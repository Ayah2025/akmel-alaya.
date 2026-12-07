'use strict';

// Service worker for أكمل الآية.
//
// It keeps the whole app, its fonts, the drawing engine and the mushaf text on
// the phone, so the app opens and the mushaf reads with the network cut.
// The version and the file list are stamped in at deploy time.

const VERSION = '__SW_VERSION__';
const CACHE = 'akmel-' + VERSION;
const PRECACHE = __PRECACHE__;

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE);
    await Promise.all(PRECACHE.map(async (url) => {
      try {
        await cache.add(new Request(url, { cache: 'reload' }));
      } catch (e) {
        // One missing file must not stop the rest of the app being saved.
      }
    }));
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(
      keys.filter((key) => key !== CACHE).map((key) => caches.delete(key)),
    );
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET') return;

  // Pages: the network first, so a new deploy is never hidden behind an old
  // cache, and the saved page when there is no network at all.
  const url = new URL(request.url);
  const shell = url.origin === self.location.origin &&
      /\.(html|js|json)$/.test(url.pathname) &&
      !url.pathname.includes('/assets/') &&
      !url.pathname.includes('/canvaskit/');

  if (request.mode === 'navigate' || shell) {
    event.respondWith((async () => {
      try {
        const fresh = await fetch(request);
        if (fresh && fresh.ok) {
          const cache = await caches.open(CACHE);
          cache.put(request, fresh.clone()).catch(() => {});
        }
        return fresh;
      } catch (e) {
        const cache = await caches.open(CACHE);
        const saved = (await cache.match(request)) ||
            (await cache.match('index.html')) ||
            (await cache.match('./'));
        return saved || Response.error();
      }
    })());
    return;
  }

  // Everything else: the saved copy first, because that is what makes the
  // mushaf readable offline. Anything not saved yet is fetched and kept.
  event.respondWith((async () => {
    const cache = await caches.open(CACHE);
    // Exact URL, never ignoring the version stamp: an old file must never be
    // handed to a page that is asking for the new one.
    const saved = await cache.match(request);
    if (saved) return saved;
    try {
      const response = await fetch(request);
      if (response && (response.ok || response.type === 'opaque')) {
        cache.put(request, response.clone()).catch(() => {});
      }
      return response;
    } catch (e) {
      return Response.error();
    }
  })());
});
