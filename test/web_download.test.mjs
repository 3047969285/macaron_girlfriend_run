// node --test
import { createHash, webcrypto } from 'node:crypto';
import { strict as assert } from 'node:assert';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { setTimeout as sleep } from 'node:timers/promises';
import { runInNewContext } from 'node:vm';
import { MessageChannel } from 'node:worker_threads';

const source = readFileSync(new URL('../web/flutter_bootstrap.js', import.meta.url), 'utf8')
  .split('\n').slice(2).join('\n')
  .replace('const ENTRY_REVISION = null', "const ENTRY_REVISION = 'script'")
  .replace('const DELIVERY_REVISION = null', "const DELIVERY_REVISION = 'release'");
const current = 'assets/assets/audio/stream/bgm_lost.m4a';
const original = 'assets/assets/audio/bgm_lost.mp3';
const photo = 'assets/assets/worlds/compact/lost.webp';
const engine = 'canvaskit/chromium/canvaskit.wasm';
const files = [current, original, photo, engine, 'canvaskit/canvaskit.wasm',
  'assets/assets/worlds/lost.webp', 'assets/assets/audio/morning.mp3',
  ...Array.from({ length: 9 }, (_, i) => 'assets/assets/character/' + i + '.webp')];

function simulate({ saveData = false, slow = false, fail = () => false, disconnectAt, revision = 'release', extra = [] } = {}) {
  const window = Object.assign(new EventTarget(), { isSecureContext: true });
  const worker = new EventTarget();
  const records = { hits: [], max: 0, stored: new Set([engine]), launches: 0 };
  const navigator = { serviceWorker: worker, onLine: true, connection: { saveData } };
  let active = 0;
  worker.controller = {
    scriptURL: 'https://example.test/play/offline_sw.js?v=' + revision,
    async postMessage({ file, complete }, [port]) {
      if (complete) return port.postMessage(true);
      if (!file) {
        return port.postMessage([...files, ...extra].map((file) => ({
          file, ready: records.stored.has(file), size: 40,
        })));
      }
      records.hits.push(file);
      // 在请求发出时切换网络，让在途请求完成，避免轮询错过断线时机。
      if (records.hits.length === disconnectAt) navigator.onLine = false;
      records.max = Math.max(++active, records.max);
      await sleep(4);
      active--;
      if (!fail(file)) records.stored.add(file);
      port.postMessage(records.stored.has(file));
    },
  };
  const build = { mainJsPath: 'main.dart.js' };
  const settings = new Map();
  runInNewContext(source, {
    window, navigator, Event, MessageChannel, URL, clearTimeout,
    setTimeout: (callback, ms) => setTimeout(callback, ms < 5000 ? 1 : ms),
    document: { baseURI: 'https://example.test/play/', createElement: () => ({ canPlayType: () => 'maybe' }) },
    innerWidth: 844, innerHeight: 390, localStorage: { setItem: (k, v) => settings.set(k, v) },
    performance: { now: () => slow ? 15000 : 50, getEntriesByType: () => [{ name: '/' + engine }] },
    _flutter: { buildConfig: { builds: [build] }, loader: { load: async () => records.launches++ } },
  });
  assert.equal(build.mainJsPath, 'https://example.test/play/main.dart.js?v=script');
  const api = window.macaronDownloads;
  api.prioritize('audio/bgm_lost.mp3', true);
  window.dispatchEvent(new Event('flutter-first-frame'));
  return { api, window, records, settings, navigator };
}

async function until(ready) {
  for (let attempt = 0; attempt < 200; attempt++) {
    if (ready()) return;
    await sleep(5);
  }
  assert.fail('下载状态未及时到达');
}

test('旧缓存升级先等新服务接管，同版刷新直接启动', async () => {
  assert.equal(simulate({ saveData: true }).records.launches, 1);
  const { records, navigator } = simulate({ revision: 'previous', saveData: true });
  assert.equal(records.launches, 0);
  const sw = navigator.serviceWorker;
  sw.controller.scriptURL = 'https://example.test/play/offline_sw.js?v=release';
  sw.dispatchEvent(new Event('controllerchange'));
  await Promise.resolve();
  assert.equal(records.launches, 1);
});

test('更新服务无回应时也能启动，迟来的接管不会重复启动', async () => {
  const { records, navigator } = simulate({ revision: 'previous', saveData: true });
  assert.equal(records.launches, 0);
  await until(() => records.launches === 1);
  navigator.serviceWorker.dispatchEvent(new Event('controllerchange'));
  await sleep(5);
  assert.equal(records.launches, 1);
});

