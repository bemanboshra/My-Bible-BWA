'use strict';

// Version token: automatically stamped during `tool/build_web.ps1` builds,
// or paired with version.json/main.dart.js change detection in pwa.js.
const CACHE_VERSION = 'v1.0.0-1';
const SHELL_CACHE = `mybible-shell-${CACHE_VERSION}`;
const ASSETS_CACHE = `mybible-assets-${CACHE_VERSION}`;
const FONTS_CACHE = 'mybible-google-fonts-v1';

const CORE_SHELL_URLS = [
  './',
  './index.html',
  './manifest.json',
  './pwa.js',
  './flutter.js',
  './flutter_bootstrap.js',
  './main.dart.js',
  './version.json',
  './favicon.png',
  './icons/Icon-192.png',
  './icons/Icon-512.png',
  './icons/Icon-maskable-192.png',
  './icons/Icon-maskable-512.png',
  './icons/apple-touch-icon.png',
];

const CORE_OFFLINE_ASSETS = [
  // Flutter manifests & icon fonts
  './assets/AssetManifest.bin',
  './assets/AssetManifest.bin.json',
  './assets/FontManifest.json',
  './assets/fonts/MaterialIcons-Regular.otf',
  './assets/packages/cupertino_icons/assets/CupertinoIcons.ttf',
  // Bundled Arabic fonts
  './assets/assets/fonts/Amiri-Regular.ttf',
  './assets/assets/fonts/Cairo-Regular.ttf',
  './assets/assets/fonts/ScheherazadeNew-Regular.ttf',
  // Complete Bible text & canonical books for immediate offline reading/search
  './assets/assets/data/bible_text.json',
  './assets/assets/data/psalm_titles.json',
  './assets/assets/data/commentary/book_intros.json',
  './assets/assets/data/canonical_books/tobias.json',
  './assets/assets/data/canonical_books/judith.json',
  './assets/assets/data/canonical_books/esther_additions.json',
  './assets/assets/data/canonical_books/wisdom.json',
  './assets/assets/data/canonical_books/sirach.json',
  './assets/assets/data/canonical_books/baruch.json',
  './assets/assets/data/canonical_books/daniel_additions.json',
  './assets/assets/data/canonical_books/1_maccabees.json',
  './assets/assets/data/canonical_books/2_maccabees.json',
  './assets/assets/data/canonical_books/psalm_151.json',
  // Essential UI & theme images
  './assets/assets/images/app_icon_original.png',
  './assets/assets/images/app_icon.png',
  './assets/assets/images/coptic_bg.jpg',
  './assets/assets/images/old_testament.png',
  './assets/assets/images/new_testament.png',
  './assets/assets/images/canonical_books.png',
  './assets/assets/images/dev_logo_dark.jpg',
  './assets/assets/images/dev_logo_light.jpg',
];

async function cacheUrlsSafely(cache, urls, requestInit = { cache: 'reload' }) {
  const batchSize = 6;
  for (let i = 0; i < urls.length; i += batchSize) {
    const batch = urls.slice(i, i + batchSize);
    await Promise.allSettled(
      batch.map(async (url) => {
        try {
          const req = new Request(url, requestInit);
          const res = await fetch(req);
          if (res && res.ok) {
            await cache.put(new Request(url), res);
          }
        } catch (_) {
          // Ignore individual optional asset failure during precache.
        }
      })
    );
  }
}

async function precacheCore() {
  const shellCache = await caches.open(SHELL_CACHE);
  await cacheUrlsSafely(shellCache, CORE_SHELL_URLS, { cache: 'reload' });

  const assetsCache = await caches.open(ASSETS_CACHE);
  await cacheUrlsSafely(assetsCache, CORE_OFFLINE_ASSETS, { cache: 'reload' });
}

let isWarmingAll = false;
async function warmAllManifestAssets() {
  if (isWarmingAll) return;
  isWarmingAll = true;
  try {
    const manifestRes = await fetch('./assets/AssetManifest.bin.json');
    if (!manifestRes || !manifestRes.ok) return;
    const manifest = await manifestRes.json();
    const assetKeys = Object.keys(manifest || {});
    if (!assetKeys.length) return;

    const assetsCache = await caches.open(ASSETS_CACHE);
    const canvasKitUrls = [
      './canvaskit/chromium/canvaskit.js',
      './canvaskit/chromium/canvaskit.wasm',
      './canvaskit/canvaskit.js',
      './canvaskit/canvaskit.wasm',
    ];
    const urlsToCache = [];
    for (const url of canvasKitUrls) {
      if (!(await assetsCache.match(url))) {
        urlsToCache.push(url);
      }
    }
    for (const key of assetKeys) {
      const url = `./assets/${key}`;
      const existing = await assetsCache.match(url);
      if (!existing) {
        urlsToCache.push(url);
      }
    }

    const batchSize = 4;
    for (let i = 0; i < urlsToCache.length; i += batchSize) {
      const batch = urlsToCache.slice(i, i + batchSize);
      await Promise.allSettled(
        batch.map(async (url) => {
          try {
            const res = await fetch(url);
            if (res && res.ok) {
              await assetsCache.put(url, res);
            }
          } catch (_) {
            // Stop silently if connection drops mid-warm.
          }
        })
      );
    }
  } catch (_) {
    // Ignore when offline or manifest unavailable.
  } finally {
    isWarmingAll = false;
  }
}

