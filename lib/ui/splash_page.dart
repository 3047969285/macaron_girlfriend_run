import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/ui/runner_portrait.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/theme/keepsake.dart';
import 'package:macaron_girlfriend_run/game/render/winter_lights.dart';
import 'package:macaron_girlfriend_run/ui/download_settings.dart'
    if (dart.library.js_interop) 'package:macaron_girlfriend_run/ui/download_settings_web.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';

/// 开屏页
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  late final _target = HomePage.playTarget;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      prioritizeWorld(_target.$1, View.of(context).physicalSize);
      // 只预载即将显示的画面。慢网和资源错误由首页的占位背景接手。
      Future<void> warm(ImageProvider image) =>
          precacheImage(image, context, onError: (_, _) {});
      await Future.wait([
        warm(playLandscape(_target.$1, _target.$2, View.of(context).physicalSize)),
        warm(AssetImage(SaveService.instance.playerRole.portraitAsset)),
      ]).timeout(const Duration(milliseconds: kIsWeb ? 420 : 1500), onTimeout: () => []);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        PageRouteBuilder<void>(
          pageBuilder: (_, _, _) => const HomePage(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 280),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = SongWorldTheme.forWorld(_target.$1);
    return Scaffold(
      backgroundColor: const Color(0xff102b32),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  size: const Size.square(64),
                  painter: MacaronMark(theme),
                ),
                const Positioned(
                  left: 4,
                  top: 3,
                  child: Icon(
                    Icons.ac_unit_rounded,
                    size: 19,
                    color: WinterLights.gold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              GameTitle.chinese,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
                color: Keepsake.paper,
              ),
            ),
            const Text(
              GameTitle.english,
              style: TextStyle(letterSpacing: 2, color: WinterLights.gold),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: 124,
              child: LinearProgressIndicator(
                minHeight: 3,
                color: WinterLights.gold,
                backgroundColor: const Color(0x34ffdda0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
