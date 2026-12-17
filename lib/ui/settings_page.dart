part of 'home_page.dart';

/// 设置页
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

/// 音量滑块规则：开关关时显示 0；拖到 0 即关，大于 0 即开。
class AudioSliderRules {
  AudioSliderRules._();

  /// enabled 为 false 时返回 0，否则返回 volume。
  static double display({required bool enabled, required double volume}) =>
      enabled ? volume : 0;

  /// 返回新的开关和音量：(enabled: value > 0, volume: value)。
  static ({bool enabled, double volume}) apply(double value) =>
      (enabled: value > 0, volume: value);
}

class _SettingsPageState extends State<SettingsPage> {
  late int fpsMode;
  late int webFrameLimit;
  late RunEffects effects;
  late PlayerRole role;
  late bool sound;
  late bool music;
  late bool haptic;
  late double soundVol;
  late double musicVol;
  late double controlScale;
  late bool voice;
  final _save = SaveService.instance;
  final _audio = AudioService.instance;

  @override
  void initState() {
    super.initState();
    voice = _save.loveVoiceEnabled;
    fpsMode = _save.fpsMode;
    webFrameLimit = _save.webFrameLimit;
    effects = _save.runEffects;
    role = _save.playerRole;
    sound = _save.soundEnabled;
    music = _save.musicEnabled;
    haptic = _save.hapticEnabled;
    soundVol = _save.soundVolume;
    musicVol = _save.musicVolume;
    controlScale = _save.controlScale;
  }