self.addEventListener('install', (event) => {
  // Activate immediately ONLY on first install (when no active SW exists yet).
  // On subsequent updates, wait in 'installed' state until the user clicks "تحديث الآن".
  const isFirstInstall = !self.registration.active;
  event.waitUntil(
    (async () => {
      await precacheCore();
      if (isFirstInstall) {
        await self.skipWaiting();
      }
    })()
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      const keys = await caches.keys();
      await Promise.all(
        keys.map((key) => {
          if (
            key.startsWith('mybible-') &&
            key !== SHELL_CACHE &&
            key !== ASSETS_CACHE &&
            key !== FONTS_CACHE
          ) {
            return caches.delete(key);
          }
          return Promise.resolve(false);
        })
      );
      await self.clients.claim();
    })()
  );
});

self.addEventListener('message', (event) => {
  const data = event.data;
  if (!data || typeof data !== 'object') return;

  if (data.type === 'SKIP_WAITING') {
    self.skipWaiting();
    return;
  }

  if (data.type === 'WARM_CACHE_OFFLINE') {
    event.waitUntil(warmAllManifestAssets());
    return;
  }

  if (data.type === 'REFRESH_APP_SHELL') {
    event.waitUntil(
      (async () => {
        try {
          await caches.delete(SHELL_CACHE);
          await caches.delete(ASSETS_CACHE);
          await precacheCore();
          if (event.ports && event.ports[0]) {
            event.ports[0].postMessage({ ok: true });
          }
        } catch (err) {
          if (event.ports && event.ports[0]) {
            event.ports[0].postMessage({ ok: false, error: String(err) });
          }
        }
      })()
    );
  }
});

function isShellPathname(pathname) {
  return (
    pathname.endsWith('/') ||
    pathname.endsWith('/index.html') ||
    pathname.endsWith('/flutter_bootstrap.js') ||
    pathname.endsWith('/main.dart.js') ||
    pathname.endsWith('/main.dart.mjs') ||
    pathname.endsWith('/main.dart.wasm') ||
    pathname.endsWith('/flutter.js') ||
    pathname.endsWith('/pwa.js') ||
    pathname.endsWith('/manifest.json')
  );
}

async function networkFirstWithShellCache(request, fallbackUrl) {
  const cache = await caches.open(SHELL_CACHE);
  try {
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 6000);
    const networkRes = await fetch(request, {
      cache: 'no-cache',
      signal: controller.signal,
    });
    clearTimeout(timeoutId);
    if (networkRes && networkRes.ok) {
      await cache.put(request, networkRes.clone());
      return networkRes;
    }
  } catch (_) {
    // Offline or network timeout: fall back to cache below.
  }
  const cached =
    (await cache.match(request, { ignoreSearch: true })) ||
    (fallbackUrl ? await cache.match(fallbackUrl, { ignoreSearch: true }) : null);
  if (cached) return cached;
  return Response.error();
}

async function cacheFirstAsset(request) {
  const assetsCache = await caches.open(ASSETS_CACHE);
  const cachedAsset = await assetsCache.match(request);
  if (cachedAsset) return cachedAsset;

  const shellCache = await caches.open(SHELL_CACHE);
  const cachedShell = await shellCache.match(request);
  if (cachedShell) return cachedShell;

  try {
    const networkRes = await fetch(request);
    if (networkRes && networkRes.ok) {
      await assetsCache.put(request, networkRes.clone());
    }
    return networkRes;
  } catch (_) {
    return Response.error();
  }
}

async function handleGoogleFonts(request, url) {
  const cache = await caches.open(FONTS_CACHE);
  if (url.hostname === 'fonts.gstatic.com') {
    const cached = await cache.match(request);
    if (cached) return cached;
    try {
      const res = await fetch(request);
      if (res && res.ok) await cache.put(request, res.clone());
      return res;
    } catch (_) {
      return Response.error();
    }
  }
  // fonts.googleapis.com CSS: Stale-While-Revalidate
  const cached = await cache.match(request);
  const fetchPromise = fetch(request)
    .then((res) => {
      if (res && res.ok) cache.put(request, res.clone());
      return res;
    })
    .catch(() => null);
  return cached || (await fetchPromise) || Response.error();
}

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET') return;

  const url = new URL(request.url);

  // Never intercept service worker script itself or explicit update probe files
  if (url.origin === self.location.origin) {
    if (
      url.pathname.endsWith('/sw.js') ||
      url.pathname.endsWith('/pwa-version.json')
    ) {
      return;
    }

    // Version JSON: network-first (never stale), offline fallback
    if (url.pathname.endsWith('/version.json')) {
      event.respondWith(networkFirstWithShellCache(request));
      return;
    }

    // Navigation & mutable Flutter entry files: Network-First so updates are never blocked
    if (request.mode === 'navigate') {
      event.respondWith(networkFirstWithShellCache(request, './index.html'));
      return;
    }

    if (isShellPathname(url.pathname)) {
      event.respondWith(networkFirstWithShellCache(request));
      return;
    }

    // Static Flutter assets, CanvasKit, fonts, images, Bible JSONs & commentaries: Cache-First
    if (
      url.pathname.includes('/assets/') ||
      url.pathname.includes('/canvaskit/') ||
      url.pathname.includes('/icons/') ||
      url.pathname.endsWith('/favicon.png')
    ) {
      event.respondWith(cacheFirstAsset(request));
      return;
    }

    event.respondWith(networkFirstWithShellCache(request));
    return;
  }

  // Optional Google Fonts selected in Settings: cache safely for offline support
  if (
    url.hostname === 'fonts.googleapis.com' ||
    url.hostname === 'fonts.gstatic.com'
  ) {
    event.respondWith(handleGoogleFonts(request, url));
  }
});
