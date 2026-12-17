import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// 暂停会惰性初始化原生歌曲播放器，VM 测试没有对应的系统插件。
void stubPlatformPlayer({void Function(MethodCall call)? onCall}) {
  final host =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = 'xyz.luan/audioplayers';
  for (final route in [channel, '$channel.global', '$channel.global/events']) {
    host.setMockMethodCallHandler(MethodChannel(route), (call) async {
      onCall?.call(call);
      if (call.method == 'create') {
        final id = call.arguments['playerId'];
        host.setMockMethodCallHandler(
          MethodChannel('$channel/events/$id'),
          (_) async => null,
        );
      }
      if (call.method == 'setSourceBytes' || call.method == 'setSourceUrl') {
        // 原生音源就绪是异步事件。只返回方法结果会留下 30 秒的插件超时。
        final id = call.arguments['playerId'];
        final message = const StandardMethodCodec().encodeSuccessEnvelope({
          'event': 'audio.onPrepared',
          'value': true,
        });
        await host.handlePlatformMessage('$channel/events/$id', message, null);
      }
      return null;
    });
  }
}
