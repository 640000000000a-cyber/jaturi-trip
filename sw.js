/* 인터넷이 되면 늘 새 것을 받고, 끊기면 마지막에 받은 화면을 연다. 여행 내용(Supabase)은 여기 담지 않는다 */
const C='jaturi-trip-1',FONT=/^https:\/\/fonts\.(googleapis|gstatic)\.com\//;
self.addEventListener('install',e=>{self.skipWaiting();e.waitUntil(caches.open(C).then(c=>c.addAll(['./','manifest.webmanifest','icon-192.png'])))});
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(l=>Promise.all(l.filter(k=>k.startsWith('jaturi-trip-')&&k!==C).map(k=>caches.delete(k)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{
  const r=e.request,own=r.url.startsWith(self.registration.scope);if(r.method!=='GET'||!own&&!FONT.test(r.url))return;
  e.respondWith((async()=>{const c=await caches.open(C),key=r.mode==='navigate'?'./':r;
    if(!own){const h=await c.match(key);if(h)return h}
    try{const x=await fetch(r,own?{cache:'no-cache'}:{});if(x.ok||x.type==='opaque')c.put(key,x.clone());return x}catch(err){const h=await c.match(key);if(h)return h;throw err}})())});
