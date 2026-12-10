import 'package:material_ui/material_ui.dart';

import '../../app/mila_route.dart';
import '../../core/widgets/adventure_widgets.dart';
import '../../data/local/app_database.dart';
import '../animations/mila_character.dart';
import 'math_tasks_screen.dart';
import 'math_lesson_diagram.dart';

class MathClassroomScreen extends StatelessWidget {
  const MathClassroomScreen({
    super.key,
    required this.database,
    required this.profileId,
  });

  final AppDatabase database;
  final int profileId;

  @override
  Widget build(BuildContext context) => AdventureScaffold(
    title: 'Matemática',
    children: [
      LayoutBuilder(
        builder: (context, constraints) {
          const gap = 14.0;
          final width = constraints.maxWidth < 560
              ? constraints.maxWidth
              : (constraints.maxWidth - gap) / 2;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              SizedBox(
                width: width,
                child: AdventureCard(
                  art: 'assets/mila/minijuegos/mj01/mj01_m04_chacra.png',
                  color: const Color(0xFF27634C),
                  title: 'Temas y clases',
                  description: 'Practica con Mila.',
                  onTap: () => Navigator.of(context).push<void>(
                    MilaRoute(builder: (_) => const _MathClassesScreen()),
                  ),
                ),
              ),
              SizedBox(
                width: width,
                child: AdventureCard(
                  icon: Icons.assignment_outlined,
                  color: const Color(0xFF8B482A),
                  title: 'Tareas asignadas',
                  description: 'Abre los ejercicios de tu docente.',
                  onTap: () => Navigator.of(context).push<void>(
                    MilaRoute(
                      builder: (_) => StudentMathTasksScreen(
                        database: database,
                        profileId: profileId,
                      ),
                    ),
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

typedef _Lesson = ({
  int grade,
  String topic,
  String title,
  String instruction,
  String example,
  String workedSolution,
  MathDiagram diagram,
});

// Programa curricular de Primaria del Minedu, Ciclo III, pp. 140, 145, 151 y 157.
const _quantity = 'Cantidad';
const _patterns = 'Regularidad y cambio';
const _shape = 'Forma y localización';
const _data = 'Gestión de datos';

const _lessons = <_Lesson>[
  (
    grade: 1,
    topic: _quantity,
    title: 'Contamos y comparamos',
    instruction: 'Cuenta las yucas y toca una canasta.',
    example: '¿Qué canasta tiene más yucas?',
    workedSolution: 'La canasta A tiene 6.\nLa canasta B tiene 4.\n6 es mayor que 4. La canasta A tiene más.',
    diagram: MathDiagram.baskets,
  ),
  (
    grade: 1,
    topic: _quantity,
    title: 'Juntamos y quitamos',
    instruction: 'Mira los dos grupos de fichas.',
    example: 'Si juntas los dos grupos, ¿cuántas yucas hay?',
    workedSolution: 'Empieza en 7.\nCuenta cuatro más: 8, 9, 10 y 11.\n7 + 4 = 11. Si quitas esas 4, quedan 7.',
    diagram: MathDiagram.addition,
  ),
  (
    grade: 1,
    topic: _patterns,
    title: 'Encontramos lo que se repite',
    instruction: 'Mira el tamaño de cada ficha.',
    example: '¿Qué ficha sigue?',
    workedSolution: 'Mira las tres primeras: grande, pequeña, pequeña.\nEse grupo se repite.\nAhora sigue una ficha grande.',
    diagram: MathDiagram.repetition,
  ),
  (
    grade: 1,
    topic: _shape,
    title: 'Describimos posiciones',
    instruction: 'Mira las semillas, la caja y la mesa.',
    example: '¿Las semillas están dentro o fuera de la caja?',
    workedSolution: 'Las semillas están dentro de la caja.\nLa caja está encima de la mesa.',
    diagram: MathDiagram.position,
  ),
  (
    grade: 1,
    topic: _data,
    title: 'Leemos un pictograma',
    instruction: 'En el aula votaron por su fruta favorita.',
    example: '¿Qué fruta recibió más votos?',
    workedSolution:
        'Plátano: 4 votos.\nPapaya: 2 votos.\nEl plátano recibió más votos.',
    diagram: MathDiagram.pictogram,
  ),
  (
    grade: 2,
    topic: _quantity,
    title: 'Formamos decenas',
    instruction: 'Una decena es un grupo de 10.',
    example: '¿Cuántas decenas hay? ¿Cuántas yucas quedan sueltas?',
    workedSolution: 'Hay 2 grupos de 10: son 2 decenas.\nQuedan 4 unidades sueltas.\n10 + 10 + 4 = 24.',
    diagram: MathDiagram.tens,
  ),
  (
    grade: 2,
    topic: _quantity,
    title: 'Hallamos la diferencia',
    instruction: 'Dos familias recogieron 18 y 26 yucas.',
    example: '¿Cuánto le falta a 18 para llegar a 26?',
    workedSolution: 'De 18 a 20 faltan 2.\nDe 20 a 26 faltan 6.\n2 + 6 = 8. La diferencia es 8 yucas.',
    diagram: MathDiagram.difference,
  ),
  (
    grade: 2,
    topic: _patterns,
    title: 'Completamos secuencias que crecen',
    instruction: 'Mira cuántas semillas hay en cada fila.',
    example: '¿Qué dos números siguen?',
    workedSolution: 'De 4 a 7 se agregan 3. En los otros pasos pasa lo mismo.\n13 + 3 = 16.\n16 + 3 = 19.',
    diagram: MathDiagram.sequence,
  ),
  (
    grade: 2,
    topic: _shape,
    title: 'Medimos con una misma unidad',
    instruction: 'Cuenta los palitos que mide cada tira.',
    example: '¿Cuál es más larga? ¿Por cuántos palitos?',
    workedSolution: 'La tira A mide 8 palitos. La B mide 5.\n8 − 5 = 3.\nLa tira A mide 3 palitos más.',
    diagram: MathDiagram.length,
  ),
  (
    grade: 2,
    topic: _data,
    title: 'Registramos y comparamos datos',
    instruction: 'Mira cómo votó el grupo.',
    example: '¿Cuántos estudiantes votaron en total?',
    workedSolution: 'Plátano: 9. Papaya: 6. Piña: 4.\nJunta los votos de las tres frutas.\n9 + 6 + 4 = 19.',
    diagram: MathDiagram.votes,
  ),
];

class _MathClassesScreen extends StatelessWidget {
  const _MathClassesScreen();

  @override
  Widget build(BuildContext context) => AdventureScaffold(
    title: 'Temas y clases',
    children: [
      for (final grade in [1, 2]) ...[
        AdventurePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '$grade.º de primaria',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              for (final lesson in _lessons.where(
                (lesson) => lesson.grade == grade,
              ))
                ListTile(
                  minTileHeight: 66,
                  title: Text(
                    lesson.title,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    lesson.topic,
                    style: const TextStyle(fontSize: 15),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push<void>(
                    MilaRoute(
                      builder: (_) => _MathLessonScreen(lesson: lesson),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    ],
  );
}

class _MathLessonScreen extends StatefulWidget {
  const _MathLessonScreen({required this.lesson});

  final _Lesson lesson;

  @override
  State<_MathLessonScreen> createState() => _MathLessonScreenState();
}

class _MathLessonScreenState extends State<_MathLessonScreen> {
  int _visibleSteps = 0;
  String? _selected;

  ({List<String> options, String answer, String hint}) get _practice =>
      switch (widget.lesson.diagram) {
        MathDiagram.baskets => (
          options: ['Canasta A', 'Canasta B'],
          answer: 'Canasta A',
          hint: 'Cuenta las yucas de las dos canastas. ¿Cuál tiene más?',
        ),
        MathDiagram.addition => (
          options: ['9', '11', '12'],
          answer: '11',
          hint: 'Empieza en 7 y cuenta cuatro más.',
        ),
        MathDiagram.repetition => (
          options: ['Grande', 'Pequeña'],
          answer: 'Grande',
          hint: 'Mira cómo empieza cada grupo de tres.',
        ),
        MathDiagram.position => (
          options: ['Dentro', 'Fuera'],
          answer: 'Dentro',
          hint: 'Mira si las semillas quedan entre los bordes de la caja.',
        ),
        MathDiagram.pictogram => (
          options: ['Plátano', 'Papaya'],
          answer: 'Plátano',
          hint: 'Cuenta las fichas de cada fruta.',
        ),
        MathDiagram.tens => (
          options: ['2 grupos y 4 sueltas', '4 grupos y 2 sueltas'],
          answer: '2 grupos y 4 sueltas',
          hint: 'Cuenta primero los grupos completos de 10.',
        ),
        MathDiagram.difference => (
          options: ['6', '8', '10'],
          answer: '8',
          hint: 'Cuenta cuánto falta de 18 a 20 y de 20 a 26.',
        ),
        MathDiagram.sequence => (
          options: ['14 y 15', '15 y 17', '16 y 19'],
          answer: '16 y 19',
          hint: 'Fíjate cuánto se suma de 4 a 7.',
        ),
        MathDiagram.length => (
          options: ['Tira A, por 3', 'Tira B, por 3', 'Tira A, por 5'],
          answer: 'Tira A, por 3',
          hint: 'Compara los palitos de las dos tiras desde el mismo extremo.',
        ),
        MathDiagram.votes => (
          options: ['15', '19', '21'],
          answer: '19',
          hint: 'Junta los votos de las tres frutas.',
        ),
      };

  void _select(String choice) => setState(() {
    _selected = choice;
    _visibleSteps = 0;
  });

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final gradeLessons = _lessons
        .where((item) => item.grade == lesson.grade)
        .toList();
    final lessonIndex = gradeLessons.indexOf(lesson);
    final nextLesson = lessonIndex + 1 < gradeLessons.length
        ? gradeLessons[lessonIndex + 1]
        : null;
    final steps = lesson.workedSolution.split('\n');
    final done = _visibleSteps == steps.length;
    final practice = _practice;
    final basketChoice = lesson.diagram == MathDiagram.baskets;
    final correct = _selected == practice.answer;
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
                    '${lesson.grade}.º de primaria · Clase ${lessonIndex + 1} de ${gradeLessons.length}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: adventureWood,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  MilaScene(
                    portraitHeight: 124,
                    portraitBreakpoint: 490,
                    state: correct
                        ? MilaState.celebrating
                        : _selected == null
                        ? MilaState.explaining
                        : MilaState.helping,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Mila',
                          style: TextStyle(
                            color: adventureWood,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            _selected == null
                                ? lesson.instruction
                                : correct
                                ? '¡Muy bien! Elegiste la respuesta correcta.'
                                : 'Inténtalo otra vez. ${practice.hint}',
                            style: body,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    lesson.example,
                    textAlign: TextAlign.center,
                    style: body.copyWith(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBF0),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Center(
                        child: MathLessonDiagram(
                          diagram: lesson.diagram,
                          onSelectBasket: basketChoice ? _select : null,
                          selectedBasket: _selected,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (!basketChoice)
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final choice in practice.options)
                          Semantics(
                            selected: choice == _selected,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: choice == _selected
                                    ? (correct
                                          ? const Color(0xFF27634C)
                                          : const Color(0xFF8E3D23))
                                    : const Color(0xFFFFD471),
                                foregroundColor: choice == _selected
                                    ? Colors.white
                                    : adventureWood,
                                minimumSize: const Size(78, 56),
                              ),
                              onPressed: () => _select(choice),
                              child: Text(choice),
                            ),
                          ),
                      ],
                    ),
                  if (_visibleSteps > 0) ...[
                    const SizedBox(height: 14),
                    Semantics(
                      liveRegion: true,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 15,
                            backgroundColor: const Color(0xFF2F6550),
                            foregroundColor: Colors.white,
                            child: Text('$_visibleSteps'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(steps[_visibleSteps - 1], style: body),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Center(
                    child: FilledButton.icon(
                      style: adventureButtonStyle,
                      icon: Icon(
                        done ? Icons.replay : Icons.arrow_forward_rounded,
                      ),
                      label: Text(switch (_visibleSteps) {
                        0 => 'Ver cómo se resuelve',
                        _ when done => 'Ver otra vez',
                        _ => 'Siguiente paso',
                      }),
                      onPressed: () => setState(
                        () => _visibleSteps = done ? 0 : _visibleSteps + 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: adventureWood,
                        backgroundColor: const Color(0xFFFFFBF0),
                        minimumSize: const Size(0, 56),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                      ),
                      icon: Icon(
                        nextLesson == null
                            ? Icons.menu_book_outlined
                            : Icons.arrow_forward_rounded,
                      ),
                      label: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            nextLesson == null
                                ? 'Volver a las clases'
                                : 'Siguiente clase',
                          ),
                          if (nextLesson != null)
                            Text(nextLesson.title, textAlign: TextAlign.center),
                        ],
                      ),
                      onPressed: () {
                        if (nextLesson == null) {
                          Navigator.of(context).pop();
                        } else {
                          Navigator.of(context).pushReplacement<void, void>(
                            MilaRoute(
                              builder: (_) =>
                                  _MathLessonScreen(lesson: nextLesson),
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
