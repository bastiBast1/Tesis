import 'package:material_ui/material_ui.dart';

import '../../app/mila_route.dart';
import '../../core/widgets/adventure_widgets.dart';
import '../../data/local/app_database.dart';
import '../animations/adventure_motion.dart';
import '../animations/mila_character.dart';
import '../games/conversations/conversation_screen.dart';
import '../games/game_introduction_screen.dart';
import '../games/dialogue_catalog.dart';
import '../games/forest/forest_mission.dart';
import '../games/forest/forest_mission_screen.dart';
import '../games/story/story_mission_screen.dart';
import '../games/story/auju_nantu.dart';
import '../games/story/jempe_yakakau.dart';
import '../tasks/math_tasks_screen.dart';
import '../tasks/math_classroom_screen.dart';
import '../tasks/communication_classroom_screen.dart';
import 'adventure_catalog.dart';

class AdventureMenuScreen extends StatelessWidget {
  const AdventureMenuScreen({
    super.key,
    required this.profile,
    required this.database,
  });

  final Profile profile;
  final AppDatabase database;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AdventureScaffold(
      title: 'Mapa de Aventuras',
      landscapeAsset: 'assets/mila/fondos/mapa_rio_calido.png',
      centerContent: true,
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
                  textAlign: TextAlign.center,
                  style: text.headlineSmall?.copyWith(
                    color: adventureWood,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                icon: const Icon(Icons.assignment_outlined),
                label: const Text('Mis tareas de Matemática'),
                onPressed: () => Navigator.of(context).push<void>(
                  MilaRoute(
                    builder: (_) => StudentMathTasksScreen(
                      database: database,
                      profileId: profile.id,
                    ),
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
                          builder: (_) => _ModuleScreen(
                            module: module,
                            database: database,
                            profileId: profile.id,
                            profileName: profile.name,
                            onReturnToMap: () {
                              final map = ModalRoute.of(context);
                              Navigator.of(context)
                                  .popUntil((route) => identical(route, map));
                            },
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.center,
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
  const _ModuleScreen({
    required this.module,
    required this.database,
    required this.profileId,
    required this.profileName,
    required this.onReturnToMap,
  });
  final AdventureModule module;
  final AppDatabase database;
  final int profileId;
  final String profileName;
  final VoidCallback onReturnToMap;

  @override
  Widget build(BuildContext context) => AdventureScaffold(
    title: module.heading,
    children: [
      MilaScene(
        state: MilaState.explaining,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (module == AdventureModule.learn)
              FilledButton.icon(
                style: adventureButtonStyle,
                icon: const Icon(Icons.menu_book_rounded),
                label: const Text('Unidades de Aprender'),
                onPressed: () => Navigator.of(context).push<void>(
                  MilaRoute(
                    builder: (context) => AdventureScaffold(
                      title: 'Unidades de Aprender',
                      children: [
                        _CardGroup(
                          columns: 2,
                          cards: [
                            for (final game in module.games)
                              AdventureCard(
                                title: game.title,
                                art: game.art,
                                color: module.color,
                                onTap: () => Navigator.of(context).push<void>(
                                  MilaRoute(
                                    builder: (_) => _openGame(game.id)!,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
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
                        builder: (_) =>
                            _openGame(game.id) ??
                            GameIntroductionScreen(game: game),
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

  Widget? _openGame(String? id) => switch (id) {
    'MJ01' => _forestMenu(),
    'MJ02' => ConversationMenuScreen(database: database, profileId: profileId),
    'MJ03' => _storyMenu(),
    'MJ04' => MathClassroomScreen(database: database, profileId: profileId),
    'MJ06' => CommunicationClassroomScreen(
      database: database,
      profileId: profileId,
    ),
    _ => null,
  };

  Widget _storyMenu() => Builder(
    builder: (context) => AdventureScaffold(
      title: 'El relato perdido',
      children: [
        _CardGroup(
          columns: 2,
          cards: [
            for (final tale in [
              (
                title: 'Auju nantujai',
                description: 'La ayaymama y la luna',
                art: '$storySceneAssets/${aujuNantu.first.image}',
                jempe: false,
              ),
              (
                title: 'Jempe yakakaujai',
                description: 'El picaflor y el tatatao',
                art: '$jempeSceneAssets/${jempeYakakau.first.image}',
                jempe: true,
              ),
            ])
              AdventureCard(
                title: tale.title,
                description: tale.description,
                art: tale.art,
                color: module.color,
                onTap: () => Navigator.of(context).push<void>(
                  MilaRoute(
                    builder: (_) => StoryMissionScreen(jempe: tale.jempe),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );

  Widget _forestMenu() => Builder(
    builder: (context) => AdventureScaffold(
      title: 'El bosque habla',
      children: [
        _CardGroup(
          columns: 2,
          cards: [
            for (final mission in forestMissions)
              AdventureCard(
                title: mission.title,
                art: '$mj01Assets/${mission.sceneFile}',
                color: module.color,
                onTap: () => Navigator.of(context).push<void>(
                  MilaRoute(
                    builder: (_) => ForestMissionScreen(
                      database: database,
                      profileId: profileId,
                      mission: mission,
                      onReturnToMap: onReturnToMap,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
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
