import '../animations/mila_character.dart';

enum DialogueValidation { pendiente, validado }

enum DialogueRole { bienvenida, instruccion, pista, acierto, error, despedida }

class MilaDialogue {
  const MilaDialogue({
    required this.dialogueId,
    required this.speakerId,
    required this.textEs,
    required this.animationState,
    required this.validationStatus,
    required this.dialogueRole,
    this.missionId,
    this.textAwajun,
    this.audioAwajunAsset,
  });

  final String dialogueId;
  final String speakerId;
  final String textEs;
  final String? textAwajun;
  final String? audioAwajunAsset;
  final MilaState animationState;
  final DialogueValidation validationStatus;
  final String? missionId;
  final DialogueRole dialogueRole;

  bool get hasValidatedAwajun =>
      validationStatus == DialogueValidation.validado &&
      (textAwajun?.trim().isNotEmpty ?? false);

  String get primaryText => hasValidatedAwajun ? textAwajun! : textEs;

  String? get playableAsset =>
      hasValidatedAwajun && (audioAwajunAsset?.trim().isNotEmpty ?? false)
      ? audioAwajunAsset
      : null;
}
