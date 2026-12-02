const {chromium}=require('playwright');
(async()=>{
const [proto,out]=process.argv.slice(2);
const b=await chromium.launch();
const ctx=await b.newContext({viewport:{width:1200,height:900},colorScheme:'light',reducedMotion:'reduce'});
const p=await ctx.newPage();
await p.goto('file://'+proto); await p.waitForTimeout(800);
const {css,scene}=await p.evaluate(()=>{
  document.querySelectorAll('#scene .off').forEach(e=>e.classList.remove('off'));
  const s=document.getElementById('scene').cloneNode(true);
  s.setAttribute('class','mode-idle comp-panda');
  return {css:document.querySelector('style').textContent, scene:s.outerHTML};
});
const sizes=[[5244,2950],[3840,1646]];
for (const [w,h] of sizes) for (const withText of [true,false]) {
  const q=await ctx.newPage();
  await q.setViewportSize({width:w,height:h});
  const sceneW = withText ? Math.round(h*1.44*0.78) : Math.round(h*1.44*0.86);
  const title = withText ? `<div class="copy"><div class="title">Maple's Nook</div><div class="sub">Cozy focus with a red panda</div></div>` : '';
  await q.setContent(`<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Baloo+2:wght@800&family=Nunito+Sans:wght@700&display=swap">
<style>${css}
html,body{margin:0;padding:0;width:${w}px;height:${h}px;overflow:hidden}
.bg{position:fixed;inset:0;background:radial-gradient(circle at 78% 40%, #F3EEFF 0%, #E4DDF7 45%, #D6CDF1 100%);display:flex;align-items:center;justify-content:${withText?'space-between':'center'};padding:0 ${Math.round(w*0.07)}px;box-sizing:border-box;gap:${Math.round(w*0.04)}px}
.bg::before{content:"";position:absolute;inset:0;background-image:radial-gradient(#C9BEEA ${h*0.0035}px, transparent ${h*0.0038}px);background-size:${h*0.035}px ${h*0.035}px;opacity:.55}
.copy{position:relative;display:flex;flex-direction:column;gap:${h*0.02}px;max-width:${w*0.40}px}
.title{font-family:"Baloo 2",system-ui,sans-serif;font-weight:800;color:#29243F;font-size:${h*0.15}px;line-height:.95;letter-spacing:-0.01em}
.sub{font-family:"Nunito Sans",system-ui,sans-serif;font-weight:700;color:#6B4BA8;font-size:${h*0.055}px;white-space:nowrap}
.card{position:relative;width:${sceneW}px;border-radius:${h*0.05}px;overflow:hidden;box-shadow:0 ${h*0.03}px ${h*0.08}px rgba(60,30,110,.28)}
.card svg{display:block;width:100%;height:auto}
</style><div class="bg">${title}<div class="card">${scene}</div></div>`);
  await q.waitForTimeout(1500);
  const name=`header-${w}x${h}${withText?'':'-no-text'}.png`;
  await q.screenshot({path:out+'/'+name});
  console.log(name);
  await q.close();
}
await b.close();})();
