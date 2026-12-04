// Public catalogue pricing: reads active products and submits bargain offers.
(function(){
 const cfg=window.SPARE_FORGE_SUPABASE||{};
 const ready=cfg.url&&cfg.anonKey&&!cfg.url.includes('PASTE_')&&!cfg.anonKey.includes('PASTE_');
 if(!ready||!window.supabase)return;
 const db=window.supabase.createClient(cfg.url,cfg.anonKey);
 const money=n=>'KSh '+Number(n).toLocaleString('en-KE');
 async function loadPrices(){
  const {data,error}=await db.from('products').select('name,was_price,offer_price').eq('active',true);
  if(error){console.warn('Spare Forge pricing:',error.message);return;}
  const map=new Map((data||[]).map(p=>[p.name.trim().toLowerCase(),p]));
  document.querySelectorAll('.price-panel').forEach(panel=>{
   const card=panel.closest('.card,article');
   const name=(card?.querySelector('h3')?.textContent||'').trim();
   const p=map.get(name.toLowerCase());if(!p)return;
   const display=panel.querySelector('.price-display');if(!display)return;
   if(p.was_price>0&&p.offer_price>0&&p.offer_price<p.was_price){
    const saving=p.was_price-p.offer_price;
    display.innerHTML='<span class="was">'+money(p.was_price)+'</span><span class="offer">'+money(p.offer_price)+'</span><span class="saving">SAVE '+money(saving)+' · '+Math.round(saving/p.was_price*100)+'% OFF</span>';
   }else if(p.offer_price>0){display.innerHTML='<span class="offer">'+money(p.offer_price)+'</span>';}
   else display.textContent='Price on Request';
  });
 }
 window.sendBargain=async function(button){
  const panel=button.closest('.price-panel'),card=button.closest('.card,article'),input=panel?.querySelector('.bargain-input');
  const part=card?.querySelector('h3')?.textContent?.trim()||'Spare part',offer=Number(input?.value);
  if(!offer||offer<=0){input?.focus();alert('Enter your bargain offer in KSh.');return;}
  const {error}=await db.from('bargain_offers').insert({product_name:part,offer_amount:offer});
  if(error){alert('Your offer could not be saved: '+error.message);return;}
  const msg='Hello Spare Forge, my offer for '+part+' (EX-Japan spare part) is KSh '+offer.toLocaleString('en-KE')+'. Please let me know if we can agree.';
  window.open('https://wa.me/254112752649?text='+encodeURIComponent(msg),'_blank');
 };
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',loadPrices);else loadPrices();
})();