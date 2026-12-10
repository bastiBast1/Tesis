import 'package:material_ui/material_ui.dart';

import 'app/mila_app.dart';
import 'data/local/open_database.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MilaApp(database: openDatabase()));
}