test('快网并行，优先当前歌曲，已缓存引擎、原图及另一种音频不会重复下载', async () => {
  const { records, api, settings } = simulate();
  await until(() => api.phase === 'complete');
  assert.equal(records.hits[0], current);
  assert.equal(records.max, 3);
  assert.equal(records.hits.length, 11);
  assert(records.hits.includes(photo));
  assert(!records.hits.some((name) => name.includes('wasm') || name.endsWith('.mp3')));
  assert.equal(api.loaded, 480);
  assert.equal(settings.get('macaron.warm'), 'release');
});

test('慢网继续准备，单文件失败可重试，失败前已完成的文件不重下', async () => {
  let broken = true;
  const { records, api, settings } = simulate({ slow: true, fail: (file) => broken && file === photo });
  await until(() => api.phase === 'retry');
  assert(records.max <= 2);
  assert.equal(records.hits.filter((name) => name === photo).length, 3);
  assert.equal(api.loaded, api.total - 40);
  assert(!settings.get('macaron.warm'));
  broken = false;
  const before = records.hits.length;
  api.resume();
  await until(() => api.phase === 'complete');
  assert.deepEqual(records.hits.slice(before), [photo]);
});

test('省流量时等待用户开始，手动加速和断线恢复均保留进度', async () => {
  const { records, api, window, navigator } = simulate({ saveData: true, disconnectAt: 6 });
  await until(() => api.phase === 'paused');
  assert.equal(records.hits.length, 0);
  api.resume();
  await until(() => api.phase === 'offline');
  assert.equal(records.max, 6);
  assert.equal(records.hits.length, 6);
  assert.equal(api.loaded, 280); // 预存引擎和本批六项，每项 40 字节。
  navigator.onLine = true;
  window.dispatchEvent(new Event('online'));
  await until(() => api.phase === 'complete');
  assert.equal(api.loaded, api.total);
  assert.equal(records.hits.length, 11);
  assert.equal(new Set(records.hits).size, records.hits.length);
});

test('轻量音频两次失败后用完整 MP3 补齐，不拖住其他资源', async () => {
  const { records, api } = simulate({ fail: (name) => name === current });
  await until(() => api.phase === 'complete');
  assert.equal(records.hits.filter((name) => name === current).length, 2);
  assert.equal(records.hits.at(-1), original);
  assert.equal(api.loaded, api.total);
});

test('同名角色换图时，首帧和离线下载都请求新指纹，保留原音频请求', async () => {
  const base = 'https://example.test/game/';
  const hero = 'assets/assets/character/boyfriend.webp';
  const manifest = 'assets/AssetManifest.bin.json';
  const font = 'assets/assets/fonts/NotoSansSC-Regular.ttf';
  const specs = {
    [hero]: [5, 'new'], [manifest]: [4, 'list'], [current]: [3, 'audio'], [font]: [6, 'font2'],
  };
  const code = readFileSync(new URL('../web/offline_sw.js', import.meta.url), 'utf8')
    .replace('const DELIVERY_FILES = {}', 'const DELIVERY_FILES = ' + JSON.stringify(specs));
  const hits = [];
  const scope = {
    self: { registration: { scope: base }, addEventListener() {} },
    caches: { open: async () => ({ match: async () => undefined }) },
    fetch: async (request) => {
      hits.push(request.url);
      return new Response(null, { status: 404 });
    },
    URL, Request, AbortController, setTimeout, clearTimeout,
  };
  runInNewContext(code, scope);
  for (const file of [hero, manifest, current, font]) {
    let saved;
    await scope.cacheFirst({ request: new Request(base + file), waitUntil(p) { saved = p; } }, file);
    await saved;
    await scope.downloadFile(file, false);
  }
  const urls = [hero + '?v=new', manifest + '?v=list', current, font + '?v=font2'];
  assert.deepEqual(hits, urls.flatMap((file) => [base + file, base + file]));
});

test('WebKit 探测、跨块偏移和末尾范围从同一首歌中精确切片', async () => {
  const code = readFileSync(new URL('../web/offline_sw.js', import.meta.url), 'utf8');
  const scope = { self: { registration: { scope: 'https://example.test/game/' }, addEventListener() {} }, ReadableStream };
  runInNewContext(code, scope);
  const expected = Uint8Array.from({ length: 35 }, (_, i) => i);
  for (const header of ['bytes=0-1', 'bytes=0-', 'bytes=12-29', 'bytes=-8', 'bytes=32-99']) {
    const { start, end } = scope.parseRange(header, expected.length);
    const input = new ReadableStream({
      start(controller) {
        for (let i = 0; i < expected.length; i += 7) controller.enqueue(expected.slice(i, i + 7));
        controller.close();
      },
    });
    const body = await new Response(scope.sliceStream(input, start, end)).arrayBuffer();
    assert.deepEqual(new Uint8Array(body), expected.slice(start, end + 1));
  }
  assert.equal(scope.parseRange('bytes=200-300', expected.length), null);
});

