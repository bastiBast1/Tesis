import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' show PointerDeviceKind;

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/services.dart'
    show CachingAssetBundle, LogicalKeyboardKey, rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mila/data/local/app_database.dart';
import 'package:mila/features/adventures/adventure_motion.dart';
import 'package:mila/main.dart';
import 'package:mila/features/adventures/adventure_widgets.dart';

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
        find.widgetWithText(FilledButton, 'Elegir mi perfil'),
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
    final choose = find.widgetWithText(FilledButton, 'Elegir mi perfil');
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
              find.widgetWithText(FilledButton, 'Elegir mi perfil'),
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

    await tester.runAsync(() => database.select(database.profiles).get());

    await tester.pumpWidget(MilaApp(database: database));
    expect(find.text('¡Bienvenido a la aventura!'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == milaPortraitAsset,
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Elegir mi perfil'));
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

    const modules = {
      'Módulo 1: Aprender awajún': [
        'El bosque habla',
        'Conversaciones con Mila',
        'El relato perdido',
      ],
      'Módulo 2: Enseñar en awajún': [
        'Matemática Mágica',
        'Guardianes del bosque',
        'Detectives del relato',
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
        await tester.pumpAndSettle();
        expect(find.text(game), findsOneWidget);
        expect(
          find.text('Próximamente podrás jugar esta aventura.'),
          findsOneWidget,
        );
        await tester.tap(find.text('Volver al módulo'));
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
    expect(
      find.text('Próximamente podrás jugar esta aventura.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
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
