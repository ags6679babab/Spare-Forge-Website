import { createClient } from "npm:@supabase/supabase-js@2";
Deno.serve(async(req)=>{
 if(req.method!=="POST")return new Response("Method not allowed",{status:405});
 const secret=Deno.env.get("FLW_SECRET_KEY"),hash=Deno.env.get("FLW_SECRET_HASH");
 if(!secret||!hash)return new Response("Webhook is not configured",{status:503});
 const signature=req.headers.get("verif-hash");
 if(!signature||signature!==hash)return new Response("Invalid signature",{status:401});
 try{
  const payload=await req.json(),eventKey=String(payload.id||payload.tx_ref||crypto.randomUUID());
  const db=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,{auth:{persistSession:false}});
  const {data:existing}=await db.from("payment_events").select("id").eq("provider","flutterwave").eq("event_key",eventKey).maybeSingle();
  if(existing)return new Response("Duplicate event",{status:200});
  const transactionId=String(payload.id||"");
  if(!transactionId)throw new Error("Missing transaction ID");
  const verifyRes=await fetch("https://api.flutterwave.com/v3/transactions/"+encodeURIComponent(transactionId)+"/verify",{headers:{"Authorization":"Bearer "+secret}});
  const verified=await verifyRes.json();
  if(!verifyRes.ok||verified.status!=="success"||verified.data?.status!=="successful"||verified.data?.currency!=="KES")throw new Error("Transaction verification failed");
  const txRef=String(verified.data.tx_ref||"");
  const {data:payment,error}=await db.from("payments").select("*").eq("provider_reference",txRef).single();
  if(error||!payment)throw new Error("Payment reference not found");
  if(Number(verified.data.amount)<Number(payment.amount_kes))throw new Error("Verified payment amount is below order total");
  const {error:eventError}=await db.from("payment_events").insert({provider:"flutterwave",event_key:eventKey,payment_id:payment.id,verified:true,payload});if(eventError){if(eventError.code==="23505")return new Response("Duplicate event",{status:200});throw eventError;}
  const {error:paymentError}=await db.from("payments").update({status:"successful",transaction_id:transactionId,paid_at:new Date().toISOString(),provider_payload:verified.data}).eq("id",payment.id);
  if(paymentError)throw paymentError;
  await db.from("orders").update({payment_status:"paid",status:"paid",updated_at:new Date().toISOString()}).eq("id",payment.order_id);
  await db.from("ledger_entries").upsert({entry_type:"payment",reference_type:"payment",reference_id:payment.id,description:"Flutterwave payment "+txRef,credit_kes:Number(payment.amount_kes)},{onConflict:"entry_type,reference_type,reference_id"});
  const {error:eventError}=await db.from("payment_events").insert({provider:"flutterwave",event_key:eventKey,payment_id:payment.id,verified:true,payload});if(eventError&&eventError.code!=="23505")throw eventError;\n  return new Response("OK",{status:200});
 }catch(e){console.error(e);return new Response("Verification failed",{status:400});}
});