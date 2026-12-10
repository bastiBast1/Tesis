import 'package:material_ui/material_ui.dart';

import '../../app/mila_route.dart';
import '../../core/widgets/adventure_widgets.dart';
import '../../data/local/app_database.dart';
import '../animations/mila_character.dart';
import '../games/story/auju_nantu.dart';
import '../games/story/jempe_yakakau.dart';
import 'math_tasks_screen.dart';

const _chacra = '$storySceneAssets/R01_E01_CHACRA_Auju_Nantu.png';
const _ascenso = '$storySceneAssets/R01_E03_ASCENSO_EXPRESIONES.png';
const _prueba = '$jempeSceneAssets/R02_E02_ARTE_RELATO.png';
const _inspeccion = '$jempeSceneAssets/R02_E04_ARTE_RELATO.png';

class CommunicationClassroomScreen extends StatelessWidget {
  const CommunicationClassroomScreen({
    super.key,
    required this.database,
    required this.profileId,
  });

  final AppDatabase database;
  final int profileId;

  @override
  Widget build(BuildContext context) => AdventureScaffold(
    title: 'Comunicación',
    children: [
      AdventureCard(
        title: 'Temas y clases',
        description: 'Lee y busca pistas con Mila.',
        color: const Color(0xFF27634C),
        art: _chacra,
        onTap: () =>
            Navigator.of(context)
                .push<void>(MilaRoute(builder: (_) => const _ReadingCatalog())),
      ),
      const SizedBox(height: 14),
      AdventureCard(
        title: 'Tareas asignadas',
        description: 'Escribe las respuestas que te pide tu docente.',
        color: const Color(0xFF8B482A),
        icon: Icons.assignment_outlined,
        onTap: () => Navigator.of(context).push<void>(
          MilaRoute(
            builder: (_) => StudentMathTasksScreen(
              database: database,
              profileId: profileId,
              subject: TaskSubject.communication,
            ),
          ),
        ),
      ),
    ],
  );
}

typedef _ReadingLesson = ({
  String title,
  String image,
  String passage,
  String? awajun,
  String question,
  List<String> options,
  String answer,
  String hint,
  String explanation,
});

// Ciclo III del Minedu: personajes, secuencia e inferencias a partir del texto.
const _readingLessons = <int, List<_ReadingLesson>>{
  1: [
    (
      title: '¿Quién subió al cielo?',
      image: _ascenso,
      passage: 'Nantu subió por una cuerda. Auju corrió tras él.',
      awajun: null,
      question: '¿Quién subió primero?',
      options: ['Auju', 'Nantu'],
      answer: 'Nantu',
      hint: 'Mira quién está arriba y lee la primera frase.',
      explanation: 'La primera frase dice que Nantu subió por una cuerda.',
    ),
    (
      title: '¿Qué pasó primero?',
      image: _chacra,
      passage: 'Primero, Auju y Nantu estaban cerca de la chacra. Después, Nantu subió al cielo.',
      awajun: null,
      question: '¿Dónde estaban al inicio?',
      options: ['Cerca de la chacra', 'En el cielo'],
      answer: 'Cerca de la chacra',
      hint: 'Busca la palabra «primero».',
      explanation: '«Primero» nos dice qué ocurrió antes. Auju y Nantu estaban cerca de la chacra.',
    ),
  ],
  2: [
    (
      title: '¿Qué causó el ruido?',
      image: _prueba,
      passage: 'Yakakau hacía rodar piedras desde una loma para aparentar que trabajaba mucho.',
      awajun: 'Yakakau takawapi tujutti tusa kayan tampetnum iwajá akagkeak tutugmitkau.',
      question: '¿De dónde venía el ruido?',
      options: ['De las piedras', 'De los cultivos'],
      answer: 'De las piedras',
      hint: 'Busca qué hacía rodar Yakakau.',
      explanation: 'Las piedras que rodaban eran las que hacían ruido.',
    ),
    (
      title: 'Encontramos una prueba',
      image: _inspeccion,
      passage: 'Cuando Etsa observó a Jempe, encontró una chacra preparada y cultivada.',
      awajun: 'Jempé diikmá wainkau aja ajamí ajakma pujuttaman.',
      question: '¿Qué le mostró a Etsa que Jempe sí había trabajado?',
      options: ['El ruido de la loma', 'Los cultivos de la chacra'],
      answer: 'Los cultivos de la chacra',
      hint: 'Busca qué vio Etsa en el terreno de Jempe.',
      explanation:
          'La chacra preparada y cultivada fue la prueba del trabajo de Jempe.',
    ),
  ],
};

class _ReadingCatalog extends StatelessWidget {
  const _ReadingCatalog();

  @override
  Widget build(BuildContext context) => AdventureScaffold(
    title: 'Temas y clases',
    children: [
      for (final entry in _readingLessons.entries) ...[
        AdventurePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${entry.key}.º de primaria',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              for (final (index, lesson) in entry.value.indexed)
                ListTile(
                  minTileHeight: 64,
                  title: Text(
                    lesson.title,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push<void>(
                    MilaRoute(
                      builder: (_) =>
                          _ReadingClass(grade: entry.key, index: index),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
      ],
    ],
  );
}

class _ReadingClass extends StatefulWidget {
  const _ReadingClass({required this.grade, required this.index});

  final int grade;
  final int index;

  @override
  State<_ReadingClass> createState() => _ReadingClassState();
}

class _ReadingClassState extends State<_ReadingClass> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final lessons = _readingLessons[widget.grade]!;
    final lesson = lessons[widget.index];
    final next = widget.index + 1 < lessons.length
        ? lessons[widget.index + 1]
        : null;
    final correct = _selected == lesson.answer;
    const body = TextStyle(color: adventureWood, fontSize: 20, height: 1.3);
    return AdventureScaffold(
      title: lesson.title,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: AdventurePanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${widget.grade}.º de primaria · Clase ${widget.index + 1} de ${lessons.length}',
                    textAlign: TextAlign.center,
                  ),
                  MilaScene(
                    portraitHeight: 116,
                    portraitBreakpoint: 460,
                    state: correct
                        ? MilaState.celebrating
                        : _selected == null
                        ? MilaState.explaining
                        : MilaState.helping,
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        _selected == null
                            ? 'Mira la imagen y lee la pista conmigo.'
                            : correct
                            ? '¡Encontraste la pista! ${lesson.explanation}'
                            : 'Inténtalo otra vez. ${lesson.hint}',
                        style: body,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      lesson.image,
                      height: 250,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -.25),
                      excludeFromSemantics: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (lesson.awajun case final awajun?) ...[
                    Text(
                      awajun,
                      style: body.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                  ],
                  Text(lesson.passage, style: body),
                  const SizedBox(height: 12),
                  Text(
                    lesson.question,
                    style: body.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in lesson.options)
                        Semantics(
                          selected: option == _selected,
                          child: FilledButton(
                            style: option == _selected
                                ? FilledButton.styleFrom(
                                    backgroundColor: correct
                                        ? const Color(0xFF27634C)
                                        : const Color(0xFF8E3D23),
                                    foregroundColor: Colors.white,
                                  )
                                : adventureButtonStyle,
                            onPressed: () => setState(() => _selected = option),
                            child: Text(option),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: adventureWood,
                        minimumSize: const Size(0, 56),
                      ),
                      icon: Icon(
                        next == null
                            ? Icons.menu_book_outlined
                            : Icons.arrow_forward_rounded,
                      ),
                      label: Text(
                        next == null
                            ? 'Volver a las clases'
                            : 'Siguiente clase · ${next.title}',
                      ),
                      onPressed: () {
                        if (next == null) {
                          Navigator.of(context).pop();
                        } else {
                          Navigator.of(context).pushReplacement<void, void>(
                            MilaRoute(
                              builder: (_) => _ReadingClass(
                                grade: widget.grade,
                                index: widget.index + 1,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
