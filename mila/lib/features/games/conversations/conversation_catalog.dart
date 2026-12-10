import 'dart:convert';

import 'package:material_ui/material_ui.dart';

const conversationAssets = 'assets/mila/minijuegos/mj02';

typedef ConversationChoice = ({String id, String label});

class ConversationStep {
  ConversationStep(Map<String, dynamic> data)
    : id = _requiredText(data, 'step_id'),
      pose = _optionalText(data, 'mila_pose') ?? 'habla',
      expression = _requiredText(_object(data['teach']), 'awajun_text'),
      translation = _requiredText(_object(data['teach']), 'spanish_text'),
      narration = _optionalText(_object(data['teach']), 'narration_es'),
      challenge = ConversationChallenge(_object(data['challenge']));

  final String id, pose, expression, translation;
  final String? narration;
  final ConversationChallenge challenge;
}

class ConversationChallenge {
  factory ConversationChallenge(Map<String, dynamic> data) {
    final field = switch (data['choice_kind']) {
      'awajun' => 'awajun_text',
      'spanish' => 'spanish_text',
      _ => throw const FormatException('choice_kind'),
    };
    final choices = [
      for (final choice in _objects(data['choices']))
        (id: _requiredText(choice, 'id'), label: _requiredText(choice, field)),
    ];
    final correct = _requiredText(data, 'correct_choice_id');
    final ids = choices.map((choice) => choice.id).toSet();
    if (choices.length != 3 || ids.length != 3 || !ids.contains(correct)) {
      throw const FormatException('choices');
    }
    return ConversationChallenge._(data, List.unmodifiable(choices), correct);
  }

  ConversationChallenge._(Map<String, dynamic> data, this.choices, this.correct)
    : prompt = _requiredText(data, 'prompt_es'),
      hint = _optionalText(data, 'hint_es'),
      success = _optionalText(data, 'correct_feedback_es') ?? '¡Muy bien!',
      retry =
          _optionalText(data, 'incorrect_feedback_es') ?? 'Inténtalo otra vez.';

  final List<ConversationChoice> choices;
  final String correct, prompt, success, retry;
  final String? hint;
}

class ConversationMission {
  ConversationMission._(
    this.index,
    this.id,
    this.title,
    this.background,
    this.steps,
    this.intro,
    this.outro,
  );

  final int index;
  final String id, title, background;
  final List<ConversationStep> steps;
  final String? intro, outro;

  String get heading => 'Misión $index – $title';

  static Future<List<ConversationMission>> load(AssetBundle bundle) async {
    Future<Map<String, dynamic>> read(String path) async =>
        _object(jsonDecode(await bundle.loadString(path)));
    final manifest = await read('$conversationAssets/manifest_mj02.json');
    final entries = _objects(manifest['missions']);
    if (manifest['minigame_id'] != 'mj02' || entries.length != 3) {
      throw const FormatException('manifest_mj02');
    }
    final missions = <ConversationMission>[];
    for (final entry in entries) {
      final index = missions.length + 1;
      final id = _requiredText(entry, 'mission_id');
      final path = '$conversationAssets/dialogos/mj02_m0$index.json';
      if (id != 'mj02_m0$index' || entry['data_asset'] != path) {
        throw const FormatException('mission_id / data_asset');
      }
      final data = await read(path);
      final steps = _objects(data['steps']).map(ConversationStep.new).toList();
      final background = _requiredText(entry, 'background_asset');
      if (data['mission_id'] != id ||
          !background.startsWith('$conversationAssets/fondos/') ||
          data['background_asset'] != background ||
          data['progress_total'] != 3 ||
          steps.length != 3 ||
          steps.map((step) => step.id).toSet().length != 3) {
        throw const FormatException('mission');
      }
      missions.add(
        ConversationMission._(
          index,
          id,
          _requiredText(data, 'title_es'),
          background,
          List.unmodifiable(steps),
          _optionalText(data, 'intro_es'),
          _optionalText(data, 'outro_es'),
        ),
      );
    }
    return List.unmodifiable(missions);
  }
}

Map<String, dynamic> _object(Object? value) => value is Map<String, dynamic>
    ? value
    : (throw const FormatException('object'));

List<Map<String, dynamic>> _objects(Object? value) => value is List
    ? value.map(_object).toList()
    : (throw const FormatException('list'));

String? _optionalText(Map<String, dynamic> data, String key) {
  final value = data[key];
  return value is String && value.trim().isNotEmpty ? value : null;
}

String _requiredText(Map<String, dynamic> data, String key) =>
    _optionalText(data, key) ?? (throw FormatException(key));
