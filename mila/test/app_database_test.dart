import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mila/data/local/app_database.dart';

void main() {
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
      } finally {
        await database.close();
      }

      final reopened = AppDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final profiles = await reopened.watchProfiles().first;
      expect(profiles.map((profile) => profile.name), ['Ana', 'Luis']);
      expect((await reopened.watchActiveProfile().first)?.name, 'Luis');
    },
  );
}
