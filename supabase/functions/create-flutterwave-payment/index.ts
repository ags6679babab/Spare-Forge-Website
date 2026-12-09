import { createClient } from "npm:@supabase/supabase-js@2";
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS"};
const json=(body:unknown,status=200)=>new Response(JSON.stringify(body),{status,headers:{...cors,"Content-Type":"application/json"}});
Deno.serve(async(req)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
 if(req.method!=="POST")return json({error:"Method not allowed"},405);
 try{
  const secret=Deno.env.get("FLW_SECRET_KEY"),redirect=Deno.env.get("FLW_REDIRECT_URL");
  if(!secret||!redirect)return json({error:"International card payments are not activated. The owner must configure Flutterwave credentials securely."},503);
  const db=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,{auth:{persistSession:false}});
  const authHeader=req.headers.get("Authorization")||"";const jwt=authHeader.replace(/^Bearer\s+/i,"");if(!jwt)return json({error:"Owner authentication required."},401);const {data:userData,error:userError}=await db.auth.getUser(jwt);if(userError||!userData.user)return json({error:"Invalid owner session."},401);const {data:admin}=await db.from("admin_users").select("user_id").eq("user_id",userData.user.id).maybeSingle();if(!admin)return json({error:"Owner authorization required."},403);
  const {order_id}=await req.json();
  const {data:order,error}=await db.from("orders").select("*").eq("id",order_id).single();
  if(error||!order)return json({error:"Order not found."},404);
  if(order.payment_status==="paid")return json({error:"This order is already paid."},409);
  if(order.status!=="pending_payment"||!order.total_kes||Number(order.total_kes)<=0)return json({error:"Shipping must be quoted before payment."},409);
  const txRef="SF-"+order.order_number+"-"+crypto.randomUUID().slice(0,8);
  const response=await fetch("https://api.flutterwave.com/v3/payments",{method:"POST",headers:{"Authorization":"Bearer "+secret,"Content-Type":"application/json"},body:JSON.stringify({
   tx_ref:txRef,amount:Number(order.total_kes).toFixed(2),currency:"KES",redirect_url:redirect,
   customer:{email:order.customer_email,name:order.customer_name,phonenumber:order.customer_phone||undefined},
   customizations:{title:"Spare Forge",description:"Order "+order.order_number},
   meta:{order_id:order.id,order_number:order.order_number}
  })});
  const result=await response.json();
  if(!response.ok||result.status!=="success"||!result.data?.link)throw new Error(result.message||"Flutterwave could not create the payment link.");
  const {error:insertError}=await db.from("payments").insert({order_id:order.id,provider:"flutterwave",provider_reference:txRef,amount_kes:Number(order.total_kes),charged_currency:"KES",status:"pending",checkout_url:result.data.link});
  if(insertError)throw insertError;
  await db.from("orders").update({payment_status:"pending",updated_at:new Date().toISOString()}).eq("id",order.id);
  return json({checkout_url:result.data.link,tx_ref:txRef});
 }catch(e){console.error(e);return json({error:e instanceof Error?e.message:"Unable to start payment."},500);}
});