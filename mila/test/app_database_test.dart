import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mila/data/local/app_database.dart';

void main() {
  test(
    'Conserva las entregas existentes al agregar el área de Comunicación',
    () async {
      final database = AppDatabase(
        NativeDatabase.memory(
          setup: (sqlite) {
            sqlite.execute('''
        CREATE TABLE math_tasks (
          id INTEGER NOT NULL PRIMARY KEY, grade INTEGER NOT NULL,
          title TEXT NOT NULL, exercise TEXT NOT NULL, assigned_profile_id INTEGER
        );
        CREATE TABLE math_answers (
          task_id INTEGER NOT NULL, profile_id INTEGER NOT NULL,
          response TEXT NOT NULL, PRIMARY KEY (task_id, profile_id)
        );
        INSERT INTO math_tasks VALUES (1, 1, 'Sumas', 'Resuelve la suma.', NULL);
        INSERT INTO math_answers VALUES (1, 7, '13');
        PRAGMA user_version = 3;
      ''');
          },
        ),
      );
      addTearDown(database.close);

      final math = await database.watchStudentMathTasks(7).first;
      expect(math.single.task.subject, TaskSubject.math.name);
      expect(math.single.answer, '13');
      expect(
        await database
            .watchStudentMathTasks(7, subject: TaskSubject.communication)
            .first,
        isEmpty,
      );
    },
  );

  test(
    'Conserva perfiles y el último perfil elegido al reabrir SQLite',
    () async {
      final directory = await Directory.systemTemp.createTemp('mila_test_');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/test.sqlite');
      final database = AppDatabase(NativeDatabase(file));
      try {
        expect(() => database.createProfile('   '), throwsArgumentError);
        final firstId = await database.createProfile('  Ana  ');
        final secondId = await database.createProfile('Luis');

        await database.selectProfile(firstId);
        await database.selectProfile(secondId);
        expect((await database.watchActiveProfile().first)?.id, secondId);
        await expectLater(
          database.selectProfile(secondId + 1),
          throwsException,
        );
        final taskId = await database.publishMathTask(
          'Comparar cosechas',
          'Escribe la operación.',
          grade: 2,
          profileId: firstId,
        );
        await expectLater(
          database.submitMathAnswer(taskId, secondId, '7'),
          throwsStateError,
        );
        await database.submitMathAnswer(taskId, firstId, '24 − 17 = 7');
      } finally {
        await database.close();
      }

      final reopened = AppDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final profiles = await reopened.watchProfiles().first;
      expect(profiles.map((profile) => profile.name), ['Ana', 'Luis']);
      expect((await reopened.watchActiveProfile().first)?.name, 'Luis');
      final tasks = await reopened
          .watchStudentMathTasks(profiles.first.id)
          .first;
      expect(tasks.single.task.grade, 2);
      expect(tasks.single.answer, '24 − 17 = 7');
      expect(
        await reopened.watchStudentMathTasks(profiles.last.id).first,
        isEmpty,
      );
      final answers = await reopened
          .watchMathAnswers(tasks.single.task.id)
          .first;
      expect(answers.single.student, 'Ana');
    },
  );
}
