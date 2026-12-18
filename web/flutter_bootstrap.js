{{flutter_js}}
{{flutter_build_config}}

{
  const ENTRY_REVISION = null;
  const STARTUP_FONTS = [];
  const DELIVERY_REVISION = null;
  const BUILD_KEY = 'macaron.build';
  const WARM_KEY = 'macaron.warm';
  const sw = navigator.serviceWorker;
  const wait = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

  function store(key, value) {
    try {
      localStorage.setItem(key, value);
    } catch (_) {
      // 隐私模式中存档不可用，网页仍可正常启动。
    }
  }

  async function developmentBuildId() {
    try {
      const response = await fetch('.last_build_id', { cache: 'no-store' });
      const value = (await response.text()).trim();
      if (response.ok && /^[a-zA-Z0-9_-]{8,128}$/.test(value)) return value;
    } catch (_) {}
    try {
      return localStorage.getItem(BUILD_KEY) || String(Date.now());
    } catch (_) {
      return String(Date.now());
    }
  }

  function requestWorker(file, reload = false, complete = false) {
    return new Promise((resolve) => {
      const channel = new MessageChannel();
      const finish = (result) => {
        clearTimeout(timer);
        channel.port1.close();
        resolve(result);
      };
      const timer = setTimeout(() => finish(null), file ? 120000 : 5000);
      channel.port1.onmessage = (event) => finish(event.data);
      try {
        sw.controller.postMessage({
          type: 'macaron-download', revision: DELIVERY_REVISION, file, reload, complete,
        }, [channel.port2]);
      } catch (_) {
        finish(null);
      }
    });
  }

  const aac = !!document.createElement('audio').canPlayType('audio/mp4; codecs="mp4a.40.2"');
  let compact = Math.min(innerWidth, innerHeight) < 600;
  let song = 'bgm_suyan';
  let jobs = [];
  let started = false;
  let storageUnavailable = false;
  let restart = false;
  let running = false;
  let paused = !!navigator.connection?.saveData;
  let manual = false;
  let includeVoices = false;
  const downloads = window.macaronDownloads = {
    phase: 'waiting', loaded: 0, total: 0,
    get accelerated() { return manual; },
    prioritize(asset, small) {
      song = asset.split('/').pop().replace(/\.mp3$/, '');
      compact = small;
    },
    pause() {
      paused = true;
      update('paused');
    },
    resume() {
      if (downloads.phase === 'playable') includeVoices = true;
      paused = false;
      manual = true;
      if (running) update('loading');
      else startDownloads();
    },
  };

  function update(phase) {
    downloads.phase = phase;
    window.dispatchEvent(new Event('macaron-progress'));
  }

  const voiceFile = (file) => /^assets\/assets\/audio\/(road|story|suyan)\/[^/]+\.mp3$/.test(file);

  // 只取浏览器正在使用的引擎、歌曲格式和屏幕尺寸，避免同一内容下载两份。
  function selectFiles(plan) {
    const slim = performance.getEntriesByType('resource')
      .some((entry) => entry.name.includes('/canvaskit/chromium/'));
    const photos = new Set(plan.filter(({ file }) => file.includes('/worlds/compact/'))
      .map(({ file }) => file.replace('/compact/', '/')));
    const saved = new Set(plan.filter((entry) => entry.ready).map((entry) => entry.file));
    return plan.filter(({ file, ready }) => {
      if (file.startsWith('canvaskit/webparagraph/')) return false;
      if (file.startsWith('canvaskit/')) return file.includes('/chromium/') === slim;
      if (file.includes('/worlds/compact/')) return compact;
      if (photos.has(file)) return !compact;
      // 已停用的四段音效不再随游戏预取。额外字库只在歌词版本变化时才有用。
      if (file.endsWith('.mp4') || file.endsWith('/NotoSansSC-Lyrics.ttf')) return false;
      if (voiceFile(file)) return includeVoices;
      if (file.endsWith('.mp3')) {
        if (!file.includes('/bgm_')) return false;
        if (!aac) return true;
        const stream = file.replace('/audio/', '/audio/stream/').replace('.mp3', '.m4a');
        return ready && !saved.has(stream);
      }
      if (file.endsWith('.m4a')) {
        return aac && (ready || !saved.has(originalSong(file)));
      }
      return true;
    });
  }

  function priority(file) {
    if (file.includes('/' + song + '.')) return 0;
    if (!file.startsWith('assets/assets/') && !file.startsWith('fonts/')) return 1;
    if (/\/(treats|song-guardians|streets-0|neighbors-0)\.webp$/.test(file)) return 2;
    if (voiceFile(file)) return 7;
    if (file.includes('/audio/') && !file.includes('/bgm_')) return 3;
    if (file.includes('/worlds/') || file.includes('/character/')) return 4;
    if (file.includes('/bgm_')) return 5;
    return 6;
  }

  function parallelism() {
    const net = navigator.connection;
    if (constrained || (net && (/2g|3g/.test(net.effectiveType) || (net.downlink > 0 && net.downlink < 2)))) {
      const playing = jobs.find((job) => priority(job.file) === 0);
      return manual || playing?.ready ? 2 : 1;
    }
    return manual ? 6 : 3;
  }

  function originalSong(file) {
    return file.replace('/stream/', '/').replace('.m4a', '.mp3');
  }

  // 单项失败不拦队列。若轻量音源持续不可达，离线包也与播放器一样切回原曲。
  async function download(job, attempt) {
    job.ready = await requestWorker(job.file, attempt > 0) === true;
    if (!job.ready && attempt === 1 && job.file.endsWith('.m4a')) {
      const original = originalSong(job.file);
      const fallback = inventory.find((entry) => entry.file === original);
      if (fallback) {
        downloads.total += fallback.size - job.size;
        Object.assign(job, fallback);
      }
    }
    if (job.ready) downloads.loaded += job.size;
    update(paused ? 'paused' : 'loading');
  }

  async function fillMissing(attempt) {
    const queue = jobs.filter((job) => !job.ready);
    let sortedFor;
    const pending = new Set();
    while (queue.length && !paused && navigator.onLine) {
      if (pending.size >= parallelism()) {
        await Promise.race(pending);
        continue;
      }
      if (sortedFor !== song) {
        queue.sort((a, b) => priority(a.file) - priority(b.file));
        sortedFor = song;
      }
      const task = download(queue.shift(), attempt).finally(() => pending.delete(task));
      pending.add(task);
    }
    await Promise.all(pending);
  }

  let inventory = [];
  async function cachePlan(plan) {
    inventory = plan;
    jobs = selectFiles(plan).map((job) => ({ ...job }));
    downloads.loaded = jobs.reduce((sum, job) => sum + (job.ready ? job.size : 0), 0);
    downloads.total = jobs.reduce((sum, job) => sum + job.size, 0);
    if (jobs.some((job) => !job.ready)) store(WARM_KEY, '');
    update('loading');
    for (let attempt = 0; attempt < 3 && jobs.some((job) => !job.ready); attempt++) {
      if (paused || !navigator.onLine) break;
      if (attempt) await wait(800 * attempt);
      await fillMissing(attempt);
    }
    if (jobs.every((job) => job.ready)) {
      store(WARM_KEY, DELIVERY_REVISION);
      requestWorker(null, false, true);
      const moreVoices = !includeVoices && plan.some((job) => !job.ready && voiceFile(job.file));
      update(moreVoices ? 'playable' : 'complete');
    } else {
      update(paused ? 'paused' : navigator.onLine ? 'retry' : 'offline');
    }
  }

  async function startDownloads() {
    if (!started) return;
    if (running) {
      restart = true;
      return;
    }
    if (storageUnavailable || !sw || !window.isSecureContext || !DELIVERY_REVISION) {
      return update('unavailable');
    }
    if (!sw.controller) return update(navigator.onLine ? 'waiting' : 'offline');
    running = true;
    try {
      const plan = await requestWorker(null);
      if (!plan?.length) return update('retry');
      await cachePlan(plan);
    } catch (_) {
      update('retry');
    } finally {
      running = false;
      if (restart) {
        restart = false;
        startDownloads();
      }
    }
  }

  let firstFrame = false;
  let constrained = false;
  function prepareFonts() {
    if (firstFrame || !sw?.controller) return;
    for (const file of STARTUP_FONTS) requestWorker(file);
  }

  function registerDownloads() {
    if (sw && window.isSecureContext) {
      sw.addEventListener('controllerchange', () => {
        setTimeout(prepareFonts, 50);
        startDownloads();
      });
      setTimeout(prepareFonts, 0);
      window.macaronWorker?.then((registration) => {
        storageUnavailable = !registration && !sw.controller;
        if (storageUnavailable) update('unavailable');
      });
    }
    window.addEventListener('online', startDownloads);
    window.addEventListener('flutter-first-frame', () => {
      firstFrame = true;
      constrained = performance.now() > 4500;
      // 首屏照片先拿到带宽，再让音乐和关卡资源开始下载。
      setTimeout(() => {
        started = true;
        startDownloads();
      }, 650);
    }, { once: true });
  }

  // 刷新版时旧服务可能仍用上版清单返回同名立绘。离线和同版启动不等待。
  function waitForController(ms) {
    return new Promise((resolve) => {
      const finish = () => {
        clearTimeout(timer);
        sw.removeEventListener('controllerchange', finish);
        resolve();
      };
      const timer = setTimeout(finish, ms);
      sw.addEventListener('controllerchange', finish);
      window.macaronWorker?.then((registration) => {
        if (!registration) finish();
      });
    });
  }

  async function startGame() {
    registerDownloads();
    const version = ENTRY_REVISION || await developmentBuildId();
    store(BUILD_KEY, DELIVERY_REVISION || version);
    for (const build of _flutter.buildConfig.builds) {
      if (!build.mainJsPath) continue;
      const entry = new URL(build.mainJsPath, document.baseURI);
      entry.searchParams.set('v', version);
      build.mainJsPath = entry.href;
    }
    const controller = sw?.controller;
    if (controller && navigator.onLine && DELIVERY_REVISION &&
        new URL(controller.scriptURL).searchParams.get('v') !== DELIVERY_REVISION) {
      await waitForController(2000);
    } else if (sw && !controller && window.macaronRelay && window.macaronWorker) {
      await waitForController(2500);
    } else if (sw && !controller && navigator.vendor === 'Apple Computer, Inc.') {
      // WebKit 首访尽量等接管，避免页面和离线服务重复下载引擎。
      await waitForController(350);
    }
    await _flutter.loader.load({
      config: { fontFallbackBaseUrl: new URL('fonts/', document.baseURI).href },
    });
  }

  startGame().catch((error) => {
    console.warn('游戏启动未完成', error);
    window.dispatchEvent(new Event('macaron-boot-error'));
  });
}
