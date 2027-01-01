(() => {
  'use strict';

  const BUILD_SIG_KEY = 'mybible_pwa_build_sig_v1';
  const INSTALL_DISMISSED_KEY = 'mybible_pwa_install_dismissed';

  let deferredInstallPrompt = null;
  let swRegistration = null;
  let pendingUpdateMode = null; // 'sw-waiting' | 'shell-refresh'
  let latestRemoteSignature = null;
  let isReloading = false;
  let lastCheckTime = 0;

  const installBanner = document.getElementById('pwa-install-btn');
  const installDismissBtn = document.getElementById('pwa-install-dismiss');
  const installWrap = document.getElementById('pwa-install-wrap');
  const updateBanner = document.getElementById('pwa-update-banner');
  const updateApplyBtn = document.getElementById('pwa-update-apply');
  const updateDismissBtn = document.getElementById('pwa-update-dismiss');
  const installDialog = document.getElementById('pwa-install-dialog');
  const installDialogSteps = document.getElementById('pwa-install-steps');
  const installDialogClose = document.getElementById('pwa-install-dialog-close');

  function isStandaloneMode() {
    return (
      window.matchMedia('(display-mode: standalone)').matches ||
      window.matchMedia('(display-mode: fullscreen)').matches ||
      window.navigator.standalone === true
    );
  }

  function isIosSafari() {
    const ua = window.navigator.userAgent || '';
    const isIos =
      /iPad|iPhone|iPod/.test(ua) ||
      (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1);
    const isSafari = /Safari/.test(ua) && !/CriOS|FxiOS|EdgiOS/.test(ua);
    return isIos && isSafari;
  }

  function updateInstallUiVisibility() {
    if (!installWrap) return;
    if (isStandaloneMode()) {
      installWrap.hidden = true;
      return;
    }
    if (sessionStorage.getItem(INSTALL_DISMISSED_KEY) === '1' && !deferredInstallPrompt) {
      installWrap.hidden = true;
      return;
    }
    if (sessionStorage.getItem(INSTALL_DISMISSED_KEY) === '1') {
      installWrap.hidden = true;
      return;
    }
    // Show install button when browser prompt is ready OR on iOS/non-prompt browsers
    // so every user has a clear path to install or read instructions.
    installWrap.hidden = false;
  }

  function showManualInstallDialog() {
    if (!installDialog || !installDialogSteps) return;
    if (isIosSafari()) {
      installDialogSteps.innerHTML = `
        <li>اضغط على زر <strong>المشاركة (Share)</strong> أسفل شاشة Safari.</li>
        <li>مرّر للأسفل واختر <strong>«إضافة إلى الشاشة الرئيسية» (Add to Home Screen)</strong>.</li>
        <li>اضغط <strong>«إضافة» (Add)</strong> ليظهر تطبيق <strong>My Bible</strong> على شاشتك ويعمل كتطبيق مستقل.</li>
      `;
    } else {
      installDialogSteps.innerHTML = `
        <li>افتح قائمة المتصفح (أيقونة <strong>⋮</strong> أو <strong>⋯</strong> في الأعلى).</li>
        <li>اختر <strong>«تثبيت التطبيق» (Install app)</strong> أو <strong>«إضافة إلى الشاشة الرئيسية» (Add to Home screen)</strong>.</li>
        <li>أكّد التثبيت ليتم فتح <strong>My Bible</strong> في نافذة مستقلة ويدعم العمل بدون إنترنت.</li>
      `;
    }
    if (typeof installDialog.showModal === 'function') {
      installDialog.showModal();
    } else {
      installDialog.setAttribute('open', '');
    }
  }

  function setupDialogFallbacks() {
    if (!installDialog) return;
    if (!('closedBy' in HTMLDialogElement.prototype)) {
      const outside = (e, dialog) => {
        const r = dialog.getBoundingClientRect();
        return (
          e.clientX < r.left ||
          e.clientX > r.right ||
          e.clientY < r.top ||
          e.clientY > r.bottom
        );
      };
      let pressedOutside = false;
      installDialog.addEventListener('pointerdown', (e) => {
        pressedOutside = outside(e, installDialog);
      });
      installDialog.addEventListener('pointerup', (e) => {
        if (pressedOutside && outside(e, installDialog)) {
          installDialog.close();
        }
      });
    }
    installDialog.addEventListener('close', () => {
      installDialog.returnValue = '';
    });
    if (installDialogClose) {
      installDialogClose.addEventListener('click', () => {
        installDialog.close();
      });
    }
  }

  async function triggerInstall() {
    if (isStandaloneMode()) return;
    if (deferredInstallPrompt) {
      try {
        await deferredInstallPrompt.prompt();
        const choice = await deferredInstallPrompt.userChoice;
        if (choice && choice.outcome === 'accepted') {
          deferredInstallPrompt = null;
          if (installWrap) installWrap.hidden = true;
        }
      } catch (_) {
        showManualInstallDialog();
      }
      return;
    }
    showManualInstallDialog();
  }

  function showUpdateBanner(mode) {
    pendingUpdateMode = mode;
    if (updateBanner) {
      updateBanner.hidden = false;
    }
  }

  async function fetchCurrentBuildSignature() {
    try {
      const [verRes, jsHead] = await Promise.all([
        fetch('./version.json', { cache: 'no-store' }),
        fetch('./main.dart.js', { method: 'HEAD', cache: 'no-store' }),
      ]);
      const verText = verRes.ok ? await verRes.text() : '';
      const etag = jsHead.headers.get('etag') || '';
      const lastMod = jsHead.headers.get('last-modified') || '';
      const len = jsHead.headers.get('content-length') || '';
      if (!verText && !etag && !lastMod && !len) return null;
      return `${verText}|${etag}|${lastMod}|${len}`;
    } catch (_) {
      return null;
    }
  }

  async function checkForUpdates(force = false) {
    if (!navigator.onLine) return false;
    const now = Date.now();
    if (!force && now - lastCheckTime < 25000) return false;
    lastCheckTime = now;

    if (swRegistration) {
      try {
        await swRegistration.update();
        if (swRegistration.waiting) {
          showUpdateBanner('sw-waiting');
          return true;
        }
      } catch (_) {
        // Offline or transient network error
      }
    }

    const remoteSig = await fetchCurrentBuildSignature();
    if (!remoteSig) return false;

    const storedSig = localStorage.getItem(BUILD_SIG_KEY);
    if (!storedSig) {
      localStorage.setItem(BUILD_SIG_KEY, remoteSig);
      return false;
    }

    if (remoteSig !== storedSig) {
      latestRemoteSignature = remoteSig;
      showUpdateBanner('shell-refresh');
      return true;
    }
    return false;
  }

  async function applyUpdate() {
    if (updateApplyBtn) {
      updateApplyBtn.disabled = true;
      updateApplyBtn.textContent = 'جاري التحديث...';
    }

    if (latestRemoteSignature) {
      localStorage.setItem(BUILD_SIG_KEY, latestRemoteSignature);
    } else {
      localStorage.removeItem(BUILD_SIG_KEY);
    }

    // 1. If a waiting service worker exists, activate it now
    if (swRegistration && swRegistration.waiting) {
      swRegistration.waiting.postMessage({ type: 'SKIP_WAITING' });
      // controllerchange listener will reload cleanly; add safety fallback timeout
      setTimeout(() => {
        if (!isReloading) {
          isReloading = true;
          window.location.reload();
        }
      }, 2500);
      return;
    }

    // 2. Otherwise refresh app shell cache in active SW then reload
    const controller = navigator.serviceWorker && navigator.serviceWorker.controller;
    if (controller) {
      try {
        await new Promise((resolve) => {
          const channel = new MessageChannel();
          const timer = setTimeout(resolve, 4000);
          channel.port1.onmessage = () => {
            clearTimeout(timer);
            resolve();
          };
          controller.postMessage({ type: 'REFRESH_APP_SHELL' }, [channel.port2]);
        });
      } catch (_) {}
    }

    if (!isReloading) {
      isReloading = true;
      window.location.reload();
    }
  }

  function warmOfflineCache() {
    const controller = navigator.serviceWorker && navigator.serviceWorker.controller;
    if (controller && navigator.onLine) {
      controller.postMessage({ type: 'WARM_CACHE_OFFLINE' });
    }
  }

  function bindInstallEvents() {
    window.addEventListener('beforeinstallprompt', (e) => {
      e.preventDefault();
      deferredInstallPrompt = e;
      sessionStorage.removeItem(INSTALL_DISMISSED_KEY);
      updateInstallUiVisibility();
    });

    window.addEventListener('appinstalled', () => {
      deferredInstallPrompt = null;
      if (installWrap) installWrap.hidden = true;
    });

    const standaloneMedia = window.matchMedia('(display-mode: standalone)');
    if (standaloneMedia && typeof standaloneMedia.addEventListener === 'function') {
      standaloneMedia.addEventListener('change', updateInstallUiVisibility);
    }

    if (installBanner) {
      installBanner.addEventListener('click', triggerInstall);
    }

    if (installDismissBtn) {
      installDismissBtn.addEventListener('click', () => {
        sessionStorage.setItem(INSTALL_DISMISSED_KEY, '1');
        if (installWrap) installWrap.hidden = true;
      });
    }

    updateInstallUiVisibility();
  }

  function bindUpdateEvents() {
    if (updateApplyBtn) {
      updateApplyBtn.addEventListener('click', applyUpdate);
    }
    if (updateDismissBtn) {
      updateDismissBtn.addEventListener('click', () => {
        if (updateBanner) updateBanner.hidden = true;
      });
    }

    window.addEventListener('focus', () => {
      checkForUpdates(false);
    });
    document.addEventListener('visibilitychange', () => {
      if (document.visibilityState === 'visible') {
        checkForUpdates(false);
      }
    });
    window.addEventListener('online', () => {
      checkForUpdates(true);
    });
  }

  async function registerServiceWorker() {
    if (!('serviceWorker' in navigator)) return;

    // Clean up any legacy flutter_service_worker.js if previously registered on this origin
    try {
      const regs = await navigator.serviceWorker.getRegistrations();
      for (const r of regs) {
        if (r.active && r.active.scriptURL.includes('flutter_service_worker.js')) {
          await r.unregister();
        }
      }
    } catch (_) {}

    navigator.serviceWorker.addEventListener('controllerchange', () => {
      if (pendingUpdateMode === 'sw-waiting' && !isReloading) {
        isReloading = true;
        window.location.reload();
      }
    });

    try {
      swRegistration = await navigator.serviceWorker.register('./sw.js', {
        updateViaCache: 'none',
      });

      if (swRegistration.waiting && navigator.serviceWorker.controller) {
        showUpdateBanner('sw-waiting');
      }

      swRegistration.addEventListener('updatefound', () => {
        const newWorker = swRegistration.installing;
        if (!newWorker) return;
        newWorker.addEventListener('statechange', () => {
          if (
            newWorker.state === 'installed' &&
            navigator.serviceWorker.controller
          ) {
            showUpdateBanner('sw-waiting');
          }
        });
      });

      // Record initial build signature when online
      if (!localStorage.getItem(BUILD_SIG_KEY) && navigator.onLine) {
        const sig = await fetchCurrentBuildSignature();
        if (sig) localStorage.setItem(BUILD_SIG_KEY, sig);
      }

      setTimeout(() => checkForUpdates(true), 2500);
      setInterval(() => checkForUpdates(false), 15 * 60 * 1000);
      window.addEventListener(
        'flutter-first-frame',
        () => setTimeout(warmOfflineCache, 2500),
        { once: true }
      );
    } catch (err) {
      console.warn('Service worker registration failed:', err);
    }
  }

  function bindSplashDismissal() {
    const loader = document.getElementById('pwa-boot-splash');
    if (!loader) return;
    const hide = () => {
      loader.classList.add('is-hidden');
      setTimeout(() => {
        loader.remove();
      }, 260);
    };
    window.addEventListener('flutter-first-frame', hide, { once: true });
    setTimeout(hide, 30000);
  }

  window.myBiblePwa = {
    checkForUpdates: () => checkForUpdates(true),
    applyUpdate,
    triggerInstall,
    warmOfflineCache,
    isStandalone: isStandaloneMode,
  };

  setupDialogFallbacks();
  bindInstallEvents();
  bindUpdateEvents();
  bindSplashDismissal();
  registerServiceWorker();
})();
