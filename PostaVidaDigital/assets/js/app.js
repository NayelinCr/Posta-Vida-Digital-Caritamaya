(() => {
'use strict';
const KEY='pvd_offline_queue_v3';
const $=s=>document.querySelector(s);
const toast=(message,type='success')=>{
 const region=$('#toastRegion'); if(!region)return;
 const el=document.createElement('div');el.className=`toast toast-${type}`;el.textContent=message;region.appendChild(el);
 setTimeout(()=>{el.classList.add('toast-out');setTimeout(()=>el.remove(),300)},4200);
};
const readQueue=()=>{try{return JSON.parse(localStorage.getItem(KEY)||'[]')}catch{return []}};
const writeQueue=q=>{localStorage.setItem(KEY,JSON.stringify(q));updateQueueUI()};
const updateQueueUI=()=>{
 const q=readQueue(),count=$('#pendingCount'),actions=$('#queueActions');
 if(count)count.textContent=q.length;
 if(actions)actions.hidden=q.length===0;
};
const state=()=>{
 const el=$('#networkState');if(!el)return;
 el.textContent=navigator.onLine?'🟢 CONECTADO AL NODO LOCAL':'🔴 MODO OFFLINE RURAL';
 el.classList.toggle('offline',!navigator.onLine);
};
async function syncQueue(){
 const q=readQueue();if(!q.length){updateQueueUI();return}
 if(!navigator.onLine){toast('Sin conexión. Los registros permanecen guardados en este dispositivo.','warning');return}
 try{
  const response=await fetch(`${window.PVD.baseUrl}/api/sync_rural.php`,{method:'POST',headers:{'Content-Type':'application/json','X-CSRF-Token':window.PVD.csrf},body:JSON.stringify({items:q})});
  const payload=await response.json().catch(()=>({error:'Respuesta no válida del servidor'}));
  if(!response.ok){toast(payload.error||`El servidor rechazó la sincronización (${response.status}). La cola se conserva.`,'error');return}
  const accepted=Number(payload.accepted||0);
  writeQueue(q.slice(accepted));toast(`${accepted} registro(s) sincronizado(s).`,'success');
 }catch(err){if(err instanceof TypeError){toast('No se pudo contactar al servidor. La cola se conserva.','warning')}else{toast('Error inesperado al sincronizar.','error')}}
}
document.addEventListener('DOMContentLoaded',()=>{
 state();updateQueueUI();window.addEventListener('online',()=>{state();syncQueue()});window.addEventListener('offline',state);
 $('#syncNow')?.addEventListener('click',syncQueue);
 $('#clearQueue')?.addEventListener('click',()=>{if(confirm('¿Eliminar todos los registros pendientes guardados en este dispositivo?')){writeQueue([]);toast('Cola offline limpiada.','warning')}});
 $('#menuToggle')?.addEventListener('click',()=>$('#sidebar')?.classList.toggle('open'));
 document.querySelectorAll('form[data-offline="true"]').forEach(form=>form.addEventListener('submit',async ev=>{
  if(!form.reportValidity())return;
  if(!navigator.onLine){ev.preventDefault();enqueue(form);return}
  ev.preventDefault();
  const data=Object.fromEntries(new FormData(form).entries());
  const target=form.getAttribute('action')||window.location.pathname;
  try{
   const response=await fetch(target,{method:'POST',body:new FormData(form),credentials:'same-origin',headers:{'X-Requested-With':'XMLHttpRequest'}});
   if(response.redirected){window.location.href=response.url;return}
   if(!response.ok){const txt=await response.text();toast(`No guardado (${response.status}). ${txt.replace(/<[^>]*>/g,' ').trim().slice(0,180)}`,'error');return}
   window.location.reload();
  }catch(err){if(err instanceof TypeError){enqueue(form)}else toast('Error inesperado al enviar el formulario.','error')}
 }));
 document.querySelectorAll('input[type="search"][data-table-search]').forEach(input=>input.addEventListener('input',()=>{
  const table=document.querySelector(input.dataset.tableSearch);if(!table)return;const term=input.value.toLocaleLowerCase('es');
  table.querySelectorAll('tbody tr').forEach(tr=>tr.hidden=!tr.textContent.toLocaleLowerCase('es').includes(term));
 }));
 document.querySelectorAll('[data-imc]').forEach(form=>form.addEventListener('input',()=>{
  const peso=parseFloat(form.querySelector('[name="peso"]')?.value),talla=parseFloat(form.querySelector('[name="talla"]')?.value);
  const out=form.querySelector('[data-imc-result]');if(out)out.textContent=peso>0&&talla>0?(peso/(talla*talla)).toFixed(2):'—';
  const sp=Number(form.querySelector('[name="saturacion_o2"]')?.value),temp=Number(form.querySelector('[name="temperatura"]')?.value),fc=Number(form.querySelector('[name="frecuencia_cardiaca"]')?.value);
  let level='VERDE - Estándar',cls='triage-green';
  if(sp<85||temp>=39||fc>125||fc<45){level='ROJO - Emergencia';cls='triage-red'}
  else if((sp>=85&&sp<=88)||(temp>=37.8&&temp<39)||fc>105){level='AMARILLO - Urgencia';cls='triage-amber'}
  const badge=form.querySelector('[data-triage-result]');if(badge){badge.textContent=level;badge.className=`triage-preview ${cls}`}
 }));
});
function enqueue(form){
 const data=Object.fromEntries(new FormData(form).entries());
 const url=form.getAttribute('action')||window.location.pathname;
 const q=readQueue();q.push({url,data,queued_at:new Date().toISOString(),id:crypto.randomUUID?.()||String(Date.now())});writeQueue(q);
 form.reset();toast('Sin conexión: registro guardado en la cola local de este dispositivo.','warning');
}
})();