import 'forest_mission.dart';

enum ForestPhase { welcome, challenge, success, finished }

class ForestRun {
  ForestRun(this.mission, {int? completed, this.attempts = 0})
    : step = completed ?? 0,
      phase = completed == null
          ? ForestPhase.welcome
          : completed == mission.challenges.length
          ? ForestPhase.finished
          : ForestPhase.challenge {
    dialogueId = switch (phase) {
      ForestPhase.welcome => mission.welcome,
      ForestPhase.finished => mission.farewell,
      _ => challenge.instruction,
    };
  }

  final ForestMission mission;
  ForestPhase phase;
  int step;
  int attempts;
  int _errors = 0;
  late String dialogueId;
  ForestObject? highlighted;
  int highlightRevision = 0;

  ForestChallenge get challenge => mission.challenges[step];
  int get completed => step + (phase == ForestPhase.success ? 1 : 0);
  bool get isComplete => completed == mission.challenges.length;
  bool get canAnswer => phase == ForestPhase.challenge;

  void advance() {
    if (phase == ForestPhase.welcome) {
      phase = ForestPhase.challenge;
    } else if (phase == ForestPhase.success) {
      step++;
      phase = step == mission.challenges.length
          ? ForestPhase.finished
          : ForestPhase.challenge;
    } else {
      return;
    }
    highlighted = null;
    _errors = 0;
    dialogueId = isComplete ? mission.farewell : challenge.instruction;
  }

  void hint() {
    if (!canAnswer) return;
    dialogueId = challenge.hint;
    highlighted = challenge.target;
    highlightRevision++;
  }

  /// Returns whether this interaction produced an attempt to persist.
  bool answer(ForestObject? object) {
    if (!canAnswer) return false;
    attempts++;
    if (object == challenge.target) {
      phase = ForestPhase.success;
      highlighted = object;
      highlightRevision++;
      dialogueId = challenge.success;
    } else {
      _errors++;
      highlighted = null;
      dialogueId = challenge.error;
      if (_errors == 2) hint();
    }
    return true;
  }
}
