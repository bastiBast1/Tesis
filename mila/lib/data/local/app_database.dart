import 'package:drift/drift.dart';

part 'app_database.g.dart';

class Profiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 30)();
}

class ActiveProfiles extends Table {
  IntColumn get slot => integer()();
  IntColumn get profileId => integer().references(Profiles, #id)();

  @override
  Set<Column> get primaryKey => {slot};

  @override
  List<String> get customConstraints => ['CHECK (slot = 1)'];
}

@DriftDatabase(tables: [Profiles, ActiveProfiles])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Stream<List<Profile>> watchProfiles() =>
      (select(profiles)..orderBy([(row) => OrderingTerm.asc(row.id)])).watch();

  Stream<Profile?> watchActiveProfile() {
    final query = select(profiles).join([
      innerJoin(
        activeProfiles,
        activeProfiles.profileId.equalsExp(profiles.id),
      ),
    ]);
    return query.watchSingleOrNull().map((row) => row?.readTable(profiles));
  }

  Future<int> createProfile(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > 30) {
      throw ArgumentError('El nombre debe tener entre 1 y 30 caracteres.');
    }
    return into(profiles).insert(ProfilesCompanion.insert(name: trimmed));
  }

  Future<void> selectProfile(int profileId) async {
    await into(activeProfiles).insertOnConflictUpdate(
      ActiveProfilesCompanion.insert(
        slot: const Value(1),
        profileId: profileId,
      ),
    );
  }
}
