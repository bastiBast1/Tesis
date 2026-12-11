import 'package:material_ui/material_ui.dart';

import '../../app/mila_route.dart';
import '../../core/widgets/adventure_widgets.dart';
import '../../data/local/app_database.dart';

const _demoPin = String.fromEnvironment(
  'MILA_TEACHER_PIN',
  defaultValue: '2468',
);

const _examples = {
  1: (
    title: 'Yucas en la chacra',
    exercise: 'Hay 8 yucas y recogemos 5 más. ¿Cuántas hay ahora? Escribe el resultado.',
  ),
  2: (
    title: 'Comparamos la cosecha',
    exercise: 'Una familia recogió 24 yucas y otra recogió 17. ¿Cuántas más recogió la primera? Escribe la operación y explica cómo lo sabes.',
  ),
};

const _communicationExamples = {
  1: (
    title: 'Un aviso para mis compañeros',
    exercise: 'Escribe en awajún un aviso para contarle al aula qué material debe traer para el dibujo de mañana. Pide a alguien que lo lea y revisa si el aviso se entiende.',
  ),
  2: (
    title: 'Instrucciones para otro grupo',
    exercise: 'Escribe en awajún al menos tres pasos para que otro grupo pueda realizar una actividad que tú conoces. Revisa si los pasos están en orden y si se entiende qué hacer en cada uno.',
  ),
};

class TeacherMathAccessScreen extends StatefulWidget {
  const TeacherMathAccessScreen({super.key, required this.database});

  final AppDatabase database;

  @override
  State<TeacherMathAccessScreen> createState() =>
      _TeacherMathAccessScreenState();
}

class _TeacherMathAccessScreenState extends State<TeacherMathAccessScreen> {
  final _pin = TextEditingController();
  bool _authorized = false;
  bool _incorrect = false;

  void _enter() {
    setState(() {
      _authorized = _demoPin.isNotEmpty && _pin.text == _demoPin;
      _incorrect = !_authorized;
    });
    if (_authorized) _pin.clear();
  }

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_authorized) return _TeacherTasks(database: widget.database);
    return AdventureScaffold(
      title: 'Acceso docente',
      children: [
        AdventurePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _pin,
                obscureText: true,
                keyboardType: TextInputType.number,
                onSubmitted: (_) => _enter(),
                decoration: InputDecoration(
                  labelText: 'PIN docente',
                  errorText: _incorrect ? 'El PIN es incorrecto.' : null,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _enter, child: const Text('Entrar')),
            ],
          ),
        ),
      ],
    );
  }
}

class _TeacherTasks extends StatelessWidget {
  const _TeacherTasks({required this.database});

  final AppDatabase database;

