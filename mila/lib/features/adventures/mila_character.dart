import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'adventure_motion.dart';

enum MilaState {
  idle,
  greeting,
  talking,
  listening,
  explaining,
  pointing,
  helping,
  celebrating,
}

const _manifest = 'assets/mila/animaciones/manifest.json';

class _Clip {
  _Clip(Map<String, dynamic> data)
    : frameTime = data['duration_ms'] as int,
      loop = data['loop'] as bool,
      width = (data['width'] as num).toDouble(),
      height = (data['height'] as num).toDouble(),
      frames = [
        for (final name in data['frame_names'] as List)
          AssetImage('${data['frame_dir']}$name'),
      ];

  final int frameTime;
  final bool loop;
  final double width;
  final double height;
  final List<AssetImage> frames;

  Duration get duration => Duration(milliseconds: frameTime * frames.length);
}

/// A state change starts a clip. Use an idle state between repeated gestures.
/// Hold [repeatSpeech] only while an explicit visual dialogue is active.
class MilaCharacter extends StatefulWidget {
  const MilaCharacter({
    super.key,
    required this.fallback,
    this.state = MilaState.idle,
    this.fullBody = false,
    this.preloadGreeting = false,
    this.requirePreloaded = false,
    this.repeatSpeech = false,
  });

  final Widget fallback;
  final MilaState state;
  final bool fullBody;
  final bool preloadGreeting;
  final bool requirePreloaded;
  final bool repeatSpeech;

  @override
  State<MilaCharacter> createState() => _MilaCharacterState();
}

class _MilaCharacterState extends State<MilaCharacter> {
  AssetBundle? _bundle;
  final _loading = <String>{};
  final _ready = <String, _Clip>{};
  bool _reduced = true;
  bool _missedStart = false;

  String get _greeting =>
      widget.fullBody ? 'saludar_cuerpo_completo' : 'saludar';

  String? get _requested => switch (widget.state) {
    MilaState.greeting => _greeting,
    MilaState.talking ||
    MilaState.explaining => widget.fullBody ? null : 'hablar',
    MilaState.celebrating => widget.fullBody ? null : 'celebrar',
    _ => null,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    if (bundle != _bundle) {
      _bundle = bundle;
      _loading.clear();
      _ready.clear();
    }
    _reduced = MediaQuery.disableAnimationsOf(context);
    _prepare();
  }

  @override
  void didUpdateWidget(covariant MilaCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state ||
        oldWidget.fullBody != widget.fullBody) {
      _missedStart = widget.requirePreloaded && !_ready.containsKey(_requested);
    }
    _prepare();
  }

  void _prepare() {
    if (_reduced) return;
    if (widget.preloadGreeting) _load(_greeting);
    if (_requested case final String name) _load(name);
  }

  Future<void> _load(String name) async {
    if (!_loading.add(name)) return;
    final bundle = _bundle!;
    try {
      final data = jsonDecode(await bundle.loadString(_manifest)) as Map;
      final clip = _Clip(data['clips'][name] as Map<String, dynamic>);
      if (!mounted || bundle != _bundle) return;
      var failed = false;
      await Future.wait([
        for (final frame in clip.frames)
          precacheImage(frame, context, onError: (_, _) => failed = true),
      ]);
      if (mounted && bundle == _bundle && !failed) {
        setState(() => _ready[name] = clip);
      }
    } catch (error) {
      debugPrint('Mila: $name — $error');
    }
  }

  Widget _frame(_Clip clip, int index) => Image(
    image: clip.frames[index],
    width: clip.width,
    height: clip.height,
    fit: BoxFit.contain,
    alignment: Alignment.bottomCenter,
    gaplessPlayback: true,
    semanticLabel: 'Mila, guía de la aventura',
    errorBuilder: (_, _, _) => widget.fallback,
  );

  @override
  Widget build(BuildContext context) {
    if (_reduced) return widget.fallback;
    final name = _requested;
    final clip = _ready[name];
    if (clip == null || _missedStart) {
      final greeting = _ready[_greeting];
      return greeting == null
          ? widget.fallback
          : _frame(greeting, greeting.frames.length - 1);
    }
    final frames = [
      for (var index = 0; index < clip.frames.length; index++)
        _frame(clip, index),
    ];
    return SceneClock(
      key: ValueKey((name, widget.state, widget.repeatSpeech)),
      period: clip.duration,
      loop: clip.loop && widget.repeatSpeech,
      builder: (context, clock) => AnimatedBuilder(
        animation: clock,
        builder: (context, _) {
          final index = (clock.value * frames.length).floor();
          return frames[index.clamp(0, frames.length - 1)];
        },
      ),
    );
  }
}
