import 'package:material_ui/material_ui.dart';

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
      ),
      AdventureGame(
        'Conversaciones con Mila',
        'Practica expresiones para conversar con Mila.',
        'mj_02_conversaciones.png',
      ),
      AdventureGame(
        'El relato perdido',
        'Escucha un relato y descubre sus pistas.',
        'mj_03_relato.png',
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
        'Matemática Mágica',
        'Explora los números y resuelve pequeños retos de matemática.',
        'mj_04_matematica.png',
      ),
      AdventureGame(
        'Guardianes del bosque',
        'Explora cómo cuidar el bosque y los seres vivos que lo habitan.',
        'mj_05_guardianes.png',
      ),
      AdventureGame(
        'Detectives del relato',
        'Busca pistas para comprender lo que sucede en una historia.',
        'mj_06_detectives.png',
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

class AdventureGame {
  const AdventureGame(this.title, this.description, this.image);
  final String title;
  final String description;
  final String image;

  String get art => 'assets/mila/iconos/$image';
}