  @override
  Widget build(BuildContext context) => AdventureScaffold(
    title: 'Tareas del docente',
    children: [
      FilledButton(
        onPressed: () => Navigator.of(context).push<void>(
          MilaRoute(builder: (_) => _PublishTask(database: database)),
        ),
        child: const Text('Nueva tarea'),
      ),
      const SizedBox(height: 16),
      StreamBuilder(
        stream: database.watchPublishedMathTasks(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Text('No se pudieron cargar las tareas.');
          }
          final tasks = snapshot.data;
          if (tasks == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (tasks.isEmpty) {
            return const AdventurePanel(
              child: Text('Aún no hay tareas publicadas.'),
            );
          }
          return AdventurePanel(
            child: Column(
              children: [
                for (final task in tasks)
                  ListTile(
                    title: Text(task.title),
                    subtitle: Text(
                      '${TaskSubject.values.byName(task.subject).label} · ${task.grade}.º de primaria',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MilaRoute(
                        builder: (_) =>
                            _TaskDeliveries(database: database, task: task),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    ],
  );
}

class _PublishTask extends StatefulWidget {
  const _PublishTask({required this.database});

  final AppDatabase database;

  @override
  State<_PublishTask> createState() => _PublishTaskState();
}

class _PublishTaskState extends State<_PublishTask> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _exercise = TextEditingController();
  late final _profiles = widget.database.watchProfiles();
  int _grade = 1;
  TaskSubject _subject = TaskSubject.math;
  int _recipient = 0;
  bool _busy = false;
  String? _error;

  Future<void> _publish() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.database.publishMathTask(
        _title.text,
        _exercise.text,
        grade: _grade,
        subject: _subject,
        profileId: _recipient == 0 ? null : _recipient,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'No se pudo publicar la tarea.';
        });
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _exercise.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AdventureScaffold(
    title: 'Nueva tarea',
    children: [
      AdventurePanel(
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<TaskSubject>(
                initialValue: _subject,
                decoration: const InputDecoration(labelText: 'Área'),
                items: [
                  for (final subject in TaskSubject.values)
                    DropdownMenuItem(
                      value: subject,
                      child: Text(subject.label),
                    ),
                ],
                onChanged: _busy
                    ? null
                    : (value) => setState(() => _subject = value!),
              ),
              DropdownButtonFormField<int>(
                initialValue: _grade,
                decoration: const InputDecoration(labelText: 'Grado'),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('1.º de primaria')),
                  DropdownMenuItem(value: 2, child: Text('2.º de primaria')),
                ],
                onChanged: _busy
                    ? null
                    : (value) => setState(() => _grade = value!),
              ),
              TextButton(
                onPressed: _busy
                    ? null
                    : () {
                        final examples = _subject == TaskSubject.math
                            ? _examples
                            : _communicationExamples;
                        final example = examples[_grade]!;
                        _title.text = example.title;
                        _exercise.text = example.exercise;
                      },
                child: Text(
                  _subject == TaskSubject.math
                      ? 'Usar ejemplo de cantidad'
                      : 'Usar ejemplo en awajún',
                ),
              ),
              TextFormField(
                controller: _title,
                enabled: !_busy,
                maxLength: 80,
                decoration: const InputDecoration(labelText: 'Título'),
                validator: (value) => _required(value, 'Escribe un título.'),
              ),
              TextFormField(
                controller: _exercise,
                enabled: !_busy,
                minLines: 3,
                maxLines: 6,
                maxLength: 1500,
                decoration: const InputDecoration(
                  labelText: 'Consigna',
                  helperText: 'Puedes escribirla en awajún.',
                ),
                validator: (value) => _required(value, 'Escribe una consigna.'),
              ),
              StreamBuilder(
                stream: _profiles,
                builder: (context, snapshot) => DropdownButtonFormField<int>(
                  initialValue: _recipient,
                  decoration: const InputDecoration(labelText: 'Asignar a'),
                  items: [
                    const DropdownMenuItem(
                      value: 0,
                      child: Text('Todos los alumnos'),
                    ),
                    for (final profile in snapshot.data ?? const <Profile>[])
                      DropdownMenuItem(
                        value: profile.id,
                        child: Text(profile.name),
                      ),
                  ],
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _recipient = value!),
                ),
              ),
              const SizedBox(height: 16),
              if (_error case final error?) Text(error),
              FilledButton(
                onPressed: _busy ? null : _publish,
                child: const Text('Publicar tarea'),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _TaskDeliveries extends StatelessWidget {
  const _TaskDeliveries({required this.database, required this.task});

  final AppDatabase database;
  final MathTask task;

  @override
  Widget build(BuildContext context) => AdventureScaffold(
    title: task.title,
    children: [
      AdventurePanel(child: Text(task.exercise)),
      const SizedBox(height: 16),
      StreamBuilder(
        stream: database.watchMathAnswers(task.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Text('No se pudieron cargar las entregas.');
          }
          final answers = snapshot.data;
          if (answers == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (answers.isEmpty) {
            return const AdventurePanel(child: Text('Aún no hay entregas.'));
          }
          return AdventurePanel(
            child: Column(
              children: [
                for (final answer in answers)
                  ListTile(
                    title: Text(answer.student),
                    subtitle: Text(answer.response),
                  ),
              ],
            ),
          );
        },
      ),
    ],
  );
}

class StudentMathTasksScreen extends StatelessWidget {
  const StudentMathTasksScreen({
    super.key,
    required this.database,
    required this.profileId,
    this.subject = TaskSubject.math,
  });

  final AppDatabase database;
  final int profileId;
  final TaskSubject subject;

  @override
  Widget build(BuildContext context) => AdventureScaffold(
    title: 'Tareas de ${subject.label}',
    children: [
      StreamBuilder(
        stream: database.watchStudentMathTasks(profileId, subject: subject),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Text('No se pudieron cargar tus tareas.');
          }
          final tasks = snapshot.data;
          if (tasks == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (tasks.isEmpty) {
            return const AdventurePanel(
              child: Text(
                'Todavía no tienes tareas asignadas. Aquí aparecerán los ejercicios que tu docente publique para ti.',
              ),
            );
          }
          return AdventurePanel(
            child: Column(
              children: [
                for (final item in [
                  ...tasks.where((item) => item.answer == null),
                  ...tasks.where((item) => item.answer != null),
                ])
                  ListTile(
                    title: Text(item.task.title),
                    subtitle: Text(
                      item.answer == null ? 'Pendiente' : 'Entregada',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MilaRoute(
                        builder: (_) => _AnswerTask(
                          database: database,
                          profileId: profileId,
                          task: item.task,
                          answer: item.answer,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    ],
  );
}

class _AnswerTask extends StatefulWidget {
  const _AnswerTask({
    required this.database,
    required this.profileId,
    required this.task,
    required this.answer,
  });

  final AppDatabase database;
  final int profileId;
  final MathTask task;
  final String? answer;

  @override
  State<_AnswerTask> createState() => _AnswerTaskState();
}

class _AnswerTaskState extends State<_AnswerTask> {
  final _form = GlobalKey<FormState>();
  final _response = TextEditingController();
  late String? _submitted = widget.answer;
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final response = _response.text.trim();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.database.submitMathAnswer(
        widget.task.id,
        widget.profileId,
        response,
      );
      if (mounted) {
        setState(() {
          _submitted = response;
          _busy = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'No se pudo guardar la respuesta.';
        });
      }
    }
  }

  @override
  void dispose() {
    _response.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AdventureScaffold(
    title: widget.task.title,
    children: [
      AdventurePanel(
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.task.exercise),
              const SizedBox(height: 16),
              if (_submitted case final answer?) ...[
                const Text('Tarea entregada'),
                const SizedBox(height: 8),
                Text(answer),
              ] else ...[
                TextFormField(
                  controller: _response,
                  enabled: !_busy,
                  minLines: 3,
                  maxLines: 6,
                  maxLength: 1500,
                  decoration: const InputDecoration(labelText: 'Tu respuesta'),
                  validator: (value) =>
                      _required(value, 'Escribe tu respuesta.'),
                ),
                const SizedBox(height: 16),
                if (_error case final error?) Text(error),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: const Text('Entregar respuesta'),
                ),
              ],
            ],
          ),
        ),
      ),
    ],
  );
}

String? _required(String? value, String message) =>
    value == null || value.trim().isEmpty ? message : null;
