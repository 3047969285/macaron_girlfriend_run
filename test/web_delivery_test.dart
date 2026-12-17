import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('八张小屏街景均来自对应关卡，保持宽高比且实际包体更小', _compact);
  test('六首歌均有可流式打开的 AAC 和对应的 MP3 原件', _streams);
  test('发布包的脚本预加载版本与主程序内容一致，嵌套部署可用', _startup);
}

Future<(int, int)> _dimensions(String path) async {
  final data = await ui.ImmutableBuffer.fromAsset(path);
  try {
    final info = await ui.ImageDescriptor.encoded(data);
    try {
      return (info.width, info.height);
    } finally {
      info.dispose();
    }
  } finally {
    data.dispose();
  }
}

Future<void> _compact() async {
  final checked = <String>{};
  for (var w = 0; w < 9; w++) {
    for (var i = 0; i < 12; i++) {
      final photo = songLandscape(w, level: i).assetName;
      final mobile = songLandscape(w, level: i, compact: true).assetName;
      expect(mobile, photo.replaceFirst('worlds/', 'worlds/compact/'));
      if (!checked.add(mobile)) continue;
      final (width, height) = await _dimensions(mobile);
      final (ow, oh) = await _dimensions(photo);
      expect(width, 1920);
      expect(height, closeTo(oh * width / ow, 1.1));
      expect(
        File(mobile).lengthSync(),
        lessThan(File(photo).lengthSync() ~/ 2),
      );
    }
  }
  expect(checked, hasLength(8));
}

void _streams() {
  for (final song in AudioService.songs) {
    final file = song.asset.split('/').last.replaceFirst('.mp3', '.m4a');
    final audio = File(
      'web/assets/assets/audio/stream/$file',
    ).readAsBytesSync();
    expect(
      audio.length,
      lessThan(File('assets/${song.asset}').lengthSync() * .6),
    );
    final header = latin1.decode(audio.take(65536).toList());
    expect(header.indexOf('ftyp'), 4);
    expect(header, contains('mp4a'));
    expect(header, contains('moov'));
    expect(header, contains('mdat'));
    expect(header.indexOf('moov'), lessThan(header.indexOf('mdat')));
  }
}

Future<void> _startup() async {
  final run = await Process.run('python3', [
    '-B',
    '-c',
    '''
from pathlib import Path
import hashlib,tempfile
from scripts.build_web_release import stamp_startup
with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    for name in ('index.html', 'flutter_bootstrap.js'):
        (root/name).write_bytes((Path('web')/name).read_bytes())
    (root/'main.dart.js').write_bytes(b"run")
    stamp_startup(root)
    entry = hashlib.sha256(b"run").hexdigest()
    assert 'href="main.dart.js?v='+entry+'"' in (root/'index.html').read_text()
    assert "const ENTRY_REVISION = '"+entry+"'" in (root/'flutter_bootstrap.js').read_text()
''',
  ]);
  expect(run.exitCode, 0, reason: run.stderr.toString());
}
