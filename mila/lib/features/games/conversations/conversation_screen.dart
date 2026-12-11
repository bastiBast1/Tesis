import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/mila_route.dart';
import '../../../core/widgets/adventure_widgets.dart';
import '../../../data/local/app_database.dart';
import '../../animations/adventure_motion.dart';
import '../../animations/mila_character.dart';
import 'conversation_catalog.dart';
import 'conversation_progress.dart';

typedef _MissionEntry = ({
  ConversationMission mission,
  bool unlocked,
  bool replay,
  String action,
});

class ConversationMenuScreen extends StatefulWidget {
  const ConversationMenuScreen({
    super.key,
    required this.database,
    required this.profileId,
  });

  final AppDatabase database;
  final int profileId;

  @override
  State<ConversationMenuScreen> createState() => _ConversationMenuScreenState();
}

class _ConversationMenuScreenState extends State<ConversationMenuScreen> {
  late final _progress = ConversationProgress(
    widget.database,
    widget.profileId,
  );
  AssetBundle? _bundle;
  late Future<List<_MissionEntry>> _entries;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    if (_bundle == bundle) return;
    _bundle = bundle;
    _entries = _load(bundle);
  }

  Future<List<_MissionEntry>> _load(AssetBundle bundle) async {
    final missions = await ConversationMission.load(bundle);
    final entries = <_MissionEntry>[];
    var unlocked = true;
    for (final mission in missions) {
      final complete = await _progress.completed(mission);
      final position = await _progress.restore(mission, replay: false);
      final replay = complete && position.phase == ConversationPhase.finished;
      entries.add((
        mission: mission,
        unlocked: unlocked || complete || position != conversationStart,
        replay: replay,
        action: replay
            ? 'Repetir'
            : position == conversationStart
            ? 'Empezar'
            : 'Continuar',
      ));
      unlocked = complete;
    }
    return entries;
  }

  void _refresh() {
    final entries = _load(_bundle!);
    setState(() {
      _entries = entries;
    });
  }

  Future<void> _open(_MissionEntry entry) async {
    await Navigator.of(context).push<void>(
      MilaRoute(
        builder: (_) => ConversationMissionScreen(
          mission: entry.mission,
          progress: _progress,
          replay: entry.replay,
        ),
      ),
    );
    if (mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) => AdventureScaffold(
    title: 'Conversaciones con Mila',
    children: [
      FutureBuilder<List<_MissionEntry>>(
        future: _entries,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _LoadError(onRetry: _refresh);
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final entry in snapshot.requireData)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AdventurePanel(
                    child: Column(
                      children: [
                        Text(entry.mission.heading, style: _heading(context)),
                        const SizedBox(height: 8),
                        FilledButton(
                          style: adventureButtonStyle,
                          onPressed: entry.unlocked ? () => _open(entry) : null,
                          child: Text(
                            entry.unlocked ? entry.action : 'Bloqueada',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

class ConversationMissionScreen extends StatefulWidget {
  const ConversationMissionScreen({
    super.key,
    required this.mission,
    required this.progress,
    required this.replay,
  });

  final ConversationMission mission;
  final ConversationProgress progress;
  final bool replay;

  @override
  State<ConversationMissionScreen> createState() =>
      _ConversationMissionScreenState();
}

class _ConversationMissionScreenState extends State<ConversationMissionScreen> {
  ConversationPosition? _position;
  bool _busy = true;
  bool _failed = false;
  bool _showTranslation = true;
  bool _highlight = false;
  String? _selectedChoice;
  final _recap = <ConversationStep>[];
  Timer? _hintTimer;

  @override
  void initState() {
    super.initState();
    unawaited(_restore());
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    super.dispose();
  }

  Future<void> _restore() async {
    setState(() {
      _busy = true;
      _failed = false;
      _selectedChoice = null;
    });
    try {
      final position = await widget.progress.restore(
        widget.mission,
        replay: widget.replay,
      );
      if (mounted) setState(() => _position = position);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save(
    ConversationPosition next, {
    bool attempted = false,
  }) async {
    if (_busy || _failed) return;
    _hintTimer?.cancel();
    setState(() {
      _busy = true;
      _highlight = false;
    });
    try {
      await widget.progress.save(
        widget.mission,
        replay: widget.replay,
        before: _position!,
        after: next,
        attempted: attempted,
      );
      if (!mounted) return;
      setState(() {
        _position = next;
        if (!attempted || next.phase == ConversationPhase.correct) {
          _selectedChoice = null;
        }
      });
      if (next.errors == 2 && attempted) _hint();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _hint() {
    _hintTimer?.cancel();
    setState(() => _highlight = true);
    _hintTimer = Timer(const Duration(seconds: 3), () {
      setState(() => _highlight = false);
    });
  }

  void _answer(ConversationChallenge challenge, String id) {
    final position = _position!;
    if (position.phase != ConversationPhase.practice) return;
    final correct = id == challenge.correct;
    unawaited(
      _save((
        phase: correct ? ConversationPhase.correct : ConversationPhase.practice,
        completed: position.completed + (correct ? 1 : 0),
        errors: correct ? 0 : position.errors + 1,
      ), attempted: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mission = widget.mission;
    final position = _position;
    final total = mission.steps.length;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        body: AdventureBackdrop(
          landscapeAsset: mission.background,
          animated: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Row(
                      children: [
                        Material(
                          color: adventureCream,
                          shape: const CircleBorder(),
                          child: IconButton(
                            tooltip: 'Volver',
                            onPressed: _busy
                                ? null
                                : () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.arrow_back,
                              color: adventureWood,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(child: WoodenSign(mission.heading)),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: adventureCream,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text(
                              '${position?.completed ?? 0}/$total',
                              style: _heading(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: LinearProgressIndicator(
                        value: (position?.completed ?? 0) / total,
                        minHeight: 10,
                        color: const Color(0xFFEAA529),
                        backgroundColor: adventureCream,
                        semanticsLabel: 'Avance de la conversación',
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                      children: [
                        if (_failed)
                          _LoadError(onRetry: _restore)
                        else if (position == null)
                          const Center(child: CircularProgressIndicator())
                        else
                          _scene(context, position),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _scene(BuildContext context, ConversationPosition position) {
    final mission = widget.mission;
    final phase = position.phase;
    final step = switch (phase) {
      ConversationPhase.correct => mission.steps[position.completed - 1],
      ConversationPhase.finished => mission.steps.last,
      _ => mission.steps[position.completed],
    };
    final (state, pose) = switch (phase) {
      ConversationPhase.correct => (MilaState.celebrating, 'feliz'),
      ConversationPhase.finished => (MilaState.idle, 'feliz'),
      ConversationPhase.practice => (MilaState.listening, 'escucha'),
      ConversationPhase.learn => switch (step.pose) {
        'saluda' => (MilaState.greeting, 'saluda'),
        'escucha' => (MilaState.listening, 'escucha'),
        _ => (MilaState.talking, 'habla'),
      },
    };
    final still = Image.asset(
      '$conversationAssets/personajes/$pose.png',
      fit: BoxFit.contain,
      semanticLabel: 'Mila',
    );
    final portrait = state == MilaState.listening || state == MilaState.idle
        ? still
        : MilaCharacter(key: ValueKey(state), state: state, fallback: still);
    final panel = CardArrival(
      key: ValueKey((mission.id, step.id, phase)),
      index: 0,
      child: AdventurePanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _dialogue(context, position, step),
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 620) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 148, child: portrait),
              panel,
            ],
          );
        }
        return Row(
          children: [
            SizedBox(
              width: constraints.maxWidth * .30,
              height: 340,
              child: portrait,
            ),
            const SizedBox(width: 14),
            Expanded(child: panel),
          ],
        );
      },
    );
  }

  List<Widget> _dialogue(
    BuildContext context,
    ConversationPosition position,
    ConversationStep step,
  ) {
    final mission = widget.mission;
    final challenge = step.challenge;
    final phase = position.phase;
    Widget heading(String text) => Text(text, style: _heading(context));
    Widget action(String label, VoidCallback onPressed) => FilledButton(
      style: adventureButtonStyle,
      onPressed: _busy ? null : onPressed,
      child: Text(label),
    );
    const gap = SizedBox(height: 12);
    switch (phase) {
      case ConversationPhase.learn:
        return [
          heading('Mila dice'),
          if (position.completed == 0 && mission.intro != null)
            Text(mission.intro!),
          if (step.narration case final String narration) Text(narration),
          gap,
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFEDF5E4),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    step.expression,
                    textAlign: TextAlign.center,
                    style: _heading(context).copyWith(fontSize: 32),
                  ),
                  if (_showTranslation || !widget.replay)
                    Text(step.translation, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
          if (widget.replay)
            TextButton(
              onPressed: () =>
                  setState(() => _showTranslation = !_showTranslation),
              child: Text(
                _showTranslation ? 'Ocultar traducción' : 'Mostrar traducción',
              ),
            ),
          gap,
          action(
            'Practicar',
            () => _save((
              phase: ConversationPhase.practice,
              completed: position.completed,
              errors: 0,
            )),
          ),
        ];
      case ConversationPhase.practice:
        return [
          heading('Tu turno'),
          if (step.narration case final String narration) Text(narration),
          Text(challenge.prompt),
          gap,
          for (final choice in challenge.choices)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Semantics(
                selected: _selectedChoice == choice.id,
                child: OutlinedButton(
                  key: ValueKey((step.id, choice.id)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: adventureWood,
                    minimumSize: const Size(0, 52),
                    backgroundColor:
                        _highlight && choice.id == challenge.correct
                        ? const Color(0xFFDAECA8)
                        : _selectedChoice == choice.id
                        ? const Color(0xFFFFDB8C)
                        : Colors.white,
                    side: BorderSide(
                      color: _highlight && choice.id == challenge.correct
                          ? const Color(0xFF386722)
                          : adventureWood,
                      width: 2,
                    ),
                  ),
                  onPressed: _busy
                      ? null
                      : () => setState(() => _selectedChoice = choice.id),
                  child: Text(choice.label, textAlign: TextAlign.center),
                ),
              ),
            ),
          FilledButton.icon(
            style: adventureButtonStyle,
            onPressed: _busy || _selectedChoice == null
                ? null
                : () => _answer(challenge, _selectedChoice!),
            icon: const Icon(Icons.send_rounded),
            label: const Text('Enviar respuesta'),
          ),
          if (position.errors > 0)
            Semantics(liveRegion: true, child: Text(challenge.retry)),
          if (_highlight)
            Semantics(
              liveRegion: true,
              child: Text(challenge.hint ?? 'Fíjate en la opción resaltada.'),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _busy ? null : _hint,
              child: const Text('Pista'),
            ),
          ),
        ];
      case ConversationPhase.correct:
        return [
          Semantics(liveRegion: true, child: heading(challenge.success)),
          Text('Tu respuesta'),
          Text(
            challenge.choices
                .firstWhere((choice) => choice.id == challenge.correct)
                .label,
            style: _heading(context),
          ),
          gap,
          action(
            'Continuar',
            () => _save((
              phase: position.completed == mission.steps.length
                  ? ConversationPhase.finished
                  : ConversationPhase.learn,
              completed: position.completed,
              errors: 0,
            )),
          ),
        ];
      case ConversationPhase.finished:
        final ordered =
            _recap.length == mission.steps.length &&
            List.generate(
              mission.steps.length,
              (index) => _recap[index] == mission.steps[index],
            ).every((matches) => matches);
        return [
          heading('¡Misión completada!'),
          if (mission.outro case final String outro) Text(outro),
          gap,
          heading('Ordena lo que dijo Mila'),
          const Text(
            'Toca las frases en el orden en que aparecieron. Puedes quitar la última y probar otra vez.',
          ),
          gap,
          for (final (index, item) in _recap.indexed)
            ListTile(
              dense: true,
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text(item.expression),
              subtitle: Text(item.translation),
            ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in mission.steps.reversed)
                if (!_recap.contains(item))
                  OutlinedButton(
                    onPressed: () => setState(() => _recap.add(item)),
                    child: Text(item.expression),
                  ),
            ],
          ),
          if (_recap.isNotEmpty && !ordered)
            TextButton.icon(
              onPressed: () => setState(() => _recap.removeLast()),
              icon: const Icon(Icons.undo_rounded),
              label: const Text('Quitar la última frase'),
            ),
          if (_recap.length == mission.steps.length)
            Semantics(
              liveRegion: true,
              child: Text(
                ordered
                    ? '¡Así fue la conversación!'
                    : 'Revisa el orden. ¿Qué frase dijo Mila primero?',
              ),
            ),
          gap,
          action(
            'Volver a Conversaciones con Mila',
            () => Navigator.of(context).pop(),
          ),
        ];
    }
  }
}

TextStyle _heading(BuildContext context) =>
    Theme.of(context).textTheme.titleLarge!
        .copyWith(color: adventureWood, fontWeight: FontWeight.w900);

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => AdventurePanel(
    child: Column(
      children: [
        const Text('No se pudo abrir la conversación o guardar el avance.'),
        TextButton(onPressed: onRetry, child: const Text('Reintentar')),
      ],
    ),
  );
}
