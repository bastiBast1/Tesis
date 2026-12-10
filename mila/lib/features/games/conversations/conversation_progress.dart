import '../../../data/local/app_database.dart';
import 'conversation_catalog.dart';

enum ConversationPhase { learn, practice, correct, finished }

typedef ConversationPosition = ({
  ConversationPhase phase,
  int completed,
  int errors,
});

const conversationStart = (
  phase: ConversationPhase.learn,
  completed: 0,
  errors: 0,
);

class ConversationProgress {
  const ConversationProgress(this.database, this.profileId);

  final AppDatabase database;
  final int profileId;
  static const _version = 1;

  Future<MissionProgressData?> _read(String id) => database.readMissionProgress(
    profileId: profileId,
    missionId: id,
    contentVersion: _version,
  );

  Future<MissionProgressData?> _record(ConversationMission mission) async {
    final current = await _read(mission.id);
    if (current?.completedAt != null) return current;
    final legacy = await _read(mission.id.toUpperCase());
    return legacy?.completedAt != null ? legacy : current ?? legacy;
  }

  Future<bool> completed(ConversationMission mission) async =>
      (await _record(mission))?.completedAt != null;

  String _cursorId(ConversationMission mission, bool replay) =>
      '${mission.id}/${replay ? 'replay' : 'current'}';

  Future<ConversationPosition> restore(
    ConversationMission mission, {
    required bool replay,
  }) async {
    final total = mission.steps.length;
    final cursor = await _read(_cursorId(mission, replay));
    if (cursor != null && cursor.attempts >= 0) {
      // Cursor rows use the attempts column for a packed phase and error count.
      // Public mission progress keeps the actual attempt count.
      final phase = ConversationPhase.values[cursor.attempts % 4];
      final count = cursor.challengesCompleted;
      final valid = switch (phase) {
        ConversationPhase.learn ||
        ConversationPhase.practice => count >= 0 && count < total,
        ConversationPhase.correct => count > 0 && count <= total,
        ConversationPhase.finished => count == total,
      };
      if (valid) {
        return replay && phase == ConversationPhase.finished
            ? conversationStart
            : (phase: phase, completed: count, errors: cursor.attempts ~/ 4);
      }
    }
    if (replay) return conversationStart;
    final record = await _record(mission);
    if (record?.completedAt != null) {
      return (phase: ConversationPhase.finished, completed: total, errors: 0);
    }
    final count = (record?.challengesCompleted ?? 0).clamp(0, total - 1);
    return (phase: ConversationPhase.learn, completed: count, errors: 0);
  }

  Future<void> save(
    ConversationMission mission, {
    required bool replay,
    required ConversationPosition before,
    required ConversationPosition after,
    required bool attempted,
  }) => database.transaction(() async {
    if (await restore(mission, replay: replay) != before) {
      throw StateError('El progreso cambió en otra sesión.');
    }
    if (!replay) {
      final record = await _record(mission);
      await database.saveMissionProgress(
        MissionProgressData(
          profileId: profileId,
          missionId: mission.id,
          contentVersion: _version,
          challengesCompleted: after.completed,
          attempts: (record?.attempts ?? 0) + (attempted ? 1 : 0),
          completedAt:
              record?.completedAt ??
              (after.completed == mission.steps.length ? DateTime.now() : null),
        ),
      );
    }
    await database.saveMissionProgress(
      MissionProgressData(
        profileId: profileId,
        missionId: _cursorId(mission, replay),
        contentVersion: _version,
        challengesCompleted: after.completed,
        attempts: after.errors * 4 + after.phase.index,
      ),
    );
  });
}
