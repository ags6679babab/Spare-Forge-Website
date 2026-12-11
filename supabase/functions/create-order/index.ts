const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS"};
const json=(body:unknown,status=200)=>new Response(JSON.stringify(body),{status,headers:{...cors,"Content-Type":"application/json"}});
Deno.serve(async(req)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
 if(req.method!=="POST")return json({error:"Method not allowed"},405);
 try{
  const url=Deno.env.get("SUPABASE_URL")!,key=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  if(!url||!key)throw new Error("Order service is not configured.");
  const { createClient } = await import("npm:@supabase/supabase-js@2");
  const db=createClient(url,key,{auth:{persistSession:false}});
  const body=await req.json();
  const name=String(body.customer_name||"").trim(),email=String(body.customer_email||"").trim(),country=String(body.country||"").trim();
  const items=Array.isArray(body.items)?body.items:[];
  if(name.length<2||!email.includes("@")||!country||items.length<1||items.length>20) return json({error:"Enter valid customer details and between 1 and 20 cart items."},400);
  const ids=[...new Set(items.map((x:any)=>String(x.product_id||"")))];
  if(ids.some((x:string)=>!/^[1-9][0-9]*$/.test(x)))return json({error:"Invalid product in cart."},400);
  const {data:products,error}=await db.from("products").select("id,name,part_number,offer_price,was_price,cost_price,active").in("id",ids).eq("active",true);
  if(error)throw error;
  if(!products||products.length!==ids.length) return json({error:"One or more parts are no longer available. Refresh your cart."},409);
  const byId=new Map(products.map((p:any)=>[p.id,p]));
  let subtotal=0,discount=0;const lines=[];
  for(const item of items){
   const p:any=byId.get(String(item.product_id)),qty=Number(item.quantity);
   if(!p||!Number.isInteger(qty)||qty<1||qty>99) return json({error:"Invalid quantity or product."},400);
   const unit=Number(p.offer_price);
   if(!Number.isFinite(unit)||unit<=0)return json({error:"A cart item does not have a confirmed selling price."},400);
   const original=Math.max(unit,Number(p.was_price||unit));const line=Math.round(unit*qty*100)/100;subtotal+=Math.round(original*qty*100)/100;discount+=Math.round((original-unit)*qty*100)/100;
   lines.push({product_id:p.id,product_name:p.name,part_number:p.part_number,quantity:qty,unit_price_kes:unit,unit_cost_kes:p.cost_price,line_total_kes:line});
  }
  subtotal=Math.round(subtotal*100)/100;
  const orderNumber="SF-"+new Date().toISOString().slice(0,10).replaceAll("-","")+"-"+crypto.randomUUID().slice(0,6).toUpperCase();
  const displayCurrency=String(body.display_currency||"KES").toUpperCase();
  const allowed=["KES","USD","EUR","GBP","JPY","AED","CAD","ZAR","TZS","UGX"];
  const orderCurrency=allowed.includes(displayCurrency)?displayCurrency:"KES";
  let rateToKes=1,rateSource="KES base";
  if(orderCurrency!=="KES"){const fxResponse=await fetch("https://open.er-api.com/v6/latest/KES");const fx=await fxResponse.json();const foreignPerKes=Number(fx?.rates?.[displayCurrency]);if(!fxResponse.ok||fx?.result!=="success"||!(foreignPerKes>0))return json({error:"Exchange-rate service is unavailable. Please submit the order in KES or try again."},503);rateToKes=1/foreignPerKes;rateSource="open.er-api.com";}
  const {data:order,error:orderError}=await db.from("orders").insert({
   order_number:orderNumber,customer_name:name,customer_email:email,customer_phone:String(body.customer_phone||"").slice(0,40),
   country,city:String(body.city||"").slice(0,100),address:String(body.address||"").slice(0,500),
   display_currency:orderCurrency,exchange_rate_to_kes:rateToKes,
   subtotal_kes:subtotal,discount_kes:discount,shipping_kes:null,total_kes:null,status:"awaiting_shipping_quote",
   payment_status:"unpaid",notes:String(body.notes||"").slice(0,1000)
  }).select("id,order_number").single();
  if(orderError)throw orderError;
  if(orderCurrency!=="KES"){const {error:rateError}=await db.from("exchange_rates").insert({base_currency:orderCurrency,quote_currency:"KES",rate:rateToKes,source:rateSource});if(rateError)console.error("Could not save FX snapshot",rateError);}
  const {error:itemError}=await db.from("order_items").insert(lines.map(x=>({...x,order_id:order.id})));
  if(itemError){await db.from("orders").delete().eq("id",order.id);throw itemError;}
  return json({order_id:order.id,order_number:order.order_number,subtotal_kes:subtotal,discount_kes:discount,status:"awaiting_shipping_quote"});
 }catch(e){console.error(e);return json({error:e instanceof Error?e.message:"Unable to create order."},500);}
});