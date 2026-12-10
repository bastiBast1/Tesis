import 'dart:convert';

import 'package:flutter/services.dart';

const unitsRoot = 'assets/mila/unidades';
typedef Json = Map<String, dynamic>;

enum ActivityType { objeto, accion, dialogo, conteo, escena, orden }

class UnitTerm {
  UnitTerm(Json data)
    : spanish = (data['translation_es'] ?? data['es']) as String,
      awajun = (data['text_awajun'] ?? data['aw']) as String?,
      status =
          (data['validation_status'] ?? data['estatus_linguistico']) as String,
      allowedForDemo = data['allowed_for_demo'] as bool? ?? false;

  final String spanish;
  final String? awajun;
  final String status;
  final bool allowedForDemo;

  bool get canPreview =>
      awajun != null &&
      awajun!.trim().isNotEmpty &&
      spanish.trim().isNotEmpty &&
      status == 'documentado_pendiente_validacion' &&
      allowedForDemo;
}

class UnitActivity {
  UnitActivity(Json data)
    : type = ActivityType.values.byName(data['tipo'] as String),
      prompt = data['pregunta'] as String,
      answer = data['correct_answer_id'] as String,
      choices = List<String>.from(data['opciones'] as List),
      region = data['visual_target_id'] as String?,
      order = List<String>.from(data['orden'] as List? ?? []),
      review = data['repaso'] as bool? ?? false,
      dialogue = data['dialogo'] as String?,
      speaker = data['hablante'] as String?,
      respondent = data['interlocutor'] as String?,
      scene = data['escena'] as String? {
    if (choices.length < 2 ||
        choices.toSet().length != choices.length ||
        !choices.contains(answer) ||
        (type == ActivityType.orden &&
            (order.length != choices.length ||
                order.toSet().length != choices.length ||
                !choices.toSet().containsAll(order)))) {
      throw const FormatException('Opciones inválidas.');
    }
  }

  final ActivityType type;
  final String prompt;
  final String answer;
  final List<String> choices;
  final String? region;
  final List<String> order;
  final bool review;
  final String? dialogue;
  final String? speaker;
  final String? respondent;
  final String? scene;
  bool get visual => type == ActivityType.accion;
  bool get hotspot => type == ActivityType.escena;
}

class UnitLesson {
  UnitLesson(this.number, String title, Json? data)
    : title = data?['titulo'] as String? ?? title,
      terms = List<String>.from(data?['vocabulario'] as List? ?? []),
      activities = [
        for (final entry in data?['actividades'] as List? ?? [])
          UnitActivity(entry as Json),
      ],
      demonstration = data?['demostracion'] as bool? ?? false,
      scene = data?['escena'] as String?;

  final int number;
  final String title;
  final List<String> terms;
  final List<UnitActivity> activities;
  final bool demonstration;
  final String? scene;
}

class LearningUnit {
  LearningUnit(Json data, Json content)
    : id = data['id'] as String,
      title = data['titulo'] as String,
      goal = data['meta'] as String,
      image = data['asset'] as String,
      aspectRatio = (data['ancho_px'] as int) / (data['alto_px'] as int),
      terms = {
        for (final entry in [
          ...data['vocab'] as List,
          ...data['frases'] as List,
        ])
          (entry as Json)['es'] as String: UnitTerm(entry),
        for (final entry in content['terminos'] as List? ?? [])
          (entry as Json)['id'] as String: UnitTerm(entry),
      },
      identities = Map<String, String>.from(content['contexto'] as Map? ?? {}),
      vocabularyScenes = Map<String, String>.from(
        content['escenas_vocabulario'] as Map? ?? {},
      ),
      regions = {
        for (final entry in (content['regiones'] as Json? ?? {}).entries)
          entry.key: _region(entry.value as List),
      },
      lessons = [
        for (final (index, title) in (data['lecciones'] as List).indexed)
          UnitLesson(
            index + 1,
            title as String,
            (content['lecciones'] as Json?)?['${index + 1}'] as Json?,
          ),
      ] {
    for (final lesson in lessons) {
      for (final term in lesson.terms) {
        _requireTerm(term);
      }
      for (final activity in lesson.activities) {
        final referenced = [
          activity.prompt,
          ...activity.choices,
          ?activity.speaker,
          ?activity.respondent,
        ];
        if (referenced.any((term) => !lesson.terms.contains(term)) ||
            activity.choices
                    .map((term) => terms[term]!.awajun)
                    .toSet()
                    .length !=
                activity.choices.length) {
          throw const FormatException(
            'La práctica requiere entradas en awajún enseñadas en la lección.',
          );
        }
        if (activity.visual || activity.hotspot) {
          if (activity.choices.any((choice) => !regions.containsKey(choice))) {
            throw const FormatException('Falta un recorte.');
          }
        }
        if ((activity.type == ActivityType.conteo ||
                activity.type == ActivityType.objeto) &&
            !regions.containsKey(activity.region)) {
          throw const FormatException('Conteo inválido.');
        }
      }
    }
  }

  final String id;
  final String title;
  final String goal;
  final String image;
  final double aspectRatio;
  final Map<String, UnitTerm> terms;
  final Map<String, String> identities;
  final Map<String, String> vocabularyScenes;
  final Map<String, Rect> regions;
  final List<UnitLesson> lessons;

  bool get hasLessons => lessons.any(
    (lesson) => !lesson.demonstration && lesson.activities.isNotEmpty,
  );

  String awajun(String term) => terms[term]!.awajun!;

  String sceneAsset(String? scene) => switch (scene) {
    null => image,
    'u03' || 'u04' || 'u05' => '$unitsRoot/escenarios/$scene.png',
    'como_estas' ||
    'presentacion' ||
    'despedida' => '$unitsRoot/escenarios/u01_complementos/$scene.png',
    _ => throw FormatException('Escena no registrada: $scene'),
  };

  String progressKey(UnitLesson lesson) => 'APRENDER-$id-L${lesson.number}';

  void _requireTerm(String name) {
    if (terms[name]?.canPreview != true) {
      throw FormatException('Entrada curricular no disponible: $name');
    }
  }

  static Rect _region(List values) {
    final parts = values.cast<num>().map((value) => value.toDouble()).toList();
    final rect = Rect.fromLTWH(parts[0], parts[1], parts[2], parts[3]);
    if (rect.isEmpty ||
        rect.left < 0 ||
        rect.top < 0 ||
        rect.right > 1.00001 ||
        rect.bottom > 1.00001) {
      throw const FormatException('Recorte fuera de la ilustración.');
    }
    return rect;
  }

  static Future<List<LearningUnit>> load() async {
    final files = await Future.wait([
      rootBundle.loadString('$unitsRoot/curriculo_visual_8_unidades.json'),
      rootBundle.loadString('$unitsRoot/practica_awajun.json'),
    ]);
    final curriculum = jsonDecode(files[0]) as Json;
    final activities = jsonDecode(files[1]) as Json;
    return [
      for (final entry in curriculum['unidades'] as List)
        LearningUnit(entry as Json, activities[entry['id']] as Json? ?? {}),
    ];
  }
}
