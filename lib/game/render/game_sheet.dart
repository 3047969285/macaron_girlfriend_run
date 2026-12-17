import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 每张有限的共享图集只解码一次。首帧不等待网络，加载失败时保留原有画法。
class GameSheet {
  GameSheet(this.name) : asset = 'assets/worlds/$name.webp';
  GameSheet.character(this.name) : asset = 'assets/character/$name.webp';

  final String asset;

  final String name;
  ui.Image? _image;
  Future<void>? _pending;
  ui.Image? get image => _image;

  Future<void> load() => _pending ??= _decode();

  Future<void> _decode() async {
    try {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(Uint8List.sublistView(data));
      try {
        _image = (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
    } catch (error) {
      _pending = null;
      debugPrint('Cannot load $name: ${error.runtimeType}');
    }
  }
}
