import 'package:material_ui/material_ui.dart';

import '../../app/mila_route.dart';
import '../../core/widgets/adventure_widgets.dart';
import '../../data/local/app_database.dart';
import '../animations/mila_character.dart';
import 'math_tasks_screen.dart';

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
        description: 'Habla, lee y escribe en awajún con Mila.',
        color: const Color(0xFF27634C),
        icon: Icons.menu_book_outlined,
        onTap: () => Navigator.of(
          context,
        ).push<void>(MilaRoute(builder: (_) => const _CommunicationCatalog())),
      ),
      const SizedBox(height: 14),
      AdventureCard(
        title: 'Tareas asignadas',
        description: 'Responde en awajún las tareas de tu docente.',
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

typedef _CommunicationLesson = ({
  String topic,
  String title,
  String goal,
  ({String text, String translation, String source})? reading,
  String instruction,
  String review,
  bool writes,
});

// Minedu, Programa Curricular de Educación Primaria, ciclo III.
// Oralidad: p. 89. Lectura: p. 79. Escritura: p. 84.
const _communicationLessons = <int, List<_CommunicationLesson>>{
  1: [
    (
      topic: 'Comunicación oral',
      title: 'Escuchamos y conversamos sobre una experiencia',
      goal: 'Contar una experiencia, recuperar un dato de lo que escuchas y responder sobre el mismo tema.',
      reading: null,
      instruction: 'En parejas, cuenten en awajún algo que hicieron con su familia. Quien escucha dice qué hizo su compañero y le pregunta con quién o dónde lo hizo. Luego cambien de turno.',
      review: '¿Mi pregunta se relacionó con lo que escuché? ¿Respondí de forma que mi compañero me entendiera?',
      writes: false,
    ),
    (
      topic: 'Lectura',
      title: 'Leemos para saber qué come cada persona',
      goal: 'Encontrar información explícita en un diálogo breve y reconocer de qué trata.',
      reading: (
        text: 'Kashikmasa umari yujai.\nPapain wakenujai.',
        translation: 'Por la mañana como umarí.\nQuiero papaya.',
        source: 'Ujaniktin 1, p. 49',
      ),
      instruction: 'Lee las dos intervenciones en awajún. Explica qué come una persona por la mañana y qué quiere la otra. Señala la línea que te ayudó y di de qué están hablando.',
      review: '¿Distinguí lo que una persona come de lo que la otra quiere? ¿Pude mostrar dónde lo dice el texto?',
      writes: false,
    ),
    (
      topic: 'Escritura',
      title: 'Escribimos un aviso para el aula',
      goal: 'Escribir un texto breve pensando en quién lo leerá y para qué lo necesita.',
      reading: null,
      instruction: 'Mañana el aula hará un dibujo en grupo. Escribe un aviso breve en awajún para que tus compañeros sepan qué material deben traer. Léelo con alguien y ajusta lo que no quede claro.',
      review: '¿Mis compañeros entienden qué deben traer y cuándo? Revisa el punto final si escribiste una oración.',
      writes: true,
    ),
  ],
  2: [
    (
      topic: 'Comunicación oral',
      title: 'Explicamos cómo se realiza una actividad',
      goal: 'Ordenar acciones al hablar y responder preguntas relacionadas con la explicación.',
      reading: null,
      instruction: 'Elige una actividad que conozcas, como sembrar o preparar un alimento. Explica en awajún qué haces al inicio, qué haces después y cómo terminas. Quien escucha vuelve a contar los pasos y pregunta por uno que necesite aclarar.',
      review: '¿Mi compañero pudo seguir el orden? ¿Aclaré lo que me preguntó sin cambiar de tema?',
      writes: false,
    ),
    (
      topic: 'Lectura',
      title: 'Leemos un texto informativo y explicamos su idea principal',
      goal: 'Relacionar datos del texto y explicar con tus palabras de qué trata.',
      reading: (
        text: 'Nantu kutsatinig kaimitun, sampin, paun nuwigtu tikich yujag aidaunashkam juu ainawai.\n\nYujagken dukap juukajag patajijai ajamdaiyas yuu ainawai dakunkut batsamsatatus.',
        translation: 'En la época seca recogen caimitos, guabillas, zapotes y otros frutos.\n\nRecogen muchos frutos, los comparten y los comen con sus familias para vivir con alegría.',
        source: 'Tsayag 2, p. 15',
      ),
      instruction: 'El texto describe la recolección de frutos entre familias shawi. Léelo en awajún. Cuenta qué hacen con los frutos después de recogerlos y explica qué idea aporta ese detalle al texto.',
      review: '¿Expliqué con mis palabras la idea principal? ¿Señalé una parte del texto que apoya mi explicación?',
      writes: false,
    ),
    (
      topic: 'Escritura',
      title: 'Escribimos y revisamos instrucciones',
      goal: 'Organizar un texto en pasos para un destinatario y revisarlo después de escribir.',
      reading: null,
      instruction: 'Escribe en awajún instrucciones para que otro grupo pueda realizar una actividad que tú conoces, como sembrar una planta. Ordena al menos tres pasos. Pide a alguien que los lea y cambia el paso que le resulte confuso.',
      review: '¿Cada paso indica qué hacer? ¿Los pasos siguen un orden? Revisa las mayúsculas al inicio y el punto final.',
      writes: true,
    ),
  ],
};

IconData _topicIcon(String topic) => switch (topic) {
  'Comunicación oral' => Icons.record_voice_over_outlined,
  'Lectura' => Icons.menu_book_outlined,
  _ => Icons.edit_outlined,
};

class _CommunicationCatalog extends StatelessWidget {
  const _CommunicationCatalog();

  @override
  Widget build(BuildContext context) => AdventureScaffold(
    title: 'Temas y clases',
    children: [
      for (final entry in _communicationLessons.entries) ...[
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
                  minTileHeight: 72,
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFE2F0DF),
                    foregroundColor: const Color(0xFF27634C),
                    child: Icon(_topicIcon(lesson.topic)),
                  ),
                  title: Text(
                    lesson.title,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(lesson.topic),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push<void>(
                    MilaRoute(
                      builder: (_) =>
                          _CommunicationClass(grade: entry.key, index: index),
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

class _CommunicationClass extends StatelessWidget {
  const _CommunicationClass({required this.grade, required this.index});

  final int grade;
  final int index;

  @override
  Widget build(BuildContext context) {
    final lessons = _communicationLessons[grade]!;
    final lesson = lessons[index];
    final nextIndex = index + 1;
    final hasNext = nextIndex < lessons.length;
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
                    '$grade.º de primaria · ${lesson.topic}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  MilaScene(
                    state: MilaState.explaining,
                    portraitHeight: 124,
                    portraitBreakpoint: 490,
                    child: Text(
                      lesson.goal,
                      style: body.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (lesson.reading case final reading?) ...[
                    const SizedBox(height: 18),
                    _LessonSection(
                      icon: Icons.menu_book_outlined,
                      title: 'Lee en awajún',
                      color: const Color(0xFFEAF3E7),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            reading.text,
                            style: body.copyWith(
                              fontSize: 23,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            reading.translation,
                            semanticsLabel:
                                'Traducción al castellano. ${reading.translation}',
                            style: body.copyWith(
                              fontSize: 16,
                              color: const Color(0xFF415449),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            reading.source,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  _LessonSection(
                    icon: _topicIcon(lesson.topic),
                    title: 'Ponlo en práctica',
                    color: const Color(0xFFFFF6E4),
                    child: Text(lesson.instruction, style: body),
                  ),
                  if (lesson.writes) ...[
                    const SizedBox(height: 14),
                    const TextField(
                      minLines: 3,
                      maxLines: 6,
                      decoration: InputDecoration(
                        labelText: 'Borrador en awajún',
                        helperText:
                            'Copia tu borrador antes de salir de esta clase.',
                        helperMaxLines: 2,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  _LessonSection(
                    icon: Icons.check_circle_outline,
                    title: 'Revisa tu trabajo',
                    color: const Color(0xFFE9F1F7),
                    child: Text(lesson.review, style: body),
                  ),
                  const SizedBox(height: 18),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      style: adventureButtonStyle.copyWith(
                        minimumSize: const WidgetStatePropertyAll(Size(0, 52)),
                      ),
                      icon: Icon(
                        hasNext
                            ? Icons.arrow_forward_rounded
                            : Icons.menu_book_outlined,
                      ),
                      onPressed: () {
                        if (hasNext) {
                          Navigator.of(context).pushReplacement<void, void>(
                            MilaRoute(
                              builder: (_) => _CommunicationClass(
                                grade: grade,
                                index: nextIndex,
                              ),
                            ),
                          );
                        } else {
                          Navigator.of(context).pop();
                        }
                      },
                      label: Text(
                        hasNext ? 'Siguiente clase' : 'Volver a las clases',
                      ),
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

class _LessonSection extends StatelessWidget {
  const _LessonSection({
    required this.icon,
    required this.title,
    required this.color,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, color: adventureWood),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: adventureWood),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}
