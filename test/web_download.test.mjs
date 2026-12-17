// node --test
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

function simulate({ saveData = false, slow = false, fail = () => false, disconnectAt } = {}) {
  const window = Object.assign(new EventTarget(), { isSecureContext: true });
  const worker = new EventTarget();
  const records = { hits: [], max: 0, stored: new Set([engine]) };
  const navigator = { serviceWorker: worker, onLine: true, connection: { saveData } };
  let active = 0;
  worker.controller = {
    async postMessage({ file, complete }, [port]) {
      if (complete) return port.postMessage(true);
      if (!file) {
        return port.postMessage(files.map((file) => ({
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
    _flutter: { buildConfig: { builds: [build] }, loader: { load: async () => {} } },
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
