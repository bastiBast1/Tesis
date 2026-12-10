import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show ByteData, FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mila/core/widgets/adventure_widgets.dart';
import 'package:mila/data/local/app_database.dart';
import 'package:mila/features/animations/mila_character.dart';
import 'package:mila/features/games/dialogue_catalog.dart';
import 'package:mila/features/games/forest/forest_mission.dart';
import 'package:mila/features/games/forest/forest_mission_screen.dart';
import 'package:mila/features/games/forest/forest_run.dart';
import 'package:mila/features/games/forest/forest_scene.dart';

void main() {
  testWidgets('Las escenas nuevas cargan sus consignas y zonas táctiles', (
    tester,
  ) async {
    const targets = [
      [
        (Offset(.21, .79), 'namak'),
        (Offset(.51, .62), 'kaya'),
        (Offset(.67, .83), 'kagkaju'),
      ],
      [
        (Offset(.32, .40), 'jega'),
        (Offset(.17, .80), 'chagkin'),
        (Offset(.80, .57), 'jampag'),
      ],
      [
        (Offset(.24, .82), 'mama'),
        (Offset(.51, .46), 'paampa'),
        (Offset(.87, .51), 'shaa'),
      ],
    ];
    await tester.runAsync(() async {
      for (final (index, mission) in forestMissions.skip(1).indexed) {
        final asset = await rootBundle.load('$mj01Assets/${mission.sceneFile}');
        expect(asset.lengthInBytes, greaterThan(0));
        final zones = await ForestHotspots.load(rootBundle, mission: mission);
        final dialogues = await DialogueCatalog.loadForest(
          rootBundle,
          file: mission.dialogueFile,
        );
        const viewport = Size(1672, 941);
        final run = ForestRun(mission)..advance();
        for (final (point, word) in targets[index]) {
          expect(dialogues.find(run.dialogueId)?.textEs, 'Selecciona $word');
          run.answer(
            zones.hitTest(
              Offset(point.dx * viewport.width, point.dy * viewport.height),
              viewport,
            ),
          );
          expect(run.phase, ForestPhase.success);
          run.advance();
        }
        expect(run.isComplete, isTrue);
      }
    });
  });
  test(
    'Cada desafío exige su objetivo y ofrece pistas sin penalizar',
    () async {
      final run = ForestRun(exploringForest);
      expect(run.answer(ForestObject.tree), isFalse);
      run.advance();
      run.advance();
      expect(run.step, 0);
      run.answer(ForestObject.canoe);
      expect(run.dialogueId, run.challenge.error);
      run.answer(null);
      expect(run.dialogueId, run.challenge.hint);
      expect(run.highlighted, ForestObject.tree);
      expect(run.completed, 0);
      expect(run.attempts, 2);
      run.answer(ForestObject.tree);
      expect(run.completed, 1);
      expect(run.answer(ForestObject.canoe), isFalse);
      run.advance();
      run.hint();
      expect(run.dialogueId, run.challenge.hint);
      run.answer(ForestObject.canoe);
      run.advance();
      expect(run.challenge.target, ForestObject.flower);
      expect(run.attempts, 4);
      run.answer(ForestObject.canoe);
      expect(run.dialogueId, run.challenge.error);
      expect(run.isComplete, isFalse);
      run.answer(ForestObject.flower);
      expect(run.isComplete, isTrue);
      expect(run.dialogueId, run.challenge.success);
      run.advance();
      expect(run.phase, ForestPhase.finished);
      final catalog = await DialogueCatalog.loadForest(rootBundle);
      expect(
        catalog.find(run.dialogueId)!.animationState,
        MilaState.celebrating,
      );
    },
  );

  test('Migra SQLite v1 y separa el progreso por perfil y versión', () async {
    final directory = await Directory.systemTemp.createTemp('mila_mission_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/mila.sqlite');
    final database = AppDatabase(
      NativeDatabase(
        file,
        setup: (raw) {
          raw.execute('''
        CREATE TABLE profiles (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL
        );
        CREATE TABLE active_profiles (
          slot INTEGER NOT NULL PRIMARY KEY CHECK (slot = 1),
          profile_id INTEGER NOT NULL REFERENCES profiles(id)
        );
        INSERT INTO profiles (id, name) VALUES (7, 'Ana'), (8, 'Luis');
        INSERT INTO active_profiles VALUES (1, 7);
        PRAGMA user_version = 1;
      ''');
        },
      ),
    );
    const checkpoint = MissionProgressData(
      profileId: 7,
      missionId: 'MJ01-M01',
      contentVersion: 1,
      challengesCompleted: 2,
      attempts: 5,
    );
    try {
      expect((await database.watchActiveProfile().first)?.name, 'Ana');
      await database.saveMissionProgress(checkpoint);
    } finally {
      await database.close();
    }
    final reopened = AppDatabase(NativeDatabase(file));
    addTearDown(reopened.close);
    Future<MissionProgressData?> read(int profile, [int version = 1]) =>
        reopened.readMissionProgress(
          profileId: profile,
          missionId: checkpoint.missionId,
          contentVersion: version,
        );
    expect(await read(7), checkpoint);
    expect(await read(8), isNull);
    expect(await read(7, 2), isNull);
    expect((await reopened.watchProfiles().first).map((p) => p.name), [
      'Ana',
      'Luis',
    ]);
    final restored = ForestRun(
      exploringForest,
      completed: (await read(7))!.challengesCompleted,
      attempts: checkpoint.attempts,
    );
    expect(restored.challenge.target, ForestObject.flower);
    expect(restored.attempts, 5);
  });

  testWidgets(
    'Toca el arte a dos tamaños, completa la misión y conserva el avance al repetir',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final database = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      addTearDown(database.close);
      final capturePath = Platform.environment['MILA_CAPTURE_PATH'];
      final captureKey = GlobalKey();
      await tester.runAsync(() async {
        await DialogueCatalog.loadForest(rootBundle);
        await ForestHotspots.load(rootBundle);
        if (capturePath != null) {
          final font = File('C:/Windows/Fonts/segoeui.ttf');
          final loader = FontLoader('MilaCapture')
            ..addFont(font.readAsBytes().then(ByteData.sublistView));
          await loader.load();
          final icons = FontLoader('MaterialIcons')
            ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
          await icons.load();
        }
      });
      final profileId = (await tester.runAsync(
        () => database.createProfile('Ana'),
      ))!;
      var returned = false;
      Future<void> openMission() => tester.pumpWidget(
        RepaintBoundary(
          key: captureKey,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: capturePath == null
                ? null
                : ThemeData(fontFamily: 'MilaCapture'),
            home: ForestMissionScreen(
              database: database,
              profileId: profileId,
              onReturnToMap: () => returned = true,
            ),
          ),
        ),
      );
      await openMission();
      await tester.pumpAndSettle();

      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      final artwork = find.byKey(const ValueKey('mj01-artwork'));
      Future<void> tapArt(double x, double y) async {
        final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
        scroll.position.jumpTo(scroll.position.minScrollExtent);
        await tester.pumpAndSettle();
        final bounds = tester.getRect(artwork);
        final painted = ForestHotspots.fittedRect(bounds.size)
            .shift(bounds.topLeft);
        await tester.tapAt(
          Offset(
            painted.left + painted.width * x,
            painted.top + painted.height * y,
          ),
        );
        await tester.pumpAndSettle();
      }

      MilaState state() =>
          tester.widget<MilaScene>(find.byType(MilaScene)).state;
      expect(state(), MilaState.greeting);
      expect(find.text('0/3'), findsOneWidget);
      expect(find.text('Escuchar en awajún'), findsNothing);
      await tap(find.text('¡Vamos!'));
      expect(state(), MilaState.explaining);
      expect(find.text('Selecciona numi'), findsOneWidget);
      expect(find.text('Continuar'), findsNothing);
      await tapArt(.76, .63);
      expect(find.textContaining('¡Casi!'), findsOneWidget);
      await tap(find.text('Pista'));
      expect(state(), MilaState.helping);
      await tapArt(.21, .45);
      expect(find.text('1/3'), findsOneWidget);
      expect(find.text('¡Muy bien! ¡Encontraste el árbol!'), findsOneWidget);
      expect(state(), MilaState.celebrating);
      await tap(find.text('Continuar'));
      expect(find.text('Selecciona kanu'), findsOneWidget);
      await tapArt(.76, .63);
      expect(find.text('2/3'), findsOneWidget);
      expect(find.text('¡Excelente! ¡La encontraste!'), findsOneWidget);
      await tap(find.text('Continuar'));
      await tapArt(.82, .28);
      expect(find.text('Continuar'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await openMission();
      await tester.pumpAndSettle();
      expect(find.text('2/3'), findsOneWidget);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(390, 750));
      await tester.pumpAndSettle();
      await tapArt(.18, .73);
      expect(find.text('3/3'), findsOneWidget);
      expect(
        find.text('¡Lo conseguiste! Has completado los desafíos.'),
        findsOneWidget,
      );
      await tap(find.text('Continuar'));
      expect(state(), MilaState.celebrating);
      expect(find.text('3 de 3 desafíos superados'), findsOneWidget);
      await tap(find.text('Volver al mapa'));
      expect(returned, isTrue);
      Future<MissionProgressData?> saved() => database.readMissionProgress(
        profileId: profileId,
        missionId: exploringForest.id,
        contentVersion: 1,
      );
      final completed = await saved();
      expect(completed!.challengesCompleted, 3);
      expect(completed.attempts, 5);
      expect(completed.completedAt, isNotNull);
      await tester.binding.setSurfaceSize(const Size(1120, 760));
      await tester.pumpAndSettle();
      await tap(find.text('Volver a jugar'));
      await tap(find.text('¡Vamos!'));
      await tapArt(.21, .11);
      await tap(find.text('Continuar'));
      await tapArt(.76, .63);
      await tap(find.text('Continuar'));
      expect(find.text('Selecciona yagkúg'), findsOneWidget);
      if (capturePath != null) {
        final context = tester.element(artwork);
        await tester.runAsync(() async {
          await rootBundle.loadString('assets/mila/animaciones/manifest.json');
          for (final asset in [
            forestSceneAsset,
            milaPortraitAsset,
            for (var index = 0; index < 9; index++)
              'assets/mila/animaciones/hablar/0$index.png',
            '$mj01Assets/ui/boton_redondo_sin_icono.png',
            '$mj01Assets/ui/banner_mision_sin_texto.png',
            '$mj01Assets/ui/contador_sin_texto.png',
          ]) {
            await precacheImage(AssetImage(asset), context);
          }
        });
        await tester.ensureVisible(
          find.text('Misión 1 - Explorando nuestro entorno'),
        );
        await tester.pumpAndSettle();
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 180));
        await tester.pump(const Duration(milliseconds: 180));
        final boundary =
            captureKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1);
          final bytes = (await image.toByteData(
            format: ui.ImageByteFormat.png,
          ))!;
          await File(capturePath).writeAsBytes(bytes.buffer.asUint8List());
          image.dispose();
        });
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        await tester.pump();
      }
      await tapArt(.18, .73);
      expect(
        find.text('¡Lo conseguiste! Has completado los desafíos.'),
        findsOneWidget,
      );
      expect(await saved(), completed);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  test(
    'Traduce los clics al rect centrado de la imagen sin aceptar márgenes',
    () async {
      final map = await ForestHotspots.load(rootBundle);
      for (final viewport in [const Size(1000, 400), const Size(390, 740)]) {
        final rect = ForestHotspots.fittedRect(viewport);
        Offset point(double x, double y) =>
            Offset(rect.left + x * rect.width, rect.top + y * rect.height);
        expect(map.hitTest(point(.21, .45), viewport), ForestObject.tree);
        expect(map.hitTest(point(.21, .11), viewport), ForestObject.tree);
        expect(map.hitTest(point(.76, .63), viewport), ForestObject.canoe);
        expect(map.hitTest(point(.18, .73), viewport), ForestObject.flower);
        expect(map.hitTest(point(.82, .28), viewport), isNull);
        expect(map.hitTest(const Offset(1, 1), viewport), isNull);
      }
    },
  );
}