  @override
  void dispose() {
    _audio.stopFinale();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Keepsake.page,
    body: MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.28,
      child: LayoutBuilder(
        builder: (context, box) {
          final rail = (box.maxWidth * .335).clamp(151.0, 590.0);
          return Row(
            children: [
              SizedBox(width: rail, child: _runnerPanel(box.maxHeight)),
              Expanded(
                child: SafeArea(
                  left: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 725),
                      child: _preferences(box.maxWidth < 690 ? 16 : 32),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );

  Widget _runnerPanel(double h) {
    final (world, level) = HomePage.playTarget;
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Keepsake.ink),
        Image(
          image: playLandscape(world, level, View.of(context).physicalSize),
          fit: BoxFit.cover,
          alignment: const Alignment(.06, 0),
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const SizedBox.expand(),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x9c172630), Color(0x37122027), Color(0xe8162428)],
              stops: [0, .32, .95],
            ),
          ),
        ),
        SafeArea(
          right: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: h < 480 ? 8 : 22,
              vertical: h < 480 ? 4 : 22,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: '返回',
                      icon: const Icon(CupertinoIcons.back, color: Keepsake.paper, size: 22),
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    Flexible(
                      child: Text(
                        '设置',
                        style: Keepsake.serif.copyWith(
                          fontSize: h < 480 ? 23 : 32,
                          letterSpacing: 3,
                          color: Keepsake.paper,
                        ),
                      ),
                    ),
                  ],
                ),
                Expanded(child: _runners(h)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _runners(double h) => Align(
    alignment: Alignment.bottomLeft,
    child: LayoutBuilder(
      builder: (_, bounds) {
        final options = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (bounds.maxHeight >= 240)
              const Padding(
                padding: EdgeInsets.fromLTRB(14, 0, 4, 10),
                child: Text(
                  '切换跑者',
                  style: TextStyle(color: Keepsake.paper, letterSpacing: 2, fontSize: 13),
                ),
              ),
            for (final option in const [
              PlayerRole.lumei,
              PlayerRole.girlfriend,
              PlayerRole.boyfriend,
            ])
              _runnerOption(option, h),
          ],
        );
        if (bounds.maxHeight < 150) {
          return SingleChildScrollView(primary: false, child: options);
        }
        return options;
      },
    ),
  );

  Widget _runnerOption(PlayerRole runner, double h) {
    final active = runner == role;
    final color = active ? Keepsake.ink : Keepsake.paper;
    return Semantics(
      selected: active,
      button: true,
      child: CupertinoButton(
        onPressed: () async {
          if (active) return;
          _audio.stopFinale();
          setState(() => role = runner);
          await _save.setPlayerRole(runner);
          await _audio.unlockAudio(force: true);
        },
        padding: EdgeInsets.zero,
        child: AnimatedContainer(
          duration: Keepsake.motion(context, 180),
          curve: Curves.easeOutCubic,
          height: h < 480 ? 42 : 54,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            color: active ? Keepsake.paper : Colors.transparent,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(runner.runnerName, style: TextStyle(color: color, fontSize: 16)),
              ),
              if (active) const Icon(Icons.done_rounded, color: Keepsake.rose, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _preferences(double inset) {
    final base = Theme.of(context);
    return Theme(
      data: base.copyWith(
        colorScheme: base.colorScheme.copyWith(primary: Keepsake.rose, surface: Keepsake.page),
        listTileTheme: ListTileThemeData(
          textColor: Keepsake.ink,
          iconColor: Keepsake.muted,
          titleTextStyle: base.textTheme.bodyMedium?.copyWith(
            fontSize: 15,
            color: Keepsake.ink,
          ),
          subtitleTextStyle: base.textTheme.bodySmall?.copyWith(
            fontSize: 12.5,
            color: Keepsake.muted,
            height: 1.45,
          ),
        ),
        sliderTheme: base.sliderTheme.copyWith(
          activeTrackColor: Keepsake.rose,
          inactiveTrackColor: const Color(0xffe4dfda),
          trackHeight: 3,
          thumbColor: Keepsake.rose,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
        ),
      ),
      child: ListView(
        padding: EdgeInsets.fromLTRB(inset, 12, inset, 32),
        children: [
          if (kIsWeb) downloadSettings(),
          _runEffects(),
          _section('声音'),
          _slider(
            '音效音量',
            AudioSliderRules.display(enabled: sound, volume: soundVol),
            _soundLevel,
          ),
          _slider(
            '音乐音量',
            AudioSliderRules.display(enabled: music, volume: musicVol),
            _musicLevel,
          ),
          _voiceControl(),
          _musicCredits(),
          _section('操作'),
          _slider('按钮大小', controlScale, (v) {
            setState(() => controlScale = v);
            _save.setControlScale(v);
          }, scale: true),
          _toggle('震动反馈', haptic, (v) {
            setState(() => haptic = v);
            _save.setHapticEnabled(v);
          }),
          if (kIsWeb || FpsBootstrap.isSupported) ..._rates(),
          ..._progressControls(),
        ],
      ),
    );
  }

  Widget _section(String label) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 4),
    child: Row(
      children: [
        Text(label, style: Keepsake.serif.copyWith(fontSize: 18, letterSpacing: 1.2)),
        const SizedBox(width: 16),
        const Expanded(child: Divider(color: Keepsake.line)),
      ],
    ),
  );

  Widget _runEffects() => ListTile(
    contentPadding: EdgeInsets.zero,
    title: const Text('跑酷特效'),
    subtitle: Text(
      effects.reduced(MediaQuery.disableAnimationsOf(context)) ? '保留花雨和光翼，减少闪动' : '展翼、花雨与心形光轨',
    ),
    trailing: DropdownButton<RunEffects>(
      value: effects,
      underline: const SizedBox.shrink(),
      borderRadius: BorderRadius.circular(12),
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Keepsake.rose),
      items: [
        for (final mode in RunEffects.values)
          DropdownMenuItem(value: mode, child: Text(mode.label)),
      ],
      onChanged: (mode) async {
        if (mode == null) return;
        setState(() => effects = mode);
        await _save.setRunEffects(mode);
      },
    ),
  );

  Widget _slider(
    String title,
    double value,
    ValueChanged<double> update, {
    bool scale = false,
  }) => Row(
    children: [
      Text(title, style: const TextStyle(fontSize: 15, color: Keepsake.ink)),
      Expanded(
        child: Slider(
          semanticFormatterCallback: (v) => '${(v * 100).round()}%',
          value: value,
          min: scale ? .85 : 0,
          max: scale ? 1.25 : 1,
          divisions: scale ? 8 : null,
          onChanged: update,
        ),
      ),
      SizedBox(
        width: 52,
        child: Text(
          '${(value * 100).round()}%',
          textAlign: TextAlign.end,
          style: const TextStyle(fontSize: 13, color: Keepsake.muted),
        ),
      ),
    ],
  );

  Future<void> _soundLevel(double v) async {
    final r = AudioSliderRules.apply(v);
    setState(() {
      sound = r.enabled;
      soundVol = r.volume;
    });
    await Future.wait([_save.setSoundEnabled(sound), _save.setSoundVolume(soundVol)]);
    await _audio.applyVolumes();
  }

  Future<void> _musicLevel(double v) async {
    final r = AudioSliderRules.apply(v);
    final wasAudible = music && musicVol > 0;
    setState(() {
      music = r.enabled;
      musicVol = r.volume;
    });
    await Future.wait([_save.setMusicEnabled(music), _save.setMusicVolume(musicVol)]);
    await _audio.applyVolumes();
    if (music != r.enabled || wasAudible == music) return;
    if (music) {
      await _audio.resumeBgm();
    } else {
      await _audio.stopBgm();
    }
  }

  Widget _voiceControl() => Row(
    children: [
      Expanded(
        child: _toggle('恋语花散 · 人声', voice, (v) {
          _audio.stopFinale();
          setState(() => voice = v);
          _save.setLoveVoiceEnabled(v);
        }, key: const ValueKey('settings.loveVoice')),
      ),
      IconButton(
        tooltip: !sound
            ? '音效已关闭'
            : voice
            ? '试听人声'
            : '试听琴声',
        onPressed: sound ? () => _audio.previewFinale(role) : null,
        icon: const Icon(Icons.play_circle_outline_rounded, size: 23),
      ),
    ],
  );

  Widget _toggle(String title, bool value, ValueChanged<bool> update, {Key? key}) => Row(
    children: [
      Expanded(
        child: Text(title, style: const TextStyle(fontSize: 15, color: Keepsake.ink)),
      ),
      CupertinoSwitch(
        key: key,
        value: value,
        activeTrackColor: Keepsake.rose,
        onChanged: update,
      ),
    ],
  );

  List<Widget> _rates() {
    final rates = kIsWeb
        ? const [(0, '自动'), (120, '120 帧上限'), (60, '60 帧上限'), (30, '30 帧省电')]
        : const [(0, '自动'), (1, '60'), (2, '90'), (3, '120')];
    final current = kIsWeb ? webFrameLimit : fpsMode;
    return [
      _section(kIsWeb ? '画面刷新率' : '帧率'),
      Wrap(
        spacing: 5,
        runSpacing: 4,
        children: [
          for (final (index, label) in rates)
            ChoiceChip(
              label: Text(label),
              showCheckmark: false,
              selected: index == current,
              selectedColor: Keepsake.ink,
              backgroundColor: Colors.transparent,
              labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: current == index ? Keepsake.paper : Keepsake.muted,
              ),
              side: const BorderSide(color: Keepsake.line),
              onSelected: (selected) async {
                if (!selected) return;
                if (kIsWeb) {
                  setState(() => webFrameLimit = index);
                  await _save.setWebFrameLimit(index);
                } else {
                  setState(() => fpsMode = index);
                  await _save.setFpsMode(index);
                  await FpsBootstrap.applyMode(index);
                }
              },
            ),
        ],
      ),
      if (kIsWeb)
        const Text('刷新率上限不影响跑速和跳跃。', style: TextStyle(fontSize: 13, color: Keepsake.muted)),
    ];
  }

  Widget _musicCredits() => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    dense: true,
    title: const Text('音乐来源与授权'),
    shape: const Border(),
    childrenPadding: const EdgeInsets.fromLTRB(0, 0, 0, 14),
    children: const [
      Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Slow Jam — Kevin MacLeod\n'
          'https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1600015',
        ),
      ),
      SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Smooth Lovin — Kevin MacLeod\n'
          'https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1700077',
        ),
      ),
      SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Morning — Kevin MacLeod\n'
          'https://incompetech.com/music/royalty-free/index.html?isrc=USUAN2300003',
        ),
      ),
      SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: Text(
          '每个世界循环播放对应歌曲，进关后可在设置中调整音量。\n'
          '许可：Creative Commons Attribution 4.0 International\n'
          'https://creativecommons.org/licenses/by/4.0/',
        ),
      ),
    ],
  );

  List<Widget> _progressControls() => [
    _section('游戏进度'),
    ListTile(
      title: const Text('重看新手教程'),
      contentPadding: EdgeInsets.zero,
      trailing: const Icon(CupertinoIcons.refresh),
      onTap: () async {
        await SaveService.instance.resetTutorial();
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('已重置教程，下次进关会再出现')));
      },
    ),
    ListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('清除游戏进度', style: TextStyle(color: Keepsake.rose)),
      subtitle: const Text('星级、解锁、钱包与外观购买会清空'),
      trailing: const Icon(CupertinoIcons.trash, color: Keepsake.rose),
      onTap: () async {
        final ok = await showCupertinoDialog<bool>(
          context: context,
          builder: (ctx) => CupertinoAlertDialog(
            title: const Text('确认清档？'),
            content: const Text('此操作不可撤销，音量与帧率设置会保留'),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('取消'),
              ),
              CupertinoDialogAction(
                isDestructiveAction: true,
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('清除'),
              ),
            ],
          ),
        );
        if (ok == true) {
          await SaveService.instance.resetProgress();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('进度已清除')));
          }
        }
      },
    ),
    ListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('关于'),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () =>
          Navigator.push(context, CupertinoPageRoute<void>(builder: (_) => const AboutPage())),
    ),
  ];
}
