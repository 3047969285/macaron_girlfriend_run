import 'package:flutter/widgets.dart';

bool get browserPrefersTouch => false;

/// 原生端使用系统提供的 MediaQuery。
VoidCallback? watchBrowserInsets(ValueChanged<EdgeInsets> onChange) => null;
