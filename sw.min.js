// Retire legacy Chirpy offline caches; all other storage is preserved.
self.addEventListener('install',event=>event.waitUntil(self.skipWaiting()));
self.addEventListener('activate',event=>event.waitUntil((async()=>{
  const keys=await caches.keys();
  await Promise.all(keys.filter(key=>key.startsWith('chirpy-')).map(key=>caches.delete(key)));
  await self.clients.claim();
  await self.registration.unregister();
})()));
