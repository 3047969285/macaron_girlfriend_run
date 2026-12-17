// 同一文件在多个版本之间复用。只有完整响应通过内容校验后才计入下载进度。
const CACHE = 'macaron-offline-v2';
const DELIVERY_REVISION = '323f6493c1acc1dc701b9575045f4abdbb8b2ff7416c7111f30661b9966e122a';
const DELIVERY_FILES = {"assets/AssetManifest.bin.json":[7382,"51fa3846e5597b545c5b6c456fe12b65eed0270bf8b6867dccab125fa7c79a62"],"assets/FontManifest.json":[600,"dab2a453d6222d79e400a948a422a96fab15500766bfc2c5addde7654e447df4"],"assets/assets/audio/bgm_5am20.mp3":[3857179,"7383053fca46c42d0d35f291259356c4c3ccf77261f062536f1f8ba570d46ba6"],"assets/assets/audio/bgm_jingqiaoqiao.mp3":[4445868,"66baba2e5af203be61d4f7b6a1915db40fa8d7f6415ac252ada2c35c8170fcbf"],"assets/assets/audio/bgm_lost.mp3":[6014474,"de4b2ecc75934b642d819b235a165090c5b876a8d32fa882f6fba77bac8c2567"],"assets/assets/audio/bgm_shenqibaima.mp3":[7520378,"3a1b6e96cafaf1ac8a55bd44a99e59b45e3c0aad621a2eee781047adbc6370ec"],"assets/assets/audio/bgm_shui.mp3":[6113524,"2b5197d4b9ec655faaaaa5a0fc398791f287a97afa2ff0cd179bded0635bce5a"],"assets/assets/audio/bgm_suyan.mp3":[5734234,"188987a56eb0df9c5144c2514ac1ffbdb80c8645916ba701b2de0f223eeea681"],"assets/assets/audio/longing_boyfriend.wav":[125324,"c071fc9ae971bf41b96c298a27bfec3386a6adbe3c54741048983d00c6e9216b"],"assets/assets/audio/longing_girlfriend.wav":[125324,"909477e55569086a3ec768fa8ef5cabe948b00342395e09e9ef4cebaa371163a"],"assets/assets/audio/longing_lumei.wav":[125324,"7c5711cbec37802b2c52852b5619c5be3b053efe1b44b5c982252b807cdc3727"],"assets/assets/audio/meme_gum.mp4":[228880,"8b629f0c5308c578b7d8f4378c38ebc8a786d1d99e10a83213d58f2c42a5db3b"],"assets/assets/audio/meme_li_march.mp4":[453707,"f2e3fef9156158b7bf5da662524f0058406f4f3d99bff16ca056c844776ab9f0"],"assets/assets/audio/meme_mamba_out.mp4":[424592,"ea90b50622ef8f5be0df30b4de3c9dce8e052abb813bad32b84e01bd598acf56"],"assets/assets/audio/meme_orchid.mp4":[356390,"867ff4b51cf1137807682edb8fc3ccde8d5ad5c41d3e9fc0014b5e1442cb0096"],"assets/assets/audio/morning.mp3":[3068475,"25a18be2e8b47ee75c336d9e27ac709bf71f0409806d696ab49ea2bddc113d80"],"assets/assets/audio/slow_jam.mp3":[8503563,"a58980fe288f9940bb158ed152b8a1b30b79f9d0a4963c5e5268c01504258081"],"assets/assets/audio/smooth_lovin.mp3":[8302917,"97f914222378859a81de72f4c117cd456604d3b106e2041d6bf01cacaaf8801a"],"assets/assets/audio/stream/bgm_5am20.m4a":[1996224,"f3ef9abe6b6486101faa89a93c820a85a08e0bfc7aa8fbeee7a5d073c4c9f025"],"assets/assets/audio/stream/bgm_jingqiaoqiao.m4a":[2269809,"7b55267abc24c5ed6e2cf1db796a84ab22ab88ad1e6679535d14f61b920cf680"],"assets/assets/audio/stream/bgm_lost.m4a":[3079398,"65c53b73a668bd27a6a113e94e76bbdebf5f0677e1ab12d7ec81c0b8440631d4"],"assets/assets/audio/stream/bgm_shenqibaima.m4a":[3854902,"3bffcc3459f97367b12e7f06c96c084731a45e90b171e0541f54b6a7cd2c461c"],"assets/assets/audio/stream/bgm_shui.m4a":[3125649,"8cc9ce076c446535093693e55d1371820e7b5d118e4ee888aa48b5daa38c194a"],"assets/assets/audio/stream/bgm_suyan.m4a":[2956031,"c7a8e232b79f2a666aa9de41991d604e324eaf5d188c15e3c71083e085336b8c"],"assets/assets/character/boyfriend.webp":[200274,"365b4068d6039783cb3fc2eab9db946492a384802925a5375b82e177a84f0a44"],"assets/assets/character/boyfriend_poses.webp":[198274,"cc31f3a72f882012ab98570b29f5153d0305e5928ceeda11c10b08a5b5b5ee92"],"assets/assets/character/boyfriend_ride.webp":[320966,"acd1c0823701095e6d5e1badec86d3270161a099eb9778ce92de4077e69ecb5f"],"assets/assets/character/boyfriend_run.webp":[317030,"9edc96e3004a87236db8f906bd1ec9c4921cc06496f59b3fd6d47fdeabfa682d"],"assets/assets/character/duck.webp":[39878,"22a110330ce7645a582a05f73c7d4c03bcf82cbbd603611e4a2e951dab632672"],"assets/assets/character/fall.webp":[46254,"b6055232b722e29a65d090391249df5d77a2d26d14fbda0e1c95828043b0a500"],"assets/assets/character/hero.webp":[199718,"d0f910e2b349398ce2ca853db7fa1854e61b5ad54ba0bd3d16be265d05381fba"],"assets/assets/character/jump.webp":[41816,"fec47530f41a7af3bbe5e74a8d5dde71a4e67a4ce672e2d0489b543310a3eb96"],"assets/assets/character/lady_masked.webp":[568092,"8eed362b3d974511424c2fbe344cd7fc485ca040fb147f29f712648cf183aa1e"],"assets/assets/character/lady_open.webp":[499896,"d96281ea52f76e7e949e2b6ff18407e718c967054709af97596c23c5bb0ae7c5"],"assets/assets/character/loopy.webp":[116736,"1cbe5eeea8c56e05d620a13fcbe2028dcd5aba2ecd62df858aa0e7b79cad4865"],"assets/assets/character/loopy_hug.webp":[321542,"f9e78877b5d5d7cf644b964b535d1bfcef44b0e104d043dec1663fc689184d90"],"assets/assets/character/loopy_steps.webp":[317526,"d374c769f0a537db133f57070393209c5fab99cda012834d09c7f2ae8175414e"],"assets/assets/character/man_masked.webp":[144892,"6ca5b1d6c637842e4a06d666ba03cea88ff14a41ca39b3f83012c9229f52c8b1"],"assets/assets/character/man_open.webp":[134108,"f9c663e97319efeb665d108484ec07d9391e65129f37acd6e6b0ad4c5d43d538"],"assets/assets/character/otter_masked.webp":[224114,"cf8e6c5866000103028924abecfc536ceefb34fa7fb1c7282f261554f73771a0"],"assets/assets/character/otter_open.webp":[182894,"4c9927373968f2a6293d7447f80769f4fe564d0f7cc3666c2db06d70f8f42ff5"],"assets/assets/character/run1.webp":[48392,"468b07f9037ea70dc4cbbe83c631b33ed9bb2c7479f156086edae17f362c67c5"],"assets/assets/character/run2.webp":[42960,"5acaab226c7c14093177b11e8dba635238f29c4930469fa846d4aff210cdb5a9"],"assets/assets/character/run3.webp":[46318,"cd2a73fa95e8e1ad0ecaf3cf865b839b77d80c1daa76a06344ff19a562224680"],"assets/assets/character/run4.webp":[45134,"cb1a48826a4ed9f7f4d71249e1545917d616a8e5c6483d07a6fb03c0679a9a76"],"assets/assets/character/stand.webp":[41922,"0f7008fb45a6e08f3d2dd3ec48d7e724d1752cec7ae78b1b063655d207020553"],"assets/assets/character/white_horse_idle.webp":[306748,"4a0842845dc27fc2a5c61c5ba948e3334c946c42b455a7ab732bcf51fb6c9465"],"assets/assets/character/white_horse_run.webp":[301136,"bdec628dbe11928937d235800dc740af10e5c6dfe21b81cb6172617863991883"],"assets/assets/fonts/LetterSerif.ttf":[557152,"1ba3435abbf34ebbc417f072b69352a4f7d88eebfa3fdccb7fff4eca767becd8"],"assets/assets/fonts/NotoColorEmoji-Subset.ttf":[226256,"e96d947351681e1cf5a55a98770a0165a3efad5854a457cf5258888672cd6a54"],"assets/assets/fonts/NotoSansSC-Bold.ttf":[410524,"fac62180f2b7cfde01a2fc368f3dad966fdbdba0511315f24381279da4ea6318"],"assets/assets/fonts/NotoSansSC-Lyrics.ttf":[2095416,"dc51c5611dda717e3b49aeb732aad46aa2486f75686aaf9b8a3d004a44fa9946"],"assets/assets/fonts/NotoSansSC-Regular.ttf":[410788,"cd2be1398d7f36ebcd2e9b89dc2767c132a389b769563850dd7cfefb776da569"],"assets/assets/fonts/Roboto-Regular.ttf":[20536,"6e615c3773fe17721bbce15aad7b65b72552ce88c978717aa9ec648d0d9018b8"],"assets/assets/worlds/clearBay.webp":[2166912,"2867950c2652d4e919566b8d35f80f27992f18bfad179d4dba008943ed03952c"],"assets/assets/worlds/compact/clearBay.webp":[412300,"cfc126fdb84b231954500d9157ce5d60b9702fc56394b191f55ddd7d63591212"],"assets/assets/worlds/compact/dawn.webp":[407116,"377b076f11ca2de702d12f5efcb509132c32d954cdaa5a6a85b15c0ba9a35552"],"assets/assets/worlds/compact/firstLove.webp":[643522,"51d8927aec99a0ff78d7f2e4307e1ec20ce3b7ffcf62877cb981535391d4d996"],"assets/assets/worlds/compact/lost.webp":[177676,"f8cfd65ea6dcf0284c119d2f8fd0981288879ec03deadda64b6f8388c679c1fc"],"assets/assets/worlds/compact/quietLove.webp":[166936,"6297f6deccc9c829421646905f03f6de5a236fe9c63800782f6176671d6f5541"],"assets/assets/worlds/compact/reflection.webp":[461130,"0a7e99d66be0d9ded51aecdc276a04e1c2a873e5baaa1cdd1fee78a6789539e6"],"assets/assets/worlds/compact/together.webp":[130700,"95be7191e32342cac0ac09d42b6236e87582bbf98345fd2a0c6b870870574861"],"assets/assets/worlds/compact/whiteHorse.webp":[187556,"582778974bdc9bbd1763f7993c1d1741f09e41e940a782735750684166abb53f"],"assets/assets/worlds/dawn.webp":[2944708,"3f5f72bc41c164f3d44cb8f09e7d5934a8b7a4a78a6ef407c01ff42c4a9d31bb"],"assets/assets/worlds/firstLove.webp":[3878198,"e86e72794b527ad3bcf29afa9f3437ce914e5540ace65175a49da0fda093e768"],"assets/assets/worlds/lost.webp":[854470,"4b379e3fa902d02d9a8a3f747eb659bd6281f56185c310bc49489ba58b3697ff"],"assets/assets/worlds/neighbors-0.webp":[1208126,"6f7a0992f3dd1c83aa53f2f4e1fc728ca59583ac6243847d5b8757f89ac50d52"],"assets/assets/worlds/neighbors-1.webp":[1185708,"30386065662fec35335235de593aba4c8ecfa02240a0ab071721eae3a8a0c164"],"assets/assets/worlds/neighbors-2.webp":[1201130,"d6f1ecf14752fd7e8ca893d33f0dfaf36d2f5a274461377f1371ad42422d0b3f"],"assets/assets/worlds/quietLove.webp":[2162206,"c14f44eedc1a23c9a24a063377b2fdfa274770ed25e95895b92f66a22a92bc92"],"assets/assets/worlds/reflection.webp":[3790988,"af0b280e1ef81a0c0f4c5360a6991c591e419e22077b2dfb389d0a6f9f4aeab6"],"assets/assets/worlds/song-guardians.webp":[997388,"4cb605a8a4a74116da02d4a1275005edeca1f21f905df1de7d883d4e7afa1e30"],"assets/assets/worlds/streets-0.webp":[932576,"482662b159509c6d677f6a2a58df4b3aac0f4c9c2d9cca46fdb3f64393026499"],"assets/assets/worlds/streets-1.webp":[754612,"bfe637a35f9e6f7d1df198254c21fe145c482ad72186a76ca5f7c3dd757161b6"],"assets/assets/worlds/together.webp":[977754,"8e0ffc95393d5be89fcf626ac15c9e6683a7bbcd2b0300f64c13783763a6a650"],"assets/assets/worlds/treats.webp":[659146,"c45e6ecec51a861f9f5b1488f3bd3a96c5c6f14091ab820326f0f23d00516e5d"],"assets/assets/worlds/whiteHorse.webp":[1446632,"5b27b4b67abd894363efc7fa79cb6904cbb7bb53e47b3a5c617f9ec2ae9ce412"],"assets/fonts/MaterialIcons-Regular.otf":[13060,"2221c57950c2f81607aa1fc463bf0390900d44aa5002c1bb66704164d8e86080"],"assets/packages/cupertino_icons/assets/CupertinoIcons.ttf":[4624,"38ec23c17ca2de20d704e06fa527919e2af66df0251367170038bb9d5e4139bb"],"assets/shaders/ink_sparkle.frag":[8890,"2dca5ab93d4ec29e963f996f3916320ba60825e9537dfb149a68008c7a16b026"],"assets/shaders/postcard.frag":[2573,"b04051b1b9d24fd484c308530654af7fc0aa3304e2d31edab385be9024b540e7"],"assets/shaders/stretch_effect.frag":[6737,"ab412f07a5b9b50b67a885b24dbe16929738ae28630407d6490c924caf0a3220"],"canvaskit/canvaskit.js":[86987,"bb559f6080c7d312ac2a912b4abec9f68ff3d3022d4a603c7796b9b31460642b"],"canvaskit/canvaskit.wasm":[7284602,"fbed517a43e82452404446683f00f2e876d835aed84410695759e67b6bb01cd3"],"canvaskit/chromium/canvaskit.js":[86226,"6018b12bd8ed37e6952eee72d59c1cf7ad707ccdb74a0a45190010f77edd9068"],"canvaskit/chromium/canvaskit.wasm":[5428806,"ae8ff1d858140f7b1300ced3fa89fb8c9dce0a400a0f4f1e11f6dcfb3315fdcf"],"canvaskit/webparagraph/canvaskit.js":[76114,"3110e3e4d9b7b5657d336f253aaca8acca5777cde9319fb69ac302d6ff5a8b23"],"canvaskit/webparagraph/canvaskit.wasm":[3729129,"0ce1b05082efdc8529550e8a01f6ff0593972d55525035010e26f5600aa9f254"],"favicon.png":[917,"7ab2525f4b86b65d3e4c70358a17e5a1aaf6f437f99cbcc046dad73d59bb9015"],"fonts/notocoloremoji/v32/Yq6P-KqIXTD0t4D9z1ESnKM3-HpFabsE4tq3luCC7p-aXxcn.2.woff2":[61760,"c62ab44e5774c86279e001e15df0d4c67cdd518bdc7366dc47f1b59c0f5cf041"],"fonts/notosanssc/v37/k3kCo84MPvpLmixcA63oeAL7Iqp5IZJF9bmaG9_FnYkldv7JjxkkgFsFSSOPMOkySAZ73y9ViAt3acb8NexQ2w.112.woff2":[30496,"a09597d61239d7810de82267c4337991a0716353b3e4d68a10a42351024941cc"],"fonts/notosanssc/v37/k3kCo84MPvpLmixcA63oeAL7Iqp5IZJF9bmaG9_FnYkldv7JjxkkgFsFSSOPMOkySAZ73y9ViAt3acb8NexQ2w.113.woff2":[31044,"56d0a0c5cede83c3e31364a9be7aff29541a297db5e496df465972707a0912ba"],"fonts/notosanssc/v37/k3kCo84MPvpLmixcA63oeAL7Iqp5IZJF9bmaG9_FnYkldv7JjxkkgFsFSSOPMOkySAZ73y9ViAt3acb8NexQ2w.114.woff2":[30780,"7bfac406b34c8a16f53513e23e6a294a9e8cca4af54558753de4cdc0f7e97801"],"fonts/notosanssc/v37/k3kCo84MPvpLmixcA63oeAL7Iqp5IZJF9bmaG9_FnYkldv7JjxkkgFsFSSOPMOkySAZ73y9ViAt3acb8NexQ2w.115.woff2":[30056,"e3e08621bf0599c9f352c8339703f204ec303b3a2955db3619a80e249f89f5f4"],"fonts/notosanssc/v37/k3kCo84MPvpLmixcA63oeAL7Iqp5IZJF9bmaG9_FnYkldv7JjxkkgFsFSSOPMOkySAZ73y9ViAt3acb8NexQ2w.117.woff2":[27952,"6c2214367eec5716dc7775b01c3c39b1f7fa977442324c860a4f8434252b60be"],"fonts/notosanssc/v37/k3kCo84MPvpLmixcA63oeAL7Iqp5IZJF9bmaG9_FnYkldv7JjxkkgFsFSSOPMOkySAZ73y9ViAt3acb8NexQ2w.118.woff2":[24780,"5e2135c71bb0cec6c26138c81c3695c6eea2ff148e48ea9d3457dd9714fc0769"],"fonts/notosanssc/v37/k3kCo84MPvpLmixcA63oeAL7Iqp5IZJF9bmaG9_FnYkldv7JjxkkgFsFSSOPMOkySAZ73y9ViAt3acb8NexQ2w.62.woff2":[31104,"e801689d1aa04b2d75330df6484f702602624a1f7f34094bfc1875efaefa8231"],"fonts/roboto/v32/KFOmCnqEu92Fr1Me4GZLCzYlKw.woff2":[63464,"35b02ca266b79eb4996590f15817425a1ce9ebf48f84471843233ff614656bf2"],"icons/Icon-192.png":[5292,"3dce99077602f70421c1c6b2a240bc9b83d64d86681d45f2154143310c980be3"],"icons/Icon-512.png":[8252,"baccb205ae45f0b421be1657259b4943ac40c95094ab877f3bcbe12cd544dcbe"],"icons/Icon-maskable-192.png":[5594,"d2c842e22a9f4ec9d996b23373a905c88d9a203b220c5c151885ad621f974b5c"],"icons/Icon-maskable-512.png":[20998,"6aee06cdcab6b2aef74b1734c4778f4421d2da100b0ff9e52b21b55240202929"],"index.html":[9051,"ecd4607bd3d333e45c938e50cb569e84b17cddb11a129ef690ee1bf75a722901"],"main.dart.js":[4052881,"450ae46866af1361b6813de86739ba331a6536028b2f18a815f1d2b9285b7719"],"manifest.json":[941,"07889a8afb3c0de0eafc1fbafc0debe37dbff91907d88f3a7a72310e7310f019"],"flutter_bootstrap.js":[23241,"0dc1103213bf05eed307dc5e3b280de6137364d9c6043ceacfe48f6ba0a37731"]};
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

