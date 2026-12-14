const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS"};
const reply=(body:unknown,status=200)=>new Response(JSON.stringify(body),{status,headers:{...cors,"Content-Type":"application/json","Cache-Control":"no-store"}});
Deno.serve(async(req:Request)=>{
 if(req.method==="OPTIONS")return new Response(null,{status:204,headers:cors});
 if(req.method!=="POST")return reply({error:"Method not allowed"},405);
 try{
  const body=await req.json(),token=String(body.payment_token||"");
  if(!/^[A-Za-z0-9_-]{40,50}$/.test(token))return reply({error:"Invalid payment link."},400);
  const base=Deno.env.get("SUPABASE_URL"),key=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if(!base||!key)return reply({error:"Payment service unavailable."},503);
  const digest=await crypto.subtle.digest("SHA-256",new TextEncoder().encode(token));
  const hash=Array.from(new Uint8Array(digest)).map(b=>b.toString(16).padStart(2,"0")).join("");
  const headers={apikey:key,Authorization:"Bearer "+key};
  const a=await fetch(base+"/rest/v1/order_payment_access?select=order_id,expires_at&token_hash=eq."+hash,{headers});
  const access=await a.json(),row=access?.[0];
  if(!a.ok||!row||new Date(row.expires_at).getTime()<Date.now())return reply({error:"Payment link invalid or expired. Contact Spare Forge."},404);
  const o=await fetch(base+"/rest/v1/orders?select=order_number,status,payment_status,total_kes,currency:display_currency&id=eq."+encodeURIComponent(row.order_id),{headers});
  const orders=await o.json(),order=orders?.[0];
  if(!o.ok||!order)return reply({error:"Order not found."},404);
  return reply({order_number:order.order_number,status:order.status,payment_status:order.payment_status,total_kes:order.total_kes,currency:"KES"});
 }catch(e){console.error(e);return reply({error:"Unable to load order details."},500);}
});