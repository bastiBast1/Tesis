import 'package:material_ui/material_ui.dart';

import '../../core/widgets/adventure_widgets.dart';
import '../animations/adventure_motion.dart';
import 'adventure_game.dart';
import 'dialogue_catalog.dart';
import 'mila_dialogue_panel.dart';

class GameIntroductionScreen extends StatelessWidget {
  const GameIntroductionScreen({super.key, required this.game});
  final AdventureGame game;

  @override
  Widget build(BuildContext context) => AdventureScaffold(
    title: game.title,
    children: [
      if (game.introDialogueId != null)
        FutureBuilder<DialogueCatalog>(
          future: DialogueCatalog.loadForest(DefaultAssetBundle.of(context)),
          builder: (context, snapshot) =>
              switch (snapshot.data?.find(game.introDialogueId)) {
                final dialogue? => MilaDialoguePanel(dialogue: dialogue),
                null => const SizedBox.shrink(),
              },
        ),
      AdventurePanel(
        child: Column(
          children: [
            Image.asset(
              game.art,
              height: 160,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
            const SizedBox(height: 16),
            Text(
              game.description,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            const Text(
              'Próximamente podrás jugar esta aventura.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ControlMotion(
              child: FilledButton.icon(
                style: adventureButtonStyle,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Volver al módulo'),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
