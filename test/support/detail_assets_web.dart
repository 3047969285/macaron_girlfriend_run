import 'dart:ui_web' as web;
import 'package:flutter_test/flutter_test.dart';

void enableBrowserAssets() {
  final original = web.TestEnvironment.instance;
  tearDownAll(() => web.TestEnvironment.setUp(original));
  web.TestEnvironment.setUp(
    const web.TestEnvironment(
      disableFontFallbacks: true,
      keepSemanticsDisabledOnUpdate: true,
      defaultToTestUrlStrategy: true,
    ),
  );
}
