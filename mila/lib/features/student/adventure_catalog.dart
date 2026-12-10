import 'package:material_ui/material_ui.dart';

import '../games/adventure_game.dart';
import '../games/dialogue_catalog.dart';

enum AdventureModule {
  learn(
    'Aprender awajún',
    'Conoce la lengua y la cultura awajún a través del vocabulario, las conversaciones y los relatos.',
    Icons.menu_book_rounded,
    Color(0xFF086491),
    [
      AdventureGame(
        'El bosque habla',
        'Explora el vocabulario y los sonidos del bosque.',
        'mj_01_bosque.png',
        introDialogueId: forestWelcomeDialogueId,
        id: 'MJ01',
      ),
      AdventureGame(
        'Conversaciones con Mila',
        'Practica expresiones para conversar con Mila.',
        'mj_02_conversaciones.png',
        id: 'MJ02',
      ),
      AdventureGame(
        'El relato perdido',
        'Sigue un relato y descubre sus pistas.',
        'mj_03_relato.png',
        id: 'MJ03',
      ),
    ],
  ),
  teach(
    'Enseñar en awajún',
    'Explora matemática, ciencia y comunicación con actividades en awajún.',
    Icons.school_rounded,
    Color(0xFF98440A),
    [
      AdventureGame(
        'Matemática',
        'Consulta tus clases y resuelve las tareas del docente.',
        'mj_04_matematica.png',
        id: 'MJ04',
      ),
      AdventureGame(
        'Guardianes del bosque',
        'Explora cómo cuidar el bosque y los seres vivos que lo habitan.',
        'mj_05_guardianes.png',
      ),
      AdventureGame(
        'Comunicación',
        'Lee con Mila y responde las tareas de tu docente.',
        'mj_06_detectives.png',
        id: 'MJ06',
      ),
    ],
  );

  const AdventureModule(
    this.title,
    this.description,
    this.icon,
    this.color,
    this.games,
  );
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final List<AdventureGame> games;

  String get heading => 'Módulo ${index + 1}: $title';
}
