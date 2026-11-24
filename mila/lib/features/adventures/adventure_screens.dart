import 'package:material_ui/material_ui.dart';

import 'adventure_motion.dart';

import '../../data/local/app_database.dart';
import 'adventure_catalog.dart';
import 'adventure_widgets.dart';
import 'mila_character.dart';

class AdventureMenuScreen extends StatelessWidget {
  const AdventureMenuScreen({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AdventureScaffold(
      title: 'Mapa de Aventuras',
      children: [
        MilaScene(
          state: MilaState.greeting,
          fullBody: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdventurePanel(
                child: Text(
                  '¡Hola, ${profile.name}! ¿Qué deseas explorar?',
                  style: text.headlineSmall?.copyWith(
                    color: adventureWood,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _CardGroup(
                columns: 2,
                cards: [
                  for (final module in AdventureModule.values)
                    AdventureCard(
                      title: module.heading,
                      description: module.description,
                      icon: module.icon,
                      color: module.color,
                      onTap: () => Navigator.of(context).push<void>(
                        MilaRoute(
                          builder: (_) => _ModuleScreen(module: module),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: ControlMotion(
                  child: FilledButton.icon(
                    style: adventureButtonStyle,
                    onPressed: () => Navigator.of(context).push<void>(
                      MilaRoute(
                        builder: (_) => _NotebookScreen(profile: profile),
                      ),
                    ),
                    icon: const Icon(Icons.menu_book_rounded),
                    label: const Text('Cuaderno de Aventuras'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ModuleScreen extends StatelessWidget {
  const _ModuleScreen({required this.module});
  final AdventureModule module;

  @override
  Widget build(BuildContext context) => AdventureScaffold(
    title: module.heading,
    children: [
      MilaScene(
        state: MilaState.explaining,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AdventurePanel(
              child: Text(
                'Elige una aventura',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: adventureWood,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 16),
            _CardGroup(
              columns: 3,
              cards: [
                for (final game in module.games)
                  AdventureCard(
                    title: game.title,
                    art: game.art,
                    color: module.color,
                    onTap: () => Navigator.of(context).push<void>(
                      MilaRoute(
                        builder: (_) => _GameIntroductionScreen(game: game),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}

class _CardGroup extends StatelessWidget {
  const _CardGroup({required this.columns, required this.cards});

  final int columns;
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 12.0;
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final minimum = (columns == 2 ? 220.0 : 148.0) * scale;
      final count = ((constraints.maxWidth + gap) / (minimum + gap))
          .floor()
          .clamp(1, columns);
      final width = (constraints.maxWidth - gap * (count - 1)) / count;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (var index = 0; index < cards.length; index++)
            SizedBox(
              width: width,
              child: CardArrival(index: index, child: cards[index]),
            ),
        ],
      );
    },
  );
}

class _GameIntroductionScreen extends StatelessWidget {
  const _GameIntroductionScreen({required this.game});
  final AdventureGame game;

  @override
  Widget build(BuildContext context) => AdventureScaffold(
    title: game.title,
    children: [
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

class _NotebookScreen extends StatelessWidget {
  const _NotebookScreen({required this.profile});
  final Profile profile;

  @override
  Widget build(BuildContext context) => AdventureScaffold(
    title: 'Cuaderno de Aventuras',
    children: [
      AdventurePanel(
        child: Column(
          children: [
            const Icon(
              Icons.auto_stories_rounded,
              size: 64,
              color: adventureWood,
            ),
            const SizedBox(height: 16),
            Text(
              'Cuaderno de ${profile.name}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'Todavía no hay aventuras registradas.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ],
  );
}
