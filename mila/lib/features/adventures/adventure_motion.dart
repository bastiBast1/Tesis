import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class MilaRoute<T> extends MaterialPageRoute<T> {
  MilaRoute({required super.builder});

  @override
  Duration get transitionDuration => const Duration(milliseconds: 320);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 260);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final progress = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: progress,
      child: SlideTransition(
        position: progress.drive(
          Tween(begin: const Offset(.025, 0), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }
}

/// Keeps the original control responsible for focus, activation and semantics.
class ControlMotion extends StatefulWidget {
  const ControlMotion({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<ControlMotion> createState() => _ControlMotionState();
}

class _ControlMotionState extends State<ControlMotion> {
  bool _hover = false;
  int? _pointer;

  void _release(PointerEvent event) {
    if (_pointer == event.pointer) setState(() => _pointer = null);
  }

  @override
  void didUpdateWidget(covariant ControlMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _pointer = null;
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final scale = reduce || !widget.enabled
        ? 1.0
        : _pointer != null
        ? .971
        : _hover
        ? 1.018
        : 1.0;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Listener(
        onPointerDown: (event) {
          if (!widget.enabled || _pointer != null || event.buttons != 1) return;
          setState(() => _pointer = event.pointer);
          if (!reduce) const _GuideReaction().dispatch(context);
        },
        onPointerUp: _release,
        onPointerCancel: _release,
        child: AnimatedScale(
          scale: scale,
          duration: reduce ? Duration.zero : const Duration(milliseconds: 125),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}

class _GuideReaction extends Notification {
  const _GuideReaction();
}

class CardArrival extends StatelessWidget {
  const CardArrival({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final delay = 75 * index;
    const entrance = 270;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: delay + entrance),
      child: child,
      builder: (context, time, child) {
        final progress = ((time * (delay + entrance) - delay) / entrance).clamp(
          0.0,
          1.0,
        );
        final eased = Curves.easeOutCubic.transform(progress);
        return Opacity(
          opacity: .12 + .88 * eased,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - eased)),
            child: child,
          ),
        );
      },
    );
  }
}

/// Runs only on the current route while the app is active.
class SceneClock extends StatefulWidget {
  const SceneClock({
    super.key,
    required this.period,
    required this.builder,
    this.loop = true,
  });

  final Duration period;
  final Widget Function(BuildContext, Animation<double>) builder;
  final bool loop;

  @override
  State<SceneClock> createState() => _SceneClockState();
}

class _SceneClockState extends State<SceneClock>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: widget.period,
  );
  bool _enabled = false;
  AppLifecycleState? _lifecycle;

  @override
  void initState() {
    super.initState();
    final binding = WidgetsBinding.instance;
    _lifecycle = binding.lifecycleState;
    binding.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _enabled =
        !MediaQuery.disableAnimationsOf(context) &&
        (ModalRoute.isCurrentOf(context) ?? true) &&
        TickerMode.valuesOf(context).enabled;
    _updateClock();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
    _updateClock();
  }

  void _updateClock() {
    final run =
        _enabled &&
        (_lifecycle == null || _lifecycle == AppLifecycleState.resumed);
    if (run && !_clock.isAnimating) {
      if (widget.loop) {
        _clock.repeat();
      } else if (!_clock.isCompleted) {
        _clock.forward();
      }
    } else if (!run && _clock.isAnimating) {
      _clock.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _clock);
}

class GuideMotion extends StatefulWidget {
  const GuideMotion({super.key, required this.portrait, required this.builder});

  final Widget portrait;
  final Widget Function(Widget portrait) builder;

  @override
  State<GuideMotion> createState() => _GuideMotionState();
}

class _GuideMotionState extends State<GuideMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reaction = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 330),
  );

  @override
  void dispose() {
    _reaction.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.builder(widget.portrait);
    }
    return NotificationListener<_GuideReaction>(
      onNotification: (_) {
        _reaction.forward(from: 0);
        return true;
      },
      child: widget.builder(
        SceneClock(
          period: const Duration(milliseconds: 6200),
          builder: (context, clock) => AnimatedBuilder(
            animation: Listenable.merge([clock, _reaction]),
            child: CardArrival(index: 0, child: widget.portrait),
            builder: (context, child) => Transform.translate(
              offset: Offset(
                2.5 * math.sin(math.pi * _reaction.value),
                -1.8 * math.sin(2 * math.pi * clock.value) -
                    2 * math.sin(math.pi * _reaction.value),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class ForestAmbience extends StatelessWidget {
  const ForestAmbience({super.key});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: SceneClock(
          period: const Duration(seconds: 24),
          builder: (context, clock) =>
              CustomPaint(painter: _ForestPainter(clock)),
        ),
      ),
    );
  }
}

class _ForestPainter extends CustomPainter {
  _ForestPainter(this.clock) : super(repaint: clock);

  final Animation<double> clock;

  static final Path _leaf = Path()
    ..moveTo(-1, 0)
    ..quadraticBezierTo(0, -1.15, 1, 0)
    ..quadraticBezierTo(0, 1.15, -1, 0)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint();
    final time = clock.value;
    for (var i = 0; i < 4; i++) {
      final rightBank = i.isEven;
      final sway = .09 * math.sin(4 * math.pi * time + i);
      final tip = Offset(rightBank ? -20 : 20, -20.0 - 5 * i);
      paint.color = const Color(0xFF709047).withValues(alpha: .48);
      canvas.save();
      canvas.translate(
        size.width * (rightBank ? .99 : .01),
        size.height * (.96 - .02 * i),
      );
      canvas.rotate(sway);
      canvas.drawLine(Offset.zero, tip, paint..strokeWidth = 1.3);
      canvas.translate(tip.dx, tip.dy);
      canvas.rotate(rightBank ? .78 : -.78);
      canvas.scale(11, 4);
      canvas.drawPath(_leaf, paint);
      canvas.restore();
    }
    for (var i = 0; i < 6; i++) {
      final phase = (time + i * .173) % 1;
      final rightBank = i.isEven;
      final sway = math.sin(phase * math.pi * 2 + i);
      final x = (rightBank ? .86 + .031 * i : .06 + .024 * i) + sway * .028;
      final y = .13 + phase * .82;
      final opacity = math.sin(math.pi * phase) * (rightBank ? .33 : .24);
      final radius = rightBank ? 6.0 + i : 4.5 + i * .6;
      paint.color =
          (rightBank ? const Color(0xFFA8C953) : const Color(0xFF789E44))
              .withValues(alpha: opacity);
      canvas.save();
      canvas.translate(size.width * x, size.height * y);
      canvas.rotate(.55 * sway + i);
      canvas.scale(radius);
      canvas.drawPath(_leaf, paint);
      canvas.restore();
    }

    const source = Size(1920, 1080);
    final covered = applyBoxFit(BoxFit.cover, source, size).source;
    final visibleImage = Alignment.center.inscribe(
      covered,
      Offset.zero & source,
    );
    const points = [
      Offset(.16, .79),
      Offset(.29, .75),
      Offset(.47, .71),
      Offset(.60, .66),
      Offset(.69, .64),
      Offset(.78, .62),
    ];
    for (var i = 0; i < points.length; i++) {
      final point = points[i];
      final wave = .5 + .5 * math.sin(2 * math.pi * (time * 2 + i * .21));
      final x =
          (point.dx * source.width - visibleImage.left) *
          size.width /
          covered.width;
      final y =
          (point.dy * source.height - visibleImage.top) *
          size.height /
          covered.height;
      paint.color = const Color(0xFFFFF3C8)
          .withValues(alpha: wave * wave * .24);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + wave * 4, y),
          width: 7 + wave * 9,
          height: 1.4,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ForestPainter oldDelegate) =>
      oldDelegate.clock != clock;
}
