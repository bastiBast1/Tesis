import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/mila_route.dart';
import '../../../core/widgets/adventure_widgets.dart';
import '../../../data/local/app_database.dart';
import '../../animations/mila_character.dart';
import 'units_catalog.dart';

class UnitsScreen extends StatefulWidget {
  const UnitsScreen({
    super.key,
    required this.database,
    required this.profileId,
    required this.profileName,
  });

  final AppDatabase database;
  final int profileId;
  final String profileName;

  @override
  State<UnitsScreen> createState() => _UnitsScreenState();
}

class _UnitsScreenState extends State<UnitsScreen> {
  late final _units = LearningUnit.load();

  @override
  Widget build(BuildContext context) => AdventureScaffold(
    title: 'Unidades de Aprender',
    children: [
      FutureBuilder<List<LearningUnit>>(
        future: _units,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return AdventurePanel(
              child: snapshot.hasError
                  ? const Text(
                      'No se pudo cargar el contenido de las unidades.',
                    )
                  : const Center(child: CircularProgressIndicator()),
            );
          }
          return _Cards(
            minimumWidth: 232,
            children: [
              for (final unit in snapshot.requireData)
                AdventureCard(
                  title: unit.title,
                  art: unit.image,
                  color: const Color(0xFF086491),
                  description: unit.hasLessons
                      ? 'Práctica en awajún'
                      : 'Vista previa',
                  onTap: () => Navigator.of(context)
                      .push<void>(MilaRoute(builder: (_) => _unitScreen(unit))),
                ),
            ],
          );
        },
      ),
    ],
  );

  Widget _unitScreen(LearningUnit unit) => AdventureScaffold(
    title: unit.title,
    children: [
      _Scene(unit: unit),
      const SizedBox(height: 16),
      Builder(
        builder: (context) => AdventurePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(unit.hasLessons ? unit.goal : 'Explora la ilustración.'),
              const SizedBox(height: 12),
              for (final lesson in unit.lessons)
                ListTile(
                  minTileHeight: 56,
                  title: Text(lesson.title),
                  subtitle: lesson.demonstration
                      ? const Text('Demostración')
                      : lesson.activities.isEmpty
                      ? const Text('Práctica en awajún pendiente')
                      : null,
                  trailing: lesson.activities.isEmpty
                      ? null
                      : const Icon(Icons.chevron_right),
                  onTap: lesson.activities.isEmpty
                      ? null
                      : () => Navigator.of(context).push<void>(
                          MilaRoute(
                            builder: (_) => _LessonScreen(
                              unit: unit,
                              lesson: lesson,
                              profileId: widget.profileId,
                              profileName: widget.profileName,
                              database: widget.database,
                            ),
                          ),
                        ),
                ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _LessonScreen extends StatefulWidget {
  const _LessonScreen({
    required this.unit,
    required this.lesson,
    required this.profileId,
    required this.profileName,
    required this.database,
  });

  final LearningUnit unit;
  final UnitLesson lesson;
  final int profileId;
  final String profileName;
  final AppDatabase database;

  @override
  State<_LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<_LessonScreen> {
  static const _contentVersion = 3;
  final _explored = <String>{};
  final _ordered = <String>[];
  int _index = 0;
  bool _loading = true;
  bool _practicing = false;
  bool _correct = false;
  bool _saving = false;
  bool _replay = false;
  bool _showHelp = false;
  bool _incorrect = false;
  String? _feedback;

  int get _total => widget.lesson.activities.length;
  bool get _done => _index == _total;
  String get _missionId => widget.unit.progressKey(widget.lesson);

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<MissionProgressData?> _read() => widget.database.readMissionProgress(
    profileId: widget.profileId,
    missionId: _missionId,
    contentVersion: _contentVersion,
  );

  Future<void> _restore() async {
    if (_feedback != null) setState(() => _feedback = null);
    try {
      final progress = widget.lesson.demonstration ? null : await _read();
      if (!mounted) return;
      setState(() {
        _index = (progress?.challengesCompleted ?? 0).clamp(0, _total);
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _feedback = 'No se pudo abrir el progreso.');
    }
  }

  Future<void> _choose(UnitActivity activity, String choice) async {
    if (_correct || _saving) return;
    final ordered = activity.type == ActivityType.orden;
    if (choice !=
        (ordered ? activity.order[_ordered.length] : activity.answer)) {
      setState(() => _incorrect = true);
      return;
    }
    if (ordered && _ordered.length + 1 < activity.order.length) {
      setState(() {
        _ordered.add(choice);
        _incorrect = false;
      });
      return;
    }
    setState(() {
      _saving = true;
      _feedback = null;
      _incorrect = false;
    });
    try {
      if (!widget.lesson.demonstration && !_replay) {
        final completed = _index + 1;
        await widget.database.transaction(() async {
          final previous = await _read();
          if ((previous?.challengesCompleted ?? 0) >= completed) return;
          await widget.database.saveMissionProgress(
            MissionProgressData(
              profileId: widget.profileId,
              missionId: _missionId,
              contentVersion: _contentVersion,
              challengesCompleted: completed,
              attempts: (previous?.attempts ?? 0) + 1,
              completedAt: completed == _total ? DateTime.now() : null,
            ),
          );
        });
      }
      if (!mounted) return;
      setState(() => _correct = true);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _feedback = 'No se pudo guardar el avance. Intenta otra vez.',
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _continue() => setState(() {
    _index++;
    _correct = false;
    _incorrect = false;
    _ordered.clear();
    _showHelp = false;
    _feedback = null;
  });

  void _repeat() => setState(() {
    _index = 0;
    _practicing = false;
    _replay = true;
    _explored.clear();
  });

  String _withName(String text) =>
      text.replaceAll('[NOMBRE]', widget.profileName);
  String _aw(String term) => _withName(widget.unit.awajun(term));

  @override
  Widget build(BuildContext context) {
    final unit = widget.unit;
    final lesson = widget.lesson;
    final activity = _done ? null : lesson.activities[_index];
    return AdventureScaffold(
      key: ValueKey((_loading, _practicing, _index)),
      title: lesson.title,
      children: [
        if (_loading)
          AdventurePanel(
            child: _feedback == null
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      Text(_feedback!),
                      _Button('Reintentar', _restore),
                    ],
                  ),
          )
        else if (_done)
          AdventurePanel(
            child: MilaScene(
              portraitHeight: 98,
              state: MilaState.celebrating,
              child: Column(
                children: [
                  Text(
                    lesson.demonstration
                        ? 'Terminaste la demostración.'
                        : 'Terminaste la práctica de esta lección.',
                  ),
                  const SizedBox(height: 12),
                  _Button('Volver a practicar', _repeat),
                ],
              ),
            ),
          )
        else ...[
          _Scene(
            unit: unit,
            scene: (_practicing ? activity?.scene : null) ?? lesson.scene,
            hotspots: _practicing && activity?.hotspot == true
                ? activity!.choices
                : const [],
            onHotspot: _correct || _saving || activity == null
                ? null
                : (choice) => _choose(activity, choice),
          ),
          const SizedBox(height: 12),
          AdventurePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${lesson.demonstration ? 'Demostración • ' : ''}'
                  '${_index + (_correct ? 1 : 0)} de $_total actividades',
                ),
                const SizedBox(height: 12),
                if (!_practicing) ...[
                  const Text(
                    'Vocabulario awajún provisional. Pendiente de validación comunitaria.',
                  ),
                  const SizedBox(height: 12),
                  _Cards(
                    minimumWidth: 196,
                    children: [
                      for (final word in lesson.terms)
                        _VocabularyCard(
                          key: ValueKey('aprender-$word'),
                          unit: unit,
                          termId: word,
                          withName: _withName,
                          explored: _explored.contains(word),
                          onExplore: () => setState(() => _explored.add(word)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _Button(
                    _index == 0 ? 'Practicar' : 'Retomar práctica',
                    _explored.length == lesson.terms.length
                        ? () => setState(() => _practicing = true)
                        : null,
                  ),
                ] else ...[
                  if (activity!.review)
                    const Icon(Icons.replay, semanticLabel: 'Repaso'),
                  for (final turn in _previousTurns(activity)) ...[
                    if (turn.speaker case final String speaker)
                      Text(_aw(speaker)),
                    Text(_aw(turn.prompt)),
                    if (turn.respondent case final String respondent)
                      Text(_aw(respondent)),
                    Text(_aw(turn.answer)),
                    const SizedBox(height: 8),
                  ],
                  if (activity.speaker case final String speaker)
                    Text(_aw(speaker)),
                  if (activity.type == ActivityType.orden) ...[
                    const Icon(
                      Icons.format_list_numbered,
                      semanticLabel: 'Ordena el diálogo',
                    ),
                    for (final term in _ordered) Text(_aw(term)),
                  ] else if (activity.type != ActivityType.accion)
                    Text(
                      _aw(activity.prompt),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  if (activity.hotspot)
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Icon(
                        Icons.touch_app,
                        semanticLabel: 'Toca un referente en la escena',
                      ),
                    ),
                  if ((activity.region ??
                          (activity.type == ActivityType.accion
                              ? activity.answer
                              : null))
                      case final String region) ...[
                    const SizedBox(height: 10),
                    _Crop(
                      unit: unit,
                      region: region,
                      height: 145,
                      scene: activity.scene,
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (activity.respondent case final String respondent)
                    Text(_aw(respondent)),
                  if (!activity.hotspot)
                    _Cards(
                      minimumWidth: 170,
                      children: [
                        for (final choice in _orderedChoices(activity))
                          if (!_ordered.contains(choice))
                            _Button(
                              _aw(choice),
                              _correct || _saving
                                  ? null
                                  : () => _choose(activity, choice),
                            ),
                      ],
                    ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => setState(() => _showHelp = !_showHelp),
                    child: Text(
                      _showHelp ? 'Ocultar español' : 'Ayuda en español',
                    ),
                  ),
                  if (_showHelp) ...[
                    if (activity.type == ActivityType.orden)
                      const Text(
                        'Selecciona las intervenciones en el orden de la conversación.',
                      )
                    else if (activity.type != ActivityType.accion)
                      Text(_withName(unit.terms[activity.prompt]!.spanish)),
                    for (final choice in _orderedChoices(activity))
                      Text(
                        '${_aw(choice)} — ${_withName(unit.terms[choice]!.spanish)}',
                      ),
                  ],
                ],
                const SizedBox(height: 12),
                MilaScene(
                  portraitHeight: 92,
                  state: _correct
                      ? MilaState.celebrating
                      : _showHelp || _incorrect
                      ? MilaState.helping
                      : _practicing
                      ? MilaState.talking
                      : MilaState.explaining,
                  child: Semantics(
                    liveRegion: true,
                    child: switch ((_correct, _incorrect, _saving)) {
                      (true, _, _) => const Icon(
                        Icons.check_circle,
                        semanticLabel: 'Acierto',
                      ),
                      (_, true, _) => const Icon(
                        Icons.refresh,
                        semanticLabel: 'Intenta de nuevo',
                      ),
                      (_, _, true) => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      _ => Text(
                        _feedback ??
                            (_practicing
                                ? ''
                                : 'Observa la ilustración y lee las palabras conmigo.'),
                      ),
                    },
                  ),
                ),
                if (_correct) ...[
                  const SizedBox(height: 12),
                  _Button('Continuar', _continue),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  List<UnitActivity> _previousTurns(UnitActivity activity) {
    final turns = widget.lesson.activities;
    var start = _index;
    while (activity.dialogue != null &&
        start > 0 &&
        turns[start - 1].dialogue == activity.dialogue) {
      start--;
    }
    return turns.sublist(start, _index);
  }

  Iterable<String> _orderedChoices(UnitActivity activity) sync* {
    final choices = activity.choices;
    for (var position = 0; position < choices.length; position++) {
      yield choices[(position + _index + widget.lesson.number) %
          choices.length];
    }
  }
}

class _Scene extends StatelessWidget {
  const _Scene({
    required this.unit,
    this.scene,
    this.hotspots = const [],
    this.onHotspot,
  });
  final LearningUnit unit;
  final String? scene;
  final List<String> hotspots;
  final ValueChanged<String>? onHotspot;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 750),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: AspectRatio(
          aspectRatio: unit.aspectRatio,
          child: LayoutBuilder(
            builder: (context, constraints) => Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(unit.sceneAsset(scene), fit: BoxFit.contain),
                for (final id in hotspots)
                  Positioned.fromRect(
                    rect: _targetRect(unit.regions[id]!, constraints.biggest),
                    child: Semantics(
                      button: true,
                      label: unit.awajun(id),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          key: ValueKey('referente-$id'),
                          onTap: onHotspot == null
                              ? null
                              : () => onHotspot!(id),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Rect _targetRect(Rect normalized, Size size) {
    final width = math.min(
      size.width,
      math.max(48.0, normalized.width * size.width),
    );
    final height = math.min(
      size.height,
      math.max(48.0, normalized.height * size.height),
    );
    return Rect.fromLTWH(
      (normalized.center.dx * size.width - width / 2).clamp(
        0.0,
        size.width - width,
      ),
      (normalized.center.dy * size.height - height / 2).clamp(
        0.0,
        size.height - height,
      ),
      width,
      height,
    );
  }
}

class _VocabularyCard extends StatelessWidget {
  const _VocabularyCard({
    super.key,
    required this.unit,
    required this.termId,
    required this.withName,
    required this.explored,
    required this.onExplore,
  });

  final LearningUnit unit;
  final String termId;
  final String Function(String) withName;
  final bool explored;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final term = unit.terms[termId]!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (unit.regions.containsKey(termId))
              _Crop(
                unit: unit,
                region: termId,
                scene: unit.vocabularyScenes[termId],
              ),
            Text(
              withName(term.awajun!),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(withName(term.spanish)),
            if (unit.identities[termId] case final String identity)
              Text(identity),
            if (term.status == 'frase_previa_por_validar')
              const Text('Frase del prototipo'),
            TextButton(
              key: ValueKey('explorar-$termId'),
              onPressed: explored ? null : onExplore,
              child: Text(explored ? 'Explorada' : 'Marcar como explorada'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Crop extends StatelessWidget {
  const _Crop({
    required this.unit,
    required this.region,
    this.height = 78,
    this.scene,
  });

  final LearningUnit unit;
  final String region;
  final double height;
  final String? scene;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final rect = unit.regions[region]!;
        final imageWidth = math.min(
          constraints.maxWidth / rect.width,
          height * unit.aspectRatio / rect.height,
        );
        final imageHeight = imageWidth / unit.aspectRatio;
        return Center(
          child: SizedBox(
            width: imageWidth * rect.width,
            height: imageHeight * rect.height,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  left: -rect.left * imageWidth,
                  top: -rect.top * imageHeight,
                  width: imageWidth,
                  height: imageHeight,
                  child: Image.asset(
                    unit.sceneAsset(scene),
                    excludeFromSemantics: true,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _Button extends StatelessWidget {
  const _Button(this.label, this.onPressed);
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: adventureButtonStyle,
    onPressed: onPressed,
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: Theme.of(context).textTheme.labelLarge?.fontFamily,
      ),
    ),
  );
}

class _Cards extends StatelessWidget {
  const _Cards({required this.minimumWidth, required this.children});
  final double minimumWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 10.0;
      final columns = ((constraints.maxWidth + gap) / (minimumWidth + gap))
          .floor()
          .clamp(1, math.min(4, children.length));
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}
