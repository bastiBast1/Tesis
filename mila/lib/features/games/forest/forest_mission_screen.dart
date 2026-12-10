import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/adventure_widgets.dart';
import '../../../data/local/app_database.dart';
import '../dialogue_catalog.dart';
import '../mila_dialogue_panel.dart';
import 'forest_mission.dart';
import 'forest_run.dart';
import 'forest_scene.dart';

class ForestMissionScreen extends StatefulWidget {
  const ForestMissionScreen({
    super.key,
    required this.database,
    required this.profileId,
    required this.onReturnToMap,
    this.mission = exploringForest,
  });

  final AppDatabase database;
  final int profileId;
  final VoidCallback onReturnToMap;
  final ForestMission mission;

  @override
  State<ForestMissionScreen> createState() => _ForestMissionScreenState();
}

class _ForestMissionScreenState extends State<ForestMissionScreen> {
  ForestRun? _run;
  AssetBundle? _bundle;
  late DialogueCatalog _dialogues;
  late ForestHotspots _hotspots;
  DateTime? _completedAt;
  bool _busy = true;
  bool _failed = false;
  bool _replay = false;

  bool get _interactive => !_busy && !_failed;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    if (_bundle == null) {
      _bundle = bundle;
      unawaited(_restore());
    }
  }

  Future<void> _restore() async {
    if (!_busy) {
      setState(() {
        _busy = true;
        _failed = false;
      });
    }
    try {
      _dialogues = await DialogueCatalog.loadForest(
        _bundle!,
        file: widget.mission.dialogueFile,
      );
      _hotspots = await ForestHotspots.load(_bundle!, mission: widget.mission);
      final progress = await widget.database.readMissionProgress(
        profileId: widget.profileId,
        missionId: widget.mission.id,
        contentVersion: widget.mission.version,
      );
      if (!mounted) return;
      setState(() {
        _completedAt = progress?.completedAt;
        _run = ForestRun(
          widget.mission,
          completed: progress?.challengesCompleted,
          attempts: progress?.attempts ?? 0,
        );
        _busy = false;
      });
    } catch (_) {
      if (mounted) _showFailure();
    }
  }

  Future<void> _save() async {
    if (_replay || _busy) return;
    final run = _run!;
    setState(() {
      _busy = true;
      _failed = false;
      if (run.isComplete) _completedAt ??= DateTime.now();
    });
    try {
      await widget.database.saveMissionProgress(
        MissionProgressData(
          profileId: widget.profileId,
          missionId: widget.mission.id,
          contentVersion: widget.mission.version,
          challengesCompleted: run.completed,
          attempts: run.attempts,
          completedAt: _completedAt,
        ),
      );
      if (mounted) setState(() => _busy = false);
    } catch (_) {
      if (mounted) _showFailure();
    }
  }

  void _showFailure() => setState(() {
    _busy = false;
    _failed = true;
  });

  void _advance() {
    if (!_interactive) return;
    final run = _run!;
    final starting = run.phase == ForestPhase.welcome;
    setState(run.advance);
    if (starting) unawaited(_save());
  }

  void _answer(ForestObject? object) {
    if (!_interactive) return;
    var attempted = false;
    setState(() => attempted = _run!.answer(object));
    if (attempted) unawaited(_save());
  }

  @override
  Widget build(BuildContext context) {
    final run = _run;
    final total = widget.mission.challenges.length;
    return Scaffold(
      backgroundColor: const Color(0xFF173D31),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) => Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: math.min(
                  1180,
                  math.max(
                    500,
                    viewport.maxHeight * .63 * forestSceneAspectRatio,
                  ),
                ),
              ),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 16),
                children: [
                  _MissionHeader(
                    title:
                        'Misión ${widget.mission.number} - ${widget.mission.title}',
                    count: '${run?.completed ?? 0}/$total',
                  ),
                  const SizedBox(height: 8),
                  if (_failed)
                    AdventurePanel(
                      child: Column(
                        children: [
                          Text(
                            run == null
                                ? 'No se pudo cargar tu avance.'
                                : 'No se pudo guardar tu avance.',
                          ),
                          TextButton(
                            onPressed: run == null ? _restore : _save,
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    ),
                  if (run == null && _busy)
                    const Center(child: CircularProgressIndicator()),
                  if (run != null) ...[
                    ForestScene(
                      key: const ValueKey('mj01-artwork'),
                      hotspots: _hotspots,
                      sceneAsset: '$mj01Assets/${widget.mission.sceneFile}',
                      onObject: _answer,
                      canAnswer: _interactive && run.canAnswer,
                      highlighted: run.highlighted,
                      highlightRevision: run.highlightRevision,
                      correct: run.phase == ForestPhase.success,
                    ),
                    const SizedBox(height: 10),
                    MilaDialoguePanel(
                      dialogue: _dialogues.find(run.dialogueId)!,
                      animateExplanation: true,
                      helpLabel: 'Pista',
                      portraitBreakpoint: 425,
                      continueStyle: adventureButtonStyle.copyWith(
                        backgroundColor: const WidgetStatePropertyAll(
                          Color(0xFF4C761C),
                        ),
                        foregroundColor: const WidgetStatePropertyAll(
                          Colors.white,
                        ),
                      ),
                      continueLabel: run.phase == ForestPhase.welcome
                          ? '¡Vamos!'
                          : 'Continuar',
                      onContinue:
                          run.phase == ForestPhase.welcome ||
                              run.phase == ForestPhase.success
                          ? _advance
                          : null,
                      onHelp: run.canAnswer && _interactive
                          ? () => setState(run.hint)
                          : null,
                    ),
                    if (run.phase == ForestPhase.finished) ...[
                      const SizedBox(height: 12),
                      AdventurePanel(
                        child: Column(
                          children: [
                            Text(
                              '¡Misión completada!',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              '${run.completed} de $total desafíos superados',
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                FilledButton(
                                  onPressed: _interactive
                                      ? widget.onReturnToMap
                                      : null,
                                  style: adventureButtonStyle,
                                  child: const Text('Volver al mapa'),
                                ),
                                OutlinedButton(
                                  onPressed: !_interactive
                                      ? null
                                      : () => setState(() {
                                          _replay = true;
                                          _run = ForestRun(widget.mission);
                                        }),
                                  child: const Text('Volver a jugar'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MissionHeader extends StatelessWidget {
  const _MissionHeader({required this.title, required this.count});

  final String title;
  final String count;

  Widget _frame(String file, Widget child) => Stack(
    alignment: Alignment.center,
    children: [
      Positioned.fill(
        child: Image.asset(
          '$mj01Assets/ui/$file.png',
          fit: BoxFit.fill,
          excludeFromSemantics: true,
        ),
      ),
      child,
    ],
  );

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox.square(
        dimension: 48,
        child: _frame(
          'boton_redondo_sin_icono',
          const BackButton(color: adventureWood),
        ),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: _frame(
          'banner_mision_sin_texto',
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: adventureCream,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(width: 6),
      SizedBox(
        width: 64,
        height: 43,
        child: _frame(
          'contador_sin_texto',
          Semantics(
            liveRegion: true,
            label: 'Desafíos superados',
            child: Text(
              count,
              style: const TextStyle(
                color: adventureWood,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
