import 'dart:async';

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../../app/mila_route.dart';
import '../../core/widgets/adventure_widgets.dart';
import '../../data/local/app_database.dart';
import '../animations/adventure_motion.dart';
import '../animations/mila_character.dart';
import '../profiles/profiles_screen.dart';
import '../tasks/math_tasks_screen.dart';

enum _Arrival { landscape, ambience, greeting, reveal, ready }

const _welcomeLandscape = 'assets/mila/fondos/bienvenida_rio.jpg';
const _gold = Color(0xFFFFC45B);

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.database});

  final AppDatabase database;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _timers = <Timer>[];
  _Arrival _arrival = _Arrival.landscape;
  bool _started = false;

  bool get _ready => _arrival == _Arrival.ready;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _cancelTimers();
      _arrival = _Arrival.ready;
    }
    if (_started || _ready) return;
    _started = true;
    _schedule(1500, _Arrival.ambience);
    _schedule(3000, _Arrival.greeting);
    _schedule(4500, _Arrival.reveal);
    _schedule(5000, _Arrival.ready);
  }

  void _schedule(int milliseconds, _Arrival phase) {
    _timers.add(
      Timer(Duration(milliseconds: milliseconds), () {
        setState(() => _arrival = phase);
      }),
    );
  }

  void _cancelTimers() {
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
  }

  void _skip() {
    _cancelTimers();
    setState(() => _arrival = _Arrival.ready);
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }

  void _chooseProfile() {
    Navigator.of(context).push<void>(
      MilaRoute(builder: (_) => ProfilesScreen(database: widget.database)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context);
    final panoramic = viewport.width >= 1000;
    return Scaffold(
      body: CallbackShortcuts(
        bindings: _ready
            ? const {}
            : {
                const SingleActivator(LogicalKeyboardKey.escape): _skip,
                const SingleActivator(LogicalKeyboardKey.enter): _skip,
                const SingleActivator(LogicalKeyboardKey.space): _skip,
              },
        child: Focus(
          autofocus: true,
          skipTraversal: true,
          child: AdventureBackdrop(
            landscapeAsset: _welcomeLandscape,
            animated: _arrival.index >= _Arrival.ambience.index,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Align(
                  alignment: Alignment(panoramic ? -.65 : 0, 0),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: panoramic
                            ? (viewport.width * .82).clamp(820.0, 1260.0)
                            : 960,
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final wide = constraints.maxWidth >= 680;
                          return MilaScene(
                            hero: true,
                            softenPortraitBase: true,
                            portraitHeight: wide
                                ? (viewport.height * .70).clamp(240.0, 590.0)
                                : (viewport.height * .32).clamp(140.0, 260.0),
                            portraitVisible:
                                _arrival.index >= _Arrival.greeting.index,
                            preloadGreeting: true,
                            state: switch (_arrival) {
                              _Arrival.greeting ||
                              _Arrival.reveal => MilaState.greeting,
                              _ => MilaState.idle,
                            },
                            child: ExcludeSemantics(
                              excluding: !_ready,
                              child: AnimatedOpacity(
                                opacity: _arrival.index >= _Arrival.reveal.index
                                    ? 1
                                    : 0,
                                duration: const Duration(milliseconds: 450),
                                child: _welcomeContent(wide),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                if (!_ready)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: FilledButton(
                      onPressed: _skip,
                      child: const Text('Omitir introducción'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _welcomeContent(bool wide) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 570),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/mila/ui_banner_madera.png'),
              fit: BoxFit.fill,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 35,
              vertical: wide ? 25 : 19,
            ),
            child: Text(
              '¡Bienvenido!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: adventureCream,
                fontSize: wide ? 49 : 34,
                height: 1.05,
                fontWeight: FontWeight.w900,
                shadows: const [
                  Shadow(color: adventureWood, offset: Offset(0, 3)),
                ],
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFF4D4), Color(0xFFFFE6A8)],
            ),
            borderRadius: BorderRadius.circular(42),
            border: Border.all(color: _gold, width: 3),
            boxShadow: const [
              BoxShadow(color: Color(0x804E240E), offset: Offset(0, 4)),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                const Icon(Icons.diamond_outlined, color: Color(0xFFA33720)),
                Expanded(
                  child: Text(
                    'Explora, juega y aprende con Mila',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: adventureWood,
                      fontSize: wide ? 28 : 21,
                      height: 1.12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Icon(Icons.diamond_outlined, color: Color(0xFFA33720)),
              ],
            ),
          ),
        ),
        SizedBox(height: wide ? 42 : 24),
        Center(
          child: ControlMotion(
            enabled: _ready,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF326C13),
                foregroundColor: adventureCream,
                disabledBackgroundColor: const Color(0xFF435922),
                disabledForegroundColor: adventureCream,
                minimumSize: Size(0, wide ? 64 : 54),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                textStyle: TextStyle(
                  fontSize: wide ? 24 : 19,
                  fontWeight: FontWeight.w900,
                ),
                side: const BorderSide(color: _gold, width: 3),
                elevation: 5,
                shadowColor: adventureWood,
              ),
              onPressed: _ready ? _chooseProfile : null,
              icon: const Icon(Icons.person_outline, size: 30),
              label: const Text('Soy estudiante'),
            ),
          ),
        ),
        if (_ready)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Center(
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.lock_outline),
                label: const Text('Soy docente'),
                onPressed: () => Navigator.of(context).push<void>(
                  MilaRoute(
                    builder: (_) =>
                        TeacherMathAccessScreen(database: widget.database),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
