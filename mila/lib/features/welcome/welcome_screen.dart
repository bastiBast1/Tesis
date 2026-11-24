import 'dart:async';

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../../data/local/app_database.dart';
import '../adventures/adventure_motion.dart';
import '../adventures/adventure_widgets.dart';
import '../adventures/mila_character.dart';
import '../profiles/profiles_screen.dart';

enum _Arrival { landscape, ambience, greeting, reveal, ready }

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
            animated: _arrival.index >= _Arrival.ambience.index,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1020),
                      child: MilaScene(
                        hero: true,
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
                            key: ValueKey(_ready),
                            opacity: _arrival.index >= _Arrival.reveal.index
                                ? 1
                                : 0,
                            duration: const Duration(milliseconds: 450),
                            child: _welcomeContent(context),
                          ),
                        ),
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

  Widget _welcomeContent(BuildContext context) => Column(
    children: [
      const WoodenSign('¡Bienvenido a la aventura!', hero: true),
      const SizedBox(height: 12),
      AdventurePanel(
        child: Text(
          'Explora, juega y aprende en la Amazonía peruana',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: adventureWood),
        ),
      ),
      const SizedBox(height: 18),
      ControlMotion(
        enabled: _ready,
        child: FilledButton.icon(
          style: adventureButtonStyle,
          onPressed: _ready ? _chooseProfile : null,
          icon: const Icon(Icons.play_arrow_rounded, size: 30),
          label: const Text('Elegir mi perfil'),
        ),
      ),
    ],
  );
}
