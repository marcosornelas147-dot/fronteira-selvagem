const one = (selector) => document.querySelector(selector);
const toggle = one('.toggle');
function menu(open) {
  toggle.setAttribute('aria-expanded', String(open));
  one('#menu').classList.toggle('show',open);
}
toggle.addEventListener('click',()=>menu(toggle.getAttribute('aria-expanded') !== 'true'));
document.addEventListener('click',e=>{ if (!toggle.contains(e.target)) menu(false); });
document.addEventListener('keydown',e=>{ if(e.key==='Escape') menu(false); });
one('#print')?.addEventListener('click',()=>window.print());
const video = one('video');
if (video) {
  const play = one('.screen button');
  play.addEventListener('click',async()=>{
    try { await video.play(); } catch { play.hidden=true; video.focus(); }
  });
  video.addEventListener('play',()=>play.hidden=true);
  video.addEventListener('ended',()=>play.hidden=false);
  const shots = [...document.querySelectorAll('.shot')];
  const filters = [...document.querySelectorAll('[data-filter]')];
  const expand=one('#expand'), dialog=one('dialog');
  let shown = shots, pos=0, expanded=false;
  function render(){
    const type=one('[data-filter][aria-pressed="true"]').dataset.filter;
    shown = shots.filter(s=>type==='all'||s.dataset.sys===type);
    shots.forEach(s=>s.hidden=!shown.includes(s)||(!expanded&&shown.indexOf(s)>=6));
    expand.hidden=shown.length<=6;
    expand.textContent=expanded?'Ver menos':('Ver todas as '+shown.length+' capturas');
    expand.setAttribute('aria-expanded',String(expanded));
  }
  filters.forEach(btn=>btn.addEventListener('click',()=>{
    filters.forEach(b=>b.setAttribute('aria-pressed',String(b===btn)));
    expanded=false;
    render();
  }));
  expand.addEventListener('click',()=>{
    expanded=!expanded;
    render();
    if (!expanded) one('#galeria').scrollIntoView();
  });
  function display(idx){
    pos=(idx+shown.length)%shown.length;
    const a=shown[pos], img=one('.viewer img');
    img.src=a.href;
    img.alt=a.querySelector('img').alt;
    one('#cap').textContent=(pos+1)+' / '+shown.length+' • '+img.alt+' • '+a.querySelector('span').textContent;
    one('.under a').href=a.href;
  }
  shots.forEach(a=>a.addEventListener('click',e=>{
    if(e.ctrlKey||e.metaKey||e.shiftKey||e.altKey||!dialog.showModal)return;
    e.preventDefault();
    display(shown.indexOf(a));
    dialog.showModal();
  }));
  dialog.addEventListener('click',e=>{if(e.target===dialog)dialog.close();});
  one('.close').addEventListener('click',()=>dialog.close());
  one('.next').addEventListener('click',()=>display(pos+1));
  one('.prev').addEventListener('click',()=>display(pos-1));
  dialog.addEventListener('keydown',e=>{
    if(e.key==='ArrowLeft')display(pos-1);
    if(e.key==='ArrowRight')display(pos+1);
  });
  let startX;
  dialog.addEventListener('touchstart',e=>startX=e.touches[0].clientX,{passive:true});
  dialog.addEventListener('touchend',e=>{
    const delta=e.changedTouches[0].clientX-startX;
    if(Math.abs(delta)>60)display(pos+(delta<0?1:-1));
  });
  render();
}
