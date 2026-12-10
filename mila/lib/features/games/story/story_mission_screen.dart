import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/adventure_widgets.dart';
import '../../animations/mila_character.dart';
import 'auju_nantu.dart';
import 'jempe_yakakau.dart';
import 'story_character_motion.dart';

class StoryMissionScreen extends StatefulWidget {
  const StoryMissionScreen({super.key, this.jempe = false});

  final bool jempe;

  @override
  State<StoryMissionScreen> createState() => _StoryMissionScreenState();
}

class _StoryMissionScreenState extends State<StoryMissionScreen> {
  int _scene = 0;
  int _line = 0;
  int _question = 0;
  StoryChoice? _choice;
  bool _retry = false;
  bool _correct = false;

  bool get _jempe => widget.jempe;
  List<
    ({
      String title,
      String image,
      List<StoryLine> lines,
      String prompt,
      List<StoryChoice> choices,
    })
  >
  get _scenes => _jempe ? jempeYakakau : aujuNantu;
  List<({String prompt, List<String> choices, String answer})> get _questions =>
      _jempe ? jempeQuestions : aujuQuestions;

  void _nextScene() => setState(() {
    _scene++;
    _line = 0;
    _choice = null;
  });

  void _nextQuestion() => setState(() {
    _question++;
    _correct = false;
    _retry = false;
  });

  @override
  Widget build(BuildContext context) {
    final reading = _scene < _scenes.length;
    final finished = !reading && _question == _questions.length;
    final scene =
        _scenes[reading
            ? _scene
            : _jempe && !finished
            ? const [1, 1, 3][_question]
            : _scenes.length - 1];
    final art = _jempe && reading && _scene == 4
        ? switch (_line) {
            2 => 'R02_E05_TRANSFORMA_YAKAKAU.png',
            >= 3 => 'R02_E05_DESPUES_VUELO.png',
            _ => scene.image,
          }
        : _jempe && finished
        ? 'R02_E05_DESPUES_VUELO.png'
        : scene.image;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 380);
    final speaker = reading && _line < scene.lines.length
        ? scene.lines[_line].speaker
        : 'Mila';
    final ascent =
        !_jempe && reading && _scene == 2 && (_line == 2 || _choice != null);
    final glow = switch ((_jempe, _scene, _line)) {
      (false, 3, 1) || (true, 4, 2) || (true, 4, 3) => const (
        color: Color(0xFFFFCB75),
        position: Alignment(.45, -.35),
      ),
      (false, 4, 1) => const (
        color: Color(0xFFBBD9FF),
        position: Alignment(.35, -.65),
      ),
      _ => null,
    };
    final cameraKey = (_scene, _line, _choice?.label);
    final jempeMotion = !_jempe || !reading
        ? null
        : switch ((_scene, _line, _choice?.label)) {
            (1, 0, _) ||
            (1, 2, _) ||
            (1, _, 'Kaya') ||
            (3, 1, _) ||
            (3, _, 'Kaya') => JempeMotion.stone,
            (4, 2, _) || (4, 4, _) => JempeMotion.yakakau,
            (4, 3, _) || (4, 5, _) => JempeMotion.hummingbird,
            _ => null,
          };
    final destination = reducedMotion || !reading
        ? (scale: 1.0, offset: Offset.zero)
        : _jempe
        ? switch ((_scene, _line, _choice?.label)) {
            (_, _, 'Kaya') ||
            (_, _, 'Yakakau') => (scale: 1.12, offset: const Offset(-.045, 0)),
            (_, _, 'Aja') ||
            (_, _, 'Jempe') ||
            (1, 1, _) ||
            (3, 2, _) => (scale: 1.12, offset: const Offset(.045, 0)),
            _ => (scale: _choice == null ? 1.0 : 1.07, offset: Offset.zero),
          }
        : switch ((_scene, _line, _choice?.label)) {
            (0, 1, _) ||
            (0, _, 'Yuwí') => (scale: 1.13, offset: const Offset(-.035, -.014)),
            (1, 2, _) ||
            (1, _, 'Auju') => (scale: 1.14, offset: const Offset(.026, -.018)),
            (2, _, _) when ascent => (
              scale: 1.18,
              offset: const Offset(0, .064),
            ),
            (3, 1, _) ||
            (3, 2, _) => (scale: 1.12, offset: const Offset(.02, -.013)),
            (4, 1, _) => (scale: 1.08, offset: const Offset(-.02, .026)),
            (_, _, final selection?) when selection.isNotEmpty => (
              scale: 1.07,
              offset: Offset.zero,
            ),
            _ => (scale: 1.0, offset: Offset.zero),
          };
    final moveDuration = reducedMotion
        ? Duration.zero
        : Duration(milliseconds: ascent ? 1300 : 850);
    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, viewport) => Stack(
          fit: StackFit.expand,
          children: [
            AnimatedSwitcher(
              duration: duration,
              layoutBuilder: (current, previous) => Stack(
                fit: StackFit.expand,
                children: [...previous, ?current],
              ),
              child: ClipRect(
                key: ValueKey(art),
                child: AnimatedSlide(
                  duration: moveDuration,
                  curve: Curves.easeInOutCubic,
                  offset: destination.offset,
                  child: AnimatedScale(
                    duration: moveDuration,
                    curve: Curves.easeInOutCubic,
                    scale: destination.scale,
                    child: Image.asset(
                      '${_jempe ? jempeSceneAssets : storySceneAssets}/$art',
                      key: const ValueKey('mj03-scene-art'),
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -.2),
                      semanticLabel: scene.title,
                    ),
                  ),
                ),
              ),
            ),
            if (!reducedMotion && reading && glow != null)
              IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(cameraKey),
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 1400),
                  builder: (context, progress, _) => DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: glow.position,
                        radius: .65,
                        colors: [
                          glow.color.withValues(
                            alpha: .34 * math.sin(math.pi * progress),
                          ),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x99000000),
                      Colors.transparent,
                      Color(0x88000000),
                    ],
                    stops: [0, .25, 1],
                  ),
                ),
              ),
            ),
            if (!_jempe && reading && _scene == 4 && _line == 0)
              IgnorePointer(
                child: StoryBirdFlight(reducedMotion: reducedMotion),
              ),
            if (jempeMotion != null)
              IgnorePointer(
                child: JempeSceneMotion(
                  key: ValueKey(cameraKey),
                  motion: jempeMotion,
                  reducedMotion: reducedMotion,
                ),
              ),
            if (reading &&
                (_jempe
                    ? speaker == 'Etsa'
                    : (_scene == 1 || _scene == 2) && speaker != 'Mila'))
              Positioned(
                right: viewport.maxWidth * .055,
                top: viewport.maxHeight * .13,
                width: math.min(
                  viewport.maxWidth * .34,
                  viewport.maxHeight * .42,
                ),
                height: math.min(
                  viewport.maxWidth * .34,
                  viewport.maxHeight * .42,
                ),
                child: IgnorePointer(
                  child: StorySpeakingPortrait(
                    key: ValueKey(cameraKey),
                    speaker: speaker,
                    reducedMotion: reducedMotion,
                  ),
                ),
              ),
            if (speaker == 'Mila' && viewport.maxHeight >= 440)
              Positioned(
                right: viewport.maxWidth < 600 ? 12 : 44,
                bottom: viewport.maxHeight * .23,
                width: viewport.maxWidth < 600 ? 108 : 205,
                height: viewport.maxHeight * .36,
                child: IgnorePointer(
                  child: MilaCharacter(
                    state: finished || _correct
                        ? MilaState.celebrating
                        : MilaState.explaining,
                    fallback: Image.asset(
                      milaPortraitAsset,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            SafeArea(
              minimum: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Material(
                        color: adventureCream,
                        shape: CircleBorder(),
                        child: BackButton(color: adventureWood),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _jempe ? 'Jempe yakakaujai' : 'Auju nantujai',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (reading)
                        Text(
                          '${_scene + 1}/${_scenes.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 1050,
                      maxHeight: viewport.maxHeight * .55,
                    ),
                    child: Container(
                      key: const ValueKey('mj03-dialogue-panel'),
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      decoration: BoxDecoration(
                        color: const Color(0xF52B1D14),
                        border: Border.all(
                          color: const Color(0xFFD8A654),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: DefaultTextStyle(
                        style: const TextStyle(
                          color: adventureCream,
                          fontSize: 17,
                          height: 1.25,
                        ),
                        child: SingleChildScrollView(
                          key: ValueKey((_scene, _line, _question)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF0CA80),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 3,
                                    ),
                                    child: Text(
                                      speaker,
                                      style: const TextStyle(
                                        color: adventureWood,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (reading)
                                ..._readingControls()
                              else if (finished) ...[
                                const Text('¡Completaste el relato!'),
                                if (!_jempe)
                                  const Text(
                                    'Fuente del guion: Relatos ancestrales del pueblo Awajún, págs. 61–62.',
                                  ),
                                _button(
                                  'Volver a leer',
                                  () => setState(() {
                                    _scene = 0;
                                    _question = 0;
                                  }),
                                ),
                              ] else
                                ..._questionControls(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _emphasis = TextStyle(
    color: adventureCream,
    fontSize: 20,
    fontWeight: FontWeight.w700,
  );

  List<Widget> _readingControls() {
    final scene = _scenes[_scene];
    if (_line < scene.lines.length) {
      final line = scene.lines[_line];
      return [
        if (line.awajun case final awajun?) ...[
          Text(awajun, style: _emphasis),
          const SizedBox(height: 8),
        ],
        Text(line.spanish),
        _button('Continuar', () {
          if (_line == scene.lines.length - 1 && scene.choices.isEmpty) {
            _nextScene();
          } else {
            setState(() => _line++);
          }
        }),
      ];
    }
    return [
      Text(scene.prompt, style: _emphasis),
      Wrap(
        spacing: 8,
        children: [
          for (final choice in scene.choices)
            _button(
              choice.label,
              () => setState(() => _choice = choice),
              selected: _choice == choice,
            ),
        ],
      ),
      if (_choice case final choice?) ...[
        const SizedBox(height: 8),
        Semantics(liveRegion: true, child: Text(choice.detail)),
        if (!_jempe || _scene != 2 || choice.label == 'El recipiente grande')
          _button(_jempe ? 'Seguir el relato' : 'Siguiente escena', _nextScene),
      ],
    ];
  }

  List<Widget> _questionControls() {
    final question = _questions[_question];
    return [
      Text(question.prompt, style: _emphasis),
      for (final choice in question.choices)
        _button(
          choice,
          _correct
              ? null
              : () => setState(() {
                  _correct = choice == question.answer;
                  _retry = !_correct;
                }),
        ),
      if (_retry)
        Semantics(liveRegion: true, child: const Text('Inténtalo otra vez.')),
      if (_correct) _button('Continuar', _nextQuestion),
    ];
  }

  Widget _button(String label, VoidCallback? action, {bool? selected}) =>
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Semantics(
          selected: selected,
          child: FilledButton(
            style: selected == true
                ? adventureButtonStyle.copyWith(
                    backgroundColor: const WidgetStatePropertyAll(
                      adventureCream,
                    ),
                    side: const WidgetStatePropertyAll(
                      BorderSide(color: Color(0xFFFFCA51), width: 3),
                    ),
                  )
                : adventureButtonStyle,
            onPressed: action,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected == true) ...[
                  const Icon(Icons.check, size: 20),
                  const SizedBox(width: 6),
                ],
                Flexible(child: Text(label)),
              ],
            ),
          ),
        ),
      );
}
