import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;

import 'app_database.dart';

AppDatabase openDatabase() {
  return AppDatabase(
    LazyDatabase(() async {
      final appData = switch (Platform.operatingSystem) {
        'windows' => Platform.environment['LOCALAPPDATA'],
        'android' => await const MethodChannel(
          'mila/local_storage',
        ).invokeMethod<String>('filesDirectory'),
        _ => null,
      };
      if (appData == null || appData.isEmpty) {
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
