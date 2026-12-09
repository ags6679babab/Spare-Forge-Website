(function(){
 const KEY='spareforge_cart_v1';
 const money=n=>'KSh '+Number(n||0).toLocaleString('en-KE',{maximumFractionDigits:2});
 const read=()=>{try{return JSON.parse(localStorage.getItem(KEY)||'[]')}catch(_){return[]}};
 const write=items=>{localStorage.setItem(KEY,JSON.stringify(items));updateBadges()};
 function updateBadges(){const count=read().reduce((n,x)=>n+Number(x.quantity||0),0);document.querySelectorAll('[data-cart-count]').forEach(el=>el.textContent=count)}
 function add(product){
  if(!product||!product.id||!(Number(product.price)>0)){alert('This part has no confirmed selling price yet. Please enquire on WhatsApp.');return}
  const items=read(),found=items.find(x=>x.id===product.id);
  if(found)found.quantity=Math.min(99,found.quantity+1);else items.push({...product,quantity:1});
  write(items);alert(product.name+' added to your cart.');
 }
 window.SpareForgeCart={read,write,add,money,updateBadges};
 document.addEventListener('DOMContentLoaded',updateBadges);
 document.addEventListener('click',event=>{
  const btn=event.target.closest('[data-add-cart]');if(!btn)return;
  add({id:btn.dataset.productId,name:btn.dataset.productName,price:Number(btn.dataset.productPrice),wasPrice:Number(btn.dataset.productWasPrice||btn.dataset.productPrice),image:btn.dataset.productImage||'',partNumber:btn.dataset.partNumber||'',make:btn.dataset.make||'',model:btn.dataset.model||''});
 });
})();