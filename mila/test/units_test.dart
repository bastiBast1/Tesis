import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mila/data/local/app_database.dart';
import 'package:mila/features/student/units/units_catalog.dart';
import 'package:mila/features/student/units/units_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'El catálogo conserva ocho escenas y sus estados curriculares',
    () async {
      final units = await LearningUnit.load();
      expect(units.map((unit) => unit.id), [
        'U01',
        'U02',
        'U03',
        'U04',
        'U05',
        'U06',
        'U07',
        'U08',
      ]);
      for (final unit in units) {
        expect(unit.lessons, hasLength(4));
        await rootBundle.load(unit.image);
        for (final lesson in unit.lessons) {
          if (lesson.scene != null) {
            await rootBundle.load(unit.sceneAsset(lesson.scene));
          }
          for (final activity in lesson.activities) {
            for (final id in [activity.prompt, ...activity.choices]) {
              expect(lesson.terms, contains(id));
              expect(unit.awajun(id), isNotEmpty);
              expect(unit.awajun(id), isNot(unit.terms[id]!.spanish));
            }
            if (activity.scene != null) {
              await rootBundle.load(unit.sceneAsset(activity.scene));
            }
          }
        }
      }
      expect(units.where((unit) => unit.hasLessons).map((unit) => unit.id), [
        'U01',
        'U02',
        'U03',
        'U04',
        'U05',
        'U06',
        'U07',
        'U08',
      ]);
      expect(units[3].terms['hamaca']!.canPreview, isFalse);
      expect(
        units.first.terms['Estoy bien']!.status,
        'frase_previa_por_validar',
      );
      final school = units[1].lessons.singleWhere(
        (lesson) => lesson.title == 'Mi escuela',
      );
      final schoolTurn = school.activities.first;
      expect(units[1].awajun(schoolTurn.prompt), 'Yamai unuimagtatji.');
      expect(units[1].awajun(schoolTurn.answer), 'Ayú jintínkagtinu.');
    },
  );

  testWidgets('La práctica se adapta y restaura el avance por perfil', (
    tester,
  ) async {
    const captureDir = String.fromEnvironment('MILA_UNITS_CAPTURE');
    final frame = GlobalKey();
    if (captureDir.isNotEmpty) {
      await tester.runAsync(() async {
        final font = FontLoader('MilaCapture')
          ..addFont(
            File('C:/Windows/Fonts/segoeui.ttf')
                .readAsBytes()
                .then(ByteData.sublistView),
          );
        await font.load();
        await (FontLoader(
          'MaterialIcons',
        )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
      });
    }

    Future<void> capture(String name, Finder anchor) async {
      if (captureDir.isEmpty) return;
      await tester.ensureVisible(anchor);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)),
      );
      await tester.pump();
      await tester.runAsync(() async {
        final boundary =
            frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        await File('$captureDir/$name.png')
            .writeAsBytes(bytes.buffer.asUint8List());
        image.dispose();
      });
    }

    final database = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(database.close);
    final profile = (await tester.runAsync(
      () => database.createProfile('Ana'),
    ))!;
    final other = (await tester.runAsync(
      () => database.createProfile('Luis'),
    ))!;
    final oldProgress = MissionProgressData(
      profileId: profile,
      missionId: 'APRENDER-U01-L2',
      contentVersion: 1,
      challengesCompleted: 2,
      attempts: 2,
      completedAt: DateTime(2025),
    );
    await tester.runAsync(() => database.saveMissionProgress(oldProgress));

    await tester.binding.setSurfaceSize(const Size(390, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      RepaintBoundary(
        key: frame,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            fontFamily: captureDir.isEmpty ? null : 'MilaCapture',
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: true,
              textScaler: const TextScaler.linear(1.2),
            ),
            child: child!,
          ),
          home: UnitsScreen(
            database: database,
            profileId: profile,
            profileName: 'Ana',
          ),
        ),
      ),
    );

    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 45; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        if (finder.evaluate().isNotEmpty) return;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 15)),
        );
      }
      expect(finder, findsOneWidget);
    }

    Future<void> tap(Finder finder) async {
      await waitFor(finder);
      await tester.ensureVisible(finder);
      await tester.pump();
      await tester.tap(finder);
      await tester.pump(const Duration(milliseconds: 400));
    }

    Future<void> explore(String button) async {
      final start = find.widgetWithText(FilledButton, button);
      await waitFor(start);
      expect(tester.widget<FilledButton>(start).onPressed, isNull);
      final cards = find.widgetWithText(TextButton, 'Marcar como explorada');
      while (cards.evaluate().isNotEmpty) {
        await tap(cards.first);
      }
      await tap(start);
    }

    await tap(find.text('Nos conocemos'));
    await tap(find.widgetWithText(ListTile, '¿Cómo estás?'));
    await waitFor(find.text('Amina daagmish yaita?'));
    expect(find.text('¿Cómo estás?'), findsWidgets);
    expect(find.text('Amina daagmish yaita?'), findsOneWidget);
    await explore('Practicar');
    expect(find.text('Wajuk pujame?'), findsOneWidget);
    expect(find.text('Estoy bien'), findsNothing);
    await tap(find.text('Ayuda en español'));
    expect(find.text('Maak pujajai — Estoy bien'), findsOneWidget);
    await tap(find.text('Ocultar español'));
    await tap(find.text('Seé'));
    expect(find.text('Continuar'), findsNothing);
    await tap(find.text('Maak pujajai'));
    await waitFor(find.text('Continuar'));

    final saved = await tester.runAsync(
      () => database.readMissionProgress(
        profileId: profile,
        missionId: 'APRENDER-U01-L2',
        contentVersion: 3,
      ),
    );
    final untouched = await tester.runAsync(
      () => database.readMissionProgress(
        profileId: other,
        missionId: 'APRENDER-U01-L2',
        contentVersion: 3,
      ),
    );
    expect(saved?.challengesCompleted, 1);
    expect(untouched, isNull);

    await tester.binding.setSurfaceSize(const Size(1280, 800));
    await tester.pump();
    await tap(find.byType(BackButton).last);
    await tap(find.widgetWithText(ListTile, '¿Cómo estás?'));
    await explore('Retomar práctica');
    expect(find.text('Amina daagmish yaita?'), findsOneWidget);
    expect(find.text('Wajuk pujame?'), findsOneWidget);
    expect(find.text('¿Cómo te llamas?'), findsNothing);
    await tap(find.text('Mina daájuk Ana'));
    await tap(find.text('Continuar'));
    await tap(find.text('Tsawaágjai'));
    await tap(find.text('Continuar'));
    await tap(find.text('Tsawaájumek'));
    await tap(find.text('Tsawaágjai'));
    await tap(find.text('Wajuk pujame?'));
    await tap(find.text('Continuar'));
    expect(
      find.text('Terminaste la práctica de esta lección.'),
      findsOneWidget,
    );
    await tap(find.text('Volver a practicar'));
    expect(find.text('0 de 4 actividades'), findsOneWidget);
    final completed = await tester.runAsync(
      () => database.readMissionProgress(
        profileId: profile,
        missionId: 'APRENDER-U01-L2',
        contentVersion: 3,
      ),
    );
    expect(completed?.challengesCompleted, 4);
    expect(completed?.completedAt, isNotNull);
    expect(
      await tester.runAsync(
        () => database.readMissionProgress(
          profileId: profile,
          missionId: 'APRENDER-U01-L2',
          contentVersion: 1,
        ),
      ),
      oldProgress,
    );

    tester
        .state<NavigatorState>(find.byType(Navigator))
        .popUntil((route) => route.isFirst);
    await tester.pumpAndSettle();
    await tap(find.text('Mi familia y comunidad'));
    await tap(find.widgetWithText(ListTile, 'Mi escuela'));
    await waitFor(find.text('Ayamtai'));
    expect(find.text('Ayamtai'), findsOneWidget);
    expect(find.text('Papíjam'), findsOneWidget);
    await capture(
      'mi-escuela-aprender',
      find.byKey(const ValueKey('aprender-escuela')),
    );
    await explore('Practicar');
    expect(find.text('Yamai unuimagtatji.'), findsOneWidget);
    expect(find.text('Ahora vamos a aprender.'), findsNothing);
    await capture('mi-escuela-practicar', find.text('Yamai unuimagtatji.'));
    await tap(find.text('Ajum wainiami.'));
    expect(find.text('Continuar'), findsNothing);
    await tap(find.text('Ayú jintínkagtinu.'));
    await tap(find.text('Continuar'));
    expect(find.text('Jintinkajtinú tsawájumek.'), findsOneWidget);
    await tap(find.text('Tsawájujmek.'));
    await tap(find.text('Continuar'));
    expect(find.text('Ayamtai'), findsOneWidget);
    await capture(
      'mi-escuela-escena',
      find.byKey(const ValueKey('referente-escuela')),
    );
    await tap(find.byKey(const ValueKey('referente-escuela')));
    await waitFor(find.text('Continuar'));
    expect(tester.takeException(), isNull);
  });
}
