/* 새 화면을 먼저 받아 보되, 2초 안에 답이 없으면 마지막에 받은 화면을 먼저 연다. 늦게 온 새 화면은 다음에 열 때 쓴다. 여행 내용(Supabase)은 여기 담지 않는다 */
/* index.html을 고쳐 올릴 때마다 C의 숫자를 올린다. 그러면 예전 화면을 비우고, 열려 있던 예전 화면도 새로 연다 */
const C='jaturi-trip-54',WAIT=2000;
self.addEventListener('install',e=>{self.skipWaiting();e.waitUntil(caches.open(C).then(c=>c.addAll(['./','jsqr.js','manifest.webmanifest','icon-192.png'].map(u=>new Request(u,{cache:'reload'})))))});
self.addEventListener('activate',e=>e.waitUntil((async()=>{const l=(await caches.keys()).filter(k=>k.startsWith('jaturi-trip-')&&k!==C);await Promise.all(l.map(k=>caches.delete(k)));await self.clients.claim();
  if(l.length)for(const w of await self.clients.matchAll({type:'window'}))w.postMessage({type:'SW_UPDATED'})})()));
self.addEventListener('fetch',e=>{
  const r=e.request;if(r.method!=='GET'||!r.url.startsWith(self.registration.scope))return;
  const nav=r.mode==='navigate'&&/^(index\.html)?$/.test(new URL(r.url).pathname.slice(new URL(self.registration.scope).pathname.length)),key=nav?'./':r,net=caches.open(C).then(async c=>{const x=await fetch(r,{cache:'no-cache'});if(x.ok)await c.put(key,x.clone()).catch(()=>{});return x});
  e.waitUntil(net.catch(()=>{}));
  e.respondWith((async()=>{const old=()=>caches.open(C).then(c=>c.match(key));
    try{const x=await Promise.race([net,new Promise(f=>setTimeout(f,WAIT))]);if(x&&x.ok)return x;return await old()||x||await net}catch(err){const h=await old();if(h)return h;throw err}})())});
/* 출발 알림 */
self.addEventListener('push',e=>{let d={};try{d=e.data.json()}catch(x){}e.waitUntil(self.registration.showNotification(d.title||'가족 여행',{body:d.body||'',tag:d.tag||'trip',icon:'icon-192.png'}))});
self.addEventListener('notificationclick',e=>{e.notification.close();e.waitUntil(self.clients.matchAll({type:'window',includeUncontrolled:true}).then(l=>{const w=l.find(c=>c.url.startsWith(self.registration.scope));return w?w.focus():self.clients.openWindow('./')}))});
