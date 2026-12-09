import { createClient } from "npm:@supabase/supabase-js@2";
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS"};
const json=(body:unknown,status=200)=>new Response(JSON.stringify(body),{status,headers:{...cors,"Content-Type":"application/json"}});
const stamp=()=>{const d=new Date();return d.getUTCFullYear()+String(d.getUTCMonth()+1).padStart(2,"0")+String(d.getUTCDate()).padStart(2,"0")+String(d.getUTCHours()).padStart(2,"0")+String(d.getUTCMinutes()).padStart(2,"0")+String(d.getUTCSeconds()).padStart(2,"0")};
Deno.serve(async(req)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
 if(req.method!=="POST")return json({error:"Method not allowed"},405);
 try{
  const env=Deno.env,consumer=env.get("MPESA_CONSUMER_KEY"),consumerSecret=env.get("MPESA_CONSUMER_SECRET"),shortcode=env.get("MPESA_SHORTCODE"),passkey=env.get("MPESA_PASSKEY"),callback=env.get("MPESA_CALLBACK_URL"),token=env.get("MPESA_CALLBACK_TOKEN");
  if(!consumer||!consumerSecret||!shortcode||!passkey||!callback||!token)return json({error:"M-PESA STK Push is not configured. Owner must add Daraja credentials securely."},503);
  const db=createClient(env.get("SUPABASE_URL")!,env.get("SUPABASE_SERVICE_ROLE_KEY")!,{auth:{persistSession:false}});
  const authHeader=req.headers.get("Authorization")||"",jwt=authHeader.replace(/^Bearer\s+/i,"");if(!jwt)return json({error:"Owner authentication required."},401);
  const {data:userData,error:userError}=await db.auth.getUser(jwt);if(userError||!userData.user)return json({error:"Invalid owner session."},401);
  const {data:admin}=await db.from("admin_users").select("user_id").eq("user_id",userData.user.id).maybeSingle();if(!admin)return json({error:"Owner authorization required."},403);
  const {order_id}=await req.json();const {data:order,error}=await db.from("orders").select("*").eq("id",order_id).single();
  if(error||!order)return json({error:"Order not found."},404);
  if(order.status!=="pending_payment"||!order.total_kes||order.payment_status==="paid")return json({error:"Order must have a shipping quote and an unpaid balance."},409);
  const phone=String(order.customer_phone||"").replace(/\D/g,"");
  const normalized=phone.startsWith("0")?"254"+phone.slice(1):phone.startsWith("254")?phone:phone;
  if(!/^254[17]\d{8}$/.test(normalized))return json({error:"Customer phone must be a valid Kenyan M-PESA number (+2547... or +2541...)."},400);
  const base=env.get("MPESA_ENV")==="production"?"https://api.safaricom.co.ke":"https://sandbox.safaricom.co.ke";
  const basic=btoa(consumer+":"+consumerSecret);
  const authRes=await fetch(base+"/oauth/v1/generate?grant_type=client_credentials",{headers:{Authorization:"Basic "+basic}});
  const auth=await authRes.json();if(!authRes.ok||!auth.access_token)throw new Error("Could not authenticate with Safaricom Daraja.");
  const timestamp=stamp(),password=btoa(shortcode+passkey+timestamp);
  const callbackUrl=callback+(callback.includes("?")?"&":"?")+"token="+encodeURIComponent(token);
  const response=await fetch(base+"/mpesa/stkpush/v1/processrequest",{method:"POST",headers:{Authorization:"Bearer "+auth.access_token,"Content-Type":"application/json"},body:JSON.stringify({
   BusinessShortCode:shortcode,Password:password,Timestamp:timestamp,TransactionType:env.get("MPESA_TRANSACTION_TYPE")||"CustomerPayBillOnline",
   Amount:Math.ceil(Number(order.total_kes)),PartyA:normalized,PartyB:shortcode,PhoneNumber:normalized,CallBackURL:callbackUrl,
   AccountReference:order.order_number.slice(0,12),TransactionDesc:"Spare Forge order "+order.order_number.slice(-8)
  })});
  const result=await response.json();if(!response.ok||result.ResponseCode!=="0"||!result.CheckoutRequestID)throw new Error(result.errorMessage||result.ResponseDescription||"Safaricom did not accept the STK request.");
  const {error:saveError}=await db.from("payments").insert({order_id:order.id,provider:"mpesa",provider_reference:result.CheckoutRequestID,amount_kes:Math.ceil(Number(order.total_kes)),charged_currency:"KES",status:"pending",provider_payload:{merchant_request_id:result.MerchantRequestID,checkout_request_id:result.CheckoutRequestID,customer_phone:normalized}});
  if(saveError)throw saveError;
  await db.from("orders").update({payment_status:"pending",updated_at:new Date().toISOString()}).eq("id",order.id);
  return json({success:true,message:"STK Push sent to customer phone.",checkout_request_id:result.CheckoutRequestID});
 }catch(e){console.error(e);return json({error:e instanceof Error?e.message:"Unable to send M-PESA prompt."},500);}
});