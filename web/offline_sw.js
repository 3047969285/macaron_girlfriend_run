// 同一文件在多个版本之间复用。只有完整响应通过内容校验后才计入下载进度。
const CACHE = 'macaron-offline-v2';
const DELIVERY_REVISION = null;
const DELIVERY_FILES = {};
const PUBLIC_MIRROR = null;
const FONT_MANIFEST = null;
const BASE = self.registration.scope;
const transfers = new Map();

self.addEventListener('install', (event) => event.waitUntil(self.skipWaiting()));
self.addEventListener('activate', (event) => {
  event.waitUntil(self.clients.claim());
});

function fileOf(url) {
  const parsed = new URL(url);
  parsed.search = '';
  if (!parsed.href.startsWith(BASE)) return null;
  return parsed.href.slice(BASE.length) || 'index.html';
}

function fileKey(file) {
  const key = new URL(file, BASE);
  const version = DELIVERY_FILES[file]?.[1];
  if (version) key.searchParams.set('v', version);
  return key.href;
}

function cacheKey(url) {
  const file = fileOf(url);
  // 新网页可能先由上个版本的 worker 接管，主程序必须与网页所指定的版本相符。
  const requested = new URL(url).searchParams.get('v');
  if (file === 'main.dart.js' && requested) {
    return new URL('main.dart.js?v=' + encodeURIComponent(requested), BASE).href;
  }
  return fileKey(file);
}

async function matchCache(request) {
  try {
    const cache = await caches.open(CACHE);
    return await cache.match(cacheKey(request.url));
  } catch (_) {
    return undefined;
  }
}

async function checksum(bytes) {
  const hash = await crypto.subtle.digest('SHA-256', bytes);
  return Array.from(new Uint8Array(hash), (byte) => byte.toString(16).padStart(2, '0')).join('');
}

async function saveFile(file, response, checked = false) {
  if (response.status !== 200 || response.redirected) return false;
  const entry = DELIVERY_FILES[file];
  if (entry && !checked && await checksum(await response.clone().arrayBuffer()) !== entry[1]) return false;
  await (await caches.open(CACHE)).put(fileKey(file), response);
  return true;
}

// 前台加载、后台下载和多个标签页共用请求。响应头到达就可以交给游戏，写盘不挡首帧。
function transfer(file, request) {
  const active = transfers.get(file);
  if (active) return active;
  const response = fetchAsset(file, request);
  const saved = response.then((res) => saveFile(file, res.clone(), verified.has(res)))
    .catch(() => false)
    .finally(() => transfers.delete(file));
  const task = { response, saved };
  transfers.set(file, task);
  return task;
}

// 旧版字库与新版同名，HTTP 缓存也必须区分字库和清单版本。
function versionedResource(file) {
  return /^(assets\/(assets\/character|assets\/fonts|fonts|packages\/cupertino_icons)\/|fonts\/)/.test(file)
    || file === 'assets/AssetManifest.bin.json' || file === 'assets/FontManifest.json';
}

// 备用线路只读这款游戏已公开的静态文件。拿到完整数据并通过发行包摘要后才能返回，
// 防止分支缓存还在上一版、错误页被当成字体或不匹配的脚本被执行。
async function verifiedResponse(file, request, fallback, signal) {
  const url = fallback ? new URL(file, PUBLIC_MIRROR) : request;
  if (fallback) url.searchParams.set('v', DELIVERY_FILES[file][1]);
  const options = fallback
    ? { signal, credentials: 'omit', referrerPolicy: 'no-referrer', mode: 'cors' }
    : { signal };
  const result = await fetch(url, options);
  if (result.status !== 200 || result.redirected) throw new Error('资源暂不可用');
  const bytes = await result.arrayBuffer();
  const [size, hash] = DELIVERY_FILES[file];
  if (bytes.byteLength !== size || await checksum(bytes) !== hash) throw new Error('资源版本不一致');
  const headers = new Headers(result.headers);
  headers.delete('Content-Encoding');
  headers.set('Content-Length', String(size));
  if (file.endsWith('.wasm')) headers.set('Content-Type', 'application/wasm');
  if (file.endsWith('.js')) headers.set('Content-Type', 'text/javascript');
  const response = new Response(bytes, { headers });
  verified.add(response);
  return response;
}

