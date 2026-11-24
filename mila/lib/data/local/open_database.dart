import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as path;

import 'app_database.dart';

AppDatabase openDatabase() {
  return AppDatabase(
    LazyDatabase(() async {
      final appData = Platform.environment['LOCALAPPDATA'];
      if (!Platform.isWindows || appData == null || appData.isEmpty) {
        throw UnsupportedError('No se encontró la carpeta local de Mila.');
      }
      final directory = await Directory(path.join(appData, 'Mila'))
          .create(recursive: true);
      return NativeDatabase.createInBackground(
        File(path.join(directory.path, 'mila.sqlite')),
      );
    }),
  );
}
