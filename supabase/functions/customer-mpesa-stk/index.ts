const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Max-Age": "86400"
};
const reply = (body: unknown, status = 200) => new Response(JSON.stringify(body), {
  status, headers: { ...cors, "Content-Type": "application/json", "Cache-Control": "no-store" }
});
const hex = (bytes: Uint8Array) => Array.from(bytes).map(b => b.toString(16).padStart(2,"0")).join("");
const stamp = () => {
  const d = new Date();
  return d.getUTCFullYear()+String(d.getUTCMonth()+1).padStart(2,"0")+String(d.getUTCDate()).padStart(2,"0")+
    String(d.getUTCHours()).padStart(2,"0")+String(d.getUTCMinutes()).padStart(2,"0")+String(d.getUTCSeconds()).padStart(2,"0");
};
Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response(null,{status:204,headers:cors});
  if (req.method !== "POST") return reply({error:"Method not allowed"},405);
  try {
    const env = Deno.env;
    const base = env.get("SUPABASE_URL"), service = env.get("SUPABASE_SERVICE_ROLE_KEY");
    const consumer = env.get("MPESA_CONSUMER_KEY"), secret = env.get("MPESA_CONSUMER_SECRET");
    const shortcode = env.get("MPESA_SHORTCODE"), passkey = env.get("MPESA_PASSKEY");
    const callback = env.get("MPESA_CALLBACK_URL"), callbackToken = env.get("MPESA_CALLBACK_TOKEN");
    if (![base,service,consumer,secret,shortcode,passkey,callback,callbackToken].every(Boolean))
      return reply({error:"M-PESA payment service is not fully configured."},503);
    const body = await req.json();
    const paymentToken = String(body.payment_token || "");
    const rawPhone = String(body.phone || "").replace(/[^0-9]/g,"");
    const phone = rawPhone.startsWith("0") ? "254"+rawPhone.slice(1) : rawPhone.startsWith("254") ? rawPhone : rawPhone;
    if (!/^[A-Za-z0-9_-]{40,50}$/.test(paymentToken)) return reply({error:"Invalid order payment link."},400);
    if (!/^254[17][0-9]{8}$/.test(phone)) return reply({error:"Enter a valid Kenyan M-PESA number, for example 0712345678."},400);
    const digest = await crypto.subtle.digest("SHA-256",new TextEncoder().encode(paymentToken));
    const tokenHash = hex(new Uint8Array(digest));
    const headers = { apikey:service!, Authorization:"Bearer "+service!, "Content-Type":"application/json" };
    const accessRes = await fetch(base+"/rest/v1/order_payment_access?select=order_id,expires_at&token_hash=eq."+tokenHash,{headers});
    const accessRows = await accessRes.json();
    if (!accessRes.ok || !Array.isArray(accessRows) || !accessRows[0] || new Date(accessRows[0].expires_at).getTime() < Date.now())
      return reply({error:"This payment link is invalid or expired. Contact Spare Forge for help."},404);
    const orderRes = await fetch(base+"/rest/v1/orders?select=id,order_number,status,payment_status,total_kes& id=eq."+encodeURIComponent(accessRows[0].order_id),{headers});
    const orders = await orderRes.json(), order = orders?.[0];
    if (!order) return reply({error:"Order not found."},404);
    if (order.status !== "pending_payment" || !(Number(order.total_kes)>0))
      return reply({error:"Your order is not ready for payment. Spare Forge must confirm delivery and the final KES total first."},409);
    if (order.payment_status === "paid" || order.status === "paid")
      return reply({error:"This order has already been paid."},409);
    const amount = Math.ceil(Number(order.total_kes));
    const recentRes = await fetch(base+"/rest/v1/payments?select=id,status,created_at&order_id=eq."+encodeURIComponent(order.id)+"&provider=eq.mpesa&status=eq.pending&order=created_at.desc&limit=1",{headers});
    const recent = (await recentRes.json())?.[0];
    if (recent && Date.now()-new Date(recent.created_at).getTime()<120000)
      return reply({error:"A payment prompt was already requested recently. Check your phone before trying again."},429);
    const apiBase = env.get("MPESA_ENV")==="production" ? "https://api.safaricom.co.ke" : "https://sandbox.safaricom.co.ke";
    const authRes = await fetch(apiBase+"/oauth/v1/generate?grant_type=client_credentials",{headers:{Authorization:"Basic "+btoa(consumer+":"+secret)}});
    const auth = await authRes.json();
    if (!authRes.ok || !auth.access_token) return reply({error:"Could not authenticate with Safaricom. Check Daraja credentials."},502);
    const timestamp=stamp(), password=btoa(shortcode+passkey+timestamp);
    const callbackUrl=callback+(callback!.includes("?")?"&":"?")+"token="+encodeURIComponent(callbackToken!);
    const stkRes=await fetch(apiBase+"/mpesa/stkpush/v1/processrequest",{
      method:"POST",headers:{Authorization:"Bearer "+auth.access_token,"Content-Type":"application/json"},
      body:JSON.stringify({
        BusinessShortCode:shortcode,Password:password,Timestamp:timestamp,
        TransactionType:env.get("MPESA_TRANSACTION_TYPE")||"CustomerPayBillOnline",
        Amount:amount,PartyA:phone,PartyB:shortcode,PhoneNumber:phone,CallBackURL:callbackUrl,
        AccountReference:String(order.order_number).slice(0,12),
        TransactionDesc:"Spare Forge "+String(order.order_number).slice(-8)
      })
    });
    const result=await stkRes.json();
    if(!stkRes.ok || result.ResponseCode!=="0" || !result.CheckoutRequestID)
      return reply({error:result.errorMessage||result.ResponseDescription||"Safaricom did not accept the payment prompt."},502);
    const paymentRes=await fetch(base+"/rest/v1/payments",{
      method:"POST",headers:{...headers,Prefer:"return=minimal"},
      body:JSON.stringify({order_id:order.id,provider:"mpesa",provider_reference:result.CheckoutRequestID,
        amount_kes:amount,charged_currency:"KES",status:"pending",
        provider_payload:{merchant_request_id:result.MerchantRequestID,checkout_request_id:result.CheckoutRequestID,customer_phone:phone}})
    });
    if(!paymentRes.ok) throw new Error("Safaricom accepted the prompt but the payment reference could not be saved. Contact Spare Forge before retrying.");
    await fetch(base+"/rest/v1/orders?id=eq."+encodeURIComponent(order.id),{
      method:"PATCH",headers:{...headers,Prefer:"return=minimal"},
      body:JSON.stringify({payment_status:"pending",updated_at:new Date().toISOString()})
    });
    return reply({success:true,message:"M-PESA prompt sent. Check your phone and enter your M-PESA PIN there.",order_number:order.order_number});
  } catch (e) {
    console.error("customer-mpesa-stk:",e);
    return reply({error:e instanceof Error?e.message:"Unable to send M-PESA prompt."},500);
  }
});