const verified = new WeakSet();
async function fetchAsset(file, request) {
  if (file === 'assets/FontManifest.json' && FONT_MANIFEST) {
    return new Response(FONT_MANIFEST, { headers: { 'Content-Type': 'application/json' } });
  }
  const spec = DELIVERY_FILES[file];
  // 原曲要边下边播，仍交给下方 Range 流处理，不能强制等整首校验完。
  if (!PUBLIC_MIRROR || !spec || file.includes('/bgm_') ||
      !/\.(wasm|js|ttf|otf|woff2|webp|mp3|wav|json)$/.test(file)) {
    return fetch(request);
  }
  const primary = new AbortController();
  const secondary = new AbortController();
  const timeout = setTimeout(() => primary.abort(), 30000);
  // 正常网络只走本站。小文件更早切换。省流量模式仅在原请求失败时启用备用线路。
  let release;
  const start = new Promise((resolve) => { release = resolve; });
  const delay = 1300 + Math.min(5000, spec[0] / 850);
  const timer = self.navigator?.connection?.saveData ? null : setTimeout(release, delay);
  const main = verifiedResponse(file, request, false, primary.signal);
  main.catch(release);
  let backupTimeout;
  const backup = start.then(() => {
    backupTimeout = setTimeout(() => secondary.abort(), 24000);
    return verifiedResponse(file, request, true, secondary.signal);
  });
  try {
    return await Promise.any([main, backup]);
  } catch (_) {
    // 两条线路同时失败时，绕过可能损坏的 HTTP 缓存再试一次本站。
    const last = new AbortController();
    const stop = setTimeout(() => last.abort(), 12000);
    try {
      return await verifiedResponse(file, new Request(request, { cache: 'reload' }), false, last.signal);
    } finally {
      clearTimeout(stop);
    }
  } finally {
    clearTimeout(timer);
    clearTimeout(timeout);
    clearTimeout(backupTimeout);
    primary.abort();
    secondary.abort();
  }
}

async function cacheFirst(event, file) {
  const cached = await matchCache(event.request);
  if (cached) return cached;
  const request = versionedResource(file) ? new Request(fileKey(file), event.request) : event.request;
  const task = transfer(file, request);
  event.waitUntil(task.saved);
  return (await task.response).clone();
}

// 仅网页入口和未加版本的配置走网络优先。后台完成更新，断网时使用本轮已校验的副本。
async function networkFirst(event, file) {
  const response = fetch(event.request, { cache: 'no-cache' });
  event.waitUntil(response.then((res) => saveFile(file, res.clone())).catch(() => {}));
  const timeout = new Promise((resolve) => setTimeout(resolve, 2500));
  const result = await Promise.race([response, timeout]).catch(() => null);
  if (result?.ok) return result;
  const cached = await matchCache(event.request);
  if (cached) return cached;
  // 老版缓存没有内容指纹，仅允许在入口断网时找回它。
  if (file === 'index.html' || file === 'flutter_bootstrap.js') {
    const legacy = await caches.open(CACHE)
      .then((cache) => cache.match(event.request, { ignoreSearch: true })).catch(() => null);
    if (legacy) return legacy;
  }
  return response;
}

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET' || new URL(request.url).origin !== self.location.origin) return;
  const file = fileOf(request.url);
  if (!file || request.headers.has('X-Macaron-Warm')) return;
  if (file === 'main.dart.js' && cacheKey(request.url) !== fileKey(file)) return;
  if (request.headers.has('Range')) {
    event.respondWith(rangeFromCache(event));
  } else if (file === 'index.html' || file === 'flutter_bootstrap.js') {
    event.respondWith(networkFirst(event, file));
  } else if (Object.hasOwn(DELIVERY_FILES, file) || /^(assets|fonts|icons|canvaskit)\//.test(file)) {
    event.respondWith(cacheFirst(event, file));
  }
});

// 仅接受当前版本目录中的本站文件。消息来源不能传入任意 URL 或缓存键。
async function downloadFile(file, reload) {
  if (!Object.hasOwn(DELIVERY_FILES, file)) return false;
  const cache = await caches.open(CACHE);
  if (await cache.match(fileKey(file))) return true;
  // 从旧版迁移时，先校验没有版本号的缓存，匹配就复用，省下再次联网下载。
  if (!reload) {
    const previous = await cache.match(new URL(file, BASE).href);
    if (previous && await saveFile(file, previous)) return true;
  }
  const script = file === 'main.dart.js' || file === 'flutter_bootstrap.js';
  const url = script || reload || versionedResource(file) ? fileKey(file) : new URL(file, BASE);
  const abort = new AbortController();
  const timer = setTimeout(() => abort.abort(), 110000);
  try {
    const request = new Request(url, {
      cache: reload ? 'reload' : 'force-cache', priority: 'low', signal: abort.signal,
    });
    return await transfer(file, request).saved;
  } finally {
    clearTimeout(timer);
  }
}

// 新包完整后再移除被替换的旧指纹，只处理本作用域、本清单内的文件。
async function pruneReplacedFiles() {
  const cache = await caches.open(CACHE);
  const entries = await cache.keys();
  const saved = new Set(entries.map((entry) => entry.url));
  const replaced = entries.filter(({ url }) => {
    const file = fileOf(url);
    if (!file || !Object.hasOwn(DELIVERY_FILES, file)) return false;
    return url !== fileKey(file) && saved.has(fileKey(file));
  });
  await Promise.all(replaced.map((entry) => cache.delete(entry)));
  return true;
}

async function downloadPlan() {
  const cache = await caches.open(CACHE);
  const saved = new Set((await cache.keys()).map((entry) => entry.url));
  const plan = [];
  for (const [file, [size]] of Object.entries(DELIVERY_FILES)) {
    plan.push({ file, size, ready: saved.has(fileKey(file)) });
  }
  return plan;
}

self.addEventListener('message', (event) => {
  const data = event.data;
  const port = event.ports[0];
  if (!port || data?.type !== 'macaron-download') return;
  if (data.revision !== DELIVERY_REVISION) {
    port.postMessage(null);
    return;
  }
  const task = data.complete ? pruneReplacedFiles() :
    data.file ? downloadFile(data.file, data.reload) : downloadPlan();
  event.waitUntil(task.catch(() => null).then((result) => port.postMessage(result)));
});

// WebKit 先探测 0-1，再按多个偏移读取。把正在下载的完整响应切给播放器，
// 每段只读到请求的末尾，不为每次探测和跳转另开整首歌的网络请求。
function sliceStream(input, start, end) {
  const reader = input.getReader();
  let position = 0;
  return new ReadableStream({
    async pull(controller) {
      while (position <= end) {
        const { done, value } = await reader.read();
        if (done) throw new Error('歌曲下载中断');
        const offset = position;
        position += value.byteLength;
        if (position <= start) continue;
        controller.enqueue(value.subarray(Math.max(0, start - offset), end + 1 - offset));
        if (position > end) {
          controller.close();
          reader.cancel().catch(() => {});
        }
        return;
      }
    },
    cancel() {
      reader.cancel().catch(() => {});
    },
  });
}

// 浏览器通常请求 bytes=0-。若歌曲正在下载，直接分出一条流，免等整首写完再起播。
async function streamSong(event) {
  const { request } = event;
  const file = fileOf(request.url);
  const task = transfers.get(file);
  const size = DELIVERY_FILES[file]?.[0];
  const range = size && parseRange(request.headers.get('Range'), size);
  if (task && range) {
    const full = await task.response.catch(() => null);
    if (full?.status === 200 && !full.headers.has('Content-Encoding')) {
      const headers = new Headers(full.headers);
      headers.set('Content-Range', 'bytes ' + range.start + '-' + range.end + '/' + size);
      headers.set('Accept-Ranges', 'bytes');
      headers.set('Content-Length', String(range.end - range.start + 1));
      const slice = sliceStream(full.clone().body, range.start, range.end);
      return new Response(slice, { status: 206, headers });
    }
  }
  const response = await fetch(request);
  const match = /^bytes 0-(\d+)\/(\d+)$/i.exec(response.headers.get('Content-Range') || '');
  const full = response.status === 206 && match && Number(match[1]) + 1 === Number(match[2]);
  if (!full || !file.startsWith('assets/assets/audio/') || transfers.has(file)) return response;
  const headers = new Headers(response.headers);
  headers.delete('Content-Range');
  headers.set('Content-Length', match[2]);
  const whole = new Response(response.clone().body, { status: 200, headers });
  const saved = saveFile(file, whole.clone()).catch(() => false)
    .finally(() => transfers.delete(file));
  transfers.set(file, { response: Promise.resolve(whole), saved });
  event.waitUntil(saved);
  return response;
}

async function rangeFromCache(event) {
  const { request } = event;
  const cached = await matchCache(request);
  if (!cached || cached.status !== 200) return streamSong(event);
  // 音频保留为 Blob；浏览器请求小段字节时，不必在 JS 中分配整首歌的 ArrayBuffer。
  const audio = await cached.blob();
  const range = parseRange(request.headers.get('Range'), audio.size);
  if (!range) return fetch(request);
  const { start, end } = range;
  const body = audio.slice(start, end + 1);
  return new Response(body, {
    status: 206,
    statusText: 'Partial Content',
    headers: {
      'Content-Type': cached.headers.get('Content-Type') || 'application/octet-stream',
      'Content-Range': `bytes ${start}-${end}/${audio.size}`,
      'Content-Length': String(body.size),
      'Accept-Ranges': 'bytes',
    },
  });
}

// 只处理单段 bytes=a-b / bytes=a- / bytes=-n；多段或越界返回 null，交给网络判定。
function parseRange(header, size) {
  const match = /^bytes=(\d*)-(\d*)$/.exec(header || '');
  if (!match || (match[1] === '' && match[2] === '')) return null;
  const [, from, to] = match;
  const start = from === '' ? Math.max(size - Number(to), 0) : Number(from);
  const end = from === '' || to === '' ? size - 1 : Math.min(Number(to), size - 1);
  return start <= end && start < size ? { start, end } : null;
}
