import 'package:material_ui/material_ui.dart';

import 'data/local/app_database.dart';
import 'data/local/open_database.dart';
import 'features/welcome/welcome_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MilaApp(database: openDatabase()));
}

class MilaApp extends StatelessWidget {
  const MilaApp({super.key, required this.database});

  final AppDatabase database;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mila',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF28604C)),
        scaffoldBackgroundColor: const Color(0xFFFFF9EC),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 56),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      home: WelcomeScreen(database: database),
    );
  }
}
