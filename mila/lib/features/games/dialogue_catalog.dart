import 'dart:convert';

import 'package:flutter/services.dart';

import '../animations/mila_character.dart';
import 'mila_dialogue.dart';

const mj01Assets = 'assets/mila/minijuegos/mj01';
const forestWelcomeDialogueId = 'MJ01-M01-BIENVENIDA';

class DialogueCatalog {
  DialogueCatalog._(this._entries);

  final Map<String, MilaDialogue> _entries;

  static Future<DialogueCatalog> loadForest(
    AssetBundle bundle, {
    String file = 'dialogos_mj01_es_provisional.json',
  }) => bundle.loadStructuredData('$mj01Assets/$file', (source) async {
    final data = jsonDecode(source) as Map<String, dynamic>;
    final mission = data['mission_id'] as String;
    final entries = <String, MilaDialogue>{};
    for (final row
        in (data['dialogues'] as List).cast<Map<String, dynamic>>()) {
      final role = DialogueRole.values.byName(row['role'] as String);
      final id = row['id'] as String;
      entries[id] = MilaDialogue(
        dialogueId: id,
        speakerId: row['speaker_id'] as String,
        textEs: row['text_es'] as String,
        textAwajun: row['text_awajun'] as String?,
        audioAwajunAsset: row['audio_awajun_asset'] as String?,
        missionId: mission,
        validationStatus: DialogueValidation.values.byName(
          row['validation_status'] as String,
        ),
        dialogueRole: role,
        animationState: switch (role) {
          DialogueRole.bienvenida => MilaState.greeting,
          DialogueRole.instruccion => MilaState.explaining,
          DialogueRole.acierto ||
          DialogueRole.despedida => MilaState.celebrating,
          DialogueRole.pista => MilaState.helping,
          DialogueRole.error => MilaState.idle,
        },
      );
    }
    return DialogueCatalog._(entries);
  });

  MilaDialogue? find(String? dialogueId) => _entries[dialogueId];
}
