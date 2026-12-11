import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' show PointerDeviceKind;

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/services.dart'
    show CachingAssetBundle, LogicalKeyboardKey, rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mila/app/mila_route.dart';
import 'package:mila/data/local/app_database.dart';
import 'package:mila/features/animations/adventure_motion.dart';
import 'package:mila/features/games/conversations/conversation_screen.dart';
import 'package:mila/features/games/dialogue_catalog.dart';
import 'package:mila/features/games/forest/forest_scene.dart';
import 'package:mila/features/games/story/story_character_motion.dart';
import 'package:mila/app/mila_app.dart';
import 'package:mila/core/widgets/adventure_widgets.dart';

class _PendingManifest extends CachingAssetBundle {
  final _pending = Completer<ByteData>();
  bool requested = false;

  @override
  Future<ByteData> load(String key) {
    if (key != 'assets/mila/animaciones/manifest.json') {
      return rootBundle.load(key);
    }
    requested = true;
    return _pending.future;
  }
}

void main() {
  testWidgets(
    'La intro reproduce PNG al final y habilita el inicio a los 5 s',
    (tester) async {
      const base = 'assets/mila/animaciones';
      const manifest = '$base/manifest.json';
      const greeting = '$base/saludar';
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);

      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      final context = tester.element(find.byType(Scaffold));
      await tester.runAsync(() async {
        await rootBundle.loadString(manifest);
        for (var i = 0; i < 9; i++) {
          await precacheImage(AssetImage('$greeting/0$i.png'), context);
        }
      });

      bool portraitVisible() =>
          tester.widget<MilaScene>(find.byType(MilaScene)).portraitVisible;
      Finder frame(int i) => find.byWidgetPredicate(
        (widget) =>
            widget is Image && widget.image == AssetImage('$greeting/0$i.png'),
      );
      FilledButton profileButton() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Soy estudiante'),
      );

      await tester.pumpWidget(MilaApp(database: database));
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
      expect(portraitVisible(), isFalse);
      expect(frame(8), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1499));
      expect(find.byType(ForestAmbience), findsNothing);
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.byType(ForestAmbience), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1499));
      expect(portraitVisible(), isFalse);
      await tester.pump(const Duration(milliseconds: 1));
      expect(portraitVisible(), isTrue);
      expect(frame(0), findsOneWidget);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 180));
      expect(frame(1), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1819));
      expect(profileButton().onPressed, isNull);
      await tester.pump(const Duration(milliseconds: 1));
      expect(frame(8), findsOneWidget);
      expect(profileButton().onPressed, isNotNull);
      expect(find.text('Omitir introducción'), findsNothing);
    },
  );

  testWidgets('La intro termina aunque el manifiesto siga pendiente', (
    tester,
  ) async {
    final database = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(database.close);
    await tester.runAsync(() => database.select(database.profiles).get());
    final bundle = _PendingManifest();
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: bundle,
        child: MilaApp(database: database),
      ),
    );
    expect(bundle.requested, isTrue);
    await tester.pump(const Duration(seconds: 5));
    final choose = find.widgetWithText(FilledButton, 'Soy estudiante');
    expect(tester.widget<FilledButton>(choose).onPressed, isNotNull);
    await tester.tap(choose);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Crear perfil'), findsOneWidget);
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.widget<FilledButton>(choose).onPressed, isNotNull);
    expect(find.text('Omitir introducción'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('La intro admite teclado y toque para continuar', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    for (final useKeyboard in [true, false]) {
      await tester.pumpWidget(MilaApp(database: database));
      await tester.pump();
      final skip = find.text('Omitir introducción');
      expect(skip, findsOneWidget);
      if (useKeyboard) {
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      } else {
        await tester.tap(skip);
      }
      await tester.pump();
      expect(skip, findsNothing);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Soy estudiante'),
            )
            .onPressed,
        isNotNull,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('El ambiente se pausa con otra ruta o la app inactiva', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    final binding = tester.binding;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    addTearDown(() {
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    });
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        home: const Scaffold(body: SizedBox.expand(child: ForestAmbience())),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(binding.transientCallbackCount, greaterThan(0));

    navigator.currentState!.push<void>(
      MilaRoute(builder: (_) => const Scaffold(body: Text('Siguiente'))),
    );
    await tester.pumpAndSettle();
    expect(binding.transientCallbackCount, 0);

    navigator.currentState!.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(binding.transientCallbackCount, greaterThan(0));

    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(binding.transientCallbackCount, 0);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'El control responde al puntero y respeta el movimiento reducido',
    (tester) async {
      var activations = 0;
      Widget app({required bool reduced}) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Scaffold(
            body: Center(
              child: ControlMotion(
                child: FilledButton(
                  onPressed: () => activations++,
                  child: const Text('Comenzar'),
                ),
              ),
            ),
          ),
        ),
      );
      double scale() =>
          tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;
      await tester.pumpWidget(app(reduced: false));
      final center = tester.getCenter(find.text('Comenzar'));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(center);
      await tester.pump(const Duration(milliseconds: 150));
      expect(scale(), greaterThan(1));

      await mouse.down(center);
      await tester.pump(const Duration(milliseconds: 150));
      expect(scale(), lessThan(1));
      await mouse.up();
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(scale(), 1);
      expect(activations, 1);

      await tester.pumpWidget(app(reduced: true));
      await mouse.moveTo(center);
      await mouse.down(center);
      await tester.pump();
      expect(scale(), 1);
      await mouse.up();
      await mouse.removePointer();
      expect(activations, 2);
    },
  );

  testWidgets('Permite crear y elegir un perfil desde la bienvenida', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final database = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );

    await tester.runAsync(() async {
      await database.select(database.profiles).get();
      await DialogueCatalog.loadForest(rootBundle);
      await ForestHotspots.load(rootBundle);
    });

    await tester.pumpWidget(MilaApp(database: database));
    expect(find.text('¡Bienvenido!'), findsOneWidget);
    expect(find.text('Explora, juega y aprende con Mila'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == milaPortraitAsset,
      ),
      findsOneWidget,
    );
    Future<void> tapLabel(String label) async {
      final target = find.text(label);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tapLabel('Soy docente');
    await tester.enterText(find.byType(TextField), '0000');
    await tapLabel('Entrar');
    expect(find.text('El PIN es incorrecto.'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField),
      const String.fromEnvironment('MILA_TEACHER_PIN', defaultValue: '2468'),
    );
    await tapLabel('Entrar');
    await tapLabel('Nueva tarea');
    await tapLabel('Usar ejemplo de cantidad');
    await tapLabel('Publicar tarea');
    expect(find.text('Yucas en la chacra'), findsOneWidget);
    await tapLabel('Nueva tarea');
    await tapLabel('Matemática');
    final communicationArea = find.text('Comunicación').last;
    await tester.tap(communicationArea);
    await tester.pumpAndSettle();
    await tapLabel('Usar ejemplo en awajún');
    await tapLabel('Publicar tarea');
    expect(find.text('Un aviso para mis compañeros'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Soy estudiante'));
    await tester.pumpAndSettle();
    expect(find.text('Crea un perfil para empezar.'), findsOneWidget);

    await tester.tap(find.text('Crear perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Escribe tu nombre o apodo.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '  Ana  ');
    await tester.tap(find.text('Guardar perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ana'));
    await tester.pumpAndSettle();
    expect(find.textContaining('¡Hola, Ana!'), findsOneWidget);
    expect(find.text('Mapa de Aventuras'), findsOneWidget);
    await tapLabel('Mis tareas de Matemática');
    expect(find.text('Yucas en la chacra'), findsOneWidget);
    expect(find.text('Pendiente'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    const modules = {
      'Módulo 1: Aprender awajún': [
        'El bosque habla',
        'Conversaciones con Mila',
        'El relato perdido',
      ],
      'Módulo 2: Enseñar en awajún': [
        'Matemática',
        'Guardianes del bosque',
        'Comunicación',
      ],
    };
    for (final module in modules.entries) {
      await tester.ensureVisible(find.text(module.key));
      await tester.tap(find.text(module.key));
      await tester.pumpAndSettle();
      for (final other in modules.values.where(
        (games) => games != module.value,
      )) {
        for (final game in other) {
          expect(find.text(game), findsNothing);
        }
      }
      for (final game in module.value) {
        await tester.ensureVisible(find.text(game));
        await tester.tap(find.text(game));
        if (game == 'Conversaciones con Mila') {
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          expect(find.byType(ConversationMenuScreen), findsOneWidget);
          await tester.pageBack();
          await tester.pumpAndSettle();
          continue;
        }
        await tester.pumpAndSettle();
        if (game == 'Comunicación') {
          await tapLabel('Temas y clases');
          await tapLabel('Escuchamos y conversamos sobre una experiencia');
          expect(find.textContaining('Quien escucha'), findsOneWidget);
          await tapLabel('Siguiente clase');
          expect(find.text('Ujaniktin 1, p. 49'), findsOneWidget);
          expect(
            find.textContaining('Por la mañana como umarí.'),
            findsOneWidget,
          );
          await tapLabel('Siguiente clase');
          await tester.enterText(find.byType(TextField), 'Borrador de prueba');
          expect(find.text('Borrador de prueba'), findsOneWidget);
          await tapLabel('Volver a las clases');
          await tapLabel(
            'Leemos un texto informativo y explicamos su idea principal',
          );
          expect(find.text('Tsayag 2, p. 15'), findsOneWidget);
          expect(find.textContaining('En la época seca'), findsOneWidget);
          await tapLabel('Siguiente clase');
          await tapLabel('Volver a las clases');
          await tester.pageBack();
          await tester.pumpAndSettle();
          await tapLabel('Tareas asignadas');
          expect(find.text('Yucas en la chacra'), findsNothing);
          await tapLabel('Un aviso para mis compañeros');
          await tester.enterText(
            find.byType(TextFormField),
            'Respuesta de prueba',
          );
          await tapLabel('Entregar respuesta');
          expect(find.text('Tarea entregada'), findsOneWidget);
          for (var index = 0; index < 3; index++) {
            await tester.pageBack();
            await tester.pumpAndSettle();
          }
          continue;
        }
        if (game == 'Matemática') {
          await tapLabel('Temas y clases');
          expect(find.text('Formamos decenas'), findsOneWidget);
          await tapLabel('Contamos y comparamos');
          expect(find.text('Mila'), findsOneWidget);
          await tapLabel('Canasta B');
          expect(find.textContaining('Inténtalo otra vez.'), findsOneWidget);
          await tapLabel('Canasta A');
          expect(
            find.text('¡Muy bien! Elegiste la respuesta correcta.'),
            findsOneWidget,
          );
          expect(find.text('1.º de primaria · Clase 1 de 5'), findsOneWidget);
          expect(find.text('Juntamos y quitamos'), findsOneWidget);
          await tapLabel('Siguiente clase');
          expect(find.text('1.º de primaria · Clase 2 de 5'), findsOneWidget);
          expect(find.text('Encontramos lo que se repite'), findsOneWidget);
          await tester.pageBack();
          await tester.pumpAndSettle();
          await tapLabel('Registramos y comparamos datos');
          await tapLabel('Ver cómo se resuelve');
          await tapLabel('Siguiente paso');
          await tapLabel('Siguiente paso');
          expect(find.textContaining('9 + 6 + 4 = 19'), findsOneWidget);
          await tapLabel('Volver a las clases');
          await tapLabel('Juntamos y quitamos');
          await tapLabel('Ver cómo se resuelve');
          await tapLabel('Siguiente paso');
          await tapLabel('Siguiente paso');
          expect(find.textContaining('7 + 4 = 11'), findsOneWidget);
          await tester.pageBack();
          await tester.pumpAndSettle();
          await tester.pageBack();
          await tester.pumpAndSettle();
          await tapLabel('Tareas asignadas');
          await tapLabel('Yucas en la chacra');
          await tester.enterText(find.byType(TextFormField), ' 13 ');
          await tapLabel('Entregar respuesta');
          expect(find.text('Tarea entregada'), findsOneWidget);
          expect(find.text('13'), findsOneWidget);
          await tester.pageBack();
          await tester.pumpAndSettle();
          expect(find.text('Entregada'), findsOneWidget);
          await tester.pageBack();
          await tester.pumpAndSettle();
          await tester.pageBack();
          await tester.pumpAndSettle();
          continue;
        }
        if (game == 'El relato perdido') {
          expect(find.text('Jempe yakakaujai'), findsOneWidget);
          await tester.tap(find.text('Auju nantujai'));
          await tester.pumpAndSettle();
          expect(find.text('Auju nantujai'), findsOneWidget);
          final art = find.byKey(const ValueKey('mj03-scene-art'));
          final panel = find.byKey(const ValueKey('mj03-dialogue-panel'));
          expect(tester.getSize(art), const Size(800, 600));
          expect(tester.getRect(panel).bottom, greaterThan(560));
          final firstLine = find.widgetWithText(FilledButton, 'Continuar');
          await tester.tap(firstLine);
          await tester.pumpAndSettle();
          final camera = find.ancestor(
            of: art,
            matching: find.byType(AnimatedScale),
          );
          expect(tester.widget<AnimatedScale>(camera).scale, 1);
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures();
          await tester.pumpAndSettle();
          expect(tester.widget<AnimatedScale>(camera).scale, greaterThan(1));
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
          await tester.pumpAndSettle();
          final speakingPortraits = <String>{};
          var sawBird = false;
          for (final answer in [
            ...List.filled(3, 'Continuar'),
            'Yuwí',
            'Siguiente escena',
            ...List.filled(4, 'Continuar'),
            'Jéga',
            'Siguiente escena',
            ...List.filled(5, 'Continuar'),
            'Nantu',
            'Siguiente escena',
            ...List.filled(3, 'Continuar'),
            'Etsa',
            'Siguiente escena',
            ...List.filled(3, 'Continuar'),
            'Auju',
            'Nantu',
            'Continuar',
            'Auju',
            'Continuar',
          ]) {
            final button = find.widgetWithText(FilledButton, answer);
            await tester.ensureVisible(button);
            await tester.pumpAndSettle();
            await tester.tap(button);
            await tester.pumpAndSettle();
            if (answer == 'Yuwí') {
              expect(
                find.descendant(of: button, matching: find.byIcon(Icons.check)),
                findsOneWidget,
              );
            }
            for (final portrait in tester.widgetList<StorySpeakingPortrait>(
              find.byType(StorySpeakingPortrait),
            )) {
              speakingPortraits.add(portrait.speaker);
            }
            sawBird |= find.byType(StoryBirdFlight).evaluate().isNotEmpty;
          }
          expect(speakingPortraits, {'Auju', 'Nantu'});
          expect(sawBird, isTrue);
          expect(find.text('¡Completaste el relato!'), findsOneWidget);
          await tester.pageBack();
          await tester.pumpAndSettle();
          await tester.tap(find.text('Jempe yakakaujai'));
          await tester.pumpAndSettle();
          expect(
            find.text('Etsa nawanjin jukitatus sumainau.'),
            findsOneWidget,
          );
          final jempeMotions = <JempeMotion>{};
          var sawEtsaPortrait = false;
          for (final answer in [
            ...List.filled(3, 'Continuar'),
            'Jempe',
            'Seguir el relato',
            ...List.filled(5, 'Continuar'),
            'Kaya',
            'Seguir el relato',
            ...List.filled(4, 'Continuar'),
            'El recipiente pequeño',
            'El recipiente grande',
            'Seguir el relato',
            ...List.filled(4, 'Continuar'),
            'Aja',
            'Seguir el relato',
            ...List.filled(6, 'Continuar'),
            'Jempe',
            'Continuar',
            'Kaya',
            'Continuar',
            'Etsa',
            'Continuar',
          ]) {
            final button = find.widgetWithText(FilledButton, answer);
            await tester.ensureVisible(button);
            await tester.pumpAndSettle();
            await tester.tap(button);
            await tester.pumpAndSettle();
            jempeMotions.addAll(
              tester
                  .widgetList<JempeSceneMotion>(find.byType(JempeSceneMotion))
                  .map((motion) => motion.motion),
            );
            sawEtsaPortrait |= tester
                .widgetList<StorySpeakingPortrait>(
                  find.byType(StorySpeakingPortrait),
                )
                .any((portrait) => portrait.speaker == 'Etsa');
          }
          expect(jempeMotions, JempeMotion.values.toSet());
          expect(sawEtsaPortrait, isTrue);
          expect(find.text('¡Completaste el relato!'), findsOneWidget);
          await tester.pageBack();
          await tester.pumpAndSettle();
          await tester.pageBack();
          await tester.pumpAndSettle();
          continue;
        }
        if (game == 'El bosque habla') {
          expect(find.text('Orilla del río'), findsOneWidget);
          expect(find.text('Patio de la casa'), findsOneWidget);
          expect(find.text('Chacra'), findsOneWidget);
          final firstMission = find.text('Explorando nuestro entorno');
          await tester.ensureVisible(firstMission);
          await tester.tap(firstMission);
          await tester.pumpAndSettle();
          expect(
            find.text('Misión 1 - Explorando nuestro entorno'),
            findsOneWidget,
          );
          expect(find.text('¡Vamos!'), findsOneWidget);
          expect(find.text('Escuchar en awajún'), findsNothing);
          await tester.pageBack();
          await tester.pumpAndSettle();
          await tester.pageBack();
          await tester.pumpAndSettle();
          continue;
        }
        expect(find.text(game), findsOneWidget);
        expect(
          find.text('Próximamente podrás jugar esta aventura.'),
          findsOneWidget,
        );
        final back = find.text('Volver al módulo');
        await tester.ensureVisible(back);
        await tester.pumpAndSettle();
        await tester.tap(back);
        await tester.pumpAndSettle();
      }
      await tester.pageBack();
      await tester.pumpAndSettle();
    }

    await tester.ensureVisible(find.text('Cuaderno de Aventuras'));
    await tester.tap(find.text('Cuaderno de Aventuras'));
    await tester.pumpAndSettle();
    expect(find.text('Cuaderno de Ana'), findsOneWidget);
    expect(find.text('Todavía no hay aventuras registradas.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('¡Hola, Ana!'), findsOneWidget);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(390, 600));
    await tester.pumpAndSettle();
    final firstModule = find.text(modules.keys.first);
    await tester.ensureVisible(firstModule);
    await tester.tap(firstModule);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('El relato perdido'), 150);
    await tester.pumpAndSettle();
    await tester.tap(find.text('El relato perdido'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Auju nantujai'));
    await tester.tap(find.text('Auju nantujai'));
    await tester.pumpAndSettle();
    expect(find.text('Auju nantujai'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('mj03-scene-art'))),
      const Size(390, 600),
    );
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Ana'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await database.close();
  });
}
