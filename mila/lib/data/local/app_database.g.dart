// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProfilesTable extends Profiles with TableInfo<$ProfilesTable, Profile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 30,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Profile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Profile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Profile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class Profile extends DataClass implements Insertable<Profile> {
  final int id;
  final String name;
  const Profile({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(id: Value(id), name: Value(name));
  }

  factory Profile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Profile(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  Profile copyWith({int? id, String? name}) =>
      Profile(id: id ?? this.id, name: name ?? this.name);
  Profile copyWithCompanion(ProfilesCompanion data) {
    return Profile(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Profile(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Profile && other.id == this.id && other.name == this.name);
}

class ProfilesCompanion extends UpdateCompanion<Profile> {
  final Value<int> id;
  final Value<String> name;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  ProfilesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<Profile> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  ProfilesCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return ProfilesCompanion(id: id ?? this.id, name: name ?? this.name);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $ActiveProfilesTable extends ActiveProfiles
    with TableInfo<$ActiveProfilesTable, ActiveProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActiveProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [slot, profileId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'active_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActiveProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {slot};
  @override
  ActiveProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActiveProfile(
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
    );
  }

  @override
  $ActiveProfilesTable createAlias(String alias) {
    return $ActiveProfilesTable(attachedDatabase, alias);
  }
}

class ActiveProfile extends DataClass implements Insertable<ActiveProfile> {
  final int slot;
  final int profileId;
  const ActiveProfile({required this.slot, required this.profileId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['slot'] = Variable<int>(slot);
    map['profile_id'] = Variable<int>(profileId);
    return map;
  }

  ActiveProfilesCompanion toCompanion(bool nullToAbsent) {
    return ActiveProfilesCompanion(
      slot: Value(slot),
      profileId: Value(profileId),
    );
  }

  factory ActiveProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActiveProfile(
      slot: serializer.fromJson<int>(json['slot']),
      profileId: serializer.fromJson<int>(json['profileId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'slot': serializer.toJson<int>(slot),
      'profileId': serializer.toJson<int>(profileId),
    };
  }

  ActiveProfile copyWith({int? slot, int? profileId}) => ActiveProfile(
    slot: slot ?? this.slot,
    profileId: profileId ?? this.profileId,
  );
  ActiveProfile copyWithCompanion(ActiveProfilesCompanion data) {
    return ActiveProfile(
      slot: data.slot.present ? data.slot.value : this.slot,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActiveProfile(')
          ..write('slot: $slot, ')
          ..write('profileId: $profileId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(slot, profileId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActiveProfile &&
          other.slot == this.slot &&
          other.profileId == this.profileId);
}

class ActiveProfilesCompanion extends UpdateCompanion<ActiveProfile> {
  final Value<int> slot;
  final Value<int> profileId;
  const ActiveProfilesCompanion({
    this.slot = const Value.absent(),
    this.profileId = const Value.absent(),
  });
  ActiveProfilesCompanion.insert({
    this.slot = const Value.absent(),
    required int profileId,
  }) : profileId = Value(profileId);
  static Insertable<ActiveProfile> custom({
    Expression<int>? slot,
    Expression<int>? profileId,
  }) {
    return RawValuesInsertable({
      if (slot != null) 'slot': slot,
      if (profileId != null) 'profile_id': profileId,
    });
  }

  ActiveProfilesCompanion copyWith({Value<int>? slot, Value<int>? profileId}) {
    return ActiveProfilesCompanion(
      slot: slot ?? this.slot,
      profileId: profileId ?? this.profileId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActiveProfilesCompanion(')
          ..write('slot: $slot, ')
          ..write('profileId: $profileId')
          ..write(')'))
        .toString();
  }
}

class $MissionProgressTable extends MissionProgress
    with TableInfo<$MissionProgressTable, MissionProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MissionProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
  );
  static const VerificationMeta _missionIdMeta = const VerificationMeta(
    'missionId',
  );
  @override
  late final GeneratedColumn<String> missionId = GeneratedColumn<String>(
    'mission_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentVersionMeta = const VerificationMeta(
    'contentVersion',
  );
  @override
  late final GeneratedColumn<int> contentVersion = GeneratedColumn<int>(
    'content_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _challengesCompletedMeta =
      const VerificationMeta('challengesCompleted');
  @override
  late final GeneratedColumn<int> challengesCompleted = GeneratedColumn<int>(
    'challenges_completed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    profileId,
    missionId,
    contentVersion,
    challengesCompleted,
    attempts,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mission_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<MissionProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('mission_id')) {
      context.handle(
        _missionIdMeta,
        missionId.isAcceptableOrUnknown(data['mission_id']!, _missionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_missionIdMeta);
    }
    if (data.containsKey('content_version')) {
      context.handle(
        _contentVersionMeta,
        contentVersion.isAcceptableOrUnknown(
          data['content_version']!,
          _contentVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentVersionMeta);
    }
    if (data.containsKey('challenges_completed')) {
      context.handle(
        _challengesCompletedMeta,
        challengesCompleted.isAcceptableOrUnknown(
          data['challenges_completed']!,
          _challengesCompletedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_challengesCompletedMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    } else if (isInserting) {
      context.missing(_attemptsMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {
    profileId,
    missionId,
    contentVersion,
  };
  @override
  MissionProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MissionProgressData(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      missionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mission_id'],
      )!,
      contentVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}content_version'],
      )!,
      challengesCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}challenges_completed'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $MissionProgressTable createAlias(String alias) {
    return $MissionProgressTable(attachedDatabase, alias);
  }
}

class MissionProgressData extends DataClass
    implements Insertable<MissionProgressData> {
  final int profileId;
  final String missionId;
  final int contentVersion;
  final int challengesCompleted;
  final int attempts;
  final DateTime? completedAt;
  const MissionProgressData({
    required this.profileId,
    required this.missionId,
    required this.contentVersion,
    required this.challengesCompleted,
    required this.attempts,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['mission_id'] = Variable<String>(missionId);
    map['content_version'] = Variable<int>(contentVersion);
    map['challenges_completed'] = Variable<int>(challengesCompleted);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  MissionProgressCompanion toCompanion(bool nullToAbsent) {
    return MissionProgressCompanion(
      profileId: Value(profileId),
      missionId: Value(missionId),
      contentVersion: Value(contentVersion),
      challengesCompleted: Value(challengesCompleted),
      attempts: Value(attempts),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory MissionProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MissionProgressData(
      profileId: serializer.fromJson<int>(json['profileId']),
      missionId: serializer.fromJson<String>(json['missionId']),
      contentVersion: serializer.fromJson<int>(json['contentVersion']),
      challengesCompleted: serializer.fromJson<int>(
        json['challengesCompleted'],
      ),
      attempts: serializer.fromJson<int>(json['attempts']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'missionId': serializer.toJson<String>(missionId),
      'contentVersion': serializer.toJson<int>(contentVersion),
      'challengesCompleted': serializer.toJson<int>(challengesCompleted),
      'attempts': serializer.toJson<int>(attempts),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  MissionProgressData copyWith({
    int? profileId,
    String? missionId,
    int? contentVersion,
    int? challengesCompleted,
    int? attempts,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => MissionProgressData(
    profileId: profileId ?? this.profileId,
    missionId: missionId ?? this.missionId,
    contentVersion: contentVersion ?? this.contentVersion,
    challengesCompleted: challengesCompleted ?? this.challengesCompleted,
    attempts: attempts ?? this.attempts,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  MissionProgressData copyWithCompanion(MissionProgressCompanion data) {
    return MissionProgressData(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      missionId: data.missionId.present ? data.missionId.value : this.missionId,
      contentVersion: data.contentVersion.present
          ? data.contentVersion.value
          : this.contentVersion,
      challengesCompleted: data.challengesCompleted.present
          ? data.challengesCompleted.value
          : this.challengesCompleted,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MissionProgressData(')
          ..write('profileId: $profileId, ')
          ..write('missionId: $missionId, ')
          ..write('contentVersion: $contentVersion, ')
          ..write('challengesCompleted: $challengesCompleted, ')
          ..write('attempts: $attempts, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    profileId,
    missionId,
    contentVersion,
    challengesCompleted,
    attempts,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MissionProgressData &&
          other.profileId == this.profileId &&
          other.missionId == this.missionId &&
          other.contentVersion == this.contentVersion &&
          other.challengesCompleted == this.challengesCompleted &&
          other.attempts == this.attempts &&
          other.completedAt == this.completedAt);
}

class MissionProgressCompanion extends UpdateCompanion<MissionProgressData> {
  final Value<int> profileId;
  final Value<String> missionId;
  final Value<int> contentVersion;
  final Value<int> challengesCompleted;
  final Value<int> attempts;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const MissionProgressCompanion({
    this.profileId = const Value.absent(),
    this.missionId = const Value.absent(),
    this.contentVersion = const Value.absent(),
    this.challengesCompleted = const Value.absent(),
    this.attempts = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MissionProgressCompanion.insert({
    required int profileId,
    required String missionId,
    required int contentVersion,
    required int challengesCompleted,
    required int attempts,
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       missionId = Value(missionId),
       contentVersion = Value(contentVersion),
       challengesCompleted = Value(challengesCompleted),
       attempts = Value(attempts);
  static Insertable<MissionProgressData> custom({
    Expression<int>? profileId,
    Expression<String>? missionId,
    Expression<int>? contentVersion,
    Expression<int>? challengesCompleted,
    Expression<int>? attempts,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (missionId != null) 'mission_id': missionId,
      if (contentVersion != null) 'content_version': contentVersion,
      if (challengesCompleted != null)
        'challenges_completed': challengesCompleted,
      if (attempts != null) 'attempts': attempts,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MissionProgressCompanion copyWith({
    Value<int>? profileId,
    Value<String>? missionId,
    Value<int>? contentVersion,
    Value<int>? challengesCompleted,
    Value<int>? attempts,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return MissionProgressCompanion(
      profileId: profileId ?? this.profileId,
      missionId: missionId ?? this.missionId,
      contentVersion: contentVersion ?? this.contentVersion,
      challengesCompleted: challengesCompleted ?? this.challengesCompleted,
      attempts: attempts ?? this.attempts,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (missionId.present) {
      map['mission_id'] = Variable<String>(missionId.value);
    }
    if (contentVersion.present) {
      map['content_version'] = Variable<int>(contentVersion.value);
    }
    if (challengesCompleted.present) {
      map['challenges_completed'] = Variable<int>(challengesCompleted.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MissionProgressCompanion(')
          ..write('profileId: $profileId, ')
          ..write('missionId: $missionId, ')
          ..write('contentVersion: $contentVersion, ')
          ..write('challengesCompleted: $challengesCompleted, ')
          ..write('attempts: $attempts, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MathTasksTable extends MathTasks
    with TableInfo<$MathTasksTable, MathTask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MathTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _gradeMeta = const VerificationMeta('grade');
  @override
  late final GeneratedColumn<int> grade = GeneratedColumn<int>(
    'grade',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('math'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseMeta = const VerificationMeta(
    'exercise',
  );
  @override
  late final GeneratedColumn<String> exercise = GeneratedColumn<String>(
    'exercise',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 1500,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assignedProfileIdMeta = const VerificationMeta(
    'assignedProfileId',
  );
  @override
  late final GeneratedColumn<int> assignedProfileId = GeneratedColumn<int>(
    'assigned_profile_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    grade,
    subject,
    title,
    exercise,
    assignedProfileId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'math_tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<MathTask> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('grade')) {
      context.handle(
        _gradeMeta,
        grade.isAcceptableOrUnknown(data['grade']!, _gradeMeta),
      );
    } else if (isInserting) {
      context.missing(_gradeMeta);
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('exercise')) {
      context.handle(
        _exerciseMeta,
        exercise.isAcceptableOrUnknown(data['exercise']!, _exerciseMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseMeta);
    }
    if (data.containsKey('assigned_profile_id')) {
      context.handle(
        _assignedProfileIdMeta,
        assignedProfileId.isAcceptableOrUnknown(
          data['assigned_profile_id']!,
          _assignedProfileIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MathTask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MathTask(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      grade: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grade'],
      )!,
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      exercise: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise'],
      )!,
      assignedProfileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}assigned_profile_id'],
      ),
    );
  }

  @override
  $MathTasksTable createAlias(String alias) {
    return $MathTasksTable(attachedDatabase, alias);
  }
}

class MathTask extends DataClass implements Insertable<MathTask> {
  final int id;
  final int grade;
  final String subject;
  final String title;
  final String exercise;
  final int? assignedProfileId;
  const MathTask({
    required this.id,
    required this.grade,
    required this.subject,
    required this.title,
    required this.exercise,
    this.assignedProfileId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['grade'] = Variable<int>(grade);
    map['subject'] = Variable<String>(subject);
    map['title'] = Variable<String>(title);
    map['exercise'] = Variable<String>(exercise);
    if (!nullToAbsent || assignedProfileId != null) {
      map['assigned_profile_id'] = Variable<int>(assignedProfileId);
    }
    return map;
  }

  MathTasksCompanion toCompanion(bool nullToAbsent) {
    return MathTasksCompanion(
      id: Value(id),
      grade: Value(grade),
      subject: Value(subject),
      title: Value(title),
      exercise: Value(exercise),
      assignedProfileId: assignedProfileId == null && nullToAbsent
          ? const Value.absent()
          : Value(assignedProfileId),
    );
  }

  factory MathTask.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MathTask(
      id: serializer.fromJson<int>(json['id']),
      grade: serializer.fromJson<int>(json['grade']),
      subject: serializer.fromJson<String>(json['subject']),
      title: serializer.fromJson<String>(json['title']),
      exercise: serializer.fromJson<String>(json['exercise']),
      assignedProfileId: serializer.fromJson<int?>(json['assignedProfileId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'grade': serializer.toJson<int>(grade),
      'subject': serializer.toJson<String>(subject),
      'title': serializer.toJson<String>(title),
      'exercise': serializer.toJson<String>(exercise),
      'assignedProfileId': serializer.toJson<int?>(assignedProfileId),
    };
  }

  MathTask copyWith({
    int? id,
    int? grade,
    String? subject,
    String? title,
    String? exercise,
    Value<int?> assignedProfileId = const Value.absent(),
  }) => MathTask(
    id: id ?? this.id,
    grade: grade ?? this.grade,
    subject: subject ?? this.subject,
    title: title ?? this.title,
    exercise: exercise ?? this.exercise,
    assignedProfileId: assignedProfileId.present
        ? assignedProfileId.value
        : this.assignedProfileId,
  );
  MathTask copyWithCompanion(MathTasksCompanion data) {
    return MathTask(
      id: data.id.present ? data.id.value : this.id,
      grade: data.grade.present ? data.grade.value : this.grade,
      subject: data.subject.present ? data.subject.value : this.subject,
      title: data.title.present ? data.title.value : this.title,
      exercise: data.exercise.present ? data.exercise.value : this.exercise,
      assignedProfileId: data.assignedProfileId.present
          ? data.assignedProfileId.value
          : this.assignedProfileId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MathTask(')
          ..write('id: $id, ')
          ..write('grade: $grade, ')
          ..write('subject: $subject, ')
          ..write('title: $title, ')
          ..write('exercise: $exercise, ')
          ..write('assignedProfileId: $assignedProfileId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, grade, subject, title, exercise, assignedProfileId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MathTask &&
          other.id == this.id &&
          other.grade == this.grade &&
          other.subject == this.subject &&
          other.title == this.title &&
          other.exercise == this.exercise &&
          other.assignedProfileId == this.assignedProfileId);
}

class MathTasksCompanion extends UpdateCompanion<MathTask> {
  final Value<int> id;
  final Value<int> grade;
  final Value<String> subject;
  final Value<String> title;
  final Value<String> exercise;
  final Value<int?> assignedProfileId;
  const MathTasksCompanion({
    this.id = const Value.absent(),
    this.grade = const Value.absent(),
    this.subject = const Value.absent(),
    this.title = const Value.absent(),
    this.exercise = const Value.absent(),
    this.assignedProfileId = const Value.absent(),
  });
  MathTasksCompanion.insert({
    this.id = const Value.absent(),
    required int grade,
    this.subject = const Value.absent(),
    required String title,
    required String exercise,
    this.assignedProfileId = const Value.absent(),
  }) : grade = Value(grade),
       title = Value(title),
       exercise = Value(exercise);
  static Insertable<MathTask> custom({
    Expression<int>? id,
    Expression<int>? grade,
    Expression<String>? subject,
    Expression<String>? title,
    Expression<String>? exercise,
    Expression<int>? assignedProfileId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (grade != null) 'grade': grade,
      if (subject != null) 'subject': subject,
      if (title != null) 'title': title,
      if (exercise != null) 'exercise': exercise,
      if (assignedProfileId != null) 'assigned_profile_id': assignedProfileId,
    });
  }

  MathTasksCompanion copyWith({
    Value<int>? id,
    Value<int>? grade,
    Value<String>? subject,
    Value<String>? title,
    Value<String>? exercise,
    Value<int?>? assignedProfileId,
  }) {
    return MathTasksCompanion(
      id: id ?? this.id,
      grade: grade ?? this.grade,
      subject: subject ?? this.subject,
      title: title ?? this.title,
      exercise: exercise ?? this.exercise,
      assignedProfileId: assignedProfileId ?? this.assignedProfileId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (grade.present) {
      map['grade'] = Variable<int>(grade.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (exercise.present) {
      map['exercise'] = Variable<String>(exercise.value);
    }
    if (assignedProfileId.present) {
      map['assigned_profile_id'] = Variable<int>(assignedProfileId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MathTasksCompanion(')
          ..write('id: $id, ')
          ..write('grade: $grade, ')
          ..write('subject: $subject, ')
          ..write('title: $title, ')
          ..write('exercise: $exercise, ')
          ..write('assignedProfileId: $assignedProfileId')
          ..write(')'))
        .toString();
  }
}

class $MathAnswersTable extends MathAnswers
    with TableInfo<$MathAnswersTable, MathAnswer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MathAnswersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<int> taskId = GeneratedColumn<int>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES math_tasks (id)',
    ),
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
  );
  static const VerificationMeta _responseMeta = const VerificationMeta(
    'response',
  );
  @override
  late final GeneratedColumn<String> response = GeneratedColumn<String>(
    'response',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 1500,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [taskId, profileId, response];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'math_answers';
  @override
  VerificationContext validateIntegrity(
    Insertable<MathAnswer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('response')) {
      context.handle(
        _responseMeta,
        response.isAcceptableOrUnknown(data['response']!, _responseMeta),
      );
    } else if (isInserting) {
      context.missing(_responseMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {taskId, profileId};
  @override
  MathAnswer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MathAnswer(
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}task_id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      response: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}response'],
      )!,
    );
  }

  @override
  $MathAnswersTable createAlias(String alias) {
    return $MathAnswersTable(attachedDatabase, alias);
  }
}

class MathAnswer extends DataClass implements Insertable<MathAnswer> {
  final int taskId;
  final int profileId;
  final String response;
  const MathAnswer({
    required this.taskId,
    required this.profileId,
    required this.response,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['task_id'] = Variable<int>(taskId);
    map['profile_id'] = Variable<int>(profileId);
    map['response'] = Variable<String>(response);
    return map;
  }

  MathAnswersCompanion toCompanion(bool nullToAbsent) {
    return MathAnswersCompanion(
      taskId: Value(taskId),
      profileId: Value(profileId),
      response: Value(response),
    );
  }

  factory MathAnswer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MathAnswer(
      taskId: serializer.fromJson<int>(json['taskId']),
      profileId: serializer.fromJson<int>(json['profileId']),
      response: serializer.fromJson<String>(json['response']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'taskId': serializer.toJson<int>(taskId),
      'profileId': serializer.toJson<int>(profileId),
      'response': serializer.toJson<String>(response),
    };
  }

  MathAnswer copyWith({int? taskId, int? profileId, String? response}) =>
      MathAnswer(
        taskId: taskId ?? this.taskId,
        profileId: profileId ?? this.profileId,
        response: response ?? this.response,
      );
  MathAnswer copyWithCompanion(MathAnswersCompanion data) {
    return MathAnswer(
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      response: data.response.present ? data.response.value : this.response,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MathAnswer(')
          ..write('taskId: $taskId, ')
          ..write('profileId: $profileId, ')
          ..write('response: $response')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(taskId, profileId, response);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MathAnswer &&
          other.taskId == this.taskId &&
          other.profileId == this.profileId &&
          other.response == this.response);
}

class MathAnswersCompanion extends UpdateCompanion<MathAnswer> {
  final Value<int> taskId;
  final Value<int> profileId;
  final Value<String> response;
  final Value<int> rowid;
  const MathAnswersCompanion({
    this.taskId = const Value.absent(),
    this.profileId = const Value.absent(),
    this.response = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MathAnswersCompanion.insert({
    required int taskId,
    required int profileId,
    required String response,
    this.rowid = const Value.absent(),
  }) : taskId = Value(taskId),
       profileId = Value(profileId),
       response = Value(response);
  static Insertable<MathAnswer> custom({
    Expression<int>? taskId,
    Expression<int>? profileId,
    Expression<String>? response,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (taskId != null) 'task_id': taskId,
      if (profileId != null) 'profile_id': profileId,
      if (response != null) 'response': response,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MathAnswersCompanion copyWith({
    Value<int>? taskId,
    Value<int>? profileId,
    Value<String>? response,
    Value<int>? rowid,
  }) {
    return MathAnswersCompanion(
      taskId: taskId ?? this.taskId,
      profileId: profileId ?? this.profileId,
      response: response ?? this.response,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (taskId.present) {
      map['task_id'] = Variable<int>(taskId.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (response.present) {
      map['response'] = Variable<String>(response.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MathAnswersCompanion(')
          ..write('taskId: $taskId, ')
          ..write('profileId: $profileId, ')
          ..write('response: $response, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $ActiveProfilesTable activeProfiles = $ActiveProfilesTable(this);
  late final $MissionProgressTable missionProgress = $MissionProgressTable(
    this,
  );
  late final $MathTasksTable mathTasks = $MathTasksTable(this);
  late final $MathAnswersTable mathAnswers = $MathAnswersTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    activeProfiles,
    missionProgress,
    mathTasks,
    mathAnswers,
  ];
}

typedef $$ProfilesTableCreateCompanionBuilder = ProfilesCompanion Function({
  Value<int> id,
  required String name,
});
typedef $$ProfilesTableUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<int> id,
  Value<String> name,
});

final class $$ProfilesTableReferences
    extends BaseReferences<_$AppDatabase, $ProfilesTable, Profile> {
  $$ProfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ActiveProfilesTable, List<ActiveProfile>>
  _activeProfilesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.activeProfiles,
    aliasName: 'profiles__id__active_profiles__profile_id',
  );

  $$ActiveProfilesTableProcessedTableManager get activeProfilesRefs {
    final manager = $$ActiveProfilesTableTableManager(
      $_db,
      $_db.activeProfiles,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_activeProfilesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MissionProgressTable, List<MissionProgressData>>
  _missionProgressRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.missionProgress,
    aliasName: 'profiles__id__mission_progress__profile_id',
  );

  $$MissionProgressTableProcessedTableManager get missionProgressRefs {
    final manager = $$MissionProgressTableTableManager(
      $_db,
      $_db.missionProgress,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _missionProgressRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MathTasksTable, List<MathTask>>
  _mathTasksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mathTasks,
    aliasName: 'profiles__id__math_tasks__assigned_profile_id',
  );

  $$MathTasksTableProcessedTableManager get mathTasksRefs {
    final manager = $$MathTasksTableTableManager(
      $_db,
      $_db.mathTasks,
    ).filter((f) => f.assignedProfileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mathTasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MathAnswersTable, List<MathAnswer>>
  _mathAnswersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mathAnswers,
    aliasName: 'profiles__id__math_answers__profile_id',
  );

  $$MathAnswersTableProcessedTableManager get mathAnswersRefs {
    final manager = $$MathAnswersTableTableManager(
      $_db,
      $_db.mathAnswers,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mathAnswersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> activeProfilesRefs(
    Expression<bool> Function($$ActiveProfilesTableFilterComposer f) f,
  ) {
    final $$ActiveProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activeProfiles,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActiveProfilesTableFilterComposer(
            $db: $db,
            $table: $db.activeProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> missionProgressRefs(
    Expression<bool> Function($$MissionProgressTableFilterComposer f) f,
  ) {
    final $$MissionProgressTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.missionProgress,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MissionProgressTableFilterComposer(
            $db: $db,
            $table: $db.missionProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mathTasksRefs(
    Expression<bool> Function($$MathTasksTableFilterComposer f) f,
  ) {
    final $$MathTasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mathTasks,
      getReferencedColumn: (t) => t.assignedProfileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MathTasksTableFilterComposer(
            $db: $db,
            $table: $db.mathTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mathAnswersRefs(
    Expression<bool> Function($$MathAnswersTableFilterComposer f) f,
  ) {
    final $$MathAnswersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mathAnswers,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MathAnswersTableFilterComposer(
            $db: $db,
            $table: $db.mathAnswers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> activeProfilesRefs<T extends Object>(
    Expression<T> Function($$ActiveProfilesTableAnnotationComposer a) f,
  ) {
    final $$ActiveProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activeProfiles,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActiveProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.activeProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> missionProgressRefs<T extends Object>(
    Expression<T> Function($$MissionProgressTableAnnotationComposer a) f,
  ) {
    final $$MissionProgressTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.missionProgress,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MissionProgressTableAnnotationComposer(
            $db: $db,
            $table: $db.missionProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> mathTasksRefs<T extends Object>(
    Expression<T> Function($$MathTasksTableAnnotationComposer a) f,
  ) {
    final $$MathTasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mathTasks,
      getReferencedColumn: (t) => t.assignedProfileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MathTasksTableAnnotationComposer(
            $db: $db,
            $table: $db.mathTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> mathAnswersRefs<T extends Object>(
    Expression<T> Function($$MathAnswersTableAnnotationComposer a) f,
  ) {
    final $$MathAnswersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mathAnswers,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MathAnswersTableAnnotationComposer(
            $db: $db,
            $table: $db.mathAnswers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilesTable,
          Profile,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (Profile, $$ProfilesTableReferences),
          Profile,
          PrefetchHooks Function({
            bool activeProfilesRefs,
            bool missionProgressRefs,
            bool mathTasksRefs,
            bool mathAnswersRefs,
          })
        > {
  $$ProfilesTableTableManager(_$AppDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
          }) => ProfilesCompanion(id: id, name: name),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
          }) => ProfilesCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, Profile>(table),
                  $$ProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                activeProfilesRefs = false,
                missionProgressRefs = false,
                mathTasksRefs = false,
                mathAnswersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (activeProfilesRefs) db.activeProfiles,
                    if (missionProgressRefs) db.missionProgress,
                    if (mathTasksRefs) db.mathTasks,
                    if (mathAnswersRefs) db.mathAnswers,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (activeProfilesRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          ActiveProfile,
                          $ActiveProfilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._activeProfilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).activeProfilesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (missionProgressRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          MissionProgressData,
                          $MissionProgressTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._missionProgressRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).missionProgressRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (mathTasksRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          MathTask,
                          $MathTasksTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._mathTasksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).mathTasksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'assigned_profile_id',
                          typedResults: items,
                        ),
                      if (mathAnswersRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          MathAnswer,
                          $MathAnswersTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._mathAnswersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).mathAnswersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilesTable,
      Profile,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (Profile, $$ProfilesTableReferences),
      Profile,
      PrefetchHooks Function({
        bool activeProfilesRefs,
        bool missionProgressRefs,
        bool mathTasksRefs,
        bool mathAnswersRefs,
      })
    >;
typedef $$ActiveProfilesTableCreateCompanionBuilder =
    ActiveProfilesCompanion Function({Value<int> slot, required int profileId});
typedef $$ActiveProfilesTableUpdateCompanionBuilder =
    ActiveProfilesCompanion Function({Value<int> slot, Value<int> profileId});

final class $$ActiveProfilesTableReferences
    extends BaseReferences<_$AppDatabase, $ActiveProfilesTable, ActiveProfile> {
  $$ActiveProfilesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('active_profiles__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ActiveProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ActiveProfilesTable> {
  $$ActiveProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActiveProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ActiveProfilesTable> {
  $$ActiveProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActiveProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActiveProfilesTable> {
  $$ActiveProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActiveProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActiveProfilesTable,
          ActiveProfile,
          $$ActiveProfilesTableFilterComposer,
          $$ActiveProfilesTableOrderingComposer,
          $$ActiveProfilesTableAnnotationComposer,
          $$ActiveProfilesTableCreateCompanionBuilder,
          $$ActiveProfilesTableUpdateCompanionBuilder,
          (ActiveProfile, $$ActiveProfilesTableReferences),
          ActiveProfile,
          PrefetchHooks Function({bool profileId})
        > {
  $$ActiveProfilesTableTableManager(
    _$AppDatabase db,
    $ActiveProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActiveProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActiveProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActiveProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> slot = const Value.absent(),
            Value<int> profileId = const Value.absent(),
          }) => ActiveProfilesCompanion(slot: slot, profileId: profileId),
          createCompanionCallback:
              ({
                Value<int> slot = const Value.absent(),
                required int profileId,
              }) => ActiveProfilesCompanion.insert(
                slot: slot,
                profileId: profileId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActiveProfilesTable, ActiveProfile>(table),
                  $$ActiveProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$ActiveProfilesTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$ActiveProfilesTableReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ActiveProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActiveProfilesTable,
      ActiveProfile,
      $$ActiveProfilesTableFilterComposer,
      $$ActiveProfilesTableOrderingComposer,
      $$ActiveProfilesTableAnnotationComposer,
      $$ActiveProfilesTableCreateCompanionBuilder,
      $$ActiveProfilesTableUpdateCompanionBuilder,
      (ActiveProfile, $$ActiveProfilesTableReferences),
      ActiveProfile,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$MissionProgressTableCreateCompanionBuilder =
    MissionProgressCompanion Function({
      required int profileId,
      required String missionId,
      required int contentVersion,
      required int challengesCompleted,
      required int attempts,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });
typedef $$MissionProgressTableUpdateCompanionBuilder =
    MissionProgressCompanion Function({
      Value<int> profileId,
      Value<String> missionId,
      Value<int> contentVersion,
      Value<int> challengesCompleted,
      Value<int> attempts,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });

final class $$MissionProgressTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MissionProgressTable,
          MissionProgressData
        > {
  $$MissionProgressTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('mission_progress__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MissionProgressTableFilterComposer
    extends Composer<_$AppDatabase, $MissionProgressTable> {
  $$MissionProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get missionId => $composableBuilder(
    column: $table.missionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get challengesCompleted => $composableBuilder(
    column: $table.challengesCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MissionProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $MissionProgressTable> {
  $$MissionProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get missionId => $composableBuilder(
    column: $table.missionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get challengesCompleted => $composableBuilder(
    column: $table.challengesCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MissionProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $MissionProgressTable> {
  $$MissionProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get missionId =>
      $composableBuilder(column: $table.missionId, builder: (column) => column);

  GeneratedColumn<int> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get challengesCompleted => $composableBuilder(
    column: $table.challengesCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MissionProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MissionProgressTable,
          MissionProgressData,
          $$MissionProgressTableFilterComposer,
          $$MissionProgressTableOrderingComposer,
          $$MissionProgressTableAnnotationComposer,
          $$MissionProgressTableCreateCompanionBuilder,
          $$MissionProgressTableUpdateCompanionBuilder,
          (MissionProgressData, $$MissionProgressTableReferences),
          MissionProgressData,
          PrefetchHooks Function({bool profileId})
        > {
  $$MissionProgressTableTableManager(
    _$AppDatabase db,
    $MissionProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MissionProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MissionProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MissionProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<String> missionId = const Value.absent(),
                Value<int> contentVersion = const Value.absent(),
                Value<int> challengesCompleted = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MissionProgressCompanion(
                profileId: profileId,
                missionId: missionId,
                contentVersion: contentVersion,
                challengesCompleted: challengesCompleted,
                attempts: attempts,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int profileId,
                required String missionId,
                required int contentVersion,
                required int challengesCompleted,
                required int attempts,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MissionProgressCompanion.insert(
                profileId: profileId,
                missionId: missionId,
                contentVersion: contentVersion,
                challengesCompleted: challengesCompleted,
                attempts: attempts,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MissionProgressTable, MissionProgressData>(
                    table,
                  ),
                  $$MissionProgressTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$MissionProgressTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$MissionProgressTableReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MissionProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MissionProgressTable,
      MissionProgressData,
      $$MissionProgressTableFilterComposer,
      $$MissionProgressTableOrderingComposer,
      $$MissionProgressTableAnnotationComposer,
      $$MissionProgressTableCreateCompanionBuilder,
      $$MissionProgressTableUpdateCompanionBuilder,
      (MissionProgressData, $$MissionProgressTableReferences),
      MissionProgressData,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$MathTasksTableCreateCompanionBuilder = MathTasksCompanion Function({
  Value<int> id,
  required int grade,
  Value<String> subject,
  required String title,
  required String exercise,
  Value<int?> assignedProfileId,
});
typedef $$MathTasksTableUpdateCompanionBuilder = MathTasksCompanion Function({
  Value<int> id,
  Value<int> grade,
  Value<String> subject,
  Value<String> title,
  Value<String> exercise,
  Value<int?> assignedProfileId,
});

final class $$MathTasksTableReferences
    extends BaseReferences<_$AppDatabase, $MathTasksTable, MathTask> {
  $$MathTasksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _assignedProfileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('math_tasks__assigned_profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager? get assignedProfileId {
    final $_column = $_itemColumn<int>('assigned_profile_id');
    if ($_column == null) return null;
    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assignedProfileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MathAnswersTable, List<MathAnswer>>
  _mathAnswersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mathAnswers,
    aliasName: 'math_tasks__id__math_answers__task_id',
  );

  $$MathAnswersTableProcessedTableManager get mathAnswersRefs {
    final manager = $$MathAnswersTableTableManager(
      $_db,
      $_db.mathAnswers,
    ).filter((f) => f.taskId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mathAnswersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MathTasksTableFilterComposer
    extends Composer<_$AppDatabase, $MathTasksTable> {
  $$MathTasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get assignedProfileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assignedProfileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> mathAnswersRefs(
    Expression<bool> Function($$MathAnswersTableFilterComposer f) f,
  ) {
    final $$MathAnswersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mathAnswers,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MathAnswersTableFilterComposer(
            $db: $db,
            $table: $db.mathAnswers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MathTasksTableOrderingComposer
    extends Composer<_$AppDatabase, $MathTasksTable> {
  $$MathTasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get assignedProfileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assignedProfileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MathTasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $MathTasksTable> {
  $$MathTasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get exercise =>
      $composableBuilder(column: $table.exercise, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get assignedProfileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assignedProfileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> mathAnswersRefs<T extends Object>(
    Expression<T> Function($$MathAnswersTableAnnotationComposer a) f,
  ) {
    final $$MathAnswersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mathAnswers,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MathAnswersTableAnnotationComposer(
            $db: $db,
            $table: $db.mathAnswers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MathTasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MathTasksTable,
          MathTask,
          $$MathTasksTableFilterComposer,
          $$MathTasksTableOrderingComposer,
          $$MathTasksTableAnnotationComposer,
          $$MathTasksTableCreateCompanionBuilder,
          $$MathTasksTableUpdateCompanionBuilder,
          (MathTask, $$MathTasksTableReferences),
          MathTask,
          PrefetchHooks Function({bool assignedProfileId, bool mathAnswersRefs})
        > {
  $$MathTasksTableTableManager(_$AppDatabase db, $MathTasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MathTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MathTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MathTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> grade = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> exercise = const Value.absent(),
                Value<int?> assignedProfileId = const Value.absent(),
              }) => MathTasksCompanion(
                id: id,
                grade: grade,
                subject: subject,
                title: title,
                exercise: exercise,
                assignedProfileId: assignedProfileId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int grade,
                Value<String> subject = const Value.absent(),
                required String title,
                required String exercise,
                Value<int?> assignedProfileId = const Value.absent(),
              }) => MathTasksCompanion.insert(
                id: id,
                grade: grade,
                subject: subject,
                title: title,
                exercise: exercise,
                assignedProfileId: assignedProfileId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MathTasksTable, MathTask>(table),
                  $$MathTasksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({assignedProfileId = false, mathAnswersRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (mathAnswersRefs) db.mathAnswers,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (assignedProfileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.assignedProfileId,
                            referencedTable: $$MathTasksTableReferences
                                ._assignedProfileIdTable(db),
                            referencedColumn: $$MathTasksTableReferences
                                ._assignedProfileIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (mathAnswersRefs)
                        await $_getPrefetchedDataByColumns<
                          MathTask,
                          $MathTasksTable,
                          MathAnswer,
                          $MathAnswersTable
                        >(
                          currentTable: table,
                          referencedTable: $$MathTasksTableReferences
                              ._mathAnswersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MathTasksTableReferences(
                                db,
                                table,
                                p0,
                              ).mathAnswersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'task_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MathTasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MathTasksTable,
      MathTask,
      $$MathTasksTableFilterComposer,
      $$MathTasksTableOrderingComposer,
      $$MathTasksTableAnnotationComposer,
      $$MathTasksTableCreateCompanionBuilder,
      $$MathTasksTableUpdateCompanionBuilder,
      (MathTask, $$MathTasksTableReferences),
      MathTask,
      PrefetchHooks Function({bool assignedProfileId, bool mathAnswersRefs})
    >;
typedef $$MathAnswersTableCreateCompanionBuilder =
    MathAnswersCompanion Function({
      required int taskId,
      required int profileId,
      required String response,
      Value<int> rowid,
    });
typedef $$MathAnswersTableUpdateCompanionBuilder =
    MathAnswersCompanion Function({
      Value<int> taskId,
      Value<int> profileId,
      Value<String> response,
      Value<int> rowid,
    });

final class $$MathAnswersTableReferences
    extends BaseReferences<_$AppDatabase, $MathAnswersTable, MathAnswer> {
  $$MathAnswersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MathTasksTable _taskIdTable(_$AppDatabase db) =>
      db.mathTasks.createAlias('math_answers__task_id__math_tasks__id');

  $$MathTasksTableProcessedTableManager get taskId {
    final $_column = $_itemColumn<int>('task_id')!;

    final manager = $$MathTasksTableTableManager(
      $_db,
      $_db.mathTasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_taskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('math_answers__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MathAnswersTableFilterComposer
    extends Composer<_$AppDatabase, $MathAnswersTable> {
  $$MathAnswersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get response => $composableBuilder(
    column: $table.response,
    builder: (column) => ColumnFilters(column),
  );

  $$MathTasksTableFilterComposer get taskId {
    final $$MathTasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.mathTasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MathTasksTableFilterComposer(
            $db: $db,
            $table: $db.mathTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MathAnswersTableOrderingComposer
    extends Composer<_$AppDatabase, $MathAnswersTable> {
  $$MathAnswersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get response => $composableBuilder(
    column: $table.response,
    builder: (column) => ColumnOrderings(column),
  );

  $$MathTasksTableOrderingComposer get taskId {
    final $$MathTasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.mathTasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MathTasksTableOrderingComposer(
            $db: $db,
            $table: $db.mathTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MathAnswersTableAnnotationComposer
    extends Composer<_$AppDatabase, $MathAnswersTable> {
  $$MathAnswersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get response =>
      $composableBuilder(column: $table.response, builder: (column) => column);

  $$MathTasksTableAnnotationComposer get taskId {
    final $$MathTasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.mathTasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MathTasksTableAnnotationComposer(
            $db: $db,
            $table: $db.mathTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MathAnswersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MathAnswersTable,
          MathAnswer,
          $$MathAnswersTableFilterComposer,
          $$MathAnswersTableOrderingComposer,
          $$MathAnswersTableAnnotationComposer,
          $$MathAnswersTableCreateCompanionBuilder,
          $$MathAnswersTableUpdateCompanionBuilder,
          (MathAnswer, $$MathAnswersTableReferences),
          MathAnswer,
          PrefetchHooks Function({bool taskId, bool profileId})
        > {
  $$MathAnswersTableTableManager(_$AppDatabase db, $MathAnswersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MathAnswersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MathAnswersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MathAnswersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> taskId = const Value.absent(),
                Value<int> profileId = const Value.absent(),
                Value<String> response = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MathAnswersCompanion(
                taskId: taskId,
                profileId: profileId,
                response: response,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int taskId,
                required int profileId,
                required String response,
                Value<int> rowid = const Value.absent(),
              }) => MathAnswersCompanion.insert(
                taskId: taskId,
                profileId: profileId,
                response: response,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MathAnswersTable, MathAnswer>(table),
                  $$MathAnswersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({taskId = false, profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (taskId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.taskId,
                        referencedTable: $$MathAnswersTableReferences
                            ._taskIdTable(db),
                        referencedColumn: $$MathAnswersTableReferences
                            ._taskIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$MathAnswersTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$MathAnswersTableReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MathAnswersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MathAnswersTable,
      MathAnswer,
      $$MathAnswersTableFilterComposer,
      $$MathAnswersTableOrderingComposer,
      $$MathAnswersTableAnnotationComposer,
      $$MathAnswersTableCreateCompanionBuilder,
      $$MathAnswersTableUpdateCompanionBuilder,
      (MathAnswer, $$MathAnswersTableReferences),
      MathAnswer,
      PrefetchHooks Function({bool taskId, bool profileId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$ActiveProfilesTableTableManager get activeProfiles =>
      $$ActiveProfilesTableTableManager(_db, _db.activeProfiles);
  $$MissionProgressTableTableManager get missionProgress =>
      $$MissionProgressTableTableManager(_db, _db.missionProgress);
  $$MathTasksTableTableManager get mathTasks =>
      $$MathTasksTableTableManager(_db, _db.mathTasks);
  $$MathAnswersTableTableManager get mathAnswers =>
      $$MathAnswersTableTableManager(_db, _db.mathAnswers);
}
