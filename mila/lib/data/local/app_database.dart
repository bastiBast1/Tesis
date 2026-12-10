import 'package:drift/drift.dart';

part 'app_database.g.dart';

class Profiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 30)();
}

class ActiveProfiles extends Table {
  IntColumn get slot => integer()();
  IntColumn get profileId => integer().references(Profiles, #id)();

  @override
  Set<Column> get primaryKey => {slot};

  @override
  List<String> get customConstraints => ['CHECK (slot = 1)'];
}

class MissionProgress extends Table {
  IntColumn get profileId => integer().references(Profiles, #id)();
  TextColumn get missionId => text()();
  IntColumn get contentVersion => integer()();
  IntColumn get challengesCompleted => integer()();
  IntColumn get attempts => integer()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {profileId, missionId, contentVersion};
}

enum TaskSubject {
  math('Matemática'),
  communication('Comunicación');

  const TaskSubject(this.label);
  final String label;
}

class MathTasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get grade => integer()();
  TextColumn get subject => text().withDefault(const Constant('math'))();
  TextColumn get title => text().withLength(min: 1, max: 80)();
  TextColumn get exercise => text().withLength(min: 1, max: 1500)();
  IntColumn get assignedProfileId =>
      integer().nullable().references(Profiles, #id)();

  @override
  List<String> get customConstraints => ['CHECK (grade IN (1, 2))'];
}

class MathAnswers extends Table {
  IntColumn get taskId => integer().references(MathTasks, #id)();
  IntColumn get profileId => integer().references(Profiles, #id)();
  TextColumn get response => text().withLength(min: 1, max: 1500)();

  @override
  Set<Column> get primaryKey => {taskId, profileId};
}

@DriftDatabase(
  tables: [Profiles, ActiveProfiles, MissionProgress, MathTasks, MathAnswers],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(missionProgress);
      if (from < 3) {
        await migrator.createTable(mathTasks);
        await migrator.createTable(mathAnswers);
      } else if (from < 4) {
        await migrator.addColumn(mathTasks, mathTasks.subject);
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Stream<List<Profile>> watchProfiles() =>
      (select(profiles)..orderBy([(row) => OrderingTerm.asc(row.id)])).watch();

  Stream<Profile?> watchActiveProfile() {
    final query = select(profiles).join([
      innerJoin(
        activeProfiles,
        activeProfiles.profileId.equalsExp(profiles.id),
      ),
    ]);
    return query.watchSingleOrNull().map((row) => row?.readTable(profiles));
  }

  Future<int> createProfile(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > 30) {
      throw ArgumentError('El nombre debe tener entre 1 y 30 caracteres.');
    }
    return into(profiles).insert(ProfilesCompanion.insert(name: trimmed));
  }

  Future<void> selectProfile(int profileId) async {
    await into(activeProfiles).insertOnConflictUpdate(
      ActiveProfilesCompanion.insert(
        slot: const Value(1),
        profileId: profileId,
      ),
    );
  }

  Future<MissionProgressData?> readMissionProgress({
    required int profileId,
    required String missionId,
    required int contentVersion,
  }) =>
      (select(missionProgress)..where(
            (row) =>
                row.profileId.equals(profileId) &
                row.missionId.equals(missionId) &
                row.contentVersion.equals(contentVersion),
          ))
          .getSingleOrNull();

  Future<void> saveMissionProgress(MissionProgressData progress) =>
      into(missionProgress).insertOnConflictUpdate(progress);

  Stream<List<MathTask>> watchPublishedMathTasks() => (select(
    mathTasks,
  )..orderBy([(row) => OrderingTerm.desc(row.id)])).watch();

  Stream<List<({MathTask task, String? answer})>> watchStudentMathTasks(
    int profileId, {
    TaskSubject subject = TaskSubject.math,
  }) {
    final query =
        select(mathTasks).join([
            leftOuterJoin(
              mathAnswers,
              mathAnswers.taskId.equalsExp(mathTasks.id) &
                  mathAnswers.profileId.equals(profileId),
            ),
          ])
          ..where(
            mathTasks.subject.equals(subject.name) &
                (mathTasks.assignedProfileId.isNull() |
                    mathTasks.assignedProfileId.equals(profileId)),
          )
          ..orderBy([OrderingTerm.desc(mathTasks.id)]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          (
            task: row.readTable(mathTasks),
            answer: row.readTableOrNull(mathAnswers)?.response,
          ),
      ],
    );
  }

  Future<int> publishMathTask(
    String title,
    String exercise, {
    required int grade,
    int? profileId,
    TaskSubject subject = TaskSubject.math,
  }) => into(mathTasks).insert(
    MathTasksCompanion.insert(
      grade: grade,
      subject: Value(subject.name),
      title: title.trim(),
      exercise: exercise.trim(),
      assignedProfileId: Value(profileId),
    ),
  );

  Stream<List<({String student, String response})>> watchMathAnswers(
    int taskId,
  ) {
    final query =
        select(mathAnswers).join([
            innerJoin(profiles, profiles.id.equalsExp(mathAnswers.profileId)),
          ])
          ..where(mathAnswers.taskId.equals(taskId))
          ..orderBy([
            OrderingTerm.asc(profiles.name),
            OrderingTerm.asc(profiles.id),
          ]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          (
            student: row.readTable(profiles).name,
            response: row.readTable(mathAnswers).response,
          ),
      ],
    );
  }

  Future<void> submitMathAnswer(
    int taskId,
    int profileId,
    String response,
  ) async {
    await transaction(() async {
      final task = await (select(
        mathTasks,
      )..where((row) => row.id.equals(taskId))).getSingleOrNull();
      if (task == null ||
          (task.assignedProfileId != null &&
              task.assignedProfileId != profileId)) {
        throw StateError('Esta tarea no está asignada al perfil.');
      }
      await into(mathAnswers).insert(
        MathAnswersCompanion.insert(
          taskId: taskId,
          profileId: profileId,
          response: response.trim(),
        ),
      );
    });
  }
}
