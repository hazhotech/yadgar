// Yadgar — offline cache. Bump VERSION on every deploy.
const VERSION = 'yadgar-v3';
const CORE = ['./', './index.html', './manifest.webmanifest', './icon.svg', './icon-192.png', './icon-512.png'];
const LIB = 'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2';

self.addEventListener('install', e => {
  e.waitUntil(caches.open(VERSION).then(c => c.addAll(CORE).then(() => c.add(LIB).catch(() => {}))).then(() => self.skipWaiting()));
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== VERSION).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});

const put = (req, res) => { if (res && (res.ok || res.type === 'opaque')) { const c = res.clone(); caches.open(VERSION).then(x => x.put(req, c)); } return res; };

self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  // Never cache Supabase API traffic
  if (url.host.endsWith('supabase.co') || url.host.endsWith('supabase.in')) return;
  // Page and config: network first, cache as offline fallback
  if (req.mode === 'navigate' || url.pathname.endsWith('/config.js')) {
    const key = req.mode === 'navigate' ? './index.html' : req;
    e.respondWith(fetch(req).then(r => put(key, r)).catch(() => caches.match(key)));
    return;
  }
  // Static files, Supabase library and fonts: cache first
  if (url.origin === location.origin || url.host.endsWith('jsdelivr.net') || url.host.endsWith('gstatic.com') || url.host.endsWith('googleapis.com')) {
    e.respondWith(caches.match(req).then(hit => hit || fetch(req).then(r => put(req, r))));
  }
});