test('普通开局不抢下全部人物线，主动补齐时复用原缓存且不下载旧音效', async () => {
  const voices = ['story/a', 'road/b', 'suyan/c'].map((id) => 'assets/assets/audio/' + id + '.mp3');
  const { api, records } = simulate({
    extra: [...voices, 'assets/assets/fonts/NotoSansSC-Lyrics.ttf', 'assets/assets/audio/meme_gum.mp4'],
  });
  await until(() => api.phase === 'playable');
  assert.equal(records.hits.length, 11);
  assert(!records.hits.some((file) => file.endsWith('.mp3')));
  api.resume();
  await until(() => api.phase === 'complete');
  assert.deepEqual(records.hits.slice(11), voices);
  assert.equal(api.loaded, api.total);
});

function simulateDelivery(handler, saveData = false) {
  const base = 'https://example.test/play/';
  const file = 'assets/assets/fonts/NotoSansSC-Regular.ttf';
  const hash = createHash('sha256').update('font').digest('hex');
  const inventory = { [file]: [4, hash], [current]: [5, 'audio'], [original]: [6, 'music'] };
  const code = readFileSync(new URL('../web/offline_sw.js', import.meta.url), 'utf8')
    .replace('const DELIVERY_FILES = {}', 'const DELIVERY_FILES = ' + JSON.stringify(inventory))
    .replace('const PUBLIC_MIRROR = null', "const PUBLIC_MIRROR = 'https://mirror.test/game/'");
  const hits = [];
  const scope = {
    self: { registration: { scope: base }, navigator: { connection: { saveData } }, addEventListener() {} },
    URL, Request, Response, Headers, AbortController, crypto: webcrypto, clearTimeout,
    setTimeout: (fn, ms) => setTimeout(fn, ms < 7000 ? 8 : 400),
    fetch: async (req, options) => {
      const url = req.url || req.href;
      hits.push(url);
      return handler(new URL(url), options, req);
    },
  };
  runInNewContext(code, scope);
  return { hits, get: (path = file) => scope.fetchAsset(path, new Request(base + path)) };
}

test('本站可用只请求一次，非清单及音乐流不切到其他主机', async () => {
  const { hits, get } = simulateDelivery(() => new Response('font'));
  assert.equal(await (await get()).text(), 'font');
  await sleep(15);
  assert.equal(hits.length, 1);
  await get(current);
  await get(original);
  await get('outside/account.json');
  assert.equal(hits.length, 4);
  assert(hits.every((s) => s.startsWith('https://example.test/')));
});

test('主站字体卡住后从备线取同一文件，不带凭据和来源，取消慢请求', async () => {
  let stopped = false;
  const { hits, get } = simulateDelivery((url, options) => {
    if (url.hostname === 'mirror.test') {
      assert.equal(options.credentials, 'omit');
      assert.equal(options.referrerPolicy, 'no-referrer');
      return new Response('font');
    }
    return new Promise((_, reject) => options.signal.addEventListener('abort', () => {
      stopped = true;
      reject(new Error('cancelled'));
    }));
  });
  assert.equal(await (await get()).text(), 'font');
  assert.equal(hits.length, 2);
  assert.equal(stopped, true);
});

test('备用线路返回旧字库，即使长度相同也不能交给游戏，重新向本站取', async () => {
  const { hits, get } = simulateDelivery((url, options, req) => {
    if (url.hostname === 'mirror.test') return new Response('fake');
    return req.cache === 'reload' ? new Response('font') : new Response('lost', {status: 503});
  }, true);
  assert.equal(await (await get()).text(), 'font');
  assert.equal(hits.length, 3);
  const corrupt = simulateDelivery(() => new Response('fake'));
  await assert.rejects(corrupt.get(), /版本不一致/);
});

test('开启省流量不和本站重复传输，慢请求仍可正常完成', async () => {
  const { hits, get } = simulateDelivery(async () => {
    await sleep(25);
    return new Response('font');
  }, true);
  assert.equal(await (await get()).text(), 'font');
  assert.equal(hits.length, 1);
});
