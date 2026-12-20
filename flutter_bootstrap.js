(()=>{var C={blink:!0,gecko:!1,webkit:!1,unknown:!1},A=()=>navigator.vendor==="Google Inc."||navigator.userAgent.includes("Edg/")?"blink":navigator.vendor==="Apple Computer, Inc."?"webkit":navigator.vendor===""&&navigator.userAgent.includes("Firefox")?"gecko":"unknown",T=A(),x=()=>typeof ImageDecoder>"u"?!1:T==="blink",R=()=>typeof Intl.v8BreakIterator<"u"&&typeof Intl.Segmenter<"u",j=()=>typeof window.TextCluster<"u",B=()=>{let n=[0,97,115,109,1,0,0,0,1,5,1,95,1,120,0];return WebAssembly.validate(new Uint8Array(n))},K=()=>{let n=document.createElement("canvas");return n.width=1,n.height=1,n.getContext("webgl2")!=null?2:n.getContext("webgl")!=null?1:-1},$=()=>window.chrome&&chrome.runtime&&chrome.runtime.id,f={browserEngine:T,hasImageCodecs:x(),hasChromiumBreakIterators:R(),hasTextCluster:j(),supportsWasmGC:B(),crossOriginIsolated:window.crossOriginIsolated,webGLVersion:K(),isChromeExtension:$()};function m(...n){return new URL(W(...n),document.baseURI).toString()}function W(...n){return n.filter(e=>!!e).map((e,s)=>s===0?L(e):F(L(e))).filter(e=>e.length).join("/")}function F(n){let e=0;for(;e<n.length&&n.charAt(e)==="/";)e++;return n.substring(e)}function L(n){let e=n.length;for(;e>0&&n.charAt(e-1)==="/";)e--;return n.substring(0,e)}function _(n,e){return n.canvasKitBaseUrl?n.canvasKitBaseUrl:e.engineRevision&&!e.useLocalCanvasKit?W("https://www.gstatic.com/flutter-canvaskit",e.engineRevision):"canvaskit"}var g=class{constructor(){this._scriptLoaded=!1}setTrustedTypesPolicy(e){this._ttPolicy=e}async loadEntrypoint(e){let{entrypointUrl:s=m("main.dart.js"),onEntrypointLoaded:t,nonce:r}=e||{};return this._loadJSEntrypoint(s,t,r)}async load(e,s,t,r,i){i??=a=>{a.initializeEngine(t).then(l=>l.runApp())};let{entrypointBaseUrl:o}=t,{entryPointBaseUrl:c}=t;if(!o&&c&&(console.warn("[deprecated] `entryPointBaseUrl` is deprecated and will be removed in a future release. Use `entrypointBaseUrl` instead."),o=c),e.compileTarget==="dart2wasm")return this._loadWasmEntrypoint(e,s,o,i);{let a=e.mainJsPath??"main.dart.js",l=m(o,a);return this._loadJSEntrypoint(l,i,r)}}didCreateEngineInitializer(e){typeof this._didCreateEngineInitializerResolve=="function"&&(this._didCreateEngineInitializerResolve(e),this._didCreateEngineInitializerResolve=null,delete _flutter.loader.didCreateEngineInitializer),typeof this._onEntrypointLoaded=="function"&&this._onEntrypointLoaded(e)}_loadJSEntrypoint(e,s,t){let r=typeof s=="function";if(!this._scriptLoaded){this._scriptLoaded=!0;let i=this._createScriptTag(e,t);if(r)console.debug("Injecting <script> tag. Using callback."),this._onEntrypointLoaded=s,document.head.append(i);else return new Promise((o,c)=>{console.debug("Injecting <script> tag. Using Promises. Use the callback approach instead!"),this._didCreateEngineInitializerResolve=o,i.addEventListener("error",c),document.head.append(i)})}}async _loadWasmEntrypoint(e,s,t,r){if(!this._scriptLoaded){this._scriptLoaded=!0,this._onEntrypointLoaded=r;let{mainWasmPath:i,jsSupportRuntimePath:o}=e,c=m(t,i),a=m(t,o);this._ttPolicy!=null&&(a=this._ttPolicy.createScriptURL(a));let p=(await import(a)).compileStreaming(fetch(c)),d;e.renderer==="skwasm"?d=(async()=>{let u=await s.skwasm;return window._flutter_skwasmInstance=u,{skwasm:u.wasmExports,skwasmWrapper:u,ffi:{memory:u.wasmMemory}}})():d=Promise.resolve({}),await(await(await p).instantiate(await d)).invokeMain()}}_createScriptTag(e,s){let t=document.createElement("script");t.type="application/javascript",s&&(t.nonce=s);let r=e;return this._ttPolicy!=null&&(r=this._ttPolicy.createScriptURL(e)),t.src=r,t}};async function E(n,e,s){if(e<0)return n;let t,r=new Promise((i,o)=>{t=setTimeout(()=>{o(new Error(`${s} took more than ${e}ms to resolve. Moving on.`,{cause:E}))},e)});return Promise.race([n,r]).finally(()=>{clearTimeout(t)})}var v=class{setTrustedTypesPolicy(e){this._ttPolicy=e}loadServiceWorker(e){if(!e||!("serviceWorker"in navigator))return Promise.resolve();let s=()=>{console.warn(`Loading the service worker using Flutter bootstrap is deprecated and will stop working in a future release.
For more details, see: https://github.com/flutter/flutter/issues/156910`)},t=()=>{let{serviceWorkerVersion:r,serviceWorkerUrl:i=m(`flutter_service_worker.js?v=${r}`),timeoutMillis:o=4e3}=e,c=i;this._ttPolicy!=null&&(c=this._ttPolicy.createScriptURL(c));let a=navigator.serviceWorker.register(c).then(l=>this._getNewServiceWorker(l,r)).then(this._waitForServiceWorkerActivation);return E(a,o,"prepareServiceWorker")};return e.serviceWorkerUrl!=null?(s(),t()):navigator.serviceWorker.getRegistration().then(r=>r?t():Promise.resolve())}async _getNewServiceWorker(e,s){if(!e.active&&(e.installing||e.waiting))return console.debug("Installing/Activating first service worker."),e.installing||e.waiting;if(e.active.scriptURL.endsWith(s))return console.debug("Loading from existing service worker."),e.active;{let t=await e.update();return console.debug("Updating service worker."),t.installing||t.waiting||t.active}}async _waitForServiceWorkerActivation(e){if(!e||e.state==="activated")if(e){console.debug("Service worker already active.");return}else throw new Error("Cannot activate a null service worker!");return new Promise((s,t)=>{e.addEventListener("statechange",()=>{e.state==="activated"&&(console.debug("Activated new service worker."),s())})})}};var y=class{constructor(e,s="flutter-js"){let t=e||[/\.js$/,/\.mjs$/];window.trustedTypes&&(this.policy=trustedTypes.createPolicy(s,{createScriptURL:function(r){if(r.startsWith("blob:"))return r;let i=new URL(r,window.location),o=i.pathname.split("/").pop();if(t.some(a=>a.test(o)))return i.toString();console.error("URL rejected by TrustedTypes policy",s,":",r,"(download prevented)")}}))}};var b=(n,e)=>{let s=window._flutter?.buildConfig?.wasmHashes,t=s?.[e];if(!t&&e.includes("/")){let a=e.split("/").pop();t=s?.[a]}let r="crossOriginStorage"in navigator&&"requestFileHandles"in navigator.crossOriginStorage;r&&console.log("Cross-Origin Storage is supported. See https://wicg.github.io/cross-origin-storage/ for more details.");let i=async a=>{let l={algorithm:"SHA-256",value:a};try{let[p]=await navigator.crossOriginStorage.requestFileHandles([l]),d=await p.getFile();return new Response(d,{headers:{"Content-Type":"application/wasm"}})}catch(p){p.name==="NotAllowedError"?console.warn(`Not allowed to retrieve ${e} (hash: ${a}).`):p.name!=="NotFoundError"&&console.warn(`Unexpected error during retrieval of ${e} (hash: ${a}).`,p)}},o=async()=>{if(r&&t){let l=await i(t);if(l)return l}let a=await fetch(n);if(r&&t&&a.ok){let l={algorithm:"SHA-256",value:t},p=a.clone();(async()=>{try{let d=await p.blob(),[h]=await navigator.crossOriginStorage.requestFileHandles([l],{create:!0}),w=await h.createWritable();await w.write(d),await w.close()}catch(d){console.warn(`Error storing ${e} (hash: ${t}):`,d)}})()}return a},c=WebAssembly.compileStreaming(o());return(a,l)=>((async()=>{let p=await c,d=await WebAssembly.instantiate(p,a);l(d,p)})(),{})};var I=(n,e,s,t)=>(window.flutterCanvasKitLoaded=(async()=>{if(window.flutterCanvasKit)return window.flutterCanvasKit;let r=s.hasChromiumBreakIterators&&s.hasImageCodecs;if(!r&&e.canvasKitVariant=="chromium")throw"Chromium CanvasKit variant specifically requested, but unsupported in this browser";let i=r&&e.canvasKitVariant!=="full",o=i&&e.preferWebParagraph&&s.hasTextCluster,c=t;o?c=m(c,"webparagraph"):i&&(c=m(c,"chromium"));let a=m(c,"canvaskit.js");n.flutterTT.policy&&(a=n.flutterTT.policy.createScriptURL(a));let l="canvaskit.wasm";o?l="webparagraph/canvaskit.wasm":i&&(l="chromium/canvaskit.wasm");let p=b(m(c,"canvaskit.wasm"),l),d=await import(a);return window.flutterCanvasKit=await d.default({instantiateWasm:p}),window.flutterCanvasKit})(),window.flutterCanvasKitLoaded);var U=async(n,e,s,t)=>{let i=!s.hasImageCodecs||!s.hasChromiumBreakIterators?"skwasm_heavy":e.enableWimp?"wimp":"skwasm",o=m(t,`${i}.js`),c=o;n.flutterTT.policy&&(c=n.flutterTT.policy.createScriptURL(c));let a=b(m(t,`${i}.wasm`),`${i}.wasm`),l=await import(c);return!s.crossOriginIsolated&&!e.forceSingleThreadedSkwasm&&!e.suppressMultithreadingWarning&&console.warn(`Flutter Web: Skwasm uses multi-threading and web workers for better performance, but your page needs to be cross-origin isolated to support multi-threading. Skwasm will run in single-threaded mode.
To enable multithreading, serve your app with these HTTP response headers:
  Cross-Origin-Opener-Policy: same-origin
  Cross-Origin-Embedder-Policy: require-corp
See https://web.dev/articles/coop-coep for guidance.
To silence this warning, set \`suppressMultithreadingWarning: true\` in your Flutter configuration.`),await l.default({skwasmSingleThreaded:e.enableWimp||!s.crossOriginIsolated||s.isChromeExtension||e.forceSingleThreadedSkwasm,instantiateWasm:a,locateFile:(p,d)=>p.endsWith(".ww.js")?URL.createObjectURL(new Blob([`
"use strict";

let eventListener;
eventListener = (message) => {
    const pendingMessages = [];
    const data = message.data;
    data["instantiateWasm"] = (info,receiveInstance) => {
        const instance = new WebAssembly.Instance(data["wasm"], info);
        return receiveInstance(instance, data["wasm"])
    };
    import(data.js).then(async (skwasm) => {
        await skwasm.default(data);

        removeEventListener("message", eventListener);
        for (const message of pendingMessages) {
            dispatchEvent(message);
        }
    });
    removeEventListener("message", eventListener);
    eventListener = (message) => {

        pendingMessages.push(message);
    };

    addEventListener("message", eventListener);
};
addEventListener("message", eventListener);
`],{type:"application/javascript"})):m(t,p),mainScriptUrlOrBlob:o})};var P=f.supportsWasmGC,k=class{async loadEntrypoint(e){let{serviceWorker:s,...t}=e||{},r=new y,i=new v;i.setTrustedTypesPolicy(r.policy),await i.loadServiceWorker(s).catch(c=>{console.warn("Exception while loading service worker:",c)});let o=new g;return o.setTrustedTypesPolicy(r.policy),this.didCreateEngineInitializer=o.didCreateEngineInitializer.bind(o),o.loadEntrypoint(t)}async load({serviceWorkerSettings:e,onEntrypointLoaded:s,nonce:t,config:r}={}){r??={};let i=_flutter.buildConfig;if(!i)throw"FlutterLoader.load requires _flutter.buildConfig to be set";let o=r.wasmAllowList?.[f.browserEngine]??C[f.browserEngine],c=u=>{switch(u){case"skwasm":return P?f.webGLVersion>0?o?null:`Skwasm is disabled by your wasmAllowList configuration for browser engine "${f.browserEngine}".`:"Skwasm requires WebGL support; this browser does not provide it.":"Skwasm requires WasmGC support; this browser does not implement it yet.";default:return null}},a=u=>u.compileTarget==="dart2wasm"&&!P?"dart2wasm requires WasmGC support; this browser does not implement it yet.":r.renderer&&r.renderer!=u.renderer?`The application is configured to use the "${r.renderer}" renderer; this build targets "${u.renderer}".`:c(u.renderer),l,p=[];for(let u of i.builds){let S=a(u);if(S===null){l=u;break}p.push({candidate:u,reason:S})}if(r.verboseBuildSelection)for(let u of p)console.warn(`Flutter Web: build ${u.candidate.compileTarget}/${u.candidate.renderer} was skipped: ${u.reason}`);if(!l)throw console.warn("Flutter Web: no compatible build found for this browser."+(r.verboseBuildSelection?"":" Set `verboseBuildSelection: true` in your Flutter configuration to see why each candidate was rejected.")),new Error("FlutterLoader could not find a build compatible with configuration and environment.");let d={};d.flutterTT=new y,e&&(d.serviceWorkerLoader=new v,d.serviceWorkerLoader.setTrustedTypesPolicy(d.flutterTT.policy),await d.serviceWorkerLoader.loadServiceWorker(e).catch(u=>{console.warn("Exception while loading service worker:",u)}));let h=_(r,i);l.renderer==="canvaskit"?d.canvasKit=I(d,r,f,h):l.renderer==="skwasm"&&(d.skwasm=U(d,r,f,h));let w=new g;return w.setTrustedTypesPolicy(d.flutterTT.policy),this.didCreateEngineInitializer=w.didCreateEngineInitializer.bind(w),w.load(l,d,r,t,s)}};window._flutter||(window._flutter={});window._flutter.loader||(window._flutter.loader=new k);})();
//# sourceMappingURL=flutter.js.map

