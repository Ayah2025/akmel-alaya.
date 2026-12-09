'use strict';

// Service worker for أكمل الآية.
//
// It keeps the whole app, its fonts, the drawing engine and the mushaf text on
// the phone, so the app opens and the mushaf reads with the network cut.
// The version and the file list are stamped in at deploy time.

const VERSION = '62634353';
const CACHE = 'akmel-' + VERSION;
const PRECACHE = ["assets/AssetManifest.bin", "assets/AssetManifest.bin.json", "assets/FontManifest.json", "assets/assets/fonts/AmiriQuran-Regular.ttf", "assets/assets/quran/mushaf.json", "assets/fonts/MaterialIcons-Regular.otf", "assets/fonts/fallback/Roboto-Regular.ttf", "assets/packages/cupertino_icons/assets/CupertinoIcons.ttf", "assets/packages/material_ui/shaders/ink_sparkle.frag", "assets/quran/word_timings.json", "favicon.png", "flutter.js", "flutter_bootstrap.js", "icons/Icon-192.png", "icons/Icon-512.png", "icons/Icon-maskable-192.png", "icons/Icon-maskable-512.png", "icons/apple-touch-icon-167.png", "icons/apple-touch-icon-180.png", "index.html", "main.dart.js", "manifest.json", "version.json"];

// A deploy replaces every file on the host at once, so a page opened in the
// middle of one can end up with the old shell and the new files, which draws
// nothing at all. The new worker only takes over once the host is serving the
// build it was made for; until then the worker already installed keeps running
// and the phone stays on the last complete build.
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

    const saved = await cache.match('index.html');
    const html = saved ? await saved.text() : '';
    if (!html.includes('v=' + VERSION)) {
      // The host is still handing out the previous build. Leave the installed
      // worker in charge and let the browser try this one again later.
      await caches.delete(CACHE);
      throw new Error('build ' + VERSION + ' is not published yet');
    }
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
        // Never let the browser's own copy answer this: after a deploy it
        // would hand back the page from the build before.
        const fresh = await fetch(request, { cache: 'no-store' });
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
