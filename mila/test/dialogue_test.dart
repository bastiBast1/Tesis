import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mila/core/widgets/adventure_widgets.dart';
import 'package:mila/features/animations/mila_character.dart';
import 'package:mila/features/games/dialogue_audio.dart';
import 'package:mila/features/games/dialogue_catalog.dart';
import 'package:mila/features/games/mila_dialogue.dart';
import 'package:mila/features/games/mila_dialogue_panel.dart';

const _recording = 'assets/mila/audio/prueba.wav';

class _AudioBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key == _recording) return ByteData(1);
    if (key.startsWith('assets/mila/audio/')) throw StateError(key);
    return rootBundle.load(key);
  }
}

class _Player extends Fake implements AudioPlayer {
  final states = StreamController<PlayerState>.broadcast(sync: true);
  final events = StreamController<AudioEvent>.broadcast(sync: true);
  final sources = <Source>[];
  int stops = 0;
  bool disposed = false;

  @override
  Stream<PlayerState> get onPlayerStateChanged => states.stream;

  @override
  Stream<AudioEvent> get eventStream => events.stream;

  @override
  Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) async {
    sources.add(source);
  }

  @override
  Future<void> stop() async {
    stops++;
    states.add(PlayerState.stopped);
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    await states.close();
    await events.close();
  }
}

MilaDialogue _entry({
  DialogueValidation status = DialogueValidation.validado,
  String? audio = _recording,
}) => MilaDialogue(
  dialogueId: 'fixture-only',
  speakerId: 'mila',
  textEs: 'Texto de apoyo de la prueba',
  textAwajun: 'Marcador de prueba de texto principal',
  audioAwajunAsset: audio,
  validationStatus: status,
  dialogueRole: DialogueRole.instruccion,
  animationState: MilaState.idle,
);

Widget _app(
  MilaDialogue dialogue, {
  DialogueAudio Function()? createAudio,
}) => MaterialApp(
  home: DefaultAssetBundle(
    bundle: _AudioBundle(),
    child: MediaQuery(
      data: const MediaQueryData(size: Size(800, 600), disableAnimations: true),
      child: Scaffold(
        body: MilaDialoguePanel(dialogue: dialogue, createAudio: createAudio),
      ),
    ),
  ),
);

void main() {
  test('Recupera las 12 intervenciones provisionales por ID estable', () async {
    final catalog = await DialogueCatalog.loadForest(rootBundle);
    const suffixes = [
      'BIENVENIDA',
      'D01',
      'OK01',
      'ERROR01',
      'PISTA01',
      'D02',
      'OK02',
      'ERROR02',
      'D03',
      'ERROR03',
      'OK03',
      'FINAL',
    ];
    for (final suffix in suffixes) {
      final id = 'MJ01-M01-$suffix';
      final dialogue = catalog.find(id)!;
      expect(dialogue.dialogueId, id);
      expect(dialogue.missionId, 'MJ01-M01');
      expect(dialogue.primaryText, dialogue.textEs);
      expect(dialogue.textAwajun, isNull);
      expect(dialogue.audioAwajunAsset, isNull);
      expect(dialogue.validationStatus, DialogueValidation.pendiente);
    }
    expect(catalog.find('inexistente'), isNull);
  });

  testWidgets('Prioriza solo el texto validado y oculta audio ausente', (
    tester,
  ) async {
    final catalog = (await tester.runAsync(
      () => DialogueCatalog.loadForest(rootBundle),
    ))!;
    final provisional = catalog.find(forestWelcomeDialogueId)!;
    await tester.pumpWidget(_app(provisional));
    expect(find.text(provisional.textEs), findsOneWidget);
    expect(find.text('Contenido provisional'), findsOneWidget);
    expect(find.text('Escuchar en awajún'), findsNothing);

    final unreviewed = _entry(status: DialogueValidation.pendiente);
    await tester.pumpWidget(_app(unreviewed));
    expect(find.text(unreviewed.textEs), findsOneWidget);
    expect(find.text(unreviewed.textAwajun!), findsNothing);
    expect(find.text('Escuchar en awajún'), findsNothing);

    final reviewed = _entry(audio: 'assets/mila/audio/inexistente.wav');
    await tester.pumpWidget(_app(reviewed));
    await tester.pump();
    expect(find.text(reviewed.textAwajun!), findsOneWidget);
    expect(find.text(reviewed.textEs), findsOneWidget);
    expect(find.text('Contenido provisional'), findsNothing);
    expect(find.text('Escuchar en awajún'), findsNothing);
  });

  test('Una ruta inexistente no abre el reproductor', () async {
    var opened = false;
    final audio = DialogueAudio(
      createPlayer: () {
        opened = true;
        return _Player();
      },
    );
    await audio.play('assets/mila/audio/inexistente.wav', _AudioBundle());
    expect(audio.playback.value, DialoguePlayback.failed);
    expect(opened, isFalse);
    await audio.close();
  });

  testWidgets('Activa el gesto solo durante la voz y libera el reproductor', (
    tester,
  ) async {
    final player = _Player();
    final audio = DialogueAudio(createPlayer: () => player);
    await tester.pumpWidget(_app(_entry(), createAudio: () => audio));
    await tester.pump();
    MilaScene scene() => tester.widget(find.byType(MilaScene));

    await tester.tap(find.text('Escuchar en awajún'));
    await tester.pump();
    expect(player.sources, hasLength(1));
    expect(
      (player.sources.single as AssetSource).path,
      'mila/audio/prueba.wav',
    );
    expect(scene().state, MilaState.idle);

    player.states.add(PlayerState.playing);
    await tester.pump();
    expect(scene().state, MilaState.talking);
    expect(scene().repeatSpeech, isTrue);
    player.states.add(PlayerState.completed);
    await tester.pump();
    expect(scene().state, MilaState.idle);
    expect(scene().repeatSpeech, isFalse);

    await tester.tap(find.text('Repetir audio'));
    await tester.pump();
    expect(player.sources, hasLength(2));
    player.states.add(PlayerState.playing);
    await tester.pump();
    await tester.tap(find.text('Detener audio'));
    await tester.pump();
    expect(scene().state, MilaState.idle);
    expect(player.stops, greaterThan(0));

    await tester.tap(find.text('Escuchar en awajún'));
    await tester.pump();
    player.states.add(PlayerState.playing);
    player.events.addError(StateError('Fallo simulado'));
    await tester.pump();
    expect(scene().state, MilaState.idle);
    expect(find.text('No se pudo reproducir la grabación.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(Duration.zero);
    });
    await tester.pump();
    expect(player.disposed, isTrue);
  });
}