if (!window._flutter) {
  window._flutter = {};
}
_flutter.buildConfig = {"engineRevision":"deb287481e3ce9468f3434937ced4240a70539ca","wasmHashes":{"wimp.wasm":"e924eaafd801d41e017d178f3fd5cf8a417f641fe35c9ed34a4e1d7582283e0c","webparagraph/canvaskit.wasm":"0ce1b05082efdc8529550e8a01f6ff0593972d55525035010e26f5600aa9f254","skwasm.wasm":"e540fd5e8303b7b68ec2718cb49e9c421f8ade3075b15e02a7059a62654df9a1","chromium/canvaskit.wasm":"ae8ff1d858140f7b1300ced3fa89fb8c9dce0a400a0f4f1e11f6dcfb3315fdcf","canvaskit.wasm":"fbed517a43e82452404446683f00f2e876d835aed84410695759e67b6bb01cd3","skwasm_heavy.wasm":"565f5cc1cca6ab120f11934b105f01fec4b58b480c82e0889dca93af8e6f8635"},"builds":[{"compileTarget":"dart2js","renderer":"canvaskit","mainJsPath":"main.dart.js"}],"useLocalCanvasKit":true};


{
  const ENTRY_REVISION = '6a94f81b03feb3eb102a6af50f9192f02675b10402ab2ffb64aa9b8f97c59eac';
  const STARTUP_FONTS = ["assets/FontManifest.json", "assets/fonts/MaterialIcons-Regular.otf", "assets/assets/fonts/LetterSerif.ttf", "assets/assets/fonts/NotoSansSC-Regular.ttf", "assets/assets/fonts/NotoSansSC-Bold.ttf", "assets/assets/fonts/Roboto-Regular.ttf", "assets/assets/fonts/NotoColorEmoji-Subset.ttf", "assets/packages/cupertino_icons/assets/CupertinoIcons.ttf"];
  const DELIVERY_REVISION = 'fbb7b81e5dc24665fcc69b73faee912a1ce48ad1c003927985c66c951162612a';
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