async function digest(response) {
  const hash = await crypto.subtle.digest('SHA-256', await response.arrayBuffer());
  return Array.from(new Uint8Array(hash), (byte) => byte.toString(16).padStart(2, '0')).join('');
}

async function saveFile(file, response) {
  if (response.status !== 200 || response.redirected) return false;
  const entry = DELIVERY_FILES[file];
  if (entry && (await digest(response.clone())) !== entry[1]) return false;
  await (await caches.open(CACHE)).put(fileKey(file), response);
  return true;
}

// 前台加载、后台下载和多个标签页共用请求。响应头到达就可以交给游戏，写盘不挡首帧。
function transfer(file, request) {
  const active = transfers.get(file);
  if (active) return active;
  const response = fetch(request);
  const saved = response.then((res) => saveFile(file, res.clone()))
    .catch(() => false)
    .finally(() => transfers.delete(file));
  const task = { response, saved };
  transfers.set(file, task);
  return task;
}

// 角色换装会替换同名图和资源清单，HTTP 缓存也要与离线缓存使用同一个指纹。
function characterResource(file) {
  return file.startsWith('assets/assets/character/') || file === 'assets/AssetManifest.bin.json';
}

async function cacheFirst(event, file) {
  const cached = await matchCache(event.request);
  if (cached) return cached;
  const request = characterResource(file) ? new Request(fileKey(file), event.request) : event.request;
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
  const url = script || reload || characterResource(file) ? fileKey(file) : new URL(file, BASE);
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
