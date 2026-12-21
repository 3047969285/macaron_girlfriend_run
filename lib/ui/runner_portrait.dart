import 'package:flutter/painting.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/player/hero_matte.dart';
import 'package:macaron_girlfriend_run/game/player/lumei_art.dart';
import 'package:macaron_girlfriend_run/game/render/boyfriend_art.dart';

/// 开屏预载、封面与合照共用同一张原画。
extension RunnerPortrait on PlayerRole {
  ImageProvider get portraitImage => switch (this) {
    PlayerRole.lumei => const AssetImage(LumeiArt.asset),
    PlayerRole.girlfriend => const _WhiteDress(),
    PlayerRole.boyfriend => const AssetImage(BoyfriendArt.portrait),
  };
}

class _WhiteDress extends AssetImage {
  const _WhiteDress() : super(HeroMatte.portrait);

  @override
  ImageStreamCompleter loadImage(
    AssetBundleImageKey key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(_frame(key, decode));

  Future<ImageInfo> _frame(
    AssetBundleImageKey key,
    ImageDecoderCallback decode,
  ) async {
    final codec = await decode(await key.bundle.loadBuffer(key.name));
    try {
      final image = (await codec.getNextFrame()).image;
      return ImageInfo(
        image: HeroMatte.apply(image, key.name),
        scale: key.scale,
      );
    } finally {
      codec.dispose();
    }
  }
}
