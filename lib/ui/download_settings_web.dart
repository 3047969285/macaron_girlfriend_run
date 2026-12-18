import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:web/web.dart' as web;

@JS('macaronDownloads')
external _Downloads? get _downloads;

extension type _Downloads(JSObject _) implements JSObject {
  external int get loaded;
  external int get total;
  external String get phase;
  external bool get accelerated;
  external void pause();
  external void resume();
  external void prioritize(String asset, bool compact);
}

void prioritizeWorld(int world, Size physical) {
  final song = SongProfile.songIndexOf(world);
  _downloads?.prioritize(
    AudioService.songs[song].asset,
    useCompactLandscape(physical),
  );
}

Widget downloadSettings() {
  final data = _downloads;
  return data == null ? const SizedBox.shrink() : _DownloadTile(data);
}

class _DownloadTile extends StatefulWidget {
  const _DownloadTile(this.data);

  final _Downloads data;

  @override
  State<_DownloadTile> createState() => _DownloadTileState();
}

class _DownloadTileState extends State<_DownloadTile> {
  late final _listener = ((web.Event _) {
    if (mounted) setState(() {});
  }).toJS;

  @override
  void initState() {
    super.initState();
    web.window.addEventListener('macaron-progress', _listener);
  }

  @override
  void dispose() {
    web.window.removeEventListener('macaron-progress', _listener);
    super.dispose();
  }

  String _status(_Downloads data) {
    final loaded = (data.loaded / 1048576).toStringAsFixed(1);
    final total = (data.total / 1048576).toStringAsFixed(1);
    final hint = switch (data.phase) {
      'complete' => '已下载，可离线玩',
      'playable' => '常用资源已缓存，配音按关加载',
      'offline' => '网络恢复后继续',
      'retry' => '有资源未下载，点按重试',
      'paused' => '已暂停',
      'unavailable' => '此浏览器暂不支持离线保存',
      'loading' => data.accelerated ? '加速下载中' : '边玩边下载',
      _ => '正在检查本机资源',
    };
    return data.total == 0 ? hint : '$hint  ·  $loaded / $total MB';
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final loading = data.phase == 'loading';
    final canStart = const ['paused', 'retry', 'playable'].contains(data.phase);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('游戏资源'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_status(data), style: const TextStyle(fontSize: 12)),
          if (data.total > 0 && data.phase != 'complete') ...[
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: data.loaded / data.total,
              minHeight: 3,
              color: MacaronColors.rose,
            ),
          ],
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canStart || (loading && !data.accelerated))
            TextButton(
              onPressed: () => data.resume(),
              child: Text(switch (data.phase) {
                'loading' => '加速',
                'retry' => '重试',
                'playable' => '下载全部配音',
                _ => '继续下载',
              }),
            ),
          if (loading)
            IconButton(
              tooltip: '暂停下载',
              onPressed: () => data.pause(),
              icon: const Icon(Icons.pause_rounded),
            ),
          if (data.phase == 'complete')
            const Icon(Icons.offline_pin_outlined, color: MacaronColors.rose),
        ],
      ),
    );
  }
}
