const db=window.supabase.createClient(window.SPARE_FORGE_SUPABASE.url,window.SPARE_FORGE_SUPABASE.anonKey);
const q=document.getElementById('q'),mode=document.getElementById('mode'),area=document.getElementById('area'),cards=document.getElementById('mechanicCards'),empty=document.getElementById('empty');
let profiles=[];
function renderMechanics(){
 const term=q.value.toLowerCase();
 const found=profiles.filter(function(m){
  const hay=[m.full_name,m.specialty,m.location,m.vehicle_makes,m.bio].join(' ').toLowerCase();
  const modeOK=mode.value==='all'||(mode.value==='garage'&&['Garage service','Garage and mobile'].includes(m.service_mode))||(mode.value==='mobile'&&['Mobile mechanic','Garage and mobile'].includes(m.service_mode))||(mode.value==='both'&&m.service_mode==='Garage and mobile');
  return hay.includes(term)&&modeOK&&(area.value==='all'||m.location.toLowerCase().includes(area.value.toLowerCase()));
 });
 cards.innerHTML='';
 found.forEach(function(m){
  const card=document.createElement('article');card.className='mechanic';
  const cover=document.createElement('div');cover.className='cover';
  const person=document.createElement('div');person.className='person';
  const avatar=document.createElement('div');avatar.className='avatar';
  if(m.photo_url){const img=document.createElement('img');img.src=m.photo_url;img.alt=m.full_name+' profile photo';avatar.append(img)}else{avatar.textContent='👤'}
  const info=document.createElement('div');const h=document.createElement('h3');h.textContent=m.full_name;
  const sub=document.createElement('div');sub.className='muted';sub.textContent=(m.verified?'Verified provider':'Approved provider')+' · '+m.location;info.append(h,sub);person.append(avatar,info);
  const chips=document.createElement('div');chips.className='chips';
  [m.service_mode,m.specialty].forEach(function(t){const x=document.createElement('span');x.className='chip';x.textContent=t;chips.append(x)});
  const details=document.createElement('div');details.className='details';details.textContent=[m.bio||m.specialty,m.experience_years!==null?'Experience: '+m.experience_years+' years':'',m.vehicle_makes?'Vehicles: '+m.vehicle_makes:''].filter(Boolean).join(' · ');
  const actions=document.createElement('div');actions.className='actions';const link=document.createElement('a');link.className='btn';link.href='mechanics.html?mechanic='+encodeURIComponent(m.id)+'#request';link.textContent='Request this mechanic';actions.append(link);
  card.append(cover,person,chips,details,actions);cards.append(card);
 });
 empty.style.display=found.length?'none':'block';
}
[q,mode,area].forEach(function(x){x.addEventListener('input',renderMechanics)});
async function loadMechanics(){
 cards.innerHTML='<p class="muted">Loading approved mechanics…</p>';
 const result=await db.from('mechanics').select('id,full_name,specialty,service_mode,location,experience_years,vehicle_makes,bio,photo_url,verified').eq('approval_status','Approved').eq('verified',true).order('full_name');
 if(result.error){cards.textContent='Mechanic directory is not connected yet. Please try again later.';console.error(result.error);return}
 profiles=result.data||[];renderMechanics();
}
document.getElementById('photo').addEventListener('change',function(e){const f=e.target.files[0];if(f){const img=document.createElement('img');img.src=URL.createObjectURL(f);const p=document.getElementById('preview');p.textContent='';p.append(img)}});
document.getElementById('joinForm').addEventListener('submit',async function(e){
 e.preventDefault();const v=function(id){return document.getElementById(id).value.trim()};const status=document.getElementById('joinStatus');const button=e.currentTarget.querySelector('button[type=submit]');button.disabled=true;status.textContent='Submitting your application…';
 const result=await db.from('mechanics').insert({full_name:v('fullName'),phone:v('phone'),specialty:v('specialty'),service_mode:v('serviceMode'),location:v('location'),experience_years:v('experience')?Number(v('experience')):null,vehicle_makes:v('vehicles'),credentials:v('credentials'),bio:v('bio'),approval_status:'Pending',verified:false});
 button.disabled=false;if(result.error){status.textContent='Could not submit: '+result.error.message;return}
 status.textContent='Application received. Spare Forge will review it before your profile appears in the directory.';e.currentTarget.reset();document.getElementById('preview').textContent='👤';
});
loadMechanics();