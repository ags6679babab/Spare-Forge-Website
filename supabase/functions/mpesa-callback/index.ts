import { createClient } from "npm:@supabase/supabase-js@2";
Deno.serve(async(req)=>{
 if(req.method!=="POST")return new Response("Method not allowed",{status:405});
 const token=Deno.env.get("MPESA_CALLBACK_TOKEN");if(!token||new URL(req.url).searchParams.get("token")!==token)return new Response("Unauthorized",{status:401});
 try{
  const payload=await req.json(),callback=payload?.Body?.stkCallback;
  if(!callback?.CheckoutRequestID)return new Response("Missing checkout reference",{status:400});
  const db=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,{auth:{persistSession:false}});
  const eventKey=String(callback.CheckoutRequestID);
  const {data:payment,error}=await db.from("payments").select("*").eq("provider","mpesa").eq("provider_reference",eventKey).single();
  if(error||!payment)return new Response("Payment reference not found",{status:404});
  const saved=payment.provider_payload||{};if(String(saved.checkout_request_id||"")!==eventKey||String(saved.merchant_request_id||"")!==String(callback.MerchantRequestID||""))return new Response("M-PESA request mismatch",{status:403});
  const resultCode=Number(callback.ResultCode);
  if(resultCode===0){
   const metadata=callback.CallbackMetadata?.Item||[];
   const val=(name:string)=>metadata.find((x:any)=>x.Name===name)?.Value;
   const amount=Number(val("Amount")),receipt=String(val("MpesaReceiptNumber")||"");
   if(!receipt||amount!==Number(payment.amount_kes))throw new Error("M-PESA callback amount or receipt does not match the requested payment.");
   const {error:paymentError}=await db.from("payments").update({status:"successful",transaction_id:receipt,paid_at:new Date().toISOString(),provider_payload:payload}).eq("id",payment.id);if(paymentError)throw paymentError;
   const {error:orderError}=await db.from("orders").update({payment_status:"paid",status:"paid",updated_at:new Date().toISOString()}).eq("id",payment.order_id);if(orderError)throw orderError;
   const {error:ledgerError}=await db.from("ledger_entries").upsert({entry_type:"payment",reference_type:"payment",reference_id:payment.id,description:"M-PESA receipt "+receipt,credit_kes:Number(payment.amount_kes)},{onConflict:"entry_type,reference_type,reference_id"});if(ledgerError)throw ledgerError;
  }else{
   const {error:paymentError}=await db.from("payments").update({status:"failed",provider_payload:payload}).eq("id",payment.id);if(paymentError)throw paymentError;
   const {error:orderError}=await db.from("orders").update({payment_status:"failed",updated_at:new Date().toISOString()}).eq("id",payment.order_id);if(orderError)throw orderError;
  }
  const {error:eventError}=await db.from("payment_events").insert({provider:"mpesa",event_key:eventKey,payment_id:payment.id,verified:true,payload});if(eventError&&eventError.code!=="23505")throw eventError;
  return new Response("OK",{status:200});
 }catch(e){console.error(e);return new Response("Callback processing failed",{status:500});}
});