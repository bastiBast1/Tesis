import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart'
    show CachingAssetBundle, FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mila/data/local/app_database.dart';
import 'package:mila/features/games/conversations/conversation_catalog.dart';
import 'package:mila/features/games/conversations/conversation_progress.dart';
import 'package:mila/features/student/adventure_screens.dart';

class _ReorderedChoices extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final source = await rootBundle.loadString(key, cache: cache);
    if (!key.endsWith('/dialogos/mj02_m02.json')) return source;
    final data = jsonDecode(source) as Map<String, dynamic>;
    for (final step in data['steps'] as List) {
      final challenge = step['challenge'] as Map;
      challenge['choices'] = (challenge['choices'] as List).reversed.toList();
    }
    return jsonEncode(data);
  }
}

void main() {
  testWidgets('MJ02 reanuda, desbloquea tres misiones y permite repetir', (
    tester,
  ) async {
    final database = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(database.close);
    final bundle = _ReorderedChoices();
    final missions = (await tester.runAsync(
      () => ConversationMission.load(bundle),
    ))!;
    final profileId = (await tester.runAsync(
      () => database.createProfile('Ana'),
    ))!;
    final secondId = (await tester.runAsync(
      () => database.createProfile('Luis'),
    ))!;
    final capture = GlobalKey();
    const capturePath = String.fromEnvironment('MJ02_CAPTURE');
    if (capturePath.isNotEmpty) {
      await tester.runAsync(() async {
        final font = FontLoader('MilaCapture')
          ..addFont(
            File('C:/Windows/Fonts/segoeui.ttf')
                .readAsBytes()
                .then(ByteData.sublistView),
          );
        final icons = FontLoader('MaterialIcons')
          ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
        await font.load();
        await icons.load();
      });
    }
    await tester.binding.setSurfaceSize(const Size(390, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      RepaintBoundary(
        key: capture,
        child: DefaultAssetBundle(
          bundle: bundle,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              fontFamily: capturePath.isEmpty ? null : 'MilaCapture',
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF28604C),
              ),
            ),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: AdventureMenuScreen(
              profile: Profile(id: profileId, name: 'Ana'),
              database: database,
            ),
          ),
        ),
      ),
    );

    Future<void> waitFor(Finder finder) async {
      for (var index = 0; index < 30; index++) {
        await tester.pump(const Duration(milliseconds: 50));
        if (finder.evaluate().isNotEmpty) return;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 15)),
        );
      }
      expect(finder, findsWidgets);
    }

    Future<void> tap(Finder finder) async {
      await waitFor(finder);
      await tester.ensureVisible(finder);
      await tester.pump();
      await tester.tap(finder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    Finder button(String label) => find.widgetWithText(FilledButton, label);
    Finder choice(ConversationStep step, String id) =>
        find.byKey(ValueKey((step.id, id)));

    await tap(find.textContaining('Módulo 1'));
    await tap(find.text('Conversaciones con Mila'));
    await waitFor(button('Empezar'));
    expect(button('Bloqueada'), findsNWidgets(2));

    for (final mission in missions) {
      await tap(button('Empezar'));
      await waitFor(find.text('Mila dice'));
      expect(find.text('0/3'), findsOneWidget);
      for (final (index, step) in mission.steps.indexed) {
        await waitFor(find.text(step.expression));
        expect(find.text(step.translation), findsOneWidget);
        await tap(button('Practicar'));
        await waitFor(find.text(step.challenge.prompt));
        expect(find.byType(OutlinedButton), findsNWidgets(3));
        expect(button('Continuar'), findsNothing);
        expect(find.text('$index/3'), findsOneWidget);

        if (mission.index == 1 && index == 0) {
          final wrong = step.challenge.choices.firstWhere(
            (candidate) => candidate.id != step.challenge.correct,
          );
          await tap(choice(step, wrong.id));
          expect(find.text(step.challenge.retry), findsNothing);
          await tap(button('Enviar respuesta'));
          await waitFor(find.text(step.challenge.retry));
          expect(find.text('0/3'), findsOneWidget);
          expect(find.text(step.challenge.hint!), findsNothing);
          await tap(choice(step, wrong.id));
          await tap(button('Enviar respuesta'));
          await waitFor(find.text(step.challenge.hint!));
          await tester.pump(const Duration(seconds: 4));
          expect(find.text(step.challenge.hint!), findsNothing);
          await tap(find.widgetWithText(TextButton, 'Pista'));
          expect(find.text(step.challenge.hint!), findsOneWidget);
          await tap(find.byTooltip('Volver'));
          await tap(button('Continuar'));
          await waitFor(find.text(step.challenge.prompt));
          expect(find.text(step.challenge.retry), findsOneWidget);
          expect(find.text(step.challenge.hint!), findsNothing);
          await tester.binding.setSurfaceSize(const Size(1280, 720));
          await tester.pump();
          if (capturePath.isNotEmpty) {
            await tester.runAsync(() async {
              await Future<void>.delayed(const Duration(milliseconds: 350));
            });
            await tester.pump();
            await tester.runAsync(() async {
              final boundary =
                  capture.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary;
              final image = await boundary.toImage();
              final png = (await image.toByteData(
                format: ui.ImageByteFormat.png,
              ))!;
              await File(capturePath).writeAsBytes(png.buffer.asUint8List());
              image.dispose();
            });
          }
        }

        await tap(choice(step, step.challenge.correct));
        await tap(button('Enviar respuesta'));
        await waitFor(find.text(step.challenge.success));
        expect(find.text('${index + 1}/3'), findsOneWidget);
        if (mission.index == 1 && index == 1) {
          await tap(find.byTooltip('Volver'));
          await tap(button('Continuar'));
          await waitFor(find.text(step.challenge.success));
          expect(find.text('2/3'), findsOneWidget);
        }
        await tap(button('Continuar'));
      }
      await waitFor(find.text('¡Misión completada!'));
      if (mission.index == 1) {
        Finder phrase(ConversationStep step) =>
            find.widgetWithText(OutlinedButton, step.expression);
        await tap(phrase(mission.steps.last));
        await tap(find.text('Quitar la última frase'));
        for (final step in mission.steps) {
          await tap(phrase(step));
        }
        expect(find.text('¡Así fue la conversación!'), findsOneWidget);
      }
      await tap(button('Volver a Conversaciones con Mila'));
      await waitFor(button('Repetir'));
    }

    final first = missions.first;
    final progress = ConversationProgress(database, profileId);
    final original = await tester.runAsync(
      () => database.readMissionProgress(
        profileId: profileId,
        missionId: first.id,
        contentVersion: 1,
      ),
    );
    expect(original!.challengesCompleted, 3);
    expect(original.attempts, 5);
    expect(original.completedAt, isNotNull);
    await waitFor(button('Repetir'));
    await tap(button('Repetir').first);
    await waitFor(find.text(first.steps.first.translation));
    await tap(find.text('Ocultar traducción'));
    expect(find.text(first.steps.first.translation), findsNothing);
    await tap(find.text('Mostrar traducción'));
    expect(find.text(first.steps.first.translation), findsOneWidget);
    await tap(button('Practicar'));
    await waitFor(find.text(first.steps.first.challenge.prompt));
    await tap(find.byTooltip('Volver'));
    await waitFor(button('Repetir'));
    await tap(button('Repetir').first);
    await waitFor(find.text(first.steps.first.challenge.prompt));
    expect(find.text('0/3'), findsOneWidget);
    expect(await tester.runAsync(() => progress.completed(first)), isTrue);
    final unchanged = await tester.runAsync(
      () => database.readMissionProgress(
        profileId: profileId,
        missionId: first.id,
        contentVersion: 1,
      ),
    );
    expect(unchanged, original);
    final other = ConversationProgress(database, secondId);
    expect(await tester.runAsync(() => other.completed(first)), isFalse);
    expect(
      await tester.runAsync(() => other.restore(first, replay: false)),
      conversationStart,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
