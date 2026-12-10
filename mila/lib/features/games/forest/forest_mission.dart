import '../dialogue_catalog.dart';

enum ForestObject {
  tree('arbol_grande'),
  canoe('canoa'),
  flower('flor_roja'),
  fish('pez'),
  stone('piedra'),
  paddle('remo'),
  house('casa'),
  basket('canasta'),
  hammock('hamaca'),
  cassava('yuca'),
  plantain('platano'),
  corn('maiz');

  const ForestObject(this.hotspotId);
  final String hotspotId;
}

class ForestChallenge {
  const ForestChallenge({
    required this.target,
    required this.instruction,
    required this.success,
    required this.error,
    required this.hint,
  });

  final ForestObject target;
  final String instruction;
  final String success;
  final String error;
  final String hint;
}

class ForestMission {
  const ForestMission({
    required this.id,
    required this.version,
    required this.title,
    required this.welcome,
    required this.farewell,
    required this.challenges,
    this.number = 1,
    this.sceneFile = 'mj01_m01_bosque.png',
    this.hotspotsFile = 'zonas_interactivas_mj01.json',
    this.dialogueFile = 'dialogos_mj01_es_provisional.json',
  });

  final String id;
  final int version;
  final String title;
  final String welcome;
  final String farewell;
  final List<ForestChallenge> challenges;
  final int number;
  final String sceneFile, hotspotsFile, dialogueFile;
}

const exploringForest = ForestMission(
  id: 'MJ01-M01',
  version: 1,
  title: 'Explorando nuestro entorno',
  welcome: forestWelcomeDialogueId,
  farewell: 'MJ01-M01-FINAL',
  challenges: [
    ForestChallenge(
      target: ForestObject.tree,
      instruction: 'MJ01-M01-D01',
      success: 'MJ01-M01-OK01',
      error: 'MJ01-M01-ERROR01',
      hint: 'MJ01-M01-PISTA01',
    ),
    ForestChallenge(
      target: ForestObject.canoe,
      instruction: 'MJ01-M01-D02',
      success: 'MJ01-M01-OK02',
      error: 'MJ01-M01-ERROR02',
      hint: 'MJ01-M01-ERROR02',
    ),
    ForestChallenge(
      target: ForestObject.flower,
      instruction: 'MJ01-M01-D03',
      success: 'MJ01-M01-OK03',
      error: 'MJ01-M01-ERROR03',
      hint: 'MJ01-M01-ERROR03',
    ),
  ],
);

final forestMissions = List<ForestMission>.unmodifiable([
  exploringForest,
  _scene(2, 'Orilla del río', 'orilla_del_rio', [
    ForestObject.fish,
    ForestObject.stone,
    ForestObject.paddle,
  ]),
  _scene(3, 'Patio de la casa', 'patio_de_la_casa', [
    ForestObject.house,
    ForestObject.basket,
    ForestObject.hammock,
  ]),
  _scene(4, 'Chacra', 'chacra', [
    ForestObject.cassava,
    ForestObject.plantain,
    ForestObject.corn,
  ]),
]);

ForestMission _scene(
  int number,
  String title,
  String sceneName,
  List<ForestObject> objects,
) {
  final id = 'MJ01-M0$number';
  return ForestMission(
    id: id,
    version: 1,
    number: number,
    title: title,
    sceneFile: 'mj01_m0${number}_$sceneName.png',
    hotspotsFile: 'zonas_m0$number.json',
    dialogueFile: 'dialogos_m0$number.json',
    welcome: '$id-BIENVENIDA',
    farewell: '$id-FINAL',
    challenges: [
      for (final (index, target) in objects.indexed)
        ForestChallenge(
          target: target,
          instruction: '$id-D0${index + 1}',
          success: '$id-OK0${index + 1}',
          error: '$id-ERROR0${index + 1}',
          hint: '$id-PISTA0${index + 1}',
        ),
    ],
  );
}
