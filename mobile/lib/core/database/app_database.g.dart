// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalUsersTable extends LocalUsers
    with TableInfo<$LocalUsersTable, LocalUser> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalUsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _handleMeta = const VerificationMeta('handle');
  @override
  late final GeneratedColumn<String> handle = GeneratedColumn<String>(
    'handle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bioMeta = const VerificationMeta('bio');
  @override
  late final GeneratedColumn<String> bio = GeneratedColumn<String>(
    'bio',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _specialtyMeta = const VerificationMeta(
    'specialty',
  );
  @override
  late final GeneratedColumn<String> specialty = GeneratedColumn<String>(
    'specialty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('general'),
  );
  static const VerificationMeta _avatarPresetMeta = const VerificationMeta(
    'avatarPreset',
  );
  @override
  late final GeneratedColumn<String> avatarPreset = GeneratedColumn<String>(
    'avatar_preset',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarUrlMeta = const VerificationMeta(
    'avatarUrl',
  );
  @override
  late final GeneratedColumn<String> avatarUrl = GeneratedColumn<String>(
    'avatar_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birthDateIsoMeta = const VerificationMeta(
    'birthDateIso',
  );
  @override
  late final GeneratedColumn<String> birthDateIso = GeneratedColumn<String>(
    'birth_date_iso',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _biologicalSexMeta = const VerificationMeta(
    'biologicalSex',
  );
  @override
  late final GeneratedColumn<String> biologicalSex = GeneratedColumn<String>(
    'biological_sex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightCmMeta = const VerificationMeta(
    'heightCm',
  );
  @override
  late final GeneratedColumn<double> heightCm = GeneratedColumn<double>(
    'height_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startWeightKgMeta = const VerificationMeta(
    'startWeightKg',
  );
  @override
  late final GeneratedColumn<double> startWeightKg = GeneratedColumn<double>(
    'start_weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goalWeightKgMeta = const VerificationMeta(
    'goalWeightKg',
  );
  @override
  late final GeneratedColumn<double> goalWeightKg = GeneratedColumn<double>(
    'goal_weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planTierMeta = const VerificationMeta(
    'planTier',
  );
  @override
  late final GeneratedColumn<String> planTier = GeneratedColumn<String>(
    'plan_tier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('free'),
  );
  static const VerificationMeta _maxCustomExercisesMeta =
      const VerificationMeta('maxCustomExercises');
  @override
  late final GeneratedColumn<int> maxCustomExercises = GeneratedColumn<int>(
    'max_custom_exercises',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(6),
  );
  static const VerificationMeta _maxCustomWorkoutsMeta = const VerificationMeta(
    'maxCustomWorkouts',
  );
  @override
  late final GeneratedColumn<int> maxCustomWorkouts = GeneratedColumn<int>(
    'max_custom_workouts',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(4),
  );
  static const VerificationMeta _entitlementValidUntilMsMeta =
      const VerificationMeta('entitlementValidUntilMs');
  @override
  late final GeneratedColumn<int> entitlementValidUntilMs =
      GeneratedColumn<int>(
        'entitlement_valid_until_ms',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    email,
    handle,
    displayName,
    bio,
    specialty,
    avatarPreset,
    avatarUrl,
    birthDateIso,
    biologicalSex,
    heightCm,
    startWeightKg,
    goalWeightKg,
    planTier,
    maxCustomExercises,
    maxCustomWorkouts,
    entitlementValidUntilMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_users';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalUser> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('handle')) {
      context.handle(
        _handleMeta,
        handle.isAcceptableOrUnknown(data['handle']!, _handleMeta),
      );
    } else if (isInserting) {
      context.missing(_handleMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('bio')) {
      context.handle(
        _bioMeta,
        bio.isAcceptableOrUnknown(data['bio']!, _bioMeta),
      );
    }
    if (data.containsKey('specialty')) {
      context.handle(
        _specialtyMeta,
        specialty.isAcceptableOrUnknown(data['specialty']!, _specialtyMeta),
      );
    }
    if (data.containsKey('avatar_preset')) {
      context.handle(
        _avatarPresetMeta,
        avatarPreset.isAcceptableOrUnknown(
          data['avatar_preset']!,
          _avatarPresetMeta,
        ),
      );
    }
    if (data.containsKey('avatar_url')) {
      context.handle(
        _avatarUrlMeta,
        avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta),
      );
    }
    if (data.containsKey('birth_date_iso')) {
      context.handle(
        _birthDateIsoMeta,
        birthDateIso.isAcceptableOrUnknown(
          data['birth_date_iso']!,
          _birthDateIsoMeta,
        ),
      );
    }
    if (data.containsKey('biological_sex')) {
      context.handle(
        _biologicalSexMeta,
        biologicalSex.isAcceptableOrUnknown(
          data['biological_sex']!,
          _biologicalSexMeta,
        ),
      );
    }
    if (data.containsKey('height_cm')) {
      context.handle(
        _heightCmMeta,
        heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta),
      );
    }
    if (data.containsKey('start_weight_kg')) {
      context.handle(
        _startWeightKgMeta,
        startWeightKg.isAcceptableOrUnknown(
          data['start_weight_kg']!,
          _startWeightKgMeta,
        ),
      );
    }
    if (data.containsKey('goal_weight_kg')) {
      context.handle(
        _goalWeightKgMeta,
        goalWeightKg.isAcceptableOrUnknown(
          data['goal_weight_kg']!,
          _goalWeightKgMeta,
        ),
      );
    }
    if (data.containsKey('plan_tier')) {
      context.handle(
        _planTierMeta,
        planTier.isAcceptableOrUnknown(data['plan_tier']!, _planTierMeta),
      );
    }
    if (data.containsKey('max_custom_exercises')) {
      context.handle(
        _maxCustomExercisesMeta,
        maxCustomExercises.isAcceptableOrUnknown(
          data['max_custom_exercises']!,
          _maxCustomExercisesMeta,
        ),
      );
    }
    if (data.containsKey('max_custom_workouts')) {
      context.handle(
        _maxCustomWorkoutsMeta,
        maxCustomWorkouts.isAcceptableOrUnknown(
          data['max_custom_workouts']!,
          _maxCustomWorkoutsMeta,
        ),
      );
    }
    if (data.containsKey('entitlement_valid_until_ms')) {
      context.handle(
        _entitlementValidUntilMsMeta,
        entitlementValidUntilMs.isAcceptableOrUnknown(
          data['entitlement_valid_until_ms']!,
          _entitlementValidUntilMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalUser map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalUser(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      handle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}handle'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      bio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bio'],
      )!,
      specialty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}specialty'],
      )!,
      avatarPreset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_preset'],
      ),
      avatarUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_url'],
      ),
      birthDateIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}birth_date_iso'],
      ),
      biologicalSex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}biological_sex'],
      ),
      heightCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height_cm'],
      ),
      startWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_weight_kg'],
      ),
      goalWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}goal_weight_kg'],
      ),
      planTier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_tier'],
      )!,
      maxCustomExercises: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_custom_exercises'],
      ),
      maxCustomWorkouts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_custom_workouts'],
      ),
      entitlementValidUntilMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entitlement_valid_until_ms'],
      ),
    );
  }

  @override
  $LocalUsersTable createAlias(String alias) {
    return $LocalUsersTable(attachedDatabase, alias);
  }
}

class LocalUser extends DataClass implements Insertable<LocalUser> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String email;
  final String handle;
  final String displayName;
  final String bio;
  final String specialty;
  final String? avatarPreset;
  final String? avatarUrl;
  final String? birthDateIso;
  final String? biologicalSex;
  final double? heightCm;
  final double? startWeightKg;
  final double? goalWeightKg;
  final String planTier;
  final int? maxCustomExercises;
  final int? maxCustomWorkouts;
  final int? entitlementValidUntilMs;
  const LocalUser({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    required this.email,
    required this.handle,
    required this.displayName,
    required this.bio,
    required this.specialty,
    this.avatarPreset,
    this.avatarUrl,
    this.birthDateIso,
    this.biologicalSex,
    this.heightCm,
    this.startWeightKg,
    this.goalWeightKg,
    required this.planTier,
    this.maxCustomExercises,
    this.maxCustomWorkouts,
    this.entitlementValidUntilMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    map['email'] = Variable<String>(email);
    map['handle'] = Variable<String>(handle);
    map['display_name'] = Variable<String>(displayName);
    map['bio'] = Variable<String>(bio);
    map['specialty'] = Variable<String>(specialty);
    if (!nullToAbsent || avatarPreset != null) {
      map['avatar_preset'] = Variable<String>(avatarPreset);
    }
    if (!nullToAbsent || avatarUrl != null) {
      map['avatar_url'] = Variable<String>(avatarUrl);
    }
    if (!nullToAbsent || birthDateIso != null) {
      map['birth_date_iso'] = Variable<String>(birthDateIso);
    }
    if (!nullToAbsent || biologicalSex != null) {
      map['biological_sex'] = Variable<String>(biologicalSex);
    }
    if (!nullToAbsent || heightCm != null) {
      map['height_cm'] = Variable<double>(heightCm);
    }
    if (!nullToAbsent || startWeightKg != null) {
      map['start_weight_kg'] = Variable<double>(startWeightKg);
    }
    if (!nullToAbsent || goalWeightKg != null) {
      map['goal_weight_kg'] = Variable<double>(goalWeightKg);
    }
    map['plan_tier'] = Variable<String>(planTier);
    if (!nullToAbsent || maxCustomExercises != null) {
      map['max_custom_exercises'] = Variable<int>(maxCustomExercises);
    }
    if (!nullToAbsent || maxCustomWorkouts != null) {
      map['max_custom_workouts'] = Variable<int>(maxCustomWorkouts);
    }
    if (!nullToAbsent || entitlementValidUntilMs != null) {
      map['entitlement_valid_until_ms'] = Variable<int>(
        entitlementValidUntilMs,
      );
    }
    return map;
  }

  LocalUsersCompanion toCompanion(bool nullToAbsent) {
    return LocalUsersCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      email: Value(email),
      handle: Value(handle),
      displayName: Value(displayName),
      bio: Value(bio),
      specialty: Value(specialty),
      avatarPreset: avatarPreset == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarPreset),
      avatarUrl: avatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarUrl),
      birthDateIso: birthDateIso == null && nullToAbsent
          ? const Value.absent()
          : Value(birthDateIso),
      biologicalSex: biologicalSex == null && nullToAbsent
          ? const Value.absent()
          : Value(biologicalSex),
      heightCm: heightCm == null && nullToAbsent
          ? const Value.absent()
          : Value(heightCm),
      startWeightKg: startWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(startWeightKg),
      goalWeightKg: goalWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(goalWeightKg),
      planTier: Value(planTier),
      maxCustomExercises: maxCustomExercises == null && nullToAbsent
          ? const Value.absent()
          : Value(maxCustomExercises),
      maxCustomWorkouts: maxCustomWorkouts == null && nullToAbsent
          ? const Value.absent()
          : Value(maxCustomWorkouts),
      entitlementValidUntilMs: entitlementValidUntilMs == null && nullToAbsent
          ? const Value.absent()
          : Value(entitlementValidUntilMs),
    );
  }

  factory LocalUser.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalUser(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      email: serializer.fromJson<String>(json['email']),
      handle: serializer.fromJson<String>(json['handle']),
      displayName: serializer.fromJson<String>(json['displayName']),
      bio: serializer.fromJson<String>(json['bio']),
      specialty: serializer.fromJson<String>(json['specialty']),
      avatarPreset: serializer.fromJson<String?>(json['avatarPreset']),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
      birthDateIso: serializer.fromJson<String?>(json['birthDateIso']),
      biologicalSex: serializer.fromJson<String?>(json['biologicalSex']),
      heightCm: serializer.fromJson<double?>(json['heightCm']),
      startWeightKg: serializer.fromJson<double?>(json['startWeightKg']),
      goalWeightKg: serializer.fromJson<double?>(json['goalWeightKg']),
      planTier: serializer.fromJson<String>(json['planTier']),
      maxCustomExercises: serializer.fromJson<int?>(json['maxCustomExercises']),
      maxCustomWorkouts: serializer.fromJson<int?>(json['maxCustomWorkouts']),
      entitlementValidUntilMs: serializer.fromJson<int?>(
        json['entitlementValidUntilMs'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'email': serializer.toJson<String>(email),
      'handle': serializer.toJson<String>(handle),
      'displayName': serializer.toJson<String>(displayName),
      'bio': serializer.toJson<String>(bio),
      'specialty': serializer.toJson<String>(specialty),
      'avatarPreset': serializer.toJson<String?>(avatarPreset),
      'avatarUrl': serializer.toJson<String?>(avatarUrl),
      'birthDateIso': serializer.toJson<String?>(birthDateIso),
      'biologicalSex': serializer.toJson<String?>(biologicalSex),
      'heightCm': serializer.toJson<double?>(heightCm),
      'startWeightKg': serializer.toJson<double?>(startWeightKg),
      'goalWeightKg': serializer.toJson<double?>(goalWeightKg),
      'planTier': serializer.toJson<String>(planTier),
      'maxCustomExercises': serializer.toJson<int?>(maxCustomExercises),
      'maxCustomWorkouts': serializer.toJson<int?>(maxCustomWorkouts),
      'entitlementValidUntilMs': serializer.toJson<int?>(
        entitlementValidUntilMs,
      ),
    };
  }

  LocalUser copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    String? email,
    String? handle,
    String? displayName,
    String? bio,
    String? specialty,
    Value<String?> avatarPreset = const Value.absent(),
    Value<String?> avatarUrl = const Value.absent(),
    Value<String?> birthDateIso = const Value.absent(),
    Value<String?> biologicalSex = const Value.absent(),
    Value<double?> heightCm = const Value.absent(),
    Value<double?> startWeightKg = const Value.absent(),
    Value<double?> goalWeightKg = const Value.absent(),
    String? planTier,
    Value<int?> maxCustomExercises = const Value.absent(),
    Value<int?> maxCustomWorkouts = const Value.absent(),
    Value<int?> entitlementValidUntilMs = const Value.absent(),
  }) => LocalUser(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    email: email ?? this.email,
    handle: handle ?? this.handle,
    displayName: displayName ?? this.displayName,
    bio: bio ?? this.bio,
    specialty: specialty ?? this.specialty,
    avatarPreset: avatarPreset.present ? avatarPreset.value : this.avatarPreset,
    avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
    birthDateIso: birthDateIso.present ? birthDateIso.value : this.birthDateIso,
    biologicalSex: biologicalSex.present
        ? biologicalSex.value
        : this.biologicalSex,
    heightCm: heightCm.present ? heightCm.value : this.heightCm,
    startWeightKg: startWeightKg.present
        ? startWeightKg.value
        : this.startWeightKg,
    goalWeightKg: goalWeightKg.present ? goalWeightKg.value : this.goalWeightKg,
    planTier: planTier ?? this.planTier,
    maxCustomExercises: maxCustomExercises.present
        ? maxCustomExercises.value
        : this.maxCustomExercises,
    maxCustomWorkouts: maxCustomWorkouts.present
        ? maxCustomWorkouts.value
        : this.maxCustomWorkouts,
    entitlementValidUntilMs: entitlementValidUntilMs.present
        ? entitlementValidUntilMs.value
        : this.entitlementValidUntilMs,
  );
  LocalUser copyWithCompanion(LocalUsersCompanion data) {
    return LocalUser(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      email: data.email.present ? data.email.value : this.email,
      handle: data.handle.present ? data.handle.value : this.handle,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      bio: data.bio.present ? data.bio.value : this.bio,
      specialty: data.specialty.present ? data.specialty.value : this.specialty,
      avatarPreset: data.avatarPreset.present
          ? data.avatarPreset.value
          : this.avatarPreset,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      birthDateIso: data.birthDateIso.present
          ? data.birthDateIso.value
          : this.birthDateIso,
      biologicalSex: data.biologicalSex.present
          ? data.biologicalSex.value
          : this.biologicalSex,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      startWeightKg: data.startWeightKg.present
          ? data.startWeightKg.value
          : this.startWeightKg,
      goalWeightKg: data.goalWeightKg.present
          ? data.goalWeightKg.value
          : this.goalWeightKg,
      planTier: data.planTier.present ? data.planTier.value : this.planTier,
      maxCustomExercises: data.maxCustomExercises.present
          ? data.maxCustomExercises.value
          : this.maxCustomExercises,
      maxCustomWorkouts: data.maxCustomWorkouts.present
          ? data.maxCustomWorkouts.value
          : this.maxCustomWorkouts,
      entitlementValidUntilMs: data.entitlementValidUntilMs.present
          ? data.entitlementValidUntilMs.value
          : this.entitlementValidUntilMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalUser(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('email: $email, ')
          ..write('handle: $handle, ')
          ..write('displayName: $displayName, ')
          ..write('bio: $bio, ')
          ..write('specialty: $specialty, ')
          ..write('avatarPreset: $avatarPreset, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('birthDateIso: $birthDateIso, ')
          ..write('biologicalSex: $biologicalSex, ')
          ..write('heightCm: $heightCm, ')
          ..write('startWeightKg: $startWeightKg, ')
          ..write('goalWeightKg: $goalWeightKg, ')
          ..write('planTier: $planTier, ')
          ..write('maxCustomExercises: $maxCustomExercises, ')
          ..write('maxCustomWorkouts: $maxCustomWorkouts, ')
          ..write('entitlementValidUntilMs: $entitlementValidUntilMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    email,
    handle,
    displayName,
    bio,
    specialty,
    avatarPreset,
    avatarUrl,
    birthDateIso,
    biologicalSex,
    heightCm,
    startWeightKg,
    goalWeightKg,
    planTier,
    maxCustomExercises,
    maxCustomWorkouts,
    entitlementValidUntilMs,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalUser &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.email == this.email &&
          other.handle == this.handle &&
          other.displayName == this.displayName &&
          other.bio == this.bio &&
          other.specialty == this.specialty &&
          other.avatarPreset == this.avatarPreset &&
          other.avatarUrl == this.avatarUrl &&
          other.birthDateIso == this.birthDateIso &&
          other.biologicalSex == this.biologicalSex &&
          other.heightCm == this.heightCm &&
          other.startWeightKg == this.startWeightKg &&
          other.goalWeightKg == this.goalWeightKg &&
          other.planTier == this.planTier &&
          other.maxCustomExercises == this.maxCustomExercises &&
          other.maxCustomWorkouts == this.maxCustomWorkouts &&
          other.entitlementValidUntilMs == this.entitlementValidUntilMs);
}

class LocalUsersCompanion extends UpdateCompanion<LocalUser> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String> email;
  final Value<String> handle;
  final Value<String> displayName;
  final Value<String> bio;
  final Value<String> specialty;
  final Value<String?> avatarPreset;
  final Value<String?> avatarUrl;
  final Value<String?> birthDateIso;
  final Value<String?> biologicalSex;
  final Value<double?> heightCm;
  final Value<double?> startWeightKg;
  final Value<double?> goalWeightKg;
  final Value<String> planTier;
  final Value<int?> maxCustomExercises;
  final Value<int?> maxCustomWorkouts;
  final Value<int?> entitlementValidUntilMs;
  final Value<int> rowid;
  const LocalUsersCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.email = const Value.absent(),
    this.handle = const Value.absent(),
    this.displayName = const Value.absent(),
    this.bio = const Value.absent(),
    this.specialty = const Value.absent(),
    this.avatarPreset = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.birthDateIso = const Value.absent(),
    this.biologicalSex = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.startWeightKg = const Value.absent(),
    this.goalWeightKg = const Value.absent(),
    this.planTier = const Value.absent(),
    this.maxCustomExercises = const Value.absent(),
    this.maxCustomWorkouts = const Value.absent(),
    this.entitlementValidUntilMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalUsersCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    required String email,
    required String handle,
    required String displayName,
    this.bio = const Value.absent(),
    this.specialty = const Value.absent(),
    this.avatarPreset = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.birthDateIso = const Value.absent(),
    this.biologicalSex = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.startWeightKg = const Value.absent(),
    this.goalWeightKg = const Value.absent(),
    this.planTier = const Value.absent(),
    this.maxCustomExercises = const Value.absent(),
    this.maxCustomWorkouts = const Value.absent(),
    this.entitlementValidUntilMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       email = Value(email),
       handle = Value(handle),
       displayName = Value(displayName);
  static Insertable<LocalUser> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? email,
    Expression<String>? handle,
    Expression<String>? displayName,
    Expression<String>? bio,
    Expression<String>? specialty,
    Expression<String>? avatarPreset,
    Expression<String>? avatarUrl,
    Expression<String>? birthDateIso,
    Expression<String>? biologicalSex,
    Expression<double>? heightCm,
    Expression<double>? startWeightKg,
    Expression<double>? goalWeightKg,
    Expression<String>? planTier,
    Expression<int>? maxCustomExercises,
    Expression<int>? maxCustomWorkouts,
    Expression<int>? entitlementValidUntilMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (email != null) 'email': email,
      if (handle != null) 'handle': handle,
      if (displayName != null) 'display_name': displayName,
      if (bio != null) 'bio': bio,
      if (specialty != null) 'specialty': specialty,
      if (avatarPreset != null) 'avatar_preset': avatarPreset,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (birthDateIso != null) 'birth_date_iso': birthDateIso,
      if (biologicalSex != null) 'biological_sex': biologicalSex,
      if (heightCm != null) 'height_cm': heightCm,
      if (startWeightKg != null) 'start_weight_kg': startWeightKg,
      if (goalWeightKg != null) 'goal_weight_kg': goalWeightKg,
      if (planTier != null) 'plan_tier': planTier,
      if (maxCustomExercises != null)
        'max_custom_exercises': maxCustomExercises,
      if (maxCustomWorkouts != null) 'max_custom_workouts': maxCustomWorkouts,
      if (entitlementValidUntilMs != null)
        'entitlement_valid_until_ms': entitlementValidUntilMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalUsersCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String>? email,
    Value<String>? handle,
    Value<String>? displayName,
    Value<String>? bio,
    Value<String>? specialty,
    Value<String?>? avatarPreset,
    Value<String?>? avatarUrl,
    Value<String?>? birthDateIso,
    Value<String?>? biologicalSex,
    Value<double?>? heightCm,
    Value<double?>? startWeightKg,
    Value<double?>? goalWeightKg,
    Value<String>? planTier,
    Value<int?>? maxCustomExercises,
    Value<int?>? maxCustomWorkouts,
    Value<int?>? entitlementValidUntilMs,
    Value<int>? rowid,
  }) {
    return LocalUsersCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      email: email ?? this.email,
      handle: handle ?? this.handle,
      displayName: displayName ?? this.displayName,
      bio: bio ?? this.bio,
      specialty: specialty ?? this.specialty,
      avatarPreset: avatarPreset ?? this.avatarPreset,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      birthDateIso: birthDateIso ?? this.birthDateIso,
      biologicalSex: biologicalSex ?? this.biologicalSex,
      heightCm: heightCm ?? this.heightCm,
      startWeightKg: startWeightKg ?? this.startWeightKg,
      goalWeightKg: goalWeightKg ?? this.goalWeightKg,
      planTier: planTier ?? this.planTier,
      maxCustomExercises: maxCustomExercises ?? this.maxCustomExercises,
      maxCustomWorkouts: maxCustomWorkouts ?? this.maxCustomWorkouts,
      entitlementValidUntilMs:
          entitlementValidUntilMs ?? this.entitlementValidUntilMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (handle.present) {
      map['handle'] = Variable<String>(handle.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (bio.present) {
      map['bio'] = Variable<String>(bio.value);
    }
    if (specialty.present) {
      map['specialty'] = Variable<String>(specialty.value);
    }
    if (avatarPreset.present) {
      map['avatar_preset'] = Variable<String>(avatarPreset.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (birthDateIso.present) {
      map['birth_date_iso'] = Variable<String>(birthDateIso.value);
    }
    if (biologicalSex.present) {
      map['biological_sex'] = Variable<String>(biologicalSex.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<double>(heightCm.value);
    }
    if (startWeightKg.present) {
      map['start_weight_kg'] = Variable<double>(startWeightKg.value);
    }
    if (goalWeightKg.present) {
      map['goal_weight_kg'] = Variable<double>(goalWeightKg.value);
    }
    if (planTier.present) {
      map['plan_tier'] = Variable<String>(planTier.value);
    }
    if (maxCustomExercises.present) {
      map['max_custom_exercises'] = Variable<int>(maxCustomExercises.value);
    }
    if (maxCustomWorkouts.present) {
      map['max_custom_workouts'] = Variable<int>(maxCustomWorkouts.value);
    }
    if (entitlementValidUntilMs.present) {
      map['entitlement_valid_until_ms'] = Variable<int>(
        entitlementValidUntilMs.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalUsersCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('email: $email, ')
          ..write('handle: $handle, ')
          ..write('displayName: $displayName, ')
          ..write('bio: $bio, ')
          ..write('specialty: $specialty, ')
          ..write('avatarPreset: $avatarPreset, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('birthDateIso: $birthDateIso, ')
          ..write('biologicalSex: $biologicalSex, ')
          ..write('heightCm: $heightCm, ')
          ..write('startWeightKg: $startWeightKg, ')
          ..write('goalWeightKg: $goalWeightKg, ')
          ..write('planTier: $planTier, ')
          ..write('maxCustomExercises: $maxCustomExercises, ')
          ..write('maxCustomWorkouts: $maxCustomWorkouts, ')
          ..write('entitlementValidUntilMs: $entitlementValidUntilMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalUserPreferencesTable extends LocalUserPreferences
    with TableInfo<$LocalUserPreferencesTable, LocalUserPreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalUserPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightUnitMeta = const VerificationMeta(
    'weightUnit',
  );
  @override
  late final GeneratedColumn<String> weightUnit = GeneratedColumn<String>(
    'weight_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('kg'),
  );
  static const VerificationMeta _heightUnitMeta = const VerificationMeta(
    'heightUnit',
  );
  @override
  late final GeneratedColumn<String> heightUnit = GeneratedColumn<String>(
    'height_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('cm'),
  );
  static const VerificationMeta _foodUnitMeta = const VerificationMeta(
    'foodUnit',
  );
  @override
  late final GeneratedColumn<String> foodUnit = GeneratedColumn<String>(
    'food_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('g'),
  );
  static const VerificationMeta _energyUnitMeta = const VerificationMeta(
    'energyUnit',
  );
  @override
  late final GeneratedColumn<String> energyUnit = GeneratedColumn<String>(
    'energy_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('kcal'),
  );
  static const VerificationMeta _waterUnitMeta = const VerificationMeta(
    'waterUnit',
  );
  @override
  late final GeneratedColumn<String> waterUnit = GeneratedColumn<String>(
    'water_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('ml'),
  );
  static const VerificationMeta _timeFormatMeta = const VerificationMeta(
    'timeFormat',
  );
  @override
  late final GeneratedColumn<String> timeFormat = GeneratedColumn<String>(
    'time_format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('24h'),
  );
  static const VerificationMeta _weekStartMeta = const VerificationMeta(
    'weekStart',
  );
  @override
  late final GeneratedColumn<String> weekStart = GeneratedColumn<String>(
    'week_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('monday'),
  );
  static const VerificationMeta _decimalSeparatorMeta = const VerificationMeta(
    'decimalSeparator',
  );
  @override
  late final GeneratedColumn<String> decimalSeparator = GeneratedColumn<String>(
    'decimal_separator',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('comma'),
  );
  static const VerificationMeta _defaultWaterStepMlMeta =
      const VerificationMeta('defaultWaterStepMl');
  @override
  late final GeneratedColumn<int> defaultWaterStepMl = GeneratedColumn<int>(
    'default_water_step_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(250),
  );
  static const VerificationMeta _mealReminderEnabledMeta =
      const VerificationMeta('mealReminderEnabled');
  @override
  late final GeneratedColumn<bool> mealReminderEnabled = GeneratedColumn<bool>(
    'meal_reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("meal_reminder_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(false),
  );
  static const VerificationMeta _mealReminderTimeMeta = const VerificationMeta(
    'mealReminderTime',
  );
  @override
  late final GeneratedColumn<String> mealReminderTime = GeneratedColumn<String>(
    'meal_reminder_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('14:00'),
  );
  static const VerificationMeta _waterReminderEnabledMeta =
      const VerificationMeta('waterReminderEnabled');
  @override
  late final GeneratedColumn<bool> waterReminderEnabled = GeneratedColumn<bool>(
    'water_reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("water_reminder_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(false),
  );
  static const VerificationMeta _healthSyncEnabledMeta = const VerificationMeta(
    'healthSyncEnabled',
  );
  @override
  late final GeneratedColumn<bool> healthSyncEnabled = GeneratedColumn<bool>(
    'health_sync_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("health_sync_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    weightUnit,
    heightUnit,
    foodUnit,
    energyUnit,
    waterUnit,
    timeFormat,
    weekStart,
    decimalSeparator,
    defaultWaterStepMl,
    mealReminderEnabled,
    mealReminderTime,
    waterReminderEnabled,
    healthSyncEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_user_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalUserPreference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('weight_unit')) {
      context.handle(
        _weightUnitMeta,
        weightUnit.isAcceptableOrUnknown(data['weight_unit']!, _weightUnitMeta),
      );
    }
    if (data.containsKey('height_unit')) {
      context.handle(
        _heightUnitMeta,
        heightUnit.isAcceptableOrUnknown(data['height_unit']!, _heightUnitMeta),
      );
    }
    if (data.containsKey('food_unit')) {
      context.handle(
        _foodUnitMeta,
        foodUnit.isAcceptableOrUnknown(data['food_unit']!, _foodUnitMeta),
      );
    }
    if (data.containsKey('energy_unit')) {
      context.handle(
        _energyUnitMeta,
        energyUnit.isAcceptableOrUnknown(data['energy_unit']!, _energyUnitMeta),
      );
    }
    if (data.containsKey('water_unit')) {
      context.handle(
        _waterUnitMeta,
        waterUnit.isAcceptableOrUnknown(data['water_unit']!, _waterUnitMeta),
      );
    }
    if (data.containsKey('time_format')) {
      context.handle(
        _timeFormatMeta,
        timeFormat.isAcceptableOrUnknown(data['time_format']!, _timeFormatMeta),
      );
    }
    if (data.containsKey('week_start')) {
      context.handle(
        _weekStartMeta,
        weekStart.isAcceptableOrUnknown(data['week_start']!, _weekStartMeta),
      );
    }
    if (data.containsKey('decimal_separator')) {
      context.handle(
        _decimalSeparatorMeta,
        decimalSeparator.isAcceptableOrUnknown(
          data['decimal_separator']!,
          _decimalSeparatorMeta,
        ),
      );
    }
    if (data.containsKey('default_water_step_ml')) {
      context.handle(
        _defaultWaterStepMlMeta,
        defaultWaterStepMl.isAcceptableOrUnknown(
          data['default_water_step_ml']!,
          _defaultWaterStepMlMeta,
        ),
      );
    }
    if (data.containsKey('meal_reminder_enabled')) {
      context.handle(
        _mealReminderEnabledMeta,
        mealReminderEnabled.isAcceptableOrUnknown(
          data['meal_reminder_enabled']!,
          _mealReminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('meal_reminder_time')) {
      context.handle(
        _mealReminderTimeMeta,
        mealReminderTime.isAcceptableOrUnknown(
          data['meal_reminder_time']!,
          _mealReminderTimeMeta,
        ),
      );
    }
    if (data.containsKey('water_reminder_enabled')) {
      context.handle(
        _waterReminderEnabledMeta,
        waterReminderEnabled.isAcceptableOrUnknown(
          data['water_reminder_enabled']!,
          _waterReminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('health_sync_enabled')) {
      context.handle(
        _healthSyncEnabledMeta,
        healthSyncEnabled.isAcceptableOrUnknown(
          data['health_sync_enabled']!,
          _healthSyncEnabledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalUserPreference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalUserPreference(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      weightUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weight_unit'],
      )!,
      heightUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}height_unit'],
      )!,
      foodUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_unit'],
      )!,
      energyUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}energy_unit'],
      )!,
      waterUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}water_unit'],
      )!,
      timeFormat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_format'],
      )!,
      weekStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week_start'],
      )!,
      decimalSeparator: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decimal_separator'],
      )!,
      defaultWaterStepMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_water_step_ml'],
      )!,
      mealReminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}meal_reminder_enabled'],
      )!,
      mealReminderTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meal_reminder_time'],
      )!,
      waterReminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}water_reminder_enabled'],
      )!,
      healthSyncEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}health_sync_enabled'],
      )!,
    );
  }

  @override
  $LocalUserPreferencesTable createAlias(String alias) {
    return $LocalUserPreferencesTable(attachedDatabase, alias);
  }
}

class LocalUserPreference extends DataClass
    implements Insertable<LocalUserPreference> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String userId;
  final String weightUnit;
  final String heightUnit;
  final String foodUnit;
  final String energyUnit;
  final String waterUnit;
  final String timeFormat;
  final String weekStart;
  final String decimalSeparator;
  final int defaultWaterStepMl;
  final bool mealReminderEnabled;
  final String mealReminderTime;
  final bool waterReminderEnabled;
  final bool healthSyncEnabled;
  const LocalUserPreference({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    required this.userId,
    required this.weightUnit,
    required this.heightUnit,
    required this.foodUnit,
    required this.energyUnit,
    required this.waterUnit,
    required this.timeFormat,
    required this.weekStart,
    required this.decimalSeparator,
    required this.defaultWaterStepMl,
    required this.mealReminderEnabled,
    required this.mealReminderTime,
    required this.waterReminderEnabled,
    required this.healthSyncEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    map['user_id'] = Variable<String>(userId);
    map['weight_unit'] = Variable<String>(weightUnit);
    map['height_unit'] = Variable<String>(heightUnit);
    map['food_unit'] = Variable<String>(foodUnit);
    map['energy_unit'] = Variable<String>(energyUnit);
    map['water_unit'] = Variable<String>(waterUnit);
    map['time_format'] = Variable<String>(timeFormat);
    map['week_start'] = Variable<String>(weekStart);
    map['decimal_separator'] = Variable<String>(decimalSeparator);
    map['default_water_step_ml'] = Variable<int>(defaultWaterStepMl);
    map['meal_reminder_enabled'] = Variable<bool>(mealReminderEnabled);
    map['meal_reminder_time'] = Variable<String>(mealReminderTime);
    map['water_reminder_enabled'] = Variable<bool>(waterReminderEnabled);
    map['health_sync_enabled'] = Variable<bool>(healthSyncEnabled);
    return map;
  }

  LocalUserPreferencesCompanion toCompanion(bool nullToAbsent) {
    return LocalUserPreferencesCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      userId: Value(userId),
      weightUnit: Value(weightUnit),
      heightUnit: Value(heightUnit),
      foodUnit: Value(foodUnit),
      energyUnit: Value(energyUnit),
      waterUnit: Value(waterUnit),
      timeFormat: Value(timeFormat),
      weekStart: Value(weekStart),
      decimalSeparator: Value(decimalSeparator),
      defaultWaterStepMl: Value(defaultWaterStepMl),
      mealReminderEnabled: Value(mealReminderEnabled),
      mealReminderTime: Value(mealReminderTime),
      waterReminderEnabled: Value(waterReminderEnabled),
      healthSyncEnabled: Value(healthSyncEnabled),
    );
  }

  factory LocalUserPreference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalUserPreference(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      userId: serializer.fromJson<String>(json['userId']),
      weightUnit: serializer.fromJson<String>(json['weightUnit']),
      heightUnit: serializer.fromJson<String>(json['heightUnit']),
      foodUnit: serializer.fromJson<String>(json['foodUnit']),
      energyUnit: serializer.fromJson<String>(json['energyUnit']),
      waterUnit: serializer.fromJson<String>(json['waterUnit']),
      timeFormat: serializer.fromJson<String>(json['timeFormat']),
      weekStart: serializer.fromJson<String>(json['weekStart']),
      decimalSeparator: serializer.fromJson<String>(json['decimalSeparator']),
      defaultWaterStepMl: serializer.fromJson<int>(json['defaultWaterStepMl']),
      mealReminderEnabled: serializer.fromJson<bool>(
        json['mealReminderEnabled'],
      ),
      mealReminderTime: serializer.fromJson<String>(json['mealReminderTime']),
      waterReminderEnabled: serializer.fromJson<bool>(
        json['waterReminderEnabled'],
      ),
      healthSyncEnabled: serializer.fromJson<bool>(json['healthSyncEnabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'userId': serializer.toJson<String>(userId),
      'weightUnit': serializer.toJson<String>(weightUnit),
      'heightUnit': serializer.toJson<String>(heightUnit),
      'foodUnit': serializer.toJson<String>(foodUnit),
      'energyUnit': serializer.toJson<String>(energyUnit),
      'waterUnit': serializer.toJson<String>(waterUnit),
      'timeFormat': serializer.toJson<String>(timeFormat),
      'weekStart': serializer.toJson<String>(weekStart),
      'decimalSeparator': serializer.toJson<String>(decimalSeparator),
      'defaultWaterStepMl': serializer.toJson<int>(defaultWaterStepMl),
      'mealReminderEnabled': serializer.toJson<bool>(mealReminderEnabled),
      'mealReminderTime': serializer.toJson<String>(mealReminderTime),
      'waterReminderEnabled': serializer.toJson<bool>(waterReminderEnabled),
      'healthSyncEnabled': serializer.toJson<bool>(healthSyncEnabled),
    };
  }

  LocalUserPreference copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    String? userId,
    String? weightUnit,
    String? heightUnit,
    String? foodUnit,
    String? energyUnit,
    String? waterUnit,
    String? timeFormat,
    String? weekStart,
    String? decimalSeparator,
    int? defaultWaterStepMl,
    bool? mealReminderEnabled,
    String? mealReminderTime,
    bool? waterReminderEnabled,
    bool? healthSyncEnabled,
  }) => LocalUserPreference(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    userId: userId ?? this.userId,
    weightUnit: weightUnit ?? this.weightUnit,
    heightUnit: heightUnit ?? this.heightUnit,
    foodUnit: foodUnit ?? this.foodUnit,
    energyUnit: energyUnit ?? this.energyUnit,
    waterUnit: waterUnit ?? this.waterUnit,
    timeFormat: timeFormat ?? this.timeFormat,
    weekStart: weekStart ?? this.weekStart,
    decimalSeparator: decimalSeparator ?? this.decimalSeparator,
    defaultWaterStepMl: defaultWaterStepMl ?? this.defaultWaterStepMl,
    mealReminderEnabled: mealReminderEnabled ?? this.mealReminderEnabled,
    mealReminderTime: mealReminderTime ?? this.mealReminderTime,
    waterReminderEnabled: waterReminderEnabled ?? this.waterReminderEnabled,
    healthSyncEnabled: healthSyncEnabled ?? this.healthSyncEnabled,
  );
  LocalUserPreference copyWithCompanion(LocalUserPreferencesCompanion data) {
    return LocalUserPreference(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      userId: data.userId.present ? data.userId.value : this.userId,
      weightUnit: data.weightUnit.present
          ? data.weightUnit.value
          : this.weightUnit,
      heightUnit: data.heightUnit.present
          ? data.heightUnit.value
          : this.heightUnit,
      foodUnit: data.foodUnit.present ? data.foodUnit.value : this.foodUnit,
      energyUnit: data.energyUnit.present
          ? data.energyUnit.value
          : this.energyUnit,
      waterUnit: data.waterUnit.present ? data.waterUnit.value : this.waterUnit,
      timeFormat: data.timeFormat.present
          ? data.timeFormat.value
          : this.timeFormat,
      weekStart: data.weekStart.present ? data.weekStart.value : this.weekStart,
      decimalSeparator: data.decimalSeparator.present
          ? data.decimalSeparator.value
          : this.decimalSeparator,
      defaultWaterStepMl: data.defaultWaterStepMl.present
          ? data.defaultWaterStepMl.value
          : this.defaultWaterStepMl,
      mealReminderEnabled: data.mealReminderEnabled.present
          ? data.mealReminderEnabled.value
          : this.mealReminderEnabled,
      mealReminderTime: data.mealReminderTime.present
          ? data.mealReminderTime.value
          : this.mealReminderTime,
      waterReminderEnabled: data.waterReminderEnabled.present
          ? data.waterReminderEnabled.value
          : this.waterReminderEnabled,
      healthSyncEnabled: data.healthSyncEnabled.present
          ? data.healthSyncEnabled.value
          : this.healthSyncEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalUserPreference(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('weightUnit: $weightUnit, ')
          ..write('heightUnit: $heightUnit, ')
          ..write('foodUnit: $foodUnit, ')
          ..write('energyUnit: $energyUnit, ')
          ..write('waterUnit: $waterUnit, ')
          ..write('timeFormat: $timeFormat, ')
          ..write('weekStart: $weekStart, ')
          ..write('decimalSeparator: $decimalSeparator, ')
          ..write('defaultWaterStepMl: $defaultWaterStepMl, ')
          ..write('mealReminderEnabled: $mealReminderEnabled, ')
          ..write('mealReminderTime: $mealReminderTime, ')
          ..write('waterReminderEnabled: $waterReminderEnabled, ')
          ..write('healthSyncEnabled: $healthSyncEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    weightUnit,
    heightUnit,
    foodUnit,
    energyUnit,
    waterUnit,
    timeFormat,
    weekStart,
    decimalSeparator,
    defaultWaterStepMl,
    mealReminderEnabled,
    mealReminderTime,
    waterReminderEnabled,
    healthSyncEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalUserPreference &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.userId == this.userId &&
          other.weightUnit == this.weightUnit &&
          other.heightUnit == this.heightUnit &&
          other.foodUnit == this.foodUnit &&
          other.energyUnit == this.energyUnit &&
          other.waterUnit == this.waterUnit &&
          other.timeFormat == this.timeFormat &&
          other.weekStart == this.weekStart &&
          other.decimalSeparator == this.decimalSeparator &&
          other.defaultWaterStepMl == this.defaultWaterStepMl &&
          other.mealReminderEnabled == this.mealReminderEnabled &&
          other.mealReminderTime == this.mealReminderTime &&
          other.waterReminderEnabled == this.waterReminderEnabled &&
          other.healthSyncEnabled == this.healthSyncEnabled);
}

class LocalUserPreferencesCompanion
    extends UpdateCompanion<LocalUserPreference> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String> userId;
  final Value<String> weightUnit;
  final Value<String> heightUnit;
  final Value<String> foodUnit;
  final Value<String> energyUnit;
  final Value<String> waterUnit;
  final Value<String> timeFormat;
  final Value<String> weekStart;
  final Value<String> decimalSeparator;
  final Value<int> defaultWaterStepMl;
  final Value<bool> mealReminderEnabled;
  final Value<String> mealReminderTime;
  final Value<bool> waterReminderEnabled;
  final Value<bool> healthSyncEnabled;
  final Value<int> rowid;
  const LocalUserPreferencesCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.userId = const Value.absent(),
    this.weightUnit = const Value.absent(),
    this.heightUnit = const Value.absent(),
    this.foodUnit = const Value.absent(),
    this.energyUnit = const Value.absent(),
    this.waterUnit = const Value.absent(),
    this.timeFormat = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.decimalSeparator = const Value.absent(),
    this.defaultWaterStepMl = const Value.absent(),
    this.mealReminderEnabled = const Value.absent(),
    this.mealReminderTime = const Value.absent(),
    this.waterReminderEnabled = const Value.absent(),
    this.healthSyncEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalUserPreferencesCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    required String userId,
    this.weightUnit = const Value.absent(),
    this.heightUnit = const Value.absent(),
    this.foodUnit = const Value.absent(),
    this.energyUnit = const Value.absent(),
    this.waterUnit = const Value.absent(),
    this.timeFormat = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.decimalSeparator = const Value.absent(),
    this.defaultWaterStepMl = const Value.absent(),
    this.mealReminderEnabled = const Value.absent(),
    this.mealReminderTime = const Value.absent(),
    this.waterReminderEnabled = const Value.absent(),
    this.healthSyncEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       userId = Value(userId);
  static Insertable<LocalUserPreference> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? userId,
    Expression<String>? weightUnit,
    Expression<String>? heightUnit,
    Expression<String>? foodUnit,
    Expression<String>? energyUnit,
    Expression<String>? waterUnit,
    Expression<String>? timeFormat,
    Expression<String>? weekStart,
    Expression<String>? decimalSeparator,
    Expression<int>? defaultWaterStepMl,
    Expression<bool>? mealReminderEnabled,
    Expression<String>? mealReminderTime,
    Expression<bool>? waterReminderEnabled,
    Expression<bool>? healthSyncEnabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (userId != null) 'user_id': userId,
      if (weightUnit != null) 'weight_unit': weightUnit,
      if (heightUnit != null) 'height_unit': heightUnit,
      if (foodUnit != null) 'food_unit': foodUnit,
      if (energyUnit != null) 'energy_unit': energyUnit,
      if (waterUnit != null) 'water_unit': waterUnit,
      if (timeFormat != null) 'time_format': timeFormat,
      if (weekStart != null) 'week_start': weekStart,
      if (decimalSeparator != null) 'decimal_separator': decimalSeparator,
      if (defaultWaterStepMl != null)
        'default_water_step_ml': defaultWaterStepMl,
      if (mealReminderEnabled != null)
        'meal_reminder_enabled': mealReminderEnabled,
      if (mealReminderTime != null) 'meal_reminder_time': mealReminderTime,
      if (waterReminderEnabled != null)
        'water_reminder_enabled': waterReminderEnabled,
      if (healthSyncEnabled != null) 'health_sync_enabled': healthSyncEnabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalUserPreferencesCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String>? userId,
    Value<String>? weightUnit,
    Value<String>? heightUnit,
    Value<String>? foodUnit,
    Value<String>? energyUnit,
    Value<String>? waterUnit,
    Value<String>? timeFormat,
    Value<String>? weekStart,
    Value<String>? decimalSeparator,
    Value<int>? defaultWaterStepMl,
    Value<bool>? mealReminderEnabled,
    Value<String>? mealReminderTime,
    Value<bool>? waterReminderEnabled,
    Value<bool>? healthSyncEnabled,
    Value<int>? rowid,
  }) {
    return LocalUserPreferencesCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      userId: userId ?? this.userId,
      weightUnit: weightUnit ?? this.weightUnit,
      heightUnit: heightUnit ?? this.heightUnit,
      foodUnit: foodUnit ?? this.foodUnit,
      energyUnit: energyUnit ?? this.energyUnit,
      waterUnit: waterUnit ?? this.waterUnit,
      timeFormat: timeFormat ?? this.timeFormat,
      weekStart: weekStart ?? this.weekStart,
      decimalSeparator: decimalSeparator ?? this.decimalSeparator,
      defaultWaterStepMl: defaultWaterStepMl ?? this.defaultWaterStepMl,
      mealReminderEnabled: mealReminderEnabled ?? this.mealReminderEnabled,
      mealReminderTime: mealReminderTime ?? this.mealReminderTime,
      waterReminderEnabled: waterReminderEnabled ?? this.waterReminderEnabled,
      healthSyncEnabled: healthSyncEnabled ?? this.healthSyncEnabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (weightUnit.present) {
      map['weight_unit'] = Variable<String>(weightUnit.value);
    }
    if (heightUnit.present) {
      map['height_unit'] = Variable<String>(heightUnit.value);
    }
    if (foodUnit.present) {
      map['food_unit'] = Variable<String>(foodUnit.value);
    }
    if (energyUnit.present) {
      map['energy_unit'] = Variable<String>(energyUnit.value);
    }
    if (waterUnit.present) {
      map['water_unit'] = Variable<String>(waterUnit.value);
    }
    if (timeFormat.present) {
      map['time_format'] = Variable<String>(timeFormat.value);
    }
    if (weekStart.present) {
      map['week_start'] = Variable<String>(weekStart.value);
    }
    if (decimalSeparator.present) {
      map['decimal_separator'] = Variable<String>(decimalSeparator.value);
    }
    if (defaultWaterStepMl.present) {
      map['default_water_step_ml'] = Variable<int>(defaultWaterStepMl.value);
    }
    if (mealReminderEnabled.present) {
      map['meal_reminder_enabled'] = Variable<bool>(mealReminderEnabled.value);
    }
    if (mealReminderTime.present) {
      map['meal_reminder_time'] = Variable<String>(mealReminderTime.value);
    }
    if (waterReminderEnabled.present) {
      map['water_reminder_enabled'] = Variable<bool>(
        waterReminderEnabled.value,
      );
    }
    if (healthSyncEnabled.present) {
      map['health_sync_enabled'] = Variable<bool>(healthSyncEnabled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalUserPreferencesCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('weightUnit: $weightUnit, ')
          ..write('heightUnit: $heightUnit, ')
          ..write('foodUnit: $foodUnit, ')
          ..write('energyUnit: $energyUnit, ')
          ..write('waterUnit: $waterUnit, ')
          ..write('timeFormat: $timeFormat, ')
          ..write('weekStart: $weekStart, ')
          ..write('decimalSeparator: $decimalSeparator, ')
          ..write('defaultWaterStepMl: $defaultWaterStepMl, ')
          ..write('mealReminderEnabled: $mealReminderEnabled, ')
          ..write('mealReminderTime: $mealReminderTime, ')
          ..write('waterReminderEnabled: $waterReminderEnabled, ')
          ..write('healthSyncEnabled: $healthSyncEnabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalUserMealSlotsTable extends LocalUserMealSlots
    with TableInfo<$LocalUserMealSlotsTable, LocalUserMealSlot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalUserMealSlotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotIndexMeta = const VerificationMeta(
    'slotIndex',
  );
  @override
  late final GeneratedColumn<int> slotIndex = GeneratedColumn<int>(
    'slot_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    slotIndex,
    name,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_user_meal_slots';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalUserMealSlot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('slot_index')) {
      context.handle(
        _slotIndexMeta,
        slotIndex.isAcceptableOrUnknown(data['slot_index']!, _slotIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_slotIndexMeta);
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
  LocalUserMealSlot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalUserMealSlot(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      slotIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot_index'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $LocalUserMealSlotsTable createAlias(String alias) {
    return $LocalUserMealSlotsTable(attachedDatabase, alias);
  }
}

class LocalUserMealSlot extends DataClass
    implements Insertable<LocalUserMealSlot> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String userId;
  final int slotIndex;
  final String name;
  const LocalUserMealSlot({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    required this.userId,
    required this.slotIndex,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    map['user_id'] = Variable<String>(userId);
    map['slot_index'] = Variable<int>(slotIndex);
    map['name'] = Variable<String>(name);
    return map;
  }

  LocalUserMealSlotsCompanion toCompanion(bool nullToAbsent) {
    return LocalUserMealSlotsCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      userId: Value(userId),
      slotIndex: Value(slotIndex),
      name: Value(name),
    );
  }

  factory LocalUserMealSlot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalUserMealSlot(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      userId: serializer.fromJson<String>(json['userId']),
      slotIndex: serializer.fromJson<int>(json['slotIndex']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'userId': serializer.toJson<String>(userId),
      'slotIndex': serializer.toJson<int>(slotIndex),
      'name': serializer.toJson<String>(name),
    };
  }

  LocalUserMealSlot copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    String? userId,
    int? slotIndex,
    String? name,
  }) => LocalUserMealSlot(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    userId: userId ?? this.userId,
    slotIndex: slotIndex ?? this.slotIndex,
    name: name ?? this.name,
  );
  LocalUserMealSlot copyWithCompanion(LocalUserMealSlotsCompanion data) {
    return LocalUserMealSlot(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      userId: data.userId.present ? data.userId.value : this.userId,
      slotIndex: data.slotIndex.present ? data.slotIndex.value : this.slotIndex,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalUserMealSlot(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('slotIndex: $slotIndex, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    slotIndex,
    name,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalUserMealSlot &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.userId == this.userId &&
          other.slotIndex == this.slotIndex &&
          other.name == this.name);
}

class LocalUserMealSlotsCompanion extends UpdateCompanion<LocalUserMealSlot> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String> userId;
  final Value<int> slotIndex;
  final Value<String> name;
  final Value<int> rowid;
  const LocalUserMealSlotsCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.userId = const Value.absent(),
    this.slotIndex = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalUserMealSlotsCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    required String userId,
    required int slotIndex,
    required String name,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       userId = Value(userId),
       slotIndex = Value(slotIndex),
       name = Value(name);
  static Insertable<LocalUserMealSlot> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? userId,
    Expression<int>? slotIndex,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (userId != null) 'user_id': userId,
      if (slotIndex != null) 'slot_index': slotIndex,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalUserMealSlotsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String>? userId,
    Value<int>? slotIndex,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return LocalUserMealSlotsCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      userId: userId ?? this.userId,
      slotIndex: slotIndex ?? this.slotIndex,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (slotIndex.present) {
      map['slot_index'] = Variable<int>(slotIndex.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalUserMealSlotsCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('slotIndex: $slotIndex, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalNutritionGoalsTable extends LocalNutritionGoals
    with TableInfo<$LocalNutritionGoalsTable, LocalNutritionGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalNutritionGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetKcalMeta = const VerificationMeta(
    'targetKcal',
  );
  @override
  late final GeneratedColumn<int> targetKcal = GeneratedColumn<int>(
    'target_kcal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maintenanceKcalMeta = const VerificationMeta(
    'maintenanceKcal',
  );
  @override
  late final GeneratedColumn<int> maintenanceKcal = GeneratedColumn<int>(
    'maintenance_kcal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dietTypeMeta = const VerificationMeta(
    'dietType',
  );
  @override
  late final GeneratedColumn<String> dietType = GeneratedColumn<String>(
    'diet_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('balanced'),
  );
  static const VerificationMeta _proteinPctMeta = const VerificationMeta(
    'proteinPct',
  );
  @override
  late final GeneratedColumn<int> proteinPct = GeneratedColumn<int>(
    'protein_pct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carbsPctMeta = const VerificationMeta(
    'carbsPct',
  );
  @override
  late final GeneratedColumn<int> carbsPct = GeneratedColumn<int>(
    'carbs_pct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fatsPctMeta = const VerificationMeta(
    'fatsPct',
  );
  @override
  late final GeneratedColumn<int> fatsPct = GeneratedColumn<int>(
    'fats_pct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lockedMacroMeta = const VerificationMeta(
    'lockedMacro',
  );
  @override
  late final GeneratedColumn<String> lockedMacro = GeneratedColumn<String>(
    'locked_macro',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exerciseDaysPerWeekMeta =
      const VerificationMeta('exerciseDaysPerWeek');
  @override
  late final GeneratedColumn<int> exerciseDaysPerWeek = GeneratedColumn<int>(
    'exercise_days_per_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(4),
  );
  static const VerificationMeta _goalDeltaPctMeta = const VerificationMeta(
    'goalDeltaPct',
  );
  @override
  late final GeneratedColumn<double> goalDeltaPct = GeneratedColumn<double>(
    'goal_delta_pct',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant<double>(0),
  );
  static const VerificationMeta _waterGoalMlMeta = const VerificationMeta(
    'waterGoalMl',
  );
  @override
  late final GeneratedColumn<int> waterGoalMl = GeneratedColumn<int>(
    'water_goal_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(2500),
  );
  static const VerificationMeta _bmrKcalMeta = const VerificationMeta(
    'bmrKcal',
  );
  @override
  late final GeneratedColumn<int> bmrKcal = GeneratedColumn<int>(
    'bmr_kcal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    targetKcal,
    maintenanceKcal,
    dietType,
    proteinPct,
    carbsPct,
    fatsPct,
    lockedMacro,
    exerciseDaysPerWeek,
    goalDeltaPct,
    waterGoalMl,
    bmrKcal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_nutrition_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalNutritionGoal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('target_kcal')) {
      context.handle(
        _targetKcalMeta,
        targetKcal.isAcceptableOrUnknown(data['target_kcal']!, _targetKcalMeta),
      );
    } else if (isInserting) {
      context.missing(_targetKcalMeta);
    }
    if (data.containsKey('maintenance_kcal')) {
      context.handle(
        _maintenanceKcalMeta,
        maintenanceKcal.isAcceptableOrUnknown(
          data['maintenance_kcal']!,
          _maintenanceKcalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_maintenanceKcalMeta);
    }
    if (data.containsKey('diet_type')) {
      context.handle(
        _dietTypeMeta,
        dietType.isAcceptableOrUnknown(data['diet_type']!, _dietTypeMeta),
      );
    }
    if (data.containsKey('protein_pct')) {
      context.handle(
        _proteinPctMeta,
        proteinPct.isAcceptableOrUnknown(data['protein_pct']!, _proteinPctMeta),
      );
    } else if (isInserting) {
      context.missing(_proteinPctMeta);
    }
    if (data.containsKey('carbs_pct')) {
      context.handle(
        _carbsPctMeta,
        carbsPct.isAcceptableOrUnknown(data['carbs_pct']!, _carbsPctMeta),
      );
    } else if (isInserting) {
      context.missing(_carbsPctMeta);
    }
    if (data.containsKey('fats_pct')) {
      context.handle(
        _fatsPctMeta,
        fatsPct.isAcceptableOrUnknown(data['fats_pct']!, _fatsPctMeta),
      );
    } else if (isInserting) {
      context.missing(_fatsPctMeta);
    }
    if (data.containsKey('locked_macro')) {
      context.handle(
        _lockedMacroMeta,
        lockedMacro.isAcceptableOrUnknown(
          data['locked_macro']!,
          _lockedMacroMeta,
        ),
      );
    }
    if (data.containsKey('exercise_days_per_week')) {
      context.handle(
        _exerciseDaysPerWeekMeta,
        exerciseDaysPerWeek.isAcceptableOrUnknown(
          data['exercise_days_per_week']!,
          _exerciseDaysPerWeekMeta,
        ),
      );
    }
    if (data.containsKey('goal_delta_pct')) {
      context.handle(
        _goalDeltaPctMeta,
        goalDeltaPct.isAcceptableOrUnknown(
          data['goal_delta_pct']!,
          _goalDeltaPctMeta,
        ),
      );
    }
    if (data.containsKey('water_goal_ml')) {
      context.handle(
        _waterGoalMlMeta,
        waterGoalMl.isAcceptableOrUnknown(
          data['water_goal_ml']!,
          _waterGoalMlMeta,
        ),
      );
    }
    if (data.containsKey('bmr_kcal')) {
      context.handle(
        _bmrKcalMeta,
        bmrKcal.isAcceptableOrUnknown(data['bmr_kcal']!, _bmrKcalMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalNutritionGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalNutritionGoal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      targetKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_kcal'],
      )!,
      maintenanceKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}maintenance_kcal'],
      )!,
      dietType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diet_type'],
      )!,
      proteinPct: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}protein_pct'],
      )!,
      carbsPct: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}carbs_pct'],
      )!,
      fatsPct: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fats_pct'],
      )!,
      lockedMacro: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locked_macro'],
      ),
      exerciseDaysPerWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_days_per_week'],
      )!,
      goalDeltaPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}goal_delta_pct'],
      )!,
      waterGoalMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}water_goal_ml'],
      )!,
      bmrKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bmr_kcal'],
      ),
    );
  }

  @override
  $LocalNutritionGoalsTable createAlias(String alias) {
    return $LocalNutritionGoalsTable(attachedDatabase, alias);
  }
}

class LocalNutritionGoal extends DataClass
    implements Insertable<LocalNutritionGoal> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String userId;
  final int targetKcal;
  final int maintenanceKcal;
  final String dietType;
  final int proteinPct;
  final int carbsPct;
  final int fatsPct;
  final String? lockedMacro;
  final int exerciseDaysPerWeek;
  final double goalDeltaPct;
  final int waterGoalMl;
  final int? bmrKcal;
  const LocalNutritionGoal({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    required this.userId,
    required this.targetKcal,
    required this.maintenanceKcal,
    required this.dietType,
    required this.proteinPct,
    required this.carbsPct,
    required this.fatsPct,
    this.lockedMacro,
    required this.exerciseDaysPerWeek,
    required this.goalDeltaPct,
    required this.waterGoalMl,
    this.bmrKcal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    map['user_id'] = Variable<String>(userId);
    map['target_kcal'] = Variable<int>(targetKcal);
    map['maintenance_kcal'] = Variable<int>(maintenanceKcal);
    map['diet_type'] = Variable<String>(dietType);
    map['protein_pct'] = Variable<int>(proteinPct);
    map['carbs_pct'] = Variable<int>(carbsPct);
    map['fats_pct'] = Variable<int>(fatsPct);
    if (!nullToAbsent || lockedMacro != null) {
      map['locked_macro'] = Variable<String>(lockedMacro);
    }
    map['exercise_days_per_week'] = Variable<int>(exerciseDaysPerWeek);
    map['goal_delta_pct'] = Variable<double>(goalDeltaPct);
    map['water_goal_ml'] = Variable<int>(waterGoalMl);
    if (!nullToAbsent || bmrKcal != null) {
      map['bmr_kcal'] = Variable<int>(bmrKcal);
    }
    return map;
  }

  LocalNutritionGoalsCompanion toCompanion(bool nullToAbsent) {
    return LocalNutritionGoalsCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      userId: Value(userId),
      targetKcal: Value(targetKcal),
      maintenanceKcal: Value(maintenanceKcal),
      dietType: Value(dietType),
      proteinPct: Value(proteinPct),
      carbsPct: Value(carbsPct),
      fatsPct: Value(fatsPct),
      lockedMacro: lockedMacro == null && nullToAbsent
          ? const Value.absent()
          : Value(lockedMacro),
      exerciseDaysPerWeek: Value(exerciseDaysPerWeek),
      goalDeltaPct: Value(goalDeltaPct),
      waterGoalMl: Value(waterGoalMl),
      bmrKcal: bmrKcal == null && nullToAbsent
          ? const Value.absent()
          : Value(bmrKcal),
    );
  }

  factory LocalNutritionGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalNutritionGoal(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      userId: serializer.fromJson<String>(json['userId']),
      targetKcal: serializer.fromJson<int>(json['targetKcal']),
      maintenanceKcal: serializer.fromJson<int>(json['maintenanceKcal']),
      dietType: serializer.fromJson<String>(json['dietType']),
      proteinPct: serializer.fromJson<int>(json['proteinPct']),
      carbsPct: serializer.fromJson<int>(json['carbsPct']),
      fatsPct: serializer.fromJson<int>(json['fatsPct']),
      lockedMacro: serializer.fromJson<String?>(json['lockedMacro']),
      exerciseDaysPerWeek: serializer.fromJson<int>(
        json['exerciseDaysPerWeek'],
      ),
      goalDeltaPct: serializer.fromJson<double>(json['goalDeltaPct']),
      waterGoalMl: serializer.fromJson<int>(json['waterGoalMl']),
      bmrKcal: serializer.fromJson<int?>(json['bmrKcal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'userId': serializer.toJson<String>(userId),
      'targetKcal': serializer.toJson<int>(targetKcal),
      'maintenanceKcal': serializer.toJson<int>(maintenanceKcal),
      'dietType': serializer.toJson<String>(dietType),
      'proteinPct': serializer.toJson<int>(proteinPct),
      'carbsPct': serializer.toJson<int>(carbsPct),
      'fatsPct': serializer.toJson<int>(fatsPct),
      'lockedMacro': serializer.toJson<String?>(lockedMacro),
      'exerciseDaysPerWeek': serializer.toJson<int>(exerciseDaysPerWeek),
      'goalDeltaPct': serializer.toJson<double>(goalDeltaPct),
      'waterGoalMl': serializer.toJson<int>(waterGoalMl),
      'bmrKcal': serializer.toJson<int?>(bmrKcal),
    };
  }

  LocalNutritionGoal copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    String? userId,
    int? targetKcal,
    int? maintenanceKcal,
    String? dietType,
    int? proteinPct,
    int? carbsPct,
    int? fatsPct,
    Value<String?> lockedMacro = const Value.absent(),
    int? exerciseDaysPerWeek,
    double? goalDeltaPct,
    int? waterGoalMl,
    Value<int?> bmrKcal = const Value.absent(),
  }) => LocalNutritionGoal(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    userId: userId ?? this.userId,
    targetKcal: targetKcal ?? this.targetKcal,
    maintenanceKcal: maintenanceKcal ?? this.maintenanceKcal,
    dietType: dietType ?? this.dietType,
    proteinPct: proteinPct ?? this.proteinPct,
    carbsPct: carbsPct ?? this.carbsPct,
    fatsPct: fatsPct ?? this.fatsPct,
    lockedMacro: lockedMacro.present ? lockedMacro.value : this.lockedMacro,
    exerciseDaysPerWeek: exerciseDaysPerWeek ?? this.exerciseDaysPerWeek,
    goalDeltaPct: goalDeltaPct ?? this.goalDeltaPct,
    waterGoalMl: waterGoalMl ?? this.waterGoalMl,
    bmrKcal: bmrKcal.present ? bmrKcal.value : this.bmrKcal,
  );
  LocalNutritionGoal copyWithCompanion(LocalNutritionGoalsCompanion data) {
    return LocalNutritionGoal(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      userId: data.userId.present ? data.userId.value : this.userId,
      targetKcal: data.targetKcal.present
          ? data.targetKcal.value
          : this.targetKcal,
      maintenanceKcal: data.maintenanceKcal.present
          ? data.maintenanceKcal.value
          : this.maintenanceKcal,
      dietType: data.dietType.present ? data.dietType.value : this.dietType,
      proteinPct: data.proteinPct.present
          ? data.proteinPct.value
          : this.proteinPct,
      carbsPct: data.carbsPct.present ? data.carbsPct.value : this.carbsPct,
      fatsPct: data.fatsPct.present ? data.fatsPct.value : this.fatsPct,
      lockedMacro: data.lockedMacro.present
          ? data.lockedMacro.value
          : this.lockedMacro,
      exerciseDaysPerWeek: data.exerciseDaysPerWeek.present
          ? data.exerciseDaysPerWeek.value
          : this.exerciseDaysPerWeek,
      goalDeltaPct: data.goalDeltaPct.present
          ? data.goalDeltaPct.value
          : this.goalDeltaPct,
      waterGoalMl: data.waterGoalMl.present
          ? data.waterGoalMl.value
          : this.waterGoalMl,
      bmrKcal: data.bmrKcal.present ? data.bmrKcal.value : this.bmrKcal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalNutritionGoal(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('targetKcal: $targetKcal, ')
          ..write('maintenanceKcal: $maintenanceKcal, ')
          ..write('dietType: $dietType, ')
          ..write('proteinPct: $proteinPct, ')
          ..write('carbsPct: $carbsPct, ')
          ..write('fatsPct: $fatsPct, ')
          ..write('lockedMacro: $lockedMacro, ')
          ..write('exerciseDaysPerWeek: $exerciseDaysPerWeek, ')
          ..write('goalDeltaPct: $goalDeltaPct, ')
          ..write('waterGoalMl: $waterGoalMl, ')
          ..write('bmrKcal: $bmrKcal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    targetKcal,
    maintenanceKcal,
    dietType,
    proteinPct,
    carbsPct,
    fatsPct,
    lockedMacro,
    exerciseDaysPerWeek,
    goalDeltaPct,
    waterGoalMl,
    bmrKcal,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalNutritionGoal &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.userId == this.userId &&
          other.targetKcal == this.targetKcal &&
          other.maintenanceKcal == this.maintenanceKcal &&
          other.dietType == this.dietType &&
          other.proteinPct == this.proteinPct &&
          other.carbsPct == this.carbsPct &&
          other.fatsPct == this.fatsPct &&
          other.lockedMacro == this.lockedMacro &&
          other.exerciseDaysPerWeek == this.exerciseDaysPerWeek &&
          other.goalDeltaPct == this.goalDeltaPct &&
          other.waterGoalMl == this.waterGoalMl &&
          other.bmrKcal == this.bmrKcal);
}

class LocalNutritionGoalsCompanion extends UpdateCompanion<LocalNutritionGoal> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String> userId;
  final Value<int> targetKcal;
  final Value<int> maintenanceKcal;
  final Value<String> dietType;
  final Value<int> proteinPct;
  final Value<int> carbsPct;
  final Value<int> fatsPct;
  final Value<String?> lockedMacro;
  final Value<int> exerciseDaysPerWeek;
  final Value<double> goalDeltaPct;
  final Value<int> waterGoalMl;
  final Value<int?> bmrKcal;
  final Value<int> rowid;
  const LocalNutritionGoalsCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.userId = const Value.absent(),
    this.targetKcal = const Value.absent(),
    this.maintenanceKcal = const Value.absent(),
    this.dietType = const Value.absent(),
    this.proteinPct = const Value.absent(),
    this.carbsPct = const Value.absent(),
    this.fatsPct = const Value.absent(),
    this.lockedMacro = const Value.absent(),
    this.exerciseDaysPerWeek = const Value.absent(),
    this.goalDeltaPct = const Value.absent(),
    this.waterGoalMl = const Value.absent(),
    this.bmrKcal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalNutritionGoalsCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    required String userId,
    required int targetKcal,
    required int maintenanceKcal,
    this.dietType = const Value.absent(),
    required int proteinPct,
    required int carbsPct,
    required int fatsPct,
    this.lockedMacro = const Value.absent(),
    this.exerciseDaysPerWeek = const Value.absent(),
    this.goalDeltaPct = const Value.absent(),
    this.waterGoalMl = const Value.absent(),
    this.bmrKcal = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       userId = Value(userId),
       targetKcal = Value(targetKcal),
       maintenanceKcal = Value(maintenanceKcal),
       proteinPct = Value(proteinPct),
       carbsPct = Value(carbsPct),
       fatsPct = Value(fatsPct);
  static Insertable<LocalNutritionGoal> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? userId,
    Expression<int>? targetKcal,
    Expression<int>? maintenanceKcal,
    Expression<String>? dietType,
    Expression<int>? proteinPct,
    Expression<int>? carbsPct,
    Expression<int>? fatsPct,
    Expression<String>? lockedMacro,
    Expression<int>? exerciseDaysPerWeek,
    Expression<double>? goalDeltaPct,
    Expression<int>? waterGoalMl,
    Expression<int>? bmrKcal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (userId != null) 'user_id': userId,
      if (targetKcal != null) 'target_kcal': targetKcal,
      if (maintenanceKcal != null) 'maintenance_kcal': maintenanceKcal,
      if (dietType != null) 'diet_type': dietType,
      if (proteinPct != null) 'protein_pct': proteinPct,
      if (carbsPct != null) 'carbs_pct': carbsPct,
      if (fatsPct != null) 'fats_pct': fatsPct,
      if (lockedMacro != null) 'locked_macro': lockedMacro,
      if (exerciseDaysPerWeek != null)
        'exercise_days_per_week': exerciseDaysPerWeek,
      if (goalDeltaPct != null) 'goal_delta_pct': goalDeltaPct,
      if (waterGoalMl != null) 'water_goal_ml': waterGoalMl,
      if (bmrKcal != null) 'bmr_kcal': bmrKcal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalNutritionGoalsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String>? userId,
    Value<int>? targetKcal,
    Value<int>? maintenanceKcal,
    Value<String>? dietType,
    Value<int>? proteinPct,
    Value<int>? carbsPct,
    Value<int>? fatsPct,
    Value<String?>? lockedMacro,
    Value<int>? exerciseDaysPerWeek,
    Value<double>? goalDeltaPct,
    Value<int>? waterGoalMl,
    Value<int?>? bmrKcal,
    Value<int>? rowid,
  }) {
    return LocalNutritionGoalsCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      userId: userId ?? this.userId,
      targetKcal: targetKcal ?? this.targetKcal,
      maintenanceKcal: maintenanceKcal ?? this.maintenanceKcal,
      dietType: dietType ?? this.dietType,
      proteinPct: proteinPct ?? this.proteinPct,
      carbsPct: carbsPct ?? this.carbsPct,
      fatsPct: fatsPct ?? this.fatsPct,
      lockedMacro: lockedMacro ?? this.lockedMacro,
      exerciseDaysPerWeek: exerciseDaysPerWeek ?? this.exerciseDaysPerWeek,
      goalDeltaPct: goalDeltaPct ?? this.goalDeltaPct,
      waterGoalMl: waterGoalMl ?? this.waterGoalMl,
      bmrKcal: bmrKcal ?? this.bmrKcal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (targetKcal.present) {
      map['target_kcal'] = Variable<int>(targetKcal.value);
    }
    if (maintenanceKcal.present) {
      map['maintenance_kcal'] = Variable<int>(maintenanceKcal.value);
    }
    if (dietType.present) {
      map['diet_type'] = Variable<String>(dietType.value);
    }
    if (proteinPct.present) {
      map['protein_pct'] = Variable<int>(proteinPct.value);
    }
    if (carbsPct.present) {
      map['carbs_pct'] = Variable<int>(carbsPct.value);
    }
    if (fatsPct.present) {
      map['fats_pct'] = Variable<int>(fatsPct.value);
    }
    if (lockedMacro.present) {
      map['locked_macro'] = Variable<String>(lockedMacro.value);
    }
    if (exerciseDaysPerWeek.present) {
      map['exercise_days_per_week'] = Variable<int>(exerciseDaysPerWeek.value);
    }
    if (goalDeltaPct.present) {
      map['goal_delta_pct'] = Variable<double>(goalDeltaPct.value);
    }
    if (waterGoalMl.present) {
      map['water_goal_ml'] = Variable<int>(waterGoalMl.value);
    }
    if (bmrKcal.present) {
      map['bmr_kcal'] = Variable<int>(bmrKcal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalNutritionGoalsCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('targetKcal: $targetKcal, ')
          ..write('maintenanceKcal: $maintenanceKcal, ')
          ..write('dietType: $dietType, ')
          ..write('proteinPct: $proteinPct, ')
          ..write('carbsPct: $carbsPct, ')
          ..write('fatsPct: $fatsPct, ')
          ..write('lockedMacro: $lockedMacro, ')
          ..write('exerciseDaysPerWeek: $exerciseDaysPerWeek, ')
          ..write('goalDeltaPct: $goalDeltaPct, ')
          ..write('waterGoalMl: $waterGoalMl, ')
          ..write('bmrKcal: $bmrKcal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalWeightEntriesTable extends LocalWeightEntries
    with TableInfo<$LocalWeightEntriesTable, LocalWeightEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalWeightEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loggedDateIsoMeta = const VerificationMeta(
    'loggedDateIso',
  );
  @override
  late final GeneratedColumn<String> loggedDateIso = GeneratedColumn<String>(
    'logged_date_iso',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMsMeta = const VerificationMeta(
    'recordedAtMs',
  );
  @override
  late final GeneratedColumn<int> recordedAtMs = GeneratedColumn<int>(
    'recorded_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contextTagMeta = const VerificationMeta(
    'contextTag',
  );
  @override
  late final GeneratedColumn<String> contextTag = GeneratedColumn<String>(
    'context_tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('fasted'),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _externalSourceMeta = const VerificationMeta(
    'externalSource',
  );
  @override
  late final GeneratedColumn<String> externalSource = GeneratedColumn<String>(
    'external_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('manual'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    weightKg,
    loggedDateIso,
    recordedAtMs,
    contextTag,
    note,
    externalSource,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_weight_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalWeightEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('logged_date_iso')) {
      context.handle(
        _loggedDateIsoMeta,
        loggedDateIso.isAcceptableOrUnknown(
          data['logged_date_iso']!,
          _loggedDateIsoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_loggedDateIsoMeta);
    }
    if (data.containsKey('recorded_at_ms')) {
      context.handle(
        _recordedAtMsMeta,
        recordedAtMs.isAcceptableOrUnknown(
          data['recorded_at_ms']!,
          _recordedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMsMeta);
    }
    if (data.containsKey('context_tag')) {
      context.handle(
        _contextTagMeta,
        contextTag.isAcceptableOrUnknown(data['context_tag']!, _contextTagMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('external_source')) {
      context.handle(
        _externalSourceMeta,
        externalSource.isAcceptableOrUnknown(
          data['external_source']!,
          _externalSourceMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalWeightEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalWeightEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      loggedDateIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logged_date_iso'],
      )!,
      recordedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recorded_at_ms'],
      )!,
      contextTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}context_tag'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      externalSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_source'],
      )!,
    );
  }

  @override
  $LocalWeightEntriesTable createAlias(String alias) {
    return $LocalWeightEntriesTable(attachedDatabase, alias);
  }
}

class LocalWeightEntry extends DataClass
    implements Insertable<LocalWeightEntry> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String userId;
  final double weightKg;
  final String loggedDateIso;
  final int recordedAtMs;
  final String contextTag;
  final String? note;
  final String externalSource;
  const LocalWeightEntry({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    required this.userId,
    required this.weightKg,
    required this.loggedDateIso,
    required this.recordedAtMs,
    required this.contextTag,
    this.note,
    required this.externalSource,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    map['user_id'] = Variable<String>(userId);
    map['weight_kg'] = Variable<double>(weightKg);
    map['logged_date_iso'] = Variable<String>(loggedDateIso);
    map['recorded_at_ms'] = Variable<int>(recordedAtMs);
    map['context_tag'] = Variable<String>(contextTag);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['external_source'] = Variable<String>(externalSource);
    return map;
  }

  LocalWeightEntriesCompanion toCompanion(bool nullToAbsent) {
    return LocalWeightEntriesCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      userId: Value(userId),
      weightKg: Value(weightKg),
      loggedDateIso: Value(loggedDateIso),
      recordedAtMs: Value(recordedAtMs),
      contextTag: Value(contextTag),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      externalSource: Value(externalSource),
    );
  }

  factory LocalWeightEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalWeightEntry(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      userId: serializer.fromJson<String>(json['userId']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      loggedDateIso: serializer.fromJson<String>(json['loggedDateIso']),
      recordedAtMs: serializer.fromJson<int>(json['recordedAtMs']),
      contextTag: serializer.fromJson<String>(json['contextTag']),
      note: serializer.fromJson<String?>(json['note']),
      externalSource: serializer.fromJson<String>(json['externalSource']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'userId': serializer.toJson<String>(userId),
      'weightKg': serializer.toJson<double>(weightKg),
      'loggedDateIso': serializer.toJson<String>(loggedDateIso),
      'recordedAtMs': serializer.toJson<int>(recordedAtMs),
      'contextTag': serializer.toJson<String>(contextTag),
      'note': serializer.toJson<String?>(note),
      'externalSource': serializer.toJson<String>(externalSource),
    };
  }

  LocalWeightEntry copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    String? userId,
    double? weightKg,
    String? loggedDateIso,
    int? recordedAtMs,
    String? contextTag,
    Value<String?> note = const Value.absent(),
    String? externalSource,
  }) => LocalWeightEntry(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    userId: userId ?? this.userId,
    weightKg: weightKg ?? this.weightKg,
    loggedDateIso: loggedDateIso ?? this.loggedDateIso,
    recordedAtMs: recordedAtMs ?? this.recordedAtMs,
    contextTag: contextTag ?? this.contextTag,
    note: note.present ? note.value : this.note,
    externalSource: externalSource ?? this.externalSource,
  );
  LocalWeightEntry copyWithCompanion(LocalWeightEntriesCompanion data) {
    return LocalWeightEntry(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      userId: data.userId.present ? data.userId.value : this.userId,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      loggedDateIso: data.loggedDateIso.present
          ? data.loggedDateIso.value
          : this.loggedDateIso,
      recordedAtMs: data.recordedAtMs.present
          ? data.recordedAtMs.value
          : this.recordedAtMs,
      contextTag: data.contextTag.present
          ? data.contextTag.value
          : this.contextTag,
      note: data.note.present ? data.note.value : this.note,
      externalSource: data.externalSource.present
          ? data.externalSource.value
          : this.externalSource,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalWeightEntry(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('weightKg: $weightKg, ')
          ..write('loggedDateIso: $loggedDateIso, ')
          ..write('recordedAtMs: $recordedAtMs, ')
          ..write('contextTag: $contextTag, ')
          ..write('note: $note, ')
          ..write('externalSource: $externalSource')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    weightKg,
    loggedDateIso,
    recordedAtMs,
    contextTag,
    note,
    externalSource,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalWeightEntry &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.userId == this.userId &&
          other.weightKg == this.weightKg &&
          other.loggedDateIso == this.loggedDateIso &&
          other.recordedAtMs == this.recordedAtMs &&
          other.contextTag == this.contextTag &&
          other.note == this.note &&
          other.externalSource == this.externalSource);
}

class LocalWeightEntriesCompanion extends UpdateCompanion<LocalWeightEntry> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String> userId;
  final Value<double> weightKg;
  final Value<String> loggedDateIso;
  final Value<int> recordedAtMs;
  final Value<String> contextTag;
  final Value<String?> note;
  final Value<String> externalSource;
  final Value<int> rowid;
  const LocalWeightEntriesCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.userId = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.loggedDateIso = const Value.absent(),
    this.recordedAtMs = const Value.absent(),
    this.contextTag = const Value.absent(),
    this.note = const Value.absent(),
    this.externalSource = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalWeightEntriesCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    required String userId,
    required double weightKg,
    required String loggedDateIso,
    required int recordedAtMs,
    this.contextTag = const Value.absent(),
    this.note = const Value.absent(),
    this.externalSource = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       userId = Value(userId),
       weightKg = Value(weightKg),
       loggedDateIso = Value(loggedDateIso),
       recordedAtMs = Value(recordedAtMs);
  static Insertable<LocalWeightEntry> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? userId,
    Expression<double>? weightKg,
    Expression<String>? loggedDateIso,
    Expression<int>? recordedAtMs,
    Expression<String>? contextTag,
    Expression<String>? note,
    Expression<String>? externalSource,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (userId != null) 'user_id': userId,
      if (weightKg != null) 'weight_kg': weightKg,
      if (loggedDateIso != null) 'logged_date_iso': loggedDateIso,
      if (recordedAtMs != null) 'recorded_at_ms': recordedAtMs,
      if (contextTag != null) 'context_tag': contextTag,
      if (note != null) 'note': note,
      if (externalSource != null) 'external_source': externalSource,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalWeightEntriesCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String>? userId,
    Value<double>? weightKg,
    Value<String>? loggedDateIso,
    Value<int>? recordedAtMs,
    Value<String>? contextTag,
    Value<String?>? note,
    Value<String>? externalSource,
    Value<int>? rowid,
  }) {
    return LocalWeightEntriesCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      userId: userId ?? this.userId,
      weightKg: weightKg ?? this.weightKg,
      loggedDateIso: loggedDateIso ?? this.loggedDateIso,
      recordedAtMs: recordedAtMs ?? this.recordedAtMs,
      contextTag: contextTag ?? this.contextTag,
      note: note ?? this.note,
      externalSource: externalSource ?? this.externalSource,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (loggedDateIso.present) {
      map['logged_date_iso'] = Variable<String>(loggedDateIso.value);
    }
    if (recordedAtMs.present) {
      map['recorded_at_ms'] = Variable<int>(recordedAtMs.value);
    }
    if (contextTag.present) {
      map['context_tag'] = Variable<String>(contextTag.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (externalSource.present) {
      map['external_source'] = Variable<String>(externalSource.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalWeightEntriesCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('weightKg: $weightKg, ')
          ..write('loggedDateIso: $loggedDateIso, ')
          ..write('recordedAtMs: $recordedAtMs, ')
          ..write('contextTag: $contextTag, ')
          ..write('note: $note, ')
          ..write('externalSource: $externalSource, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalFoodsTable extends LocalFoods
    with TableInfo<$LocalFoodsTable, LocalFood> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalFoodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseAmountGMeta = const VerificationMeta(
    'baseAmountG',
  );
  @override
  late final GeneratedColumn<double> baseAmountG = GeneratedColumn<double>(
    'base_amount_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant<double>(100),
  );
  static const VerificationMeta _defaultServingGMeta = const VerificationMeta(
    'defaultServingG',
  );
  @override
  late final GeneratedColumn<double> defaultServingG = GeneratedColumn<double>(
    'default_serving_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant<double>(100),
  );
  static const VerificationMeta _servingLabelMeta = const VerificationMeta(
    'servingLabel',
  );
  @override
  late final GeneratedColumn<String> servingLabel = GeneratedColumn<String>(
    'serving_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('g'),
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<double> kcal = GeneratedColumn<double>(
    'kcal',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<double> proteinG = GeneratedColumn<double>(
    'protein_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carbsGMeta = const VerificationMeta('carbsG');
  @override
  late final GeneratedColumn<double> carbsG = GeneratedColumn<double>(
    'carbs_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fatsGMeta = const VerificationMeta('fatsG');
  @override
  late final GeneratedColumn<double> fatsG = GeneratedColumn<double>(
    'fats_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sugarsGMeta = const VerificationMeta(
    'sugarsG',
  );
  @override
  late final GeneratedColumn<double> sugarsG = GeneratedColumn<double>(
    'sugars_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fiberGMeta = const VerificationMeta('fiberG');
  @override
  late final GeneratedColumn<double> fiberG = GeneratedColumn<double>(
    'fiber_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _saturatedFatGMeta = const VerificationMeta(
    'saturatedFatG',
  );
  @override
  late final GeneratedColumn<double> saturatedFatG = GeneratedColumn<double>(
    'saturated_fat_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _monounsaturatedFatGMeta =
      const VerificationMeta('monounsaturatedFatG');
  @override
  late final GeneratedColumn<double> monounsaturatedFatG =
      GeneratedColumn<double>(
        'monounsaturated_fat_g',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _polyunsaturatedFatGMeta =
      const VerificationMeta('polyunsaturatedFatG');
  @override
  late final GeneratedColumn<double> polyunsaturatedFatG =
      GeneratedColumn<double>(
        'polyunsaturated_fat_g',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _transFatGMeta = const VerificationMeta(
    'transFatG',
  );
  @override
  late final GeneratedColumn<double> transFatG = GeneratedColumn<double>(
    'trans_fat_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _saltGMeta = const VerificationMeta('saltG');
  @override
  late final GeneratedColumn<double> saltG = GeneratedColumn<double>(
    'salt_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sodiumMgMeta = const VerificationMeta(
    'sodiumMg',
  );
  @override
  late final GeneratedColumn<double> sodiumMg = GeneratedColumn<double>(
    'sodium_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cholesterolMgMeta = const VerificationMeta(
    'cholesterolMg',
  );
  @override
  late final GeneratedColumn<double> cholesterolMg = GeneratedColumn<double>(
    'cholesterol_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    ownerUserId,
    name,
    brand,
    barcode,
    source,
    baseAmountG,
    defaultServingG,
    servingLabel,
    kcal,
    proteinG,
    carbsG,
    fatsG,
    sugarsG,
    fiberG,
    saturatedFatG,
    monounsaturatedFatG,
    polyunsaturatedFatG,
    transFatG,
    saltG,
    sodiumMg,
    cholesterolMg,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_foods';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalFood> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('base_amount_g')) {
      context.handle(
        _baseAmountGMeta,
        baseAmountG.isAcceptableOrUnknown(
          data['base_amount_g']!,
          _baseAmountGMeta,
        ),
      );
    }
    if (data.containsKey('default_serving_g')) {
      context.handle(
        _defaultServingGMeta,
        defaultServingG.isAcceptableOrUnknown(
          data['default_serving_g']!,
          _defaultServingGMeta,
        ),
      );
    }
    if (data.containsKey('serving_label')) {
      context.handle(
        _servingLabelMeta,
        servingLabel.isAcceptableOrUnknown(
          data['serving_label']!,
          _servingLabelMeta,
        ),
      );
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    } else if (isInserting) {
      context.missing(_kcalMeta);
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    } else if (isInserting) {
      context.missing(_proteinGMeta);
    }
    if (data.containsKey('carbs_g')) {
      context.handle(
        _carbsGMeta,
        carbsG.isAcceptableOrUnknown(data['carbs_g']!, _carbsGMeta),
      );
    } else if (isInserting) {
      context.missing(_carbsGMeta);
    }
    if (data.containsKey('fats_g')) {
      context.handle(
        _fatsGMeta,
        fatsG.isAcceptableOrUnknown(data['fats_g']!, _fatsGMeta),
      );
    } else if (isInserting) {
      context.missing(_fatsGMeta);
    }
    if (data.containsKey('sugars_g')) {
      context.handle(
        _sugarsGMeta,
        sugarsG.isAcceptableOrUnknown(data['sugars_g']!, _sugarsGMeta),
      );
    }
    if (data.containsKey('fiber_g')) {
      context.handle(
        _fiberGMeta,
        fiberG.isAcceptableOrUnknown(data['fiber_g']!, _fiberGMeta),
      );
    }
    if (data.containsKey('saturated_fat_g')) {
      context.handle(
        _saturatedFatGMeta,
        saturatedFatG.isAcceptableOrUnknown(
          data['saturated_fat_g']!,
          _saturatedFatGMeta,
        ),
      );
    }
    if (data.containsKey('monounsaturated_fat_g')) {
      context.handle(
        _monounsaturatedFatGMeta,
        monounsaturatedFatG.isAcceptableOrUnknown(
          data['monounsaturated_fat_g']!,
          _monounsaturatedFatGMeta,
        ),
      );
    }
    if (data.containsKey('polyunsaturated_fat_g')) {
      context.handle(
        _polyunsaturatedFatGMeta,
        polyunsaturatedFatG.isAcceptableOrUnknown(
          data['polyunsaturated_fat_g']!,
          _polyunsaturatedFatGMeta,
        ),
      );
    }
    if (data.containsKey('trans_fat_g')) {
      context.handle(
        _transFatGMeta,
        transFatG.isAcceptableOrUnknown(data['trans_fat_g']!, _transFatGMeta),
      );
    }
    if (data.containsKey('salt_g')) {
      context.handle(
        _saltGMeta,
        saltG.isAcceptableOrUnknown(data['salt_g']!, _saltGMeta),
      );
    }
    if (data.containsKey('sodium_mg')) {
      context.handle(
        _sodiumMgMeta,
        sodiumMg.isAcceptableOrUnknown(data['sodium_mg']!, _sodiumMgMeta),
      );
    }
    if (data.containsKey('cholesterol_mg')) {
      context.handle(
        _cholesterolMgMeta,
        cholesterolMg.isAcceptableOrUnknown(
          data['cholesterol_mg']!,
          _cholesterolMgMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalFood map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalFood(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      baseAmountG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}base_amount_g'],
      )!,
      defaultServingG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_serving_g'],
      )!,
      servingLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serving_label'],
      )!,
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}kcal'],
      )!,
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_g'],
      )!,
      carbsG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs_g'],
      )!,
      fatsG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fats_g'],
      )!,
      sugarsG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sugars_g'],
      ),
      fiberG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fiber_g'],
      ),
      saturatedFatG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}saturated_fat_g'],
      ),
      monounsaturatedFatG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monounsaturated_fat_g'],
      ),
      polyunsaturatedFatG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}polyunsaturated_fat_g'],
      ),
      transFatG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}trans_fat_g'],
      ),
      saltG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}salt_g'],
      ),
      sodiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sodium_mg'],
      ),
      cholesterolMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cholesterol_mg'],
      ),
    );
  }

  @override
  $LocalFoodsTable createAlias(String alias) {
    return $LocalFoodsTable(attachedDatabase, alias);
  }
}

class LocalFood extends DataClass implements Insertable<LocalFood> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String? ownerUserId;
  final String name;
  final String? brand;
  final String? barcode;
  final String source;
  final double baseAmountG;
  final double defaultServingG;
  final String servingLabel;
  final double kcal;
  final double proteinG;
  final double carbsG;
  final double fatsG;
  final double? sugarsG;
  final double? fiberG;
  final double? saturatedFatG;
  final double? monounsaturatedFatG;
  final double? polyunsaturatedFatG;
  final double? transFatG;
  final double? saltG;
  final double? sodiumMg;
  final double? cholesterolMg;
  const LocalFood({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    this.ownerUserId,
    required this.name,
    this.brand,
    this.barcode,
    required this.source,
    required this.baseAmountG,
    required this.defaultServingG,
    required this.servingLabel,
    required this.kcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
    this.sugarsG,
    this.fiberG,
    this.saturatedFatG,
    this.monounsaturatedFatG,
    this.polyunsaturatedFatG,
    this.transFatG,
    this.saltG,
    this.sodiumMg,
    this.cholesterolMg,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || ownerUserId != null) {
      map['owner_user_id'] = Variable<String>(ownerUserId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    map['source'] = Variable<String>(source);
    map['base_amount_g'] = Variable<double>(baseAmountG);
    map['default_serving_g'] = Variable<double>(defaultServingG);
    map['serving_label'] = Variable<String>(servingLabel);
    map['kcal'] = Variable<double>(kcal);
    map['protein_g'] = Variable<double>(proteinG);
    map['carbs_g'] = Variable<double>(carbsG);
    map['fats_g'] = Variable<double>(fatsG);
    if (!nullToAbsent || sugarsG != null) {
      map['sugars_g'] = Variable<double>(sugarsG);
    }
    if (!nullToAbsent || fiberG != null) {
      map['fiber_g'] = Variable<double>(fiberG);
    }
    if (!nullToAbsent || saturatedFatG != null) {
      map['saturated_fat_g'] = Variable<double>(saturatedFatG);
    }
    if (!nullToAbsent || monounsaturatedFatG != null) {
      map['monounsaturated_fat_g'] = Variable<double>(monounsaturatedFatG);
    }
    if (!nullToAbsent || polyunsaturatedFatG != null) {
      map['polyunsaturated_fat_g'] = Variable<double>(polyunsaturatedFatG);
    }
    if (!nullToAbsent || transFatG != null) {
      map['trans_fat_g'] = Variable<double>(transFatG);
    }
    if (!nullToAbsent || saltG != null) {
      map['salt_g'] = Variable<double>(saltG);
    }
    if (!nullToAbsent || sodiumMg != null) {
      map['sodium_mg'] = Variable<double>(sodiumMg);
    }
    if (!nullToAbsent || cholesterolMg != null) {
      map['cholesterol_mg'] = Variable<double>(cholesterolMg);
    }
    return map;
  }

  LocalFoodsCompanion toCompanion(bool nullToAbsent) {
    return LocalFoodsCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      ownerUserId: ownerUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerUserId),
      name: Value(name),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      source: Value(source),
      baseAmountG: Value(baseAmountG),
      defaultServingG: Value(defaultServingG),
      servingLabel: Value(servingLabel),
      kcal: Value(kcal),
      proteinG: Value(proteinG),
      carbsG: Value(carbsG),
      fatsG: Value(fatsG),
      sugarsG: sugarsG == null && nullToAbsent
          ? const Value.absent()
          : Value(sugarsG),
      fiberG: fiberG == null && nullToAbsent
          ? const Value.absent()
          : Value(fiberG),
      saturatedFatG: saturatedFatG == null && nullToAbsent
          ? const Value.absent()
          : Value(saturatedFatG),
      monounsaturatedFatG: monounsaturatedFatG == null && nullToAbsent
          ? const Value.absent()
          : Value(monounsaturatedFatG),
      polyunsaturatedFatG: polyunsaturatedFatG == null && nullToAbsent
          ? const Value.absent()
          : Value(polyunsaturatedFatG),
      transFatG: transFatG == null && nullToAbsent
          ? const Value.absent()
          : Value(transFatG),
      saltG: saltG == null && nullToAbsent
          ? const Value.absent()
          : Value(saltG),
      sodiumMg: sodiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(sodiumMg),
      cholesterolMg: cholesterolMg == null && nullToAbsent
          ? const Value.absent()
          : Value(cholesterolMg),
    );
  }

  factory LocalFood.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalFood(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      ownerUserId: serializer.fromJson<String?>(json['ownerUserId']),
      name: serializer.fromJson<String>(json['name']),
      brand: serializer.fromJson<String?>(json['brand']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      source: serializer.fromJson<String>(json['source']),
      baseAmountG: serializer.fromJson<double>(json['baseAmountG']),
      defaultServingG: serializer.fromJson<double>(json['defaultServingG']),
      servingLabel: serializer.fromJson<String>(json['servingLabel']),
      kcal: serializer.fromJson<double>(json['kcal']),
      proteinG: serializer.fromJson<double>(json['proteinG']),
      carbsG: serializer.fromJson<double>(json['carbsG']),
      fatsG: serializer.fromJson<double>(json['fatsG']),
      sugarsG: serializer.fromJson<double?>(json['sugarsG']),
      fiberG: serializer.fromJson<double?>(json['fiberG']),
      saturatedFatG: serializer.fromJson<double?>(json['saturatedFatG']),
      monounsaturatedFatG: serializer.fromJson<double?>(
        json['monounsaturatedFatG'],
      ),
      polyunsaturatedFatG: serializer.fromJson<double?>(
        json['polyunsaturatedFatG'],
      ),
      transFatG: serializer.fromJson<double?>(json['transFatG']),
      saltG: serializer.fromJson<double?>(json['saltG']),
      sodiumMg: serializer.fromJson<double?>(json['sodiumMg']),
      cholesterolMg: serializer.fromJson<double?>(json['cholesterolMg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'ownerUserId': serializer.toJson<String?>(ownerUserId),
      'name': serializer.toJson<String>(name),
      'brand': serializer.toJson<String?>(brand),
      'barcode': serializer.toJson<String?>(barcode),
      'source': serializer.toJson<String>(source),
      'baseAmountG': serializer.toJson<double>(baseAmountG),
      'defaultServingG': serializer.toJson<double>(defaultServingG),
      'servingLabel': serializer.toJson<String>(servingLabel),
      'kcal': serializer.toJson<double>(kcal),
      'proteinG': serializer.toJson<double>(proteinG),
      'carbsG': serializer.toJson<double>(carbsG),
      'fatsG': serializer.toJson<double>(fatsG),
      'sugarsG': serializer.toJson<double?>(sugarsG),
      'fiberG': serializer.toJson<double?>(fiberG),
      'saturatedFatG': serializer.toJson<double?>(saturatedFatG),
      'monounsaturatedFatG': serializer.toJson<double?>(monounsaturatedFatG),
      'polyunsaturatedFatG': serializer.toJson<double?>(polyunsaturatedFatG),
      'transFatG': serializer.toJson<double?>(transFatG),
      'saltG': serializer.toJson<double?>(saltG),
      'sodiumMg': serializer.toJson<double?>(sodiumMg),
      'cholesterolMg': serializer.toJson<double?>(cholesterolMg),
    };
  }

  LocalFood copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    Value<String?> ownerUserId = const Value.absent(),
    String? name,
    Value<String?> brand = const Value.absent(),
    Value<String?> barcode = const Value.absent(),
    String? source,
    double? baseAmountG,
    double? defaultServingG,
    String? servingLabel,
    double? kcal,
    double? proteinG,
    double? carbsG,
    double? fatsG,
    Value<double?> sugarsG = const Value.absent(),
    Value<double?> fiberG = const Value.absent(),
    Value<double?> saturatedFatG = const Value.absent(),
    Value<double?> monounsaturatedFatG = const Value.absent(),
    Value<double?> polyunsaturatedFatG = const Value.absent(),
    Value<double?> transFatG = const Value.absent(),
    Value<double?> saltG = const Value.absent(),
    Value<double?> sodiumMg = const Value.absent(),
    Value<double?> cholesterolMg = const Value.absent(),
  }) => LocalFood(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    ownerUserId: ownerUserId.present ? ownerUserId.value : this.ownerUserId,
    name: name ?? this.name,
    brand: brand.present ? brand.value : this.brand,
    barcode: barcode.present ? barcode.value : this.barcode,
    source: source ?? this.source,
    baseAmountG: baseAmountG ?? this.baseAmountG,
    defaultServingG: defaultServingG ?? this.defaultServingG,
    servingLabel: servingLabel ?? this.servingLabel,
    kcal: kcal ?? this.kcal,
    proteinG: proteinG ?? this.proteinG,
    carbsG: carbsG ?? this.carbsG,
    fatsG: fatsG ?? this.fatsG,
    sugarsG: sugarsG.present ? sugarsG.value : this.sugarsG,
    fiberG: fiberG.present ? fiberG.value : this.fiberG,
    saturatedFatG: saturatedFatG.present
        ? saturatedFatG.value
        : this.saturatedFatG,
    monounsaturatedFatG: monounsaturatedFatG.present
        ? monounsaturatedFatG.value
        : this.monounsaturatedFatG,
    polyunsaturatedFatG: polyunsaturatedFatG.present
        ? polyunsaturatedFatG.value
        : this.polyunsaturatedFatG,
    transFatG: transFatG.present ? transFatG.value : this.transFatG,
    saltG: saltG.present ? saltG.value : this.saltG,
    sodiumMg: sodiumMg.present ? sodiumMg.value : this.sodiumMg,
    cholesterolMg: cholesterolMg.present
        ? cholesterolMg.value
        : this.cholesterolMg,
  );
  LocalFood copyWithCompanion(LocalFoodsCompanion data) {
    return LocalFood(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      source: data.source.present ? data.source.value : this.source,
      baseAmountG: data.baseAmountG.present
          ? data.baseAmountG.value
          : this.baseAmountG,
      defaultServingG: data.defaultServingG.present
          ? data.defaultServingG.value
          : this.defaultServingG,
      servingLabel: data.servingLabel.present
          ? data.servingLabel.value
          : this.servingLabel,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      carbsG: data.carbsG.present ? data.carbsG.value : this.carbsG,
      fatsG: data.fatsG.present ? data.fatsG.value : this.fatsG,
      sugarsG: data.sugarsG.present ? data.sugarsG.value : this.sugarsG,
      fiberG: data.fiberG.present ? data.fiberG.value : this.fiberG,
      saturatedFatG: data.saturatedFatG.present
          ? data.saturatedFatG.value
          : this.saturatedFatG,
      monounsaturatedFatG: data.monounsaturatedFatG.present
          ? data.monounsaturatedFatG.value
          : this.monounsaturatedFatG,
      polyunsaturatedFatG: data.polyunsaturatedFatG.present
          ? data.polyunsaturatedFatG.value
          : this.polyunsaturatedFatG,
      transFatG: data.transFatG.present ? data.transFatG.value : this.transFatG,
      saltG: data.saltG.present ? data.saltG.value : this.saltG,
      sodiumMg: data.sodiumMg.present ? data.sodiumMg.value : this.sodiumMg,
      cholesterolMg: data.cholesterolMg.present
          ? data.cholesterolMg.value
          : this.cholesterolMg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalFood(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('barcode: $barcode, ')
          ..write('source: $source, ')
          ..write('baseAmountG: $baseAmountG, ')
          ..write('defaultServingG: $defaultServingG, ')
          ..write('servingLabel: $servingLabel, ')
          ..write('kcal: $kcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatsG: $fatsG, ')
          ..write('sugarsG: $sugarsG, ')
          ..write('fiberG: $fiberG, ')
          ..write('saturatedFatG: $saturatedFatG, ')
          ..write('monounsaturatedFatG: $monounsaturatedFatG, ')
          ..write('polyunsaturatedFatG: $polyunsaturatedFatG, ')
          ..write('transFatG: $transFatG, ')
          ..write('saltG: $saltG, ')
          ..write('sodiumMg: $sodiumMg, ')
          ..write('cholesterolMg: $cholesterolMg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    ownerUserId,
    name,
    brand,
    barcode,
    source,
    baseAmountG,
    defaultServingG,
    servingLabel,
    kcal,
    proteinG,
    carbsG,
    fatsG,
    sugarsG,
    fiberG,
    saturatedFatG,
    monounsaturatedFatG,
    polyunsaturatedFatG,
    transFatG,
    saltG,
    sodiumMg,
    cholesterolMg,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalFood &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.ownerUserId == this.ownerUserId &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.barcode == this.barcode &&
          other.source == this.source &&
          other.baseAmountG == this.baseAmountG &&
          other.defaultServingG == this.defaultServingG &&
          other.servingLabel == this.servingLabel &&
          other.kcal == this.kcal &&
          other.proteinG == this.proteinG &&
          other.carbsG == this.carbsG &&
          other.fatsG == this.fatsG &&
          other.sugarsG == this.sugarsG &&
          other.fiberG == this.fiberG &&
          other.saturatedFatG == this.saturatedFatG &&
          other.monounsaturatedFatG == this.monounsaturatedFatG &&
          other.polyunsaturatedFatG == this.polyunsaturatedFatG &&
          other.transFatG == this.transFatG &&
          other.saltG == this.saltG &&
          other.sodiumMg == this.sodiumMg &&
          other.cholesterolMg == this.cholesterolMg);
}

class LocalFoodsCompanion extends UpdateCompanion<LocalFood> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String?> ownerUserId;
  final Value<String> name;
  final Value<String?> brand;
  final Value<String?> barcode;
  final Value<String> source;
  final Value<double> baseAmountG;
  final Value<double> defaultServingG;
  final Value<String> servingLabel;
  final Value<double> kcal;
  final Value<double> proteinG;
  final Value<double> carbsG;
  final Value<double> fatsG;
  final Value<double?> sugarsG;
  final Value<double?> fiberG;
  final Value<double?> saturatedFatG;
  final Value<double?> monounsaturatedFatG;
  final Value<double?> polyunsaturatedFatG;
  final Value<double?> transFatG;
  final Value<double?> saltG;
  final Value<double?> sodiumMg;
  final Value<double?> cholesterolMg;
  final Value<int> rowid;
  const LocalFoodsCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.barcode = const Value.absent(),
    this.source = const Value.absent(),
    this.baseAmountG = const Value.absent(),
    this.defaultServingG = const Value.absent(),
    this.servingLabel = const Value.absent(),
    this.kcal = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbsG = const Value.absent(),
    this.fatsG = const Value.absent(),
    this.sugarsG = const Value.absent(),
    this.fiberG = const Value.absent(),
    this.saturatedFatG = const Value.absent(),
    this.monounsaturatedFatG = const Value.absent(),
    this.polyunsaturatedFatG = const Value.absent(),
    this.transFatG = const Value.absent(),
    this.saltG = const Value.absent(),
    this.sodiumMg = const Value.absent(),
    this.cholesterolMg = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalFoodsCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    required String name,
    this.brand = const Value.absent(),
    this.barcode = const Value.absent(),
    required String source,
    this.baseAmountG = const Value.absent(),
    this.defaultServingG = const Value.absent(),
    this.servingLabel = const Value.absent(),
    required double kcal,
    required double proteinG,
    required double carbsG,
    required double fatsG,
    this.sugarsG = const Value.absent(),
    this.fiberG = const Value.absent(),
    this.saturatedFatG = const Value.absent(),
    this.monounsaturatedFatG = const Value.absent(),
    this.polyunsaturatedFatG = const Value.absent(),
    this.transFatG = const Value.absent(),
    this.saltG = const Value.absent(),
    this.sodiumMg = const Value.absent(),
    this.cholesterolMg = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       name = Value(name),
       source = Value(source),
       kcal = Value(kcal),
       proteinG = Value(proteinG),
       carbsG = Value(carbsG),
       fatsG = Value(fatsG);
  static Insertable<LocalFood> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? ownerUserId,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<String>? barcode,
    Expression<String>? source,
    Expression<double>? baseAmountG,
    Expression<double>? defaultServingG,
    Expression<String>? servingLabel,
    Expression<double>? kcal,
    Expression<double>? proteinG,
    Expression<double>? carbsG,
    Expression<double>? fatsG,
    Expression<double>? sugarsG,
    Expression<double>? fiberG,
    Expression<double>? saturatedFatG,
    Expression<double>? monounsaturatedFatG,
    Expression<double>? polyunsaturatedFatG,
    Expression<double>? transFatG,
    Expression<double>? saltG,
    Expression<double>? sodiumMg,
    Expression<double>? cholesterolMg,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (barcode != null) 'barcode': barcode,
      if (source != null) 'source': source,
      if (baseAmountG != null) 'base_amount_g': baseAmountG,
      if (defaultServingG != null) 'default_serving_g': defaultServingG,
      if (servingLabel != null) 'serving_label': servingLabel,
      if (kcal != null) 'kcal': kcal,
      if (proteinG != null) 'protein_g': proteinG,
      if (carbsG != null) 'carbs_g': carbsG,
      if (fatsG != null) 'fats_g': fatsG,
      if (sugarsG != null) 'sugars_g': sugarsG,
      if (fiberG != null) 'fiber_g': fiberG,
      if (saturatedFatG != null) 'saturated_fat_g': saturatedFatG,
      if (monounsaturatedFatG != null)
        'monounsaturated_fat_g': monounsaturatedFatG,
      if (polyunsaturatedFatG != null)
        'polyunsaturated_fat_g': polyunsaturatedFatG,
      if (transFatG != null) 'trans_fat_g': transFatG,
      if (saltG != null) 'salt_g': saltG,
      if (sodiumMg != null) 'sodium_mg': sodiumMg,
      if (cholesterolMg != null) 'cholesterol_mg': cholesterolMg,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalFoodsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String?>? ownerUserId,
    Value<String>? name,
    Value<String?>? brand,
    Value<String?>? barcode,
    Value<String>? source,
    Value<double>? baseAmountG,
    Value<double>? defaultServingG,
    Value<String>? servingLabel,
    Value<double>? kcal,
    Value<double>? proteinG,
    Value<double>? carbsG,
    Value<double>? fatsG,
    Value<double?>? sugarsG,
    Value<double?>? fiberG,
    Value<double?>? saturatedFatG,
    Value<double?>? monounsaturatedFatG,
    Value<double?>? polyunsaturatedFatG,
    Value<double?>? transFatG,
    Value<double?>? saltG,
    Value<double?>? sodiumMg,
    Value<double?>? cholesterolMg,
    Value<int>? rowid,
  }) {
    return LocalFoodsCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      barcode: barcode ?? this.barcode,
      source: source ?? this.source,
      baseAmountG: baseAmountG ?? this.baseAmountG,
      defaultServingG: defaultServingG ?? this.defaultServingG,
      servingLabel: servingLabel ?? this.servingLabel,
      kcal: kcal ?? this.kcal,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatsG: fatsG ?? this.fatsG,
      sugarsG: sugarsG ?? this.sugarsG,
      fiberG: fiberG ?? this.fiberG,
      saturatedFatG: saturatedFatG ?? this.saturatedFatG,
      monounsaturatedFatG: monounsaturatedFatG ?? this.monounsaturatedFatG,
      polyunsaturatedFatG: polyunsaturatedFatG ?? this.polyunsaturatedFatG,
      transFatG: transFatG ?? this.transFatG,
      saltG: saltG ?? this.saltG,
      sodiumMg: sodiumMg ?? this.sodiumMg,
      cholesterolMg: cholesterolMg ?? this.cholesterolMg,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (baseAmountG.present) {
      map['base_amount_g'] = Variable<double>(baseAmountG.value);
    }
    if (defaultServingG.present) {
      map['default_serving_g'] = Variable<double>(defaultServingG.value);
    }
    if (servingLabel.present) {
      map['serving_label'] = Variable<String>(servingLabel.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<double>(kcal.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<double>(proteinG.value);
    }
    if (carbsG.present) {
      map['carbs_g'] = Variable<double>(carbsG.value);
    }
    if (fatsG.present) {
      map['fats_g'] = Variable<double>(fatsG.value);
    }
    if (sugarsG.present) {
      map['sugars_g'] = Variable<double>(sugarsG.value);
    }
    if (fiberG.present) {
      map['fiber_g'] = Variable<double>(fiberG.value);
    }
    if (saturatedFatG.present) {
      map['saturated_fat_g'] = Variable<double>(saturatedFatG.value);
    }
    if (monounsaturatedFatG.present) {
      map['monounsaturated_fat_g'] = Variable<double>(
        monounsaturatedFatG.value,
      );
    }
    if (polyunsaturatedFatG.present) {
      map['polyunsaturated_fat_g'] = Variable<double>(
        polyunsaturatedFatG.value,
      );
    }
    if (transFatG.present) {
      map['trans_fat_g'] = Variable<double>(transFatG.value);
    }
    if (saltG.present) {
      map['salt_g'] = Variable<double>(saltG.value);
    }
    if (sodiumMg.present) {
      map['sodium_mg'] = Variable<double>(sodiumMg.value);
    }
    if (cholesterolMg.present) {
      map['cholesterol_mg'] = Variable<double>(cholesterolMg.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalFoodsCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('barcode: $barcode, ')
          ..write('source: $source, ')
          ..write('baseAmountG: $baseAmountG, ')
          ..write('defaultServingG: $defaultServingG, ')
          ..write('servingLabel: $servingLabel, ')
          ..write('kcal: $kcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatsG: $fatsG, ')
          ..write('sugarsG: $sugarsG, ')
          ..write('fiberG: $fiberG, ')
          ..write('saturatedFatG: $saturatedFatG, ')
          ..write('monounsaturatedFatG: $monounsaturatedFatG, ')
          ..write('polyunsaturatedFatG: $polyunsaturatedFatG, ')
          ..write('transFatG: $transFatG, ')
          ..write('saltG: $saltG, ')
          ..write('sodiumMg: $sodiumMg, ')
          ..write('cholesterolMg: $cholesterolMg, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalRecipesTable extends LocalRecipes
    with TableInfo<$LocalRecipesTable, LocalRecipe> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalRecipesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _servingsYieldMeta = const VerificationMeta(
    'servingsYield',
  );
  @override
  late final GeneratedColumn<double> servingsYield = GeneratedColumn<double>(
    'servings_yield',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant<double>(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    name,
    servingsYield,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_recipes';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalRecipe> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('servings_yield')) {
      context.handle(
        _servingsYieldMeta,
        servingsYield.isAcceptableOrUnknown(
          data['servings_yield']!,
          _servingsYieldMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalRecipe map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalRecipe(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      servingsYield: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}servings_yield'],
      )!,
    );
  }

  @override
  $LocalRecipesTable createAlias(String alias) {
    return $LocalRecipesTable(attachedDatabase, alias);
  }
}

class LocalRecipe extends DataClass implements Insertable<LocalRecipe> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String userId;
  final String name;
  final double servingsYield;
  const LocalRecipe({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    required this.userId,
    required this.name,
    required this.servingsYield,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    map['user_id'] = Variable<String>(userId);
    map['name'] = Variable<String>(name);
    map['servings_yield'] = Variable<double>(servingsYield);
    return map;
  }

  LocalRecipesCompanion toCompanion(bool nullToAbsent) {
    return LocalRecipesCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      userId: Value(userId),
      name: Value(name),
      servingsYield: Value(servingsYield),
    );
  }

  factory LocalRecipe.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalRecipe(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      userId: serializer.fromJson<String>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      servingsYield: serializer.fromJson<double>(json['servingsYield']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'userId': serializer.toJson<String>(userId),
      'name': serializer.toJson<String>(name),
      'servingsYield': serializer.toJson<double>(servingsYield),
    };
  }

  LocalRecipe copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    String? userId,
    String? name,
    double? servingsYield,
  }) => LocalRecipe(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    userId: userId ?? this.userId,
    name: name ?? this.name,
    servingsYield: servingsYield ?? this.servingsYield,
  );
  LocalRecipe copyWithCompanion(LocalRecipesCompanion data) {
    return LocalRecipe(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      servingsYield: data.servingsYield.present
          ? data.servingsYield.value
          : this.servingsYield,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalRecipe(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('servingsYield: $servingsYield')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    name,
    servingsYield,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalRecipe &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.servingsYield == this.servingsYield);
}

class LocalRecipesCompanion extends UpdateCompanion<LocalRecipe> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String> userId;
  final Value<String> name;
  final Value<double> servingsYield;
  final Value<int> rowid;
  const LocalRecipesCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.servingsYield = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalRecipesCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    required String userId,
    required String name,
    this.servingsYield = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       userId = Value(userId),
       name = Value(name);
  static Insertable<LocalRecipe> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<double>? servingsYield,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (servingsYield != null) 'servings_yield': servingsYield,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalRecipesCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String>? userId,
    Value<String>? name,
    Value<double>? servingsYield,
    Value<int>? rowid,
  }) {
    return LocalRecipesCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      servingsYield: servingsYield ?? this.servingsYield,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (servingsYield.present) {
      map['servings_yield'] = Variable<double>(servingsYield.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalRecipesCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('servingsYield: $servingsYield, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalRecipeIngredientsTable extends LocalRecipeIngredients
    with TableInfo<$LocalRecipeIngredientsTable, LocalRecipeIngredient> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalRecipeIngredientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _recipeIdMeta = const VerificationMeta(
    'recipeId',
  );
  @override
  late final GeneratedColumn<String> recipeId = GeneratedColumn<String>(
    'recipe_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<String> foodId = GeneratedColumn<String>(
    'food_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountGMeta = const VerificationMeta(
    'amountG',
  );
  @override
  late final GeneratedColumn<double> amountG = GeneratedColumn<double>(
    'amount_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    recipeId,
    foodId,
    amountG,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_recipe_ingredients';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalRecipeIngredient> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('recipe_id')) {
      context.handle(
        _recipeIdMeta,
        recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recipeIdMeta);
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_foodIdMeta);
    }
    if (data.containsKey('amount_g')) {
      context.handle(
        _amountGMeta,
        amountG.isAcceptableOrUnknown(data['amount_g']!, _amountGMeta),
      );
    } else if (isInserting) {
      context.missing(_amountGMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalRecipeIngredient map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalRecipeIngredient(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      recipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe_id'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_id'],
      )!,
      amountG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount_g'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $LocalRecipeIngredientsTable createAlias(String alias) {
    return $LocalRecipeIngredientsTable(attachedDatabase, alias);
  }
}

class LocalRecipeIngredient extends DataClass
    implements Insertable<LocalRecipeIngredient> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String recipeId;
  final String foodId;
  final double amountG;
  final int position;
  const LocalRecipeIngredient({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    required this.recipeId,
    required this.foodId,
    required this.amountG,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    map['recipe_id'] = Variable<String>(recipeId);
    map['food_id'] = Variable<String>(foodId);
    map['amount_g'] = Variable<double>(amountG);
    map['position'] = Variable<int>(position);
    return map;
  }

  LocalRecipeIngredientsCompanion toCompanion(bool nullToAbsent) {
    return LocalRecipeIngredientsCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      recipeId: Value(recipeId),
      foodId: Value(foodId),
      amountG: Value(amountG),
      position: Value(position),
    );
  }

  factory LocalRecipeIngredient.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalRecipeIngredient(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      recipeId: serializer.fromJson<String>(json['recipeId']),
      foodId: serializer.fromJson<String>(json['foodId']),
      amountG: serializer.fromJson<double>(json['amountG']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'recipeId': serializer.toJson<String>(recipeId),
      'foodId': serializer.toJson<String>(foodId),
      'amountG': serializer.toJson<double>(amountG),
      'position': serializer.toJson<int>(position),
    };
  }

  LocalRecipeIngredient copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    String? recipeId,
    String? foodId,
    double? amountG,
    int? position,
  }) => LocalRecipeIngredient(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    recipeId: recipeId ?? this.recipeId,
    foodId: foodId ?? this.foodId,
    amountG: amountG ?? this.amountG,
    position: position ?? this.position,
  );
  LocalRecipeIngredient copyWithCompanion(
    LocalRecipeIngredientsCompanion data,
  ) {
    return LocalRecipeIngredient(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      amountG: data.amountG.present ? data.amountG.value : this.amountG,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalRecipeIngredient(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('recipeId: $recipeId, ')
          ..write('foodId: $foodId, ')
          ..write('amountG: $amountG, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    recipeId,
    foodId,
    amountG,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalRecipeIngredient &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.recipeId == this.recipeId &&
          other.foodId == this.foodId &&
          other.amountG == this.amountG &&
          other.position == this.position);
}

class LocalRecipeIngredientsCompanion
    extends UpdateCompanion<LocalRecipeIngredient> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String> recipeId;
  final Value<String> foodId;
  final Value<double> amountG;
  final Value<int> position;
  final Value<int> rowid;
  const LocalRecipeIngredientsCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.foodId = const Value.absent(),
    this.amountG = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalRecipeIngredientsCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    required String recipeId,
    required String foodId,
    required double amountG,
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       recipeId = Value(recipeId),
       foodId = Value(foodId),
       amountG = Value(amountG);
  static Insertable<LocalRecipeIngredient> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? recipeId,
    Expression<String>? foodId,
    Expression<double>? amountG,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (recipeId != null) 'recipe_id': recipeId,
      if (foodId != null) 'food_id': foodId,
      if (amountG != null) 'amount_g': amountG,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalRecipeIngredientsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String>? recipeId,
    Value<String>? foodId,
    Value<double>? amountG,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return LocalRecipeIngredientsCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      recipeId: recipeId ?? this.recipeId,
      foodId: foodId ?? this.foodId,
      amountG: amountG ?? this.amountG,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (recipeId.present) {
      map['recipe_id'] = Variable<String>(recipeId.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<String>(foodId.value);
    }
    if (amountG.present) {
      map['amount_g'] = Variable<double>(amountG.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalRecipeIngredientsCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('recipeId: $recipeId, ')
          ..write('foodId: $foodId, ')
          ..write('amountG: $amountG, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalDiaryEntriesTable extends LocalDiaryEntries
    with TableInfo<$LocalDiaryEntriesTable, LocalDiaryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalDiaryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _diaryDateIsoMeta = const VerificationMeta(
    'diaryDateIso',
  );
  @override
  late final GeneratedColumn<String> diaryDateIso = GeneratedColumn<String>(
    'diary_date_iso',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mealSlotIdMeta = const VerificationMeta(
    'mealSlotId',
  );
  @override
  late final GeneratedColumn<String> mealSlotId = GeneratedColumn<String>(
    'meal_slot_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<String> foodId = GeneratedColumn<String>(
    'food_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recipeIdMeta = const VerificationMeta(
    'recipeId',
  );
  @override
  late final GeneratedColumn<String> recipeId = GeneratedColumn<String>(
    'recipe_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _itemNameSnapshotMeta = const VerificationMeta(
    'itemNameSnapshot',
  );
  @override
  late final GeneratedColumn<String> itemNameSnapshot = GeneratedColumn<String>(
    'item_name_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityGMeta = const VerificationMeta(
    'quantityG',
  );
  @override
  late final GeneratedColumn<double> quantityG = GeneratedColumn<double>(
    'quantity_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _servingsCountMeta = const VerificationMeta(
    'servingsCount',
  );
  @override
  late final GeneratedColumn<double> servingsCount = GeneratedColumn<double>(
    'servings_count',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<double> kcal = GeneratedColumn<double>(
    'kcal',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<double> proteinG = GeneratedColumn<double>(
    'protein_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carbsGMeta = const VerificationMeta('carbsG');
  @override
  late final GeneratedColumn<double> carbsG = GeneratedColumn<double>(
    'carbs_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fatsGMeta = const VerificationMeta('fatsG');
  @override
  late final GeneratedColumn<double> fatsG = GeneratedColumn<double>(
    'fats_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    diaryDateIso,
    mealSlotId,
    foodId,
    recipeId,
    itemNameSnapshot,
    quantityG,
    servingsCount,
    kcal,
    proteinG,
    carbsG,
    fatsG,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_diary_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalDiaryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('diary_date_iso')) {
      context.handle(
        _diaryDateIsoMeta,
        diaryDateIso.isAcceptableOrUnknown(
          data['diary_date_iso']!,
          _diaryDateIsoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_diaryDateIsoMeta);
    }
    if (data.containsKey('meal_slot_id')) {
      context.handle(
        _mealSlotIdMeta,
        mealSlotId.isAcceptableOrUnknown(
          data['meal_slot_id']!,
          _mealSlotIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mealSlotIdMeta);
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    }
    if (data.containsKey('recipe_id')) {
      context.handle(
        _recipeIdMeta,
        recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta),
      );
    }
    if (data.containsKey('item_name_snapshot')) {
      context.handle(
        _itemNameSnapshotMeta,
        itemNameSnapshot.isAcceptableOrUnknown(
          data['item_name_snapshot']!,
          _itemNameSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_itemNameSnapshotMeta);
    }
    if (data.containsKey('quantity_g')) {
      context.handle(
        _quantityGMeta,
        quantityG.isAcceptableOrUnknown(data['quantity_g']!, _quantityGMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityGMeta);
    }
    if (data.containsKey('servings_count')) {
      context.handle(
        _servingsCountMeta,
        servingsCount.isAcceptableOrUnknown(
          data['servings_count']!,
          _servingsCountMeta,
        ),
      );
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    } else if (isInserting) {
      context.missing(_kcalMeta);
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    } else if (isInserting) {
      context.missing(_proteinGMeta);
    }
    if (data.containsKey('carbs_g')) {
      context.handle(
        _carbsGMeta,
        carbsG.isAcceptableOrUnknown(data['carbs_g']!, _carbsGMeta),
      );
    } else if (isInserting) {
      context.missing(_carbsGMeta);
    }
    if (data.containsKey('fats_g')) {
      context.handle(
        _fatsGMeta,
        fatsG.isAcceptableOrUnknown(data['fats_g']!, _fatsGMeta),
      );
    } else if (isInserting) {
      context.missing(_fatsGMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalDiaryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalDiaryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      diaryDateIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diary_date_iso'],
      )!,
      mealSlotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meal_slot_id'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_id'],
      ),
      recipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe_id'],
      ),
      itemNameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_name_snapshot'],
      )!,
      quantityG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity_g'],
      )!,
      servingsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}servings_count'],
      ),
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}kcal'],
      )!,
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_g'],
      )!,
      carbsG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs_g'],
      )!,
      fatsG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fats_g'],
      )!,
    );
  }

  @override
  $LocalDiaryEntriesTable createAlias(String alias) {
    return $LocalDiaryEntriesTable(attachedDatabase, alias);
  }
}

class LocalDiaryEntry extends DataClass implements Insertable<LocalDiaryEntry> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String userId;
  final String diaryDateIso;
  final String mealSlotId;
  final String? foodId;
  final String? recipeId;
  final String itemNameSnapshot;
  final double quantityG;
  final double? servingsCount;
  final double kcal;
  final double proteinG;
  final double carbsG;
  final double fatsG;
  const LocalDiaryEntry({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    required this.userId,
    required this.diaryDateIso,
    required this.mealSlotId,
    this.foodId,
    this.recipeId,
    required this.itemNameSnapshot,
    required this.quantityG,
    this.servingsCount,
    required this.kcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    map['user_id'] = Variable<String>(userId);
    map['diary_date_iso'] = Variable<String>(diaryDateIso);
    map['meal_slot_id'] = Variable<String>(mealSlotId);
    if (!nullToAbsent || foodId != null) {
      map['food_id'] = Variable<String>(foodId);
    }
    if (!nullToAbsent || recipeId != null) {
      map['recipe_id'] = Variable<String>(recipeId);
    }
    map['item_name_snapshot'] = Variable<String>(itemNameSnapshot);
    map['quantity_g'] = Variable<double>(quantityG);
    if (!nullToAbsent || servingsCount != null) {
      map['servings_count'] = Variable<double>(servingsCount);
    }
    map['kcal'] = Variable<double>(kcal);
    map['protein_g'] = Variable<double>(proteinG);
    map['carbs_g'] = Variable<double>(carbsG);
    map['fats_g'] = Variable<double>(fatsG);
    return map;
  }

  LocalDiaryEntriesCompanion toCompanion(bool nullToAbsent) {
    return LocalDiaryEntriesCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      userId: Value(userId),
      diaryDateIso: Value(diaryDateIso),
      mealSlotId: Value(mealSlotId),
      foodId: foodId == null && nullToAbsent
          ? const Value.absent()
          : Value(foodId),
      recipeId: recipeId == null && nullToAbsent
          ? const Value.absent()
          : Value(recipeId),
      itemNameSnapshot: Value(itemNameSnapshot),
      quantityG: Value(quantityG),
      servingsCount: servingsCount == null && nullToAbsent
          ? const Value.absent()
          : Value(servingsCount),
      kcal: Value(kcal),
      proteinG: Value(proteinG),
      carbsG: Value(carbsG),
      fatsG: Value(fatsG),
    );
  }

  factory LocalDiaryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalDiaryEntry(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      userId: serializer.fromJson<String>(json['userId']),
      diaryDateIso: serializer.fromJson<String>(json['diaryDateIso']),
      mealSlotId: serializer.fromJson<String>(json['mealSlotId']),
      foodId: serializer.fromJson<String?>(json['foodId']),
      recipeId: serializer.fromJson<String?>(json['recipeId']),
      itemNameSnapshot: serializer.fromJson<String>(json['itemNameSnapshot']),
      quantityG: serializer.fromJson<double>(json['quantityG']),
      servingsCount: serializer.fromJson<double?>(json['servingsCount']),
      kcal: serializer.fromJson<double>(json['kcal']),
      proteinG: serializer.fromJson<double>(json['proteinG']),
      carbsG: serializer.fromJson<double>(json['carbsG']),
      fatsG: serializer.fromJson<double>(json['fatsG']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'userId': serializer.toJson<String>(userId),
      'diaryDateIso': serializer.toJson<String>(diaryDateIso),
      'mealSlotId': serializer.toJson<String>(mealSlotId),
      'foodId': serializer.toJson<String?>(foodId),
      'recipeId': serializer.toJson<String?>(recipeId),
      'itemNameSnapshot': serializer.toJson<String>(itemNameSnapshot),
      'quantityG': serializer.toJson<double>(quantityG),
      'servingsCount': serializer.toJson<double?>(servingsCount),
      'kcal': serializer.toJson<double>(kcal),
      'proteinG': serializer.toJson<double>(proteinG),
      'carbsG': serializer.toJson<double>(carbsG),
      'fatsG': serializer.toJson<double>(fatsG),
    };
  }

  LocalDiaryEntry copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    String? userId,
    String? diaryDateIso,
    String? mealSlotId,
    Value<String?> foodId = const Value.absent(),
    Value<String?> recipeId = const Value.absent(),
    String? itemNameSnapshot,
    double? quantityG,
    Value<double?> servingsCount = const Value.absent(),
    double? kcal,
    double? proteinG,
    double? carbsG,
    double? fatsG,
  }) => LocalDiaryEntry(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    userId: userId ?? this.userId,
    diaryDateIso: diaryDateIso ?? this.diaryDateIso,
    mealSlotId: mealSlotId ?? this.mealSlotId,
    foodId: foodId.present ? foodId.value : this.foodId,
    recipeId: recipeId.present ? recipeId.value : this.recipeId,
    itemNameSnapshot: itemNameSnapshot ?? this.itemNameSnapshot,
    quantityG: quantityG ?? this.quantityG,
    servingsCount: servingsCount.present
        ? servingsCount.value
        : this.servingsCount,
    kcal: kcal ?? this.kcal,
    proteinG: proteinG ?? this.proteinG,
    carbsG: carbsG ?? this.carbsG,
    fatsG: fatsG ?? this.fatsG,
  );
  LocalDiaryEntry copyWithCompanion(LocalDiaryEntriesCompanion data) {
    return LocalDiaryEntry(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      userId: data.userId.present ? data.userId.value : this.userId,
      diaryDateIso: data.diaryDateIso.present
          ? data.diaryDateIso.value
          : this.diaryDateIso,
      mealSlotId: data.mealSlotId.present
          ? data.mealSlotId.value
          : this.mealSlotId,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      itemNameSnapshot: data.itemNameSnapshot.present
          ? data.itemNameSnapshot.value
          : this.itemNameSnapshot,
      quantityG: data.quantityG.present ? data.quantityG.value : this.quantityG,
      servingsCount: data.servingsCount.present
          ? data.servingsCount.value
          : this.servingsCount,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      carbsG: data.carbsG.present ? data.carbsG.value : this.carbsG,
      fatsG: data.fatsG.present ? data.fatsG.value : this.fatsG,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalDiaryEntry(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('diaryDateIso: $diaryDateIso, ')
          ..write('mealSlotId: $mealSlotId, ')
          ..write('foodId: $foodId, ')
          ..write('recipeId: $recipeId, ')
          ..write('itemNameSnapshot: $itemNameSnapshot, ')
          ..write('quantityG: $quantityG, ')
          ..write('servingsCount: $servingsCount, ')
          ..write('kcal: $kcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatsG: $fatsG')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    diaryDateIso,
    mealSlotId,
    foodId,
    recipeId,
    itemNameSnapshot,
    quantityG,
    servingsCount,
    kcal,
    proteinG,
    carbsG,
    fatsG,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalDiaryEntry &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.userId == this.userId &&
          other.diaryDateIso == this.diaryDateIso &&
          other.mealSlotId == this.mealSlotId &&
          other.foodId == this.foodId &&
          other.recipeId == this.recipeId &&
          other.itemNameSnapshot == this.itemNameSnapshot &&
          other.quantityG == this.quantityG &&
          other.servingsCount == this.servingsCount &&
          other.kcal == this.kcal &&
          other.proteinG == this.proteinG &&
          other.carbsG == this.carbsG &&
          other.fatsG == this.fatsG);
}

class LocalDiaryEntriesCompanion extends UpdateCompanion<LocalDiaryEntry> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String> userId;
  final Value<String> diaryDateIso;
  final Value<String> mealSlotId;
  final Value<String?> foodId;
  final Value<String?> recipeId;
  final Value<String> itemNameSnapshot;
  final Value<double> quantityG;
  final Value<double?> servingsCount;
  final Value<double> kcal;
  final Value<double> proteinG;
  final Value<double> carbsG;
  final Value<double> fatsG;
  final Value<int> rowid;
  const LocalDiaryEntriesCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.userId = const Value.absent(),
    this.diaryDateIso = const Value.absent(),
    this.mealSlotId = const Value.absent(),
    this.foodId = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.itemNameSnapshot = const Value.absent(),
    this.quantityG = const Value.absent(),
    this.servingsCount = const Value.absent(),
    this.kcal = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbsG = const Value.absent(),
    this.fatsG = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalDiaryEntriesCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    required String userId,
    required String diaryDateIso,
    required String mealSlotId,
    this.foodId = const Value.absent(),
    this.recipeId = const Value.absent(),
    required String itemNameSnapshot,
    required double quantityG,
    this.servingsCount = const Value.absent(),
    required double kcal,
    required double proteinG,
    required double carbsG,
    required double fatsG,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       userId = Value(userId),
       diaryDateIso = Value(diaryDateIso),
       mealSlotId = Value(mealSlotId),
       itemNameSnapshot = Value(itemNameSnapshot),
       quantityG = Value(quantityG),
       kcal = Value(kcal),
       proteinG = Value(proteinG),
       carbsG = Value(carbsG),
       fatsG = Value(fatsG);
  static Insertable<LocalDiaryEntry> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? userId,
    Expression<String>? diaryDateIso,
    Expression<String>? mealSlotId,
    Expression<String>? foodId,
    Expression<String>? recipeId,
    Expression<String>? itemNameSnapshot,
    Expression<double>? quantityG,
    Expression<double>? servingsCount,
    Expression<double>? kcal,
    Expression<double>? proteinG,
    Expression<double>? carbsG,
    Expression<double>? fatsG,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (userId != null) 'user_id': userId,
      if (diaryDateIso != null) 'diary_date_iso': diaryDateIso,
      if (mealSlotId != null) 'meal_slot_id': mealSlotId,
      if (foodId != null) 'food_id': foodId,
      if (recipeId != null) 'recipe_id': recipeId,
      if (itemNameSnapshot != null) 'item_name_snapshot': itemNameSnapshot,
      if (quantityG != null) 'quantity_g': quantityG,
      if (servingsCount != null) 'servings_count': servingsCount,
      if (kcal != null) 'kcal': kcal,
      if (proteinG != null) 'protein_g': proteinG,
      if (carbsG != null) 'carbs_g': carbsG,
      if (fatsG != null) 'fats_g': fatsG,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalDiaryEntriesCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String>? userId,
    Value<String>? diaryDateIso,
    Value<String>? mealSlotId,
    Value<String?>? foodId,
    Value<String?>? recipeId,
    Value<String>? itemNameSnapshot,
    Value<double>? quantityG,
    Value<double?>? servingsCount,
    Value<double>? kcal,
    Value<double>? proteinG,
    Value<double>? carbsG,
    Value<double>? fatsG,
    Value<int>? rowid,
  }) {
    return LocalDiaryEntriesCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      userId: userId ?? this.userId,
      diaryDateIso: diaryDateIso ?? this.diaryDateIso,
      mealSlotId: mealSlotId ?? this.mealSlotId,
      foodId: foodId ?? this.foodId,
      recipeId: recipeId ?? this.recipeId,
      itemNameSnapshot: itemNameSnapshot ?? this.itemNameSnapshot,
      quantityG: quantityG ?? this.quantityG,
      servingsCount: servingsCount ?? this.servingsCount,
      kcal: kcal ?? this.kcal,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatsG: fatsG ?? this.fatsG,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (diaryDateIso.present) {
      map['diary_date_iso'] = Variable<String>(diaryDateIso.value);
    }
    if (mealSlotId.present) {
      map['meal_slot_id'] = Variable<String>(mealSlotId.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<String>(foodId.value);
    }
    if (recipeId.present) {
      map['recipe_id'] = Variable<String>(recipeId.value);
    }
    if (itemNameSnapshot.present) {
      map['item_name_snapshot'] = Variable<String>(itemNameSnapshot.value);
    }
    if (quantityG.present) {
      map['quantity_g'] = Variable<double>(quantityG.value);
    }
    if (servingsCount.present) {
      map['servings_count'] = Variable<double>(servingsCount.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<double>(kcal.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<double>(proteinG.value);
    }
    if (carbsG.present) {
      map['carbs_g'] = Variable<double>(carbsG.value);
    }
    if (fatsG.present) {
      map['fats_g'] = Variable<double>(fatsG.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalDiaryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('diaryDateIso: $diaryDateIso, ')
          ..write('mealSlotId: $mealSlotId, ')
          ..write('foodId: $foodId, ')
          ..write('recipeId: $recipeId, ')
          ..write('itemNameSnapshot: $itemNameSnapshot, ')
          ..write('quantityG: $quantityG, ')
          ..write('servingsCount: $servingsCount, ')
          ..write('kcal: $kcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatsG: $fatsG, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalWaterLogsTable extends LocalWaterLogs
    with TableInfo<$LocalWaterLogsTable, LocalWaterLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalWaterLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _diaryDateIsoMeta = const VerificationMeta(
    'diaryDateIso',
  );
  @override
  late final GeneratedColumn<String> diaryDateIso = GeneratedColumn<String>(
    'diary_date_iso',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMlMeta = const VerificationMeta(
    'amountMl',
  );
  @override
  late final GeneratedColumn<int> amountMl = GeneratedColumn<int>(
    'amount_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepUsedMlMeta = const VerificationMeta(
    'stepUsedMl',
  );
  @override
  late final GeneratedColumn<int> stepUsedMl = GeneratedColumn<int>(
    'step_used_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(250),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    diaryDateIso,
    amountMl,
    stepUsedMl,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_water_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalWaterLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('diary_date_iso')) {
      context.handle(
        _diaryDateIsoMeta,
        diaryDateIso.isAcceptableOrUnknown(
          data['diary_date_iso']!,
          _diaryDateIsoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_diaryDateIsoMeta);
    }
    if (data.containsKey('amount_ml')) {
      context.handle(
        _amountMlMeta,
        amountMl.isAcceptableOrUnknown(data['amount_ml']!, _amountMlMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMlMeta);
    }
    if (data.containsKey('step_used_ml')) {
      context.handle(
        _stepUsedMlMeta,
        stepUsedMl.isAcceptableOrUnknown(
          data['step_used_ml']!,
          _stepUsedMlMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalWaterLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalWaterLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      diaryDateIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diary_date_iso'],
      )!,
      amountMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_ml'],
      )!,
      stepUsedMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_used_ml'],
      )!,
    );
  }

  @override
  $LocalWaterLogsTable createAlias(String alias) {
    return $LocalWaterLogsTable(attachedDatabase, alias);
  }
}

class LocalWaterLog extends DataClass implements Insertable<LocalWaterLog> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String userId;
  final String diaryDateIso;
  final int amountMl;
  final int stepUsedMl;
  const LocalWaterLog({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    required this.userId,
    required this.diaryDateIso,
    required this.amountMl,
    required this.stepUsedMl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    map['user_id'] = Variable<String>(userId);
    map['diary_date_iso'] = Variable<String>(diaryDateIso);
    map['amount_ml'] = Variable<int>(amountMl);
    map['step_used_ml'] = Variable<int>(stepUsedMl);
    return map;
  }

  LocalWaterLogsCompanion toCompanion(bool nullToAbsent) {
    return LocalWaterLogsCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      userId: Value(userId),
      diaryDateIso: Value(diaryDateIso),
      amountMl: Value(amountMl),
      stepUsedMl: Value(stepUsedMl),
    );
  }

  factory LocalWaterLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalWaterLog(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      userId: serializer.fromJson<String>(json['userId']),
      diaryDateIso: serializer.fromJson<String>(json['diaryDateIso']),
      amountMl: serializer.fromJson<int>(json['amountMl']),
      stepUsedMl: serializer.fromJson<int>(json['stepUsedMl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'userId': serializer.toJson<String>(userId),
      'diaryDateIso': serializer.toJson<String>(diaryDateIso),
      'amountMl': serializer.toJson<int>(amountMl),
      'stepUsedMl': serializer.toJson<int>(stepUsedMl),
    };
  }

  LocalWaterLog copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    String? userId,
    String? diaryDateIso,
    int? amountMl,
    int? stepUsedMl,
  }) => LocalWaterLog(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    userId: userId ?? this.userId,
    diaryDateIso: diaryDateIso ?? this.diaryDateIso,
    amountMl: amountMl ?? this.amountMl,
    stepUsedMl: stepUsedMl ?? this.stepUsedMl,
  );
  LocalWaterLog copyWithCompanion(LocalWaterLogsCompanion data) {
    return LocalWaterLog(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      userId: data.userId.present ? data.userId.value : this.userId,
      diaryDateIso: data.diaryDateIso.present
          ? data.diaryDateIso.value
          : this.diaryDateIso,
      amountMl: data.amountMl.present ? data.amountMl.value : this.amountMl,
      stepUsedMl: data.stepUsedMl.present
          ? data.stepUsedMl.value
          : this.stepUsedMl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalWaterLog(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('diaryDateIso: $diaryDateIso, ')
          ..write('amountMl: $amountMl, ')
          ..write('stepUsedMl: $stepUsedMl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    diaryDateIso,
    amountMl,
    stepUsedMl,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalWaterLog &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.userId == this.userId &&
          other.diaryDateIso == this.diaryDateIso &&
          other.amountMl == this.amountMl &&
          other.stepUsedMl == this.stepUsedMl);
}

class LocalWaterLogsCompanion extends UpdateCompanion<LocalWaterLog> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String> userId;
  final Value<String> diaryDateIso;
  final Value<int> amountMl;
  final Value<int> stepUsedMl;
  final Value<int> rowid;
  const LocalWaterLogsCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.userId = const Value.absent(),
    this.diaryDateIso = const Value.absent(),
    this.amountMl = const Value.absent(),
    this.stepUsedMl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalWaterLogsCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    required String userId,
    required String diaryDateIso,
    required int amountMl,
    this.stepUsedMl = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       userId = Value(userId),
       diaryDateIso = Value(diaryDateIso),
       amountMl = Value(amountMl);
  static Insertable<LocalWaterLog> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? userId,
    Expression<String>? diaryDateIso,
    Expression<int>? amountMl,
    Expression<int>? stepUsedMl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (userId != null) 'user_id': userId,
      if (diaryDateIso != null) 'diary_date_iso': diaryDateIso,
      if (amountMl != null) 'amount_ml': amountMl,
      if (stepUsedMl != null) 'step_used_ml': stepUsedMl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalWaterLogsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String>? userId,
    Value<String>? diaryDateIso,
    Value<int>? amountMl,
    Value<int>? stepUsedMl,
    Value<int>? rowid,
  }) {
    return LocalWaterLogsCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      userId: userId ?? this.userId,
      diaryDateIso: diaryDateIso ?? this.diaryDateIso,
      amountMl: amountMl ?? this.amountMl,
      stepUsedMl: stepUsedMl ?? this.stepUsedMl,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (diaryDateIso.present) {
      map['diary_date_iso'] = Variable<String>(diaryDateIso.value);
    }
    if (amountMl.present) {
      map['amount_ml'] = Variable<int>(amountMl.value);
    }
    if (stepUsedMl.present) {
      map['step_used_ml'] = Variable<int>(stepUsedMl.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalWaterLogsCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('diaryDateIso: $diaryDateIso, ')
          ..write('amountMl: $amountMl, ')
          ..write('stepUsedMl: $stepUsedMl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalExercisesTable extends LocalExercises
    with TableInfo<$LocalExercisesTable, LocalExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wgerIdMeta = const VerificationMeta('wgerId');
  @override
  late final GeneratedColumn<int> wgerId = GeneratedColumn<int>(
    'wger_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEsMeta = const VerificationMeta('nameEs');
  @override
  late final GeneratedColumn<String> nameEs = GeneratedColumn<String>(
    'name_es',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('other'),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _equipmentMeta = const VerificationMeta(
    'equipment',
  );
  @override
  late final GeneratedColumn<String> equipment = GeneratedColumn<String>(
    'equipment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _primaryMuscleMeta = const VerificationMeta(
    'primaryMuscle',
  );
  @override
  late final GeneratedColumn<String> primaryMuscle = GeneratedColumn<String>(
    'primary_muscle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondaryMusclesJsonMeta =
      const VerificationMeta('secondaryMusclesJson');
  @override
  late final GeneratedColumn<String> secondaryMusclesJson =
      GeneratedColumn<String>(
        'secondary_muscles_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant<String>('[]'),
      );
  static const VerificationMeta _frontAnatomyZonesJsonMeta =
      const VerificationMeta('frontAnatomyZonesJson');
  @override
  late final GeneratedColumn<String> frontAnatomyZonesJson =
      GeneratedColumn<String>(
        'front_anatomy_zones_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant<String>('[]'),
      );
  static const VerificationMeta _backAnatomyZonesJsonMeta =
      const VerificationMeta('backAnatomyZonesJson');
  @override
  late final GeneratedColumn<String> backAnatomyZonesJson =
      GeneratedColumn<String>(
        'back_anatomy_zones_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant<String>('[]'),
      );
  static const VerificationMeta _trackingTypeMeta = const VerificationMeta(
    'trackingType',
  );
  @override
  late final GeneratedColumn<String> trackingType = GeneratedColumn<String>(
    'tracking_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('weight_reps'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cachedImagePathMeta = const VerificationMeta(
    'cachedImagePath',
  );
  @override
  late final GeneratedColumn<String> cachedImagePath = GeneratedColumn<String>(
    'cached_image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visualRefsMeta = const VerificationMeta(
    'visualRefs',
  );
  @override
  late final GeneratedColumn<String> visualRefs = GeneratedColumn<String>(
    'visual_refs',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    ownerUserId,
    wgerId,
    name,
    nameEs,
    nameEn,
    category,
    source,
    equipment,
    primaryMuscle,
    secondaryMusclesJson,
    frontAnatomyZonesJson,
    backAnatomyZonesJson,
    trackingType,
    notes,
    cachedImagePath,
    visualRefs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    }
    if (data.containsKey('wger_id')) {
      context.handle(
        _wgerIdMeta,
        wgerId.isAcceptableOrUnknown(data['wger_id']!, _wgerIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('name_es')) {
      context.handle(
        _nameEsMeta,
        nameEs.isAcceptableOrUnknown(data['name_es']!, _nameEsMeta),
      );
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('equipment')) {
      context.handle(
        _equipmentMeta,
        equipment.isAcceptableOrUnknown(data['equipment']!, _equipmentMeta),
      );
    } else if (isInserting) {
      context.missing(_equipmentMeta);
    }
    if (data.containsKey('primary_muscle')) {
      context.handle(
        _primaryMuscleMeta,
        primaryMuscle.isAcceptableOrUnknown(
          data['primary_muscle']!,
          _primaryMuscleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_primaryMuscleMeta);
    }
    if (data.containsKey('secondary_muscles_json')) {
      context.handle(
        _secondaryMusclesJsonMeta,
        secondaryMusclesJson.isAcceptableOrUnknown(
          data['secondary_muscles_json']!,
          _secondaryMusclesJsonMeta,
        ),
      );
    }
    if (data.containsKey('front_anatomy_zones_json')) {
      context.handle(
        _frontAnatomyZonesJsonMeta,
        frontAnatomyZonesJson.isAcceptableOrUnknown(
          data['front_anatomy_zones_json']!,
          _frontAnatomyZonesJsonMeta,
        ),
      );
    }
    if (data.containsKey('back_anatomy_zones_json')) {
      context.handle(
        _backAnatomyZonesJsonMeta,
        backAnatomyZonesJson.isAcceptableOrUnknown(
          data['back_anatomy_zones_json']!,
          _backAnatomyZonesJsonMeta,
        ),
      );
    }
    if (data.containsKey('tracking_type')) {
      context.handle(
        _trackingTypeMeta,
        trackingType.isAcceptableOrUnknown(
          data['tracking_type']!,
          _trackingTypeMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('cached_image_path')) {
      context.handle(
        _cachedImagePathMeta,
        cachedImagePath.isAcceptableOrUnknown(
          data['cached_image_path']!,
          _cachedImagePathMeta,
        ),
      );
    }
    if (data.containsKey('visual_refs')) {
      context.handle(
        _visualRefsMeta,
        visualRefs.isAcceptableOrUnknown(data['visual_refs']!, _visualRefsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalExercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      ),
      wgerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wger_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nameEs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_es'],
      ),
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      equipment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment'],
      )!,
      primaryMuscle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_muscle'],
      )!,
      secondaryMusclesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}secondary_muscles_json'],
      )!,
      frontAnatomyZonesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}front_anatomy_zones_json'],
      )!,
      backAnatomyZonesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}back_anatomy_zones_json'],
      )!,
      trackingType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tracking_type'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      cachedImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cached_image_path'],
      ),
      visualRefs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visual_refs'],
      )!,
    );
  }

  @override
  $LocalExercisesTable createAlias(String alias) {
    return $LocalExercisesTable(attachedDatabase, alias);
  }
}

class LocalExercise extends DataClass implements Insertable<LocalExercise> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String? ownerUserId;
  final int? wgerId;
  final String name;
  final String? nameEs;
  final String? nameEn;
  final String category;
  final String source;
  final String equipment;
  final String primaryMuscle;
  final String secondaryMusclesJson;
  final String frontAnatomyZonesJson;
  final String backAnatomyZonesJson;
  final String trackingType;
  final String? notes;
  final String? cachedImagePath;
  final String visualRefs;
  const LocalExercise({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    this.ownerUserId,
    this.wgerId,
    required this.name,
    this.nameEs,
    this.nameEn,
    required this.category,
    required this.source,
    required this.equipment,
    required this.primaryMuscle,
    required this.secondaryMusclesJson,
    required this.frontAnatomyZonesJson,
    required this.backAnatomyZonesJson,
    required this.trackingType,
    this.notes,
    this.cachedImagePath,
    required this.visualRefs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || ownerUserId != null) {
      map['owner_user_id'] = Variable<String>(ownerUserId);
    }
    if (!nullToAbsent || wgerId != null) {
      map['wger_id'] = Variable<int>(wgerId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || nameEs != null) {
      map['name_es'] = Variable<String>(nameEs);
    }
    if (!nullToAbsent || nameEn != null) {
      map['name_en'] = Variable<String>(nameEn);
    }
    map['category'] = Variable<String>(category);
    map['source'] = Variable<String>(source);
    map['equipment'] = Variable<String>(equipment);
    map['primary_muscle'] = Variable<String>(primaryMuscle);
    map['secondary_muscles_json'] = Variable<String>(secondaryMusclesJson);
    map['front_anatomy_zones_json'] = Variable<String>(frontAnatomyZonesJson);
    map['back_anatomy_zones_json'] = Variable<String>(backAnatomyZonesJson);
    map['tracking_type'] = Variable<String>(trackingType);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || cachedImagePath != null) {
      map['cached_image_path'] = Variable<String>(cachedImagePath);
    }
    map['visual_refs'] = Variable<String>(visualRefs);
    return map;
  }

  LocalExercisesCompanion toCompanion(bool nullToAbsent) {
    return LocalExercisesCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      ownerUserId: ownerUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerUserId),
      wgerId: wgerId == null && nullToAbsent
          ? const Value.absent()
          : Value(wgerId),
      name: Value(name),
      nameEs: nameEs == null && nullToAbsent
          ? const Value.absent()
          : Value(nameEs),
      nameEn: nameEn == null && nullToAbsent
          ? const Value.absent()
          : Value(nameEn),
      category: Value(category),
      source: Value(source),
      equipment: Value(equipment),
      primaryMuscle: Value(primaryMuscle),
      secondaryMusclesJson: Value(secondaryMusclesJson),
      frontAnatomyZonesJson: Value(frontAnatomyZonesJson),
      backAnatomyZonesJson: Value(backAnatomyZonesJson),
      trackingType: Value(trackingType),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      cachedImagePath: cachedImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(cachedImagePath),
      visualRefs: Value(visualRefs),
    );
  }

  factory LocalExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalExercise(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      ownerUserId: serializer.fromJson<String?>(json['ownerUserId']),
      wgerId: serializer.fromJson<int?>(json['wgerId']),
      name: serializer.fromJson<String>(json['name']),
      nameEs: serializer.fromJson<String?>(json['nameEs']),
      nameEn: serializer.fromJson<String?>(json['nameEn']),
      category: serializer.fromJson<String>(json['category']),
      source: serializer.fromJson<String>(json['source']),
      equipment: serializer.fromJson<String>(json['equipment']),
      primaryMuscle: serializer.fromJson<String>(json['primaryMuscle']),
      secondaryMusclesJson: serializer.fromJson<String>(
        json['secondaryMusclesJson'],
      ),
      frontAnatomyZonesJson: serializer.fromJson<String>(
        json['frontAnatomyZonesJson'],
      ),
      backAnatomyZonesJson: serializer.fromJson<String>(
        json['backAnatomyZonesJson'],
      ),
      trackingType: serializer.fromJson<String>(json['trackingType']),
      notes: serializer.fromJson<String?>(json['notes']),
      cachedImagePath: serializer.fromJson<String?>(json['cachedImagePath']),
      visualRefs: serializer.fromJson<String>(json['visualRefs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'ownerUserId': serializer.toJson<String?>(ownerUserId),
      'wgerId': serializer.toJson<int?>(wgerId),
      'name': serializer.toJson<String>(name),
      'nameEs': serializer.toJson<String?>(nameEs),
      'nameEn': serializer.toJson<String?>(nameEn),
      'category': serializer.toJson<String>(category),
      'source': serializer.toJson<String>(source),
      'equipment': serializer.toJson<String>(equipment),
      'primaryMuscle': serializer.toJson<String>(primaryMuscle),
      'secondaryMusclesJson': serializer.toJson<String>(secondaryMusclesJson),
      'frontAnatomyZonesJson': serializer.toJson<String>(frontAnatomyZonesJson),
      'backAnatomyZonesJson': serializer.toJson<String>(backAnatomyZonesJson),
      'trackingType': serializer.toJson<String>(trackingType),
      'notes': serializer.toJson<String?>(notes),
      'cachedImagePath': serializer.toJson<String?>(cachedImagePath),
      'visualRefs': serializer.toJson<String>(visualRefs),
    };
  }

  LocalExercise copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    Value<String?> ownerUserId = const Value.absent(),
    Value<int?> wgerId = const Value.absent(),
    String? name,
    Value<String?> nameEs = const Value.absent(),
    Value<String?> nameEn = const Value.absent(),
    String? category,
    String? source,
    String? equipment,
    String? primaryMuscle,
    String? secondaryMusclesJson,
    String? frontAnatomyZonesJson,
    String? backAnatomyZonesJson,
    String? trackingType,
    Value<String?> notes = const Value.absent(),
    Value<String?> cachedImagePath = const Value.absent(),
    String? visualRefs,
  }) => LocalExercise(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    ownerUserId: ownerUserId.present ? ownerUserId.value : this.ownerUserId,
    wgerId: wgerId.present ? wgerId.value : this.wgerId,
    name: name ?? this.name,
    nameEs: nameEs.present ? nameEs.value : this.nameEs,
    nameEn: nameEn.present ? nameEn.value : this.nameEn,
    category: category ?? this.category,
    source: source ?? this.source,
    equipment: equipment ?? this.equipment,
    primaryMuscle: primaryMuscle ?? this.primaryMuscle,
    secondaryMusclesJson: secondaryMusclesJson ?? this.secondaryMusclesJson,
    frontAnatomyZonesJson: frontAnatomyZonesJson ?? this.frontAnatomyZonesJson,
    backAnatomyZonesJson: backAnatomyZonesJson ?? this.backAnatomyZonesJson,
    trackingType: trackingType ?? this.trackingType,
    notes: notes.present ? notes.value : this.notes,
    cachedImagePath: cachedImagePath.present
        ? cachedImagePath.value
        : this.cachedImagePath,
    visualRefs: visualRefs ?? this.visualRefs,
  );
  LocalExercise copyWithCompanion(LocalExercisesCompanion data) {
    return LocalExercise(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      wgerId: data.wgerId.present ? data.wgerId.value : this.wgerId,
      name: data.name.present ? data.name.value : this.name,
      nameEs: data.nameEs.present ? data.nameEs.value : this.nameEs,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      category: data.category.present ? data.category.value : this.category,
      source: data.source.present ? data.source.value : this.source,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      primaryMuscle: data.primaryMuscle.present
          ? data.primaryMuscle.value
          : this.primaryMuscle,
      secondaryMusclesJson: data.secondaryMusclesJson.present
          ? data.secondaryMusclesJson.value
          : this.secondaryMusclesJson,
      frontAnatomyZonesJson: data.frontAnatomyZonesJson.present
          ? data.frontAnatomyZonesJson.value
          : this.frontAnatomyZonesJson,
      backAnatomyZonesJson: data.backAnatomyZonesJson.present
          ? data.backAnatomyZonesJson.value
          : this.backAnatomyZonesJson,
      trackingType: data.trackingType.present
          ? data.trackingType.value
          : this.trackingType,
      notes: data.notes.present ? data.notes.value : this.notes,
      cachedImagePath: data.cachedImagePath.present
          ? data.cachedImagePath.value
          : this.cachedImagePath,
      visualRefs: data.visualRefs.present
          ? data.visualRefs.value
          : this.visualRefs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalExercise(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('wgerId: $wgerId, ')
          ..write('name: $name, ')
          ..write('nameEs: $nameEs, ')
          ..write('nameEn: $nameEn, ')
          ..write('category: $category, ')
          ..write('source: $source, ')
          ..write('equipment: $equipment, ')
          ..write('primaryMuscle: $primaryMuscle, ')
          ..write('secondaryMusclesJson: $secondaryMusclesJson, ')
          ..write('frontAnatomyZonesJson: $frontAnatomyZonesJson, ')
          ..write('backAnatomyZonesJson: $backAnatomyZonesJson, ')
          ..write('trackingType: $trackingType, ')
          ..write('notes: $notes, ')
          ..write('cachedImagePath: $cachedImagePath, ')
          ..write('visualRefs: $visualRefs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    ownerUserId,
    wgerId,
    name,
    nameEs,
    nameEn,
    category,
    source,
    equipment,
    primaryMuscle,
    secondaryMusclesJson,
    frontAnatomyZonesJson,
    backAnatomyZonesJson,
    trackingType,
    notes,
    cachedImagePath,
    visualRefs,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalExercise &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.ownerUserId == this.ownerUserId &&
          other.wgerId == this.wgerId &&
          other.name == this.name &&
          other.nameEs == this.nameEs &&
          other.nameEn == this.nameEn &&
          other.category == this.category &&
          other.source == this.source &&
          other.equipment == this.equipment &&
          other.primaryMuscle == this.primaryMuscle &&
          other.secondaryMusclesJson == this.secondaryMusclesJson &&
          other.frontAnatomyZonesJson == this.frontAnatomyZonesJson &&
          other.backAnatomyZonesJson == this.backAnatomyZonesJson &&
          other.trackingType == this.trackingType &&
          other.notes == this.notes &&
          other.cachedImagePath == this.cachedImagePath &&
          other.visualRefs == this.visualRefs);
}

class LocalExercisesCompanion extends UpdateCompanion<LocalExercise> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String?> ownerUserId;
  final Value<int?> wgerId;
  final Value<String> name;
  final Value<String?> nameEs;
  final Value<String?> nameEn;
  final Value<String> category;
  final Value<String> source;
  final Value<String> equipment;
  final Value<String> primaryMuscle;
  final Value<String> secondaryMusclesJson;
  final Value<String> frontAnatomyZonesJson;
  final Value<String> backAnatomyZonesJson;
  final Value<String> trackingType;
  final Value<String?> notes;
  final Value<String?> cachedImagePath;
  final Value<String> visualRefs;
  final Value<int> rowid;
  const LocalExercisesCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.wgerId = const Value.absent(),
    this.name = const Value.absent(),
    this.nameEs = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.category = const Value.absent(),
    this.source = const Value.absent(),
    this.equipment = const Value.absent(),
    this.primaryMuscle = const Value.absent(),
    this.secondaryMusclesJson = const Value.absent(),
    this.frontAnatomyZonesJson = const Value.absent(),
    this.backAnatomyZonesJson = const Value.absent(),
    this.trackingType = const Value.absent(),
    this.notes = const Value.absent(),
    this.cachedImagePath = const Value.absent(),
    this.visualRefs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalExercisesCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.wgerId = const Value.absent(),
    required String name,
    this.nameEs = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.category = const Value.absent(),
    required String source,
    required String equipment,
    required String primaryMuscle,
    this.secondaryMusclesJson = const Value.absent(),
    this.frontAnatomyZonesJson = const Value.absent(),
    this.backAnatomyZonesJson = const Value.absent(),
    this.trackingType = const Value.absent(),
    this.notes = const Value.absent(),
    this.cachedImagePath = const Value.absent(),
    this.visualRefs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       name = Value(name),
       source = Value(source),
       equipment = Value(equipment),
       primaryMuscle = Value(primaryMuscle);
  static Insertable<LocalExercise> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? ownerUserId,
    Expression<int>? wgerId,
    Expression<String>? name,
    Expression<String>? nameEs,
    Expression<String>? nameEn,
    Expression<String>? category,
    Expression<String>? source,
    Expression<String>? equipment,
    Expression<String>? primaryMuscle,
    Expression<String>? secondaryMusclesJson,
    Expression<String>? frontAnatomyZonesJson,
    Expression<String>? backAnatomyZonesJson,
    Expression<String>? trackingType,
    Expression<String>? notes,
    Expression<String>? cachedImagePath,
    Expression<String>? visualRefs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (wgerId != null) 'wger_id': wgerId,
      if (name != null) 'name': name,
      if (nameEs != null) 'name_es': nameEs,
      if (nameEn != null) 'name_en': nameEn,
      if (category != null) 'category': category,
      if (source != null) 'source': source,
      if (equipment != null) 'equipment': equipment,
      if (primaryMuscle != null) 'primary_muscle': primaryMuscle,
      if (secondaryMusclesJson != null)
        'secondary_muscles_json': secondaryMusclesJson,
      if (frontAnatomyZonesJson != null)
        'front_anatomy_zones_json': frontAnatomyZonesJson,
      if (backAnatomyZonesJson != null)
        'back_anatomy_zones_json': backAnatomyZonesJson,
      if (trackingType != null) 'tracking_type': trackingType,
      if (notes != null) 'notes': notes,
      if (cachedImagePath != null) 'cached_image_path': cachedImagePath,
      if (visualRefs != null) 'visual_refs': visualRefs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalExercisesCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String?>? ownerUserId,
    Value<int?>? wgerId,
    Value<String>? name,
    Value<String?>? nameEs,
    Value<String?>? nameEn,
    Value<String>? category,
    Value<String>? source,
    Value<String>? equipment,
    Value<String>? primaryMuscle,
    Value<String>? secondaryMusclesJson,
    Value<String>? frontAnatomyZonesJson,
    Value<String>? backAnatomyZonesJson,
    Value<String>? trackingType,
    Value<String?>? notes,
    Value<String?>? cachedImagePath,
    Value<String>? visualRefs,
    Value<int>? rowid,
  }) {
    return LocalExercisesCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      wgerId: wgerId ?? this.wgerId,
      name: name ?? this.name,
      nameEs: nameEs ?? this.nameEs,
      nameEn: nameEn ?? this.nameEn,
      category: category ?? this.category,
      source: source ?? this.source,
      equipment: equipment ?? this.equipment,
      primaryMuscle: primaryMuscle ?? this.primaryMuscle,
      secondaryMusclesJson: secondaryMusclesJson ?? this.secondaryMusclesJson,
      frontAnatomyZonesJson:
          frontAnatomyZonesJson ?? this.frontAnatomyZonesJson,
      backAnatomyZonesJson: backAnatomyZonesJson ?? this.backAnatomyZonesJson,
      trackingType: trackingType ?? this.trackingType,
      notes: notes ?? this.notes,
      cachedImagePath: cachedImagePath ?? this.cachedImagePath,
      visualRefs: visualRefs ?? this.visualRefs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (wgerId.present) {
      map['wger_id'] = Variable<int>(wgerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nameEs.present) {
      map['name_es'] = Variable<String>(nameEs.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(equipment.value);
    }
    if (primaryMuscle.present) {
      map['primary_muscle'] = Variable<String>(primaryMuscle.value);
    }
    if (secondaryMusclesJson.present) {
      map['secondary_muscles_json'] = Variable<String>(
        secondaryMusclesJson.value,
      );
    }
    if (frontAnatomyZonesJson.present) {
      map['front_anatomy_zones_json'] = Variable<String>(
        frontAnatomyZonesJson.value,
      );
    }
    if (backAnatomyZonesJson.present) {
      map['back_anatomy_zones_json'] = Variable<String>(
        backAnatomyZonesJson.value,
      );
    }
    if (trackingType.present) {
      map['tracking_type'] = Variable<String>(trackingType.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (cachedImagePath.present) {
      map['cached_image_path'] = Variable<String>(cachedImagePath.value);
    }
    if (visualRefs.present) {
      map['visual_refs'] = Variable<String>(visualRefs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalExercisesCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('wgerId: $wgerId, ')
          ..write('name: $name, ')
          ..write('nameEs: $nameEs, ')
          ..write('nameEn: $nameEn, ')
          ..write('category: $category, ')
          ..write('source: $source, ')
          ..write('equipment: $equipment, ')
          ..write('primaryMuscle: $primaryMuscle, ')
          ..write('secondaryMusclesJson: $secondaryMusclesJson, ')
          ..write('frontAnatomyZonesJson: $frontAnatomyZonesJson, ')
          ..write('backAnatomyZonesJson: $backAnatomyZonesJson, ')
          ..write('trackingType: $trackingType, ')
          ..write('notes: $notes, ')
          ..write('cachedImagePath: $cachedImagePath, ')
          ..write('visualRefs: $visualRefs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalTrainingPlansTable extends LocalTrainingPlans
    with TableInfo<$LocalTrainingPlansTable, LocalTrainingPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalTrainingPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalMeta = const VerificationMeta('goal');
  @override
  late final GeneratedColumn<String> goal = GeneratedColumn<String>(
    'goal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    ownerUserId,
    name,
    source,
    goal,
    level,
    isActive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_training_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalTrainingPlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('goal')) {
      context.handle(
        _goalMeta,
        goal.isAcceptableOrUnknown(data['goal']!, _goalMeta),
      );
    } else if (isInserting) {
      context.missing(_goalMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalTrainingPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalTrainingPlan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      goal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $LocalTrainingPlansTable createAlias(String alias) {
    return $LocalTrainingPlansTable(attachedDatabase, alias);
  }
}

class LocalTrainingPlan extends DataClass
    implements Insertable<LocalTrainingPlan> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String? ownerUserId;
  final String name;
  final String source;
  final String goal;
  final String level;
  final bool isActive;
  const LocalTrainingPlan({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    this.ownerUserId,
    required this.name,
    required this.source,
    required this.goal,
    required this.level,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || ownerUserId != null) {
      map['owner_user_id'] = Variable<String>(ownerUserId);
    }
    map['name'] = Variable<String>(name);
    map['source'] = Variable<String>(source);
    map['goal'] = Variable<String>(goal);
    map['level'] = Variable<String>(level);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  LocalTrainingPlansCompanion toCompanion(bool nullToAbsent) {
    return LocalTrainingPlansCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      ownerUserId: ownerUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerUserId),
      name: Value(name),
      source: Value(source),
      goal: Value(goal),
      level: Value(level),
      isActive: Value(isActive),
    );
  }

  factory LocalTrainingPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalTrainingPlan(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      ownerUserId: serializer.fromJson<String?>(json['ownerUserId']),
      name: serializer.fromJson<String>(json['name']),
      source: serializer.fromJson<String>(json['source']),
      goal: serializer.fromJson<String>(json['goal']),
      level: serializer.fromJson<String>(json['level']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'ownerUserId': serializer.toJson<String?>(ownerUserId),
      'name': serializer.toJson<String>(name),
      'source': serializer.toJson<String>(source),
      'goal': serializer.toJson<String>(goal),
      'level': serializer.toJson<String>(level),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  LocalTrainingPlan copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    Value<String?> ownerUserId = const Value.absent(),
    String? name,
    String? source,
    String? goal,
    String? level,
    bool? isActive,
  }) => LocalTrainingPlan(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    ownerUserId: ownerUserId.present ? ownerUserId.value : this.ownerUserId,
    name: name ?? this.name,
    source: source ?? this.source,
    goal: goal ?? this.goal,
    level: level ?? this.level,
    isActive: isActive ?? this.isActive,
  );
  LocalTrainingPlan copyWithCompanion(LocalTrainingPlansCompanion data) {
    return LocalTrainingPlan(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      name: data.name.present ? data.name.value : this.name,
      source: data.source.present ? data.source.value : this.source,
      goal: data.goal.present ? data.goal.value : this.goal,
      level: data.level.present ? data.level.value : this.level,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalTrainingPlan(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('name: $name, ')
          ..write('source: $source, ')
          ..write('goal: $goal, ')
          ..write('level: $level, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    ownerUserId,
    name,
    source,
    goal,
    level,
    isActive,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalTrainingPlan &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.ownerUserId == this.ownerUserId &&
          other.name == this.name &&
          other.source == this.source &&
          other.goal == this.goal &&
          other.level == this.level &&
          other.isActive == this.isActive);
}

class LocalTrainingPlansCompanion extends UpdateCompanion<LocalTrainingPlan> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String?> ownerUserId;
  final Value<String> name;
  final Value<String> source;
  final Value<String> goal;
  final Value<String> level;
  final Value<bool> isActive;
  final Value<int> rowid;
  const LocalTrainingPlansCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.name = const Value.absent(),
    this.source = const Value.absent(),
    this.goal = const Value.absent(),
    this.level = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalTrainingPlansCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    required String name,
    required String source,
    required String goal,
    required String level,
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       name = Value(name),
       source = Value(source),
       goal = Value(goal),
       level = Value(level);
  static Insertable<LocalTrainingPlan> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? ownerUserId,
    Expression<String>? name,
    Expression<String>? source,
    Expression<String>? goal,
    Expression<String>? level,
    Expression<bool>? isActive,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (name != null) 'name': name,
      if (source != null) 'source': source,
      if (goal != null) 'goal': goal,
      if (level != null) 'level': level,
      if (isActive != null) 'is_active': isActive,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalTrainingPlansCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String?>? ownerUserId,
    Value<String>? name,
    Value<String>? source,
    Value<String>? goal,
    Value<String>? level,
    Value<bool>? isActive,
    Value<int>? rowid,
  }) {
    return LocalTrainingPlansCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      name: name ?? this.name,
      source: source ?? this.source,
      goal: goal ?? this.goal,
      level: level ?? this.level,
      isActive: isActive ?? this.isActive,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (goal.present) {
      map['goal'] = Variable<String>(goal.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalTrainingPlansCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('name: $name, ')
          ..write('source: $source, ')
          ..write('goal: $goal, ')
          ..write('level: $level, ')
          ..write('isActive: $isActive, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalTrainingPlanDaysTable extends LocalTrainingPlanDays
    with TableInfo<$LocalTrainingPlanDaysTable, LocalTrainingPlanDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalTrainingPlanDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayOfWeekMeta = const VerificationMeta(
    'dayOfWeek',
  );
  @override
  late final GeneratedColumn<int> dayOfWeek = GeneratedColumn<int>(
    'day_of_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isRestDayMeta = const VerificationMeta(
    'isRestDay',
  );
  @override
  late final GeneratedColumn<bool> isRestDay = GeneratedColumn<bool>(
    'is_rest_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_rest_day" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(false),
  );
  static const VerificationMeta _focusTitleMeta = const VerificationMeta(
    'focusTitle',
  );
  @override
  late final GeneratedColumn<String> focusTitle = GeneratedColumn<String>(
    'focus_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estimatedDurationMinMeta =
      const VerificationMeta('estimatedDurationMin');
  @override
  late final GeneratedColumn<int> estimatedDurationMin = GeneratedColumn<int>(
    'estimated_duration_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _workoutTemplateIdMeta = const VerificationMeta(
    'workoutTemplateId',
  );
  @override
  late final GeneratedColumn<String> workoutTemplateId =
      GeneratedColumn<String>(
        'workout_template_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    planId,
    dayOfWeek,
    isRestDay,
    focusTitle,
    estimatedDurationMin,
    workoutTemplateId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_training_plan_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalTrainingPlanDay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('day_of_week')) {
      context.handle(
        _dayOfWeekMeta,
        dayOfWeek.isAcceptableOrUnknown(data['day_of_week']!, _dayOfWeekMeta),
      );
    } else if (isInserting) {
      context.missing(_dayOfWeekMeta);
    }
    if (data.containsKey('is_rest_day')) {
      context.handle(
        _isRestDayMeta,
        isRestDay.isAcceptableOrUnknown(data['is_rest_day']!, _isRestDayMeta),
      );
    }
    if (data.containsKey('focus_title')) {
      context.handle(
        _focusTitleMeta,
        focusTitle.isAcceptableOrUnknown(data['focus_title']!, _focusTitleMeta),
      );
    }
    if (data.containsKey('estimated_duration_min')) {
      context.handle(
        _estimatedDurationMinMeta,
        estimatedDurationMin.isAcceptableOrUnknown(
          data['estimated_duration_min']!,
          _estimatedDurationMinMeta,
        ),
      );
    }
    if (data.containsKey('workout_template_id')) {
      context.handle(
        _workoutTemplateIdMeta,
        workoutTemplateId.isAcceptableOrUnknown(
          data['workout_template_id']!,
          _workoutTemplateIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalTrainingPlanDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalTrainingPlanDay(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      dayOfWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_of_week'],
      )!,
      isRestDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_rest_day'],
      )!,
      focusTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}focus_title'],
      ),
      estimatedDurationMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimated_duration_min'],
      ),
      workoutTemplateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_template_id'],
      ),
    );
  }

  @override
  $LocalTrainingPlanDaysTable createAlias(String alias) {
    return $LocalTrainingPlanDaysTable(attachedDatabase, alias);
  }
}

class LocalTrainingPlanDay extends DataClass
    implements Insertable<LocalTrainingPlanDay> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String planId;
  final int dayOfWeek;
  final bool isRestDay;
  final String? focusTitle;
  final int? estimatedDurationMin;
  final String? workoutTemplateId;
  const LocalTrainingPlanDay({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    required this.planId,
    required this.dayOfWeek,
    required this.isRestDay,
    this.focusTitle,
    this.estimatedDurationMin,
    this.workoutTemplateId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    map['plan_id'] = Variable<String>(planId);
    map['day_of_week'] = Variable<int>(dayOfWeek);
    map['is_rest_day'] = Variable<bool>(isRestDay);
    if (!nullToAbsent || focusTitle != null) {
      map['focus_title'] = Variable<String>(focusTitle);
    }
    if (!nullToAbsent || estimatedDurationMin != null) {
      map['estimated_duration_min'] = Variable<int>(estimatedDurationMin);
    }
    if (!nullToAbsent || workoutTemplateId != null) {
      map['workout_template_id'] = Variable<String>(workoutTemplateId);
    }
    return map;
  }

  LocalTrainingPlanDaysCompanion toCompanion(bool nullToAbsent) {
    return LocalTrainingPlanDaysCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      planId: Value(planId),
      dayOfWeek: Value(dayOfWeek),
      isRestDay: Value(isRestDay),
      focusTitle: focusTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(focusTitle),
      estimatedDurationMin: estimatedDurationMin == null && nullToAbsent
          ? const Value.absent()
          : Value(estimatedDurationMin),
      workoutTemplateId: workoutTemplateId == null && nullToAbsent
          ? const Value.absent()
          : Value(workoutTemplateId),
    );
  }

  factory LocalTrainingPlanDay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalTrainingPlanDay(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      planId: serializer.fromJson<String>(json['planId']),
      dayOfWeek: serializer.fromJson<int>(json['dayOfWeek']),
      isRestDay: serializer.fromJson<bool>(json['isRestDay']),
      focusTitle: serializer.fromJson<String?>(json['focusTitle']),
      estimatedDurationMin: serializer.fromJson<int?>(
        json['estimatedDurationMin'],
      ),
      workoutTemplateId: serializer.fromJson<String?>(
        json['workoutTemplateId'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'planId': serializer.toJson<String>(planId),
      'dayOfWeek': serializer.toJson<int>(dayOfWeek),
      'isRestDay': serializer.toJson<bool>(isRestDay),
      'focusTitle': serializer.toJson<String?>(focusTitle),
      'estimatedDurationMin': serializer.toJson<int?>(estimatedDurationMin),
      'workoutTemplateId': serializer.toJson<String?>(workoutTemplateId),
    };
  }

  LocalTrainingPlanDay copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    String? planId,
    int? dayOfWeek,
    bool? isRestDay,
    Value<String?> focusTitle = const Value.absent(),
    Value<int?> estimatedDurationMin = const Value.absent(),
    Value<String?> workoutTemplateId = const Value.absent(),
  }) => LocalTrainingPlanDay(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    planId: planId ?? this.planId,
    dayOfWeek: dayOfWeek ?? this.dayOfWeek,
    isRestDay: isRestDay ?? this.isRestDay,
    focusTitle: focusTitle.present ? focusTitle.value : this.focusTitle,
    estimatedDurationMin: estimatedDurationMin.present
        ? estimatedDurationMin.value
        : this.estimatedDurationMin,
    workoutTemplateId: workoutTemplateId.present
        ? workoutTemplateId.value
        : this.workoutTemplateId,
  );
  LocalTrainingPlanDay copyWithCompanion(LocalTrainingPlanDaysCompanion data) {
    return LocalTrainingPlanDay(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      planId: data.planId.present ? data.planId.value : this.planId,
      dayOfWeek: data.dayOfWeek.present ? data.dayOfWeek.value : this.dayOfWeek,
      isRestDay: data.isRestDay.present ? data.isRestDay.value : this.isRestDay,
      focusTitle: data.focusTitle.present
          ? data.focusTitle.value
          : this.focusTitle,
      estimatedDurationMin: data.estimatedDurationMin.present
          ? data.estimatedDurationMin.value
          : this.estimatedDurationMin,
      workoutTemplateId: data.workoutTemplateId.present
          ? data.workoutTemplateId.value
          : this.workoutTemplateId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalTrainingPlanDay(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('planId: $planId, ')
          ..write('dayOfWeek: $dayOfWeek, ')
          ..write('isRestDay: $isRestDay, ')
          ..write('focusTitle: $focusTitle, ')
          ..write('estimatedDurationMin: $estimatedDurationMin, ')
          ..write('workoutTemplateId: $workoutTemplateId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    planId,
    dayOfWeek,
    isRestDay,
    focusTitle,
    estimatedDurationMin,
    workoutTemplateId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalTrainingPlanDay &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.planId == this.planId &&
          other.dayOfWeek == this.dayOfWeek &&
          other.isRestDay == this.isRestDay &&
          other.focusTitle == this.focusTitle &&
          other.estimatedDurationMin == this.estimatedDurationMin &&
          other.workoutTemplateId == this.workoutTemplateId);
}

class LocalTrainingPlanDaysCompanion
    extends UpdateCompanion<LocalTrainingPlanDay> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String> planId;
  final Value<int> dayOfWeek;
  final Value<bool> isRestDay;
  final Value<String?> focusTitle;
  final Value<int?> estimatedDurationMin;
  final Value<String?> workoutTemplateId;
  final Value<int> rowid;
  const LocalTrainingPlanDaysCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.planId = const Value.absent(),
    this.dayOfWeek = const Value.absent(),
    this.isRestDay = const Value.absent(),
    this.focusTitle = const Value.absent(),
    this.estimatedDurationMin = const Value.absent(),
    this.workoutTemplateId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalTrainingPlanDaysCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    required String planId,
    required int dayOfWeek,
    this.isRestDay = const Value.absent(),
    this.focusTitle = const Value.absent(),
    this.estimatedDurationMin = const Value.absent(),
    this.workoutTemplateId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       planId = Value(planId),
       dayOfWeek = Value(dayOfWeek);
  static Insertable<LocalTrainingPlanDay> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? planId,
    Expression<int>? dayOfWeek,
    Expression<bool>? isRestDay,
    Expression<String>? focusTitle,
    Expression<int>? estimatedDurationMin,
    Expression<String>? workoutTemplateId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (planId != null) 'plan_id': planId,
      if (dayOfWeek != null) 'day_of_week': dayOfWeek,
      if (isRestDay != null) 'is_rest_day': isRestDay,
      if (focusTitle != null) 'focus_title': focusTitle,
      if (estimatedDurationMin != null)
        'estimated_duration_min': estimatedDurationMin,
      if (workoutTemplateId != null) 'workout_template_id': workoutTemplateId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalTrainingPlanDaysCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String>? planId,
    Value<int>? dayOfWeek,
    Value<bool>? isRestDay,
    Value<String?>? focusTitle,
    Value<int?>? estimatedDurationMin,
    Value<String?>? workoutTemplateId,
    Value<int>? rowid,
  }) {
    return LocalTrainingPlanDaysCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      planId: planId ?? this.planId,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      isRestDay: isRestDay ?? this.isRestDay,
      focusTitle: focusTitle ?? this.focusTitle,
      estimatedDurationMin: estimatedDurationMin ?? this.estimatedDurationMin,
      workoutTemplateId: workoutTemplateId ?? this.workoutTemplateId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (dayOfWeek.present) {
      map['day_of_week'] = Variable<int>(dayOfWeek.value);
    }
    if (isRestDay.present) {
      map['is_rest_day'] = Variable<bool>(isRestDay.value);
    }
    if (focusTitle.present) {
      map['focus_title'] = Variable<String>(focusTitle.value);
    }
    if (estimatedDurationMin.present) {
      map['estimated_duration_min'] = Variable<int>(estimatedDurationMin.value);
    }
    if (workoutTemplateId.present) {
      map['workout_template_id'] = Variable<String>(workoutTemplateId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalTrainingPlanDaysCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('planId: $planId, ')
          ..write('dayOfWeek: $dayOfWeek, ')
          ..write('isRestDay: $isRestDay, ')
          ..write('focusTitle: $focusTitle, ')
          ..write('estimatedDurationMin: $estimatedDurationMin, ')
          ..write('workoutTemplateId: $workoutTemplateId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalWorkoutTemplatesTable extends LocalWorkoutTemplates
    with TableInfo<$LocalWorkoutTemplatesTable, LocalWorkoutTemplate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalWorkoutTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _focusMeta = const VerificationMeta('focus');
  @override
  late final GeneratedColumn<String> focus = GeneratedColumn<String>(
    'focus',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('general'),
  );
  static const VerificationMeta _estimatedDurationMinMeta =
      const VerificationMeta('estimatedDurationMin');
  @override
  late final GeneratedColumn<int> estimatedDurationMin = GeneratedColumn<int>(
    'estimated_duration_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(55),
  );
  static const VerificationMeta _clonedFromPostIdMeta = const VerificationMeta(
    'clonedFromPostId',
  );
  @override
  late final GeneratedColumn<String> clonedFromPostId = GeneratedColumn<String>(
    'cloned_from_post_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    name,
    focus,
    estimatedDurationMin,
    clonedFromPostId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_workout_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalWorkoutTemplate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('focus')) {
      context.handle(
        _focusMeta,
        focus.isAcceptableOrUnknown(data['focus']!, _focusMeta),
      );
    }
    if (data.containsKey('estimated_duration_min')) {
      context.handle(
        _estimatedDurationMinMeta,
        estimatedDurationMin.isAcceptableOrUnknown(
          data['estimated_duration_min']!,
          _estimatedDurationMinMeta,
        ),
      );
    }
    if (data.containsKey('cloned_from_post_id')) {
      context.handle(
        _clonedFromPostIdMeta,
        clonedFromPostId.isAcceptableOrUnknown(
          data['cloned_from_post_id']!,
          _clonedFromPostIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalWorkoutTemplate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalWorkoutTemplate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      focus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}focus'],
      )!,
      estimatedDurationMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimated_duration_min'],
      )!,
      clonedFromPostId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cloned_from_post_id'],
      ),
    );
  }

  @override
  $LocalWorkoutTemplatesTable createAlias(String alias) {
    return $LocalWorkoutTemplatesTable(attachedDatabase, alias);
  }
}

class LocalWorkoutTemplate extends DataClass
    implements Insertable<LocalWorkoutTemplate> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String userId;
  final String name;
  final String focus;
  final int estimatedDurationMin;
  final String? clonedFromPostId;
  const LocalWorkoutTemplate({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    required this.userId,
    required this.name,
    required this.focus,
    required this.estimatedDurationMin,
    this.clonedFromPostId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    map['user_id'] = Variable<String>(userId);
    map['name'] = Variable<String>(name);
    map['focus'] = Variable<String>(focus);
    map['estimated_duration_min'] = Variable<int>(estimatedDurationMin);
    if (!nullToAbsent || clonedFromPostId != null) {
      map['cloned_from_post_id'] = Variable<String>(clonedFromPostId);
    }
    return map;
  }

  LocalWorkoutTemplatesCompanion toCompanion(bool nullToAbsent) {
    return LocalWorkoutTemplatesCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      userId: Value(userId),
      name: Value(name),
      focus: Value(focus),
      estimatedDurationMin: Value(estimatedDurationMin),
      clonedFromPostId: clonedFromPostId == null && nullToAbsent
          ? const Value.absent()
          : Value(clonedFromPostId),
    );
  }

  factory LocalWorkoutTemplate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalWorkoutTemplate(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      userId: serializer.fromJson<String>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      focus: serializer.fromJson<String>(json['focus']),
      estimatedDurationMin: serializer.fromJson<int>(
        json['estimatedDurationMin'],
      ),
      clonedFromPostId: serializer.fromJson<String?>(json['clonedFromPostId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'userId': serializer.toJson<String>(userId),
      'name': serializer.toJson<String>(name),
      'focus': serializer.toJson<String>(focus),
      'estimatedDurationMin': serializer.toJson<int>(estimatedDurationMin),
      'clonedFromPostId': serializer.toJson<String?>(clonedFromPostId),
    };
  }

  LocalWorkoutTemplate copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    String? userId,
    String? name,
    String? focus,
    int? estimatedDurationMin,
    Value<String?> clonedFromPostId = const Value.absent(),
  }) => LocalWorkoutTemplate(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    userId: userId ?? this.userId,
    name: name ?? this.name,
    focus: focus ?? this.focus,
    estimatedDurationMin: estimatedDurationMin ?? this.estimatedDurationMin,
    clonedFromPostId: clonedFromPostId.present
        ? clonedFromPostId.value
        : this.clonedFromPostId,
  );
  LocalWorkoutTemplate copyWithCompanion(LocalWorkoutTemplatesCompanion data) {
    return LocalWorkoutTemplate(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      focus: data.focus.present ? data.focus.value : this.focus,
      estimatedDurationMin: data.estimatedDurationMin.present
          ? data.estimatedDurationMin.value
          : this.estimatedDurationMin,
      clonedFromPostId: data.clonedFromPostId.present
          ? data.clonedFromPostId.value
          : this.clonedFromPostId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalWorkoutTemplate(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('focus: $focus, ')
          ..write('estimatedDurationMin: $estimatedDurationMin, ')
          ..write('clonedFromPostId: $clonedFromPostId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    name,
    focus,
    estimatedDurationMin,
    clonedFromPostId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalWorkoutTemplate &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.focus == this.focus &&
          other.estimatedDurationMin == this.estimatedDurationMin &&
          other.clonedFromPostId == this.clonedFromPostId);
}

class LocalWorkoutTemplatesCompanion
    extends UpdateCompanion<LocalWorkoutTemplate> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String> userId;
  final Value<String> name;
  final Value<String> focus;
  final Value<int> estimatedDurationMin;
  final Value<String?> clonedFromPostId;
  final Value<int> rowid;
  const LocalWorkoutTemplatesCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.focus = const Value.absent(),
    this.estimatedDurationMin = const Value.absent(),
    this.clonedFromPostId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalWorkoutTemplatesCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    required String userId,
    required String name,
    this.focus = const Value.absent(),
    this.estimatedDurationMin = const Value.absent(),
    this.clonedFromPostId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       userId = Value(userId),
       name = Value(name);
  static Insertable<LocalWorkoutTemplate> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? focus,
    Expression<int>? estimatedDurationMin,
    Expression<String>? clonedFromPostId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (focus != null) 'focus': focus,
      if (estimatedDurationMin != null)
        'estimated_duration_min': estimatedDurationMin,
      if (clonedFromPostId != null) 'cloned_from_post_id': clonedFromPostId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalWorkoutTemplatesCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String>? userId,
    Value<String>? name,
    Value<String>? focus,
    Value<int>? estimatedDurationMin,
    Value<String?>? clonedFromPostId,
    Value<int>? rowid,
  }) {
    return LocalWorkoutTemplatesCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      focus: focus ?? this.focus,
      estimatedDurationMin: estimatedDurationMin ?? this.estimatedDurationMin,
      clonedFromPostId: clonedFromPostId ?? this.clonedFromPostId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (focus.present) {
      map['focus'] = Variable<String>(focus.value);
    }
    if (estimatedDurationMin.present) {
      map['estimated_duration_min'] = Variable<int>(estimatedDurationMin.value);
    }
    if (clonedFromPostId.present) {
      map['cloned_from_post_id'] = Variable<String>(clonedFromPostId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalWorkoutTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('focus: $focus, ')
          ..write('estimatedDurationMin: $estimatedDurationMin, ')
          ..write('clonedFromPostId: $clonedFromPostId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalWorkoutTemplateExercisesTable extends LocalWorkoutTemplateExercises
    with
        TableInfo<
          $LocalWorkoutTemplateExercisesTable,
          LocalWorkoutTemplateExercise
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalWorkoutTemplateExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _workoutTemplateIdMeta = const VerificationMeta(
    'workoutTemplateId',
  );
  @override
  late final GeneratedColumn<String> workoutTemplateId =
      GeneratedColumn<String>(
        'workout_template_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _targetSetsMeta = const VerificationMeta(
    'targetSets',
  );
  @override
  late final GeneratedColumn<int> targetSets = GeneratedColumn<int>(
    'target_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(3),
  );
  static const VerificationMeta _targetRepsMinMeta = const VerificationMeta(
    'targetRepsMin',
  );
  @override
  late final GeneratedColumn<int> targetRepsMin = GeneratedColumn<int>(
    'target_reps_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetRepsMaxMeta = const VerificationMeta(
    'targetRepsMax',
  );
  @override
  late final GeneratedColumn<int> targetRepsMax = GeneratedColumn<int>(
    'target_reps_max',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restSecondsMeta = const VerificationMeta(
    'restSeconds',
  );
  @override
  late final GeneratedColumn<int> restSeconds = GeneratedColumn<int>(
    'rest_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(90),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    workoutTemplateId,
    exerciseId,
    position,
    targetSets,
    targetRepsMin,
    targetRepsMax,
    restSeconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_workout_template_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalWorkoutTemplateExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('workout_template_id')) {
      context.handle(
        _workoutTemplateIdMeta,
        workoutTemplateId.isAcceptableOrUnknown(
          data['workout_template_id']!,
          _workoutTemplateIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workoutTemplateIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('target_sets')) {
      context.handle(
        _targetSetsMeta,
        targetSets.isAcceptableOrUnknown(data['target_sets']!, _targetSetsMeta),
      );
    }
    if (data.containsKey('target_reps_min')) {
      context.handle(
        _targetRepsMinMeta,
        targetRepsMin.isAcceptableOrUnknown(
          data['target_reps_min']!,
          _targetRepsMinMeta,
        ),
      );
    }
    if (data.containsKey('target_reps_max')) {
      context.handle(
        _targetRepsMaxMeta,
        targetRepsMax.isAcceptableOrUnknown(
          data['target_reps_max']!,
          _targetRepsMaxMeta,
        ),
      );
    }
    if (data.containsKey('rest_seconds')) {
      context.handle(
        _restSecondsMeta,
        restSeconds.isAcceptableOrUnknown(
          data['rest_seconds']!,
          _restSecondsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalWorkoutTemplateExercise map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalWorkoutTemplateExercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      workoutTemplateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_template_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      targetSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_sets'],
      )!,
      targetRepsMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps_min'],
      ),
      targetRepsMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps_max'],
      ),
      restSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_seconds'],
      )!,
    );
  }

  @override
  $LocalWorkoutTemplateExercisesTable createAlias(String alias) {
    return $LocalWorkoutTemplateExercisesTable(attachedDatabase, alias);
  }
}

class LocalWorkoutTemplateExercise extends DataClass
    implements Insertable<LocalWorkoutTemplateExercise> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String workoutTemplateId;
  final String exerciseId;
  final int position;
  final int targetSets;
  final int? targetRepsMin;
  final int? targetRepsMax;
  final int restSeconds;
  const LocalWorkoutTemplateExercise({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    required this.workoutTemplateId,
    required this.exerciseId,
    required this.position,
    required this.targetSets,
    this.targetRepsMin,
    this.targetRepsMax,
    required this.restSeconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    map['workout_template_id'] = Variable<String>(workoutTemplateId);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['position'] = Variable<int>(position);
    map['target_sets'] = Variable<int>(targetSets);
    if (!nullToAbsent || targetRepsMin != null) {
      map['target_reps_min'] = Variable<int>(targetRepsMin);
    }
    if (!nullToAbsent || targetRepsMax != null) {
      map['target_reps_max'] = Variable<int>(targetRepsMax);
    }
    map['rest_seconds'] = Variable<int>(restSeconds);
    return map;
  }

  LocalWorkoutTemplateExercisesCompanion toCompanion(bool nullToAbsent) {
    return LocalWorkoutTemplateExercisesCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      workoutTemplateId: Value(workoutTemplateId),
      exerciseId: Value(exerciseId),
      position: Value(position),
      targetSets: Value(targetSets),
      targetRepsMin: targetRepsMin == null && nullToAbsent
          ? const Value.absent()
          : Value(targetRepsMin),
      targetRepsMax: targetRepsMax == null && nullToAbsent
          ? const Value.absent()
          : Value(targetRepsMax),
      restSeconds: Value(restSeconds),
    );
  }

  factory LocalWorkoutTemplateExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalWorkoutTemplateExercise(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      workoutTemplateId: serializer.fromJson<String>(json['workoutTemplateId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      position: serializer.fromJson<int>(json['position']),
      targetSets: serializer.fromJson<int>(json['targetSets']),
      targetRepsMin: serializer.fromJson<int?>(json['targetRepsMin']),
      targetRepsMax: serializer.fromJson<int?>(json['targetRepsMax']),
      restSeconds: serializer.fromJson<int>(json['restSeconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'workoutTemplateId': serializer.toJson<String>(workoutTemplateId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'position': serializer.toJson<int>(position),
      'targetSets': serializer.toJson<int>(targetSets),
      'targetRepsMin': serializer.toJson<int?>(targetRepsMin),
      'targetRepsMax': serializer.toJson<int?>(targetRepsMax),
      'restSeconds': serializer.toJson<int>(restSeconds),
    };
  }

  LocalWorkoutTemplateExercise copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    String? workoutTemplateId,
    String? exerciseId,
    int? position,
    int? targetSets,
    Value<int?> targetRepsMin = const Value.absent(),
    Value<int?> targetRepsMax = const Value.absent(),
    int? restSeconds,
  }) => LocalWorkoutTemplateExercise(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    workoutTemplateId: workoutTemplateId ?? this.workoutTemplateId,
    exerciseId: exerciseId ?? this.exerciseId,
    position: position ?? this.position,
    targetSets: targetSets ?? this.targetSets,
    targetRepsMin: targetRepsMin.present
        ? targetRepsMin.value
        : this.targetRepsMin,
    targetRepsMax: targetRepsMax.present
        ? targetRepsMax.value
        : this.targetRepsMax,
    restSeconds: restSeconds ?? this.restSeconds,
  );
  LocalWorkoutTemplateExercise copyWithCompanion(
    LocalWorkoutTemplateExercisesCompanion data,
  ) {
    return LocalWorkoutTemplateExercise(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      workoutTemplateId: data.workoutTemplateId.present
          ? data.workoutTemplateId.value
          : this.workoutTemplateId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      position: data.position.present ? data.position.value : this.position,
      targetSets: data.targetSets.present
          ? data.targetSets.value
          : this.targetSets,
      targetRepsMin: data.targetRepsMin.present
          ? data.targetRepsMin.value
          : this.targetRepsMin,
      targetRepsMax: data.targetRepsMax.present
          ? data.targetRepsMax.value
          : this.targetRepsMax,
      restSeconds: data.restSeconds.present
          ? data.restSeconds.value
          : this.restSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalWorkoutTemplateExercise(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('workoutTemplateId: $workoutTemplateId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('position: $position, ')
          ..write('targetSets: $targetSets, ')
          ..write('targetRepsMin: $targetRepsMin, ')
          ..write('targetRepsMax: $targetRepsMax, ')
          ..write('restSeconds: $restSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    workoutTemplateId,
    exerciseId,
    position,
    targetSets,
    targetRepsMin,
    targetRepsMax,
    restSeconds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalWorkoutTemplateExercise &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.workoutTemplateId == this.workoutTemplateId &&
          other.exerciseId == this.exerciseId &&
          other.position == this.position &&
          other.targetSets == this.targetSets &&
          other.targetRepsMin == this.targetRepsMin &&
          other.targetRepsMax == this.targetRepsMax &&
          other.restSeconds == this.restSeconds);
}

class LocalWorkoutTemplateExercisesCompanion
    extends UpdateCompanion<LocalWorkoutTemplateExercise> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String> workoutTemplateId;
  final Value<String> exerciseId;
  final Value<int> position;
  final Value<int> targetSets;
  final Value<int?> targetRepsMin;
  final Value<int?> targetRepsMax;
  final Value<int> restSeconds;
  final Value<int> rowid;
  const LocalWorkoutTemplateExercisesCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.workoutTemplateId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.position = const Value.absent(),
    this.targetSets = const Value.absent(),
    this.targetRepsMin = const Value.absent(),
    this.targetRepsMax = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalWorkoutTemplateExercisesCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    required String workoutTemplateId,
    required String exerciseId,
    this.position = const Value.absent(),
    this.targetSets = const Value.absent(),
    this.targetRepsMin = const Value.absent(),
    this.targetRepsMax = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       workoutTemplateId = Value(workoutTemplateId),
       exerciseId = Value(exerciseId);
  static Insertable<LocalWorkoutTemplateExercise> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? workoutTemplateId,
    Expression<String>? exerciseId,
    Expression<int>? position,
    Expression<int>? targetSets,
    Expression<int>? targetRepsMin,
    Expression<int>? targetRepsMax,
    Expression<int>? restSeconds,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (workoutTemplateId != null) 'workout_template_id': workoutTemplateId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (position != null) 'position': position,
      if (targetSets != null) 'target_sets': targetSets,
      if (targetRepsMin != null) 'target_reps_min': targetRepsMin,
      if (targetRepsMax != null) 'target_reps_max': targetRepsMax,
      if (restSeconds != null) 'rest_seconds': restSeconds,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalWorkoutTemplateExercisesCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String>? workoutTemplateId,
    Value<String>? exerciseId,
    Value<int>? position,
    Value<int>? targetSets,
    Value<int?>? targetRepsMin,
    Value<int?>? targetRepsMax,
    Value<int>? restSeconds,
    Value<int>? rowid,
  }) {
    return LocalWorkoutTemplateExercisesCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      workoutTemplateId: workoutTemplateId ?? this.workoutTemplateId,
      exerciseId: exerciseId ?? this.exerciseId,
      position: position ?? this.position,
      targetSets: targetSets ?? this.targetSets,
      targetRepsMin: targetRepsMin ?? this.targetRepsMin,
      targetRepsMax: targetRepsMax ?? this.targetRepsMax,
      restSeconds: restSeconds ?? this.restSeconds,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (workoutTemplateId.present) {
      map['workout_template_id'] = Variable<String>(workoutTemplateId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (targetSets.present) {
      map['target_sets'] = Variable<int>(targetSets.value);
    }
    if (targetRepsMin.present) {
      map['target_reps_min'] = Variable<int>(targetRepsMin.value);
    }
    if (targetRepsMax.present) {
      map['target_reps_max'] = Variable<int>(targetRepsMax.value);
    }
    if (restSeconds.present) {
      map['rest_seconds'] = Variable<int>(restSeconds.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalWorkoutTemplateExercisesCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('workoutTemplateId: $workoutTemplateId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('position: $position, ')
          ..write('targetSets: $targetSets, ')
          ..write('targetRepsMin: $targetRepsMin, ')
          ..write('targetRepsMax: $targetRepsMax, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalWorkoutSessionsTable extends LocalWorkoutSessions
    with TableInfo<$LocalWorkoutSessionsTable, LocalWorkoutSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalWorkoutSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _workoutTemplateIdMeta = const VerificationMeta(
    'workoutTemplateId',
  );
  @override
  late final GeneratedColumn<String> workoutTemplateId =
      GeneratedColumn<String>(
        'workout_template_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _startedAtMsMeta = const VerificationMeta(
    'startedAtMs',
  );
  @override
  late final GeneratedColumn<int> startedAtMs = GeneratedColumn<int>(
    'started_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMsMeta = const VerificationMeta(
    'endedAtMs',
  );
  @override
  late final GeneratedColumn<int> endedAtMs = GeneratedColumn<int>(
    'ended_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecMeta = const VerificationMeta(
    'durationSec',
  );
  @override
  late final GeneratedColumn<int> durationSec = GeneratedColumn<int>(
    'duration_sec',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalVolumeKgMeta = const VerificationMeta(
    'totalVolumeKg',
  );
  @override
  late final GeneratedColumn<double> totalVolumeKg = GeneratedColumn<double>(
    'total_volume_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant<double>(0),
  );
  static const VerificationMeta _estimatedKcalMeta = const VerificationMeta(
    'estimatedKcal',
  );
  @override
  late final GeneratedColumn<int> estimatedKcal = GeneratedColumn<int>(
    'estimated_kcal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _prCountMeta = const VerificationMeta(
    'prCount',
  );
  @override
  late final GeneratedColumn<int> prCount = GeneratedColumn<int>(
    'pr_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    title,
    mode,
    status,
    planId,
    workoutTemplateId,
    startedAtMs,
    endedAtMs,
    durationSec,
    totalVolumeKg,
    estimatedKcal,
    prCount,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_workout_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalWorkoutSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    }
    if (data.containsKey('workout_template_id')) {
      context.handle(
        _workoutTemplateIdMeta,
        workoutTemplateId.isAcceptableOrUnknown(
          data['workout_template_id']!,
          _workoutTemplateIdMeta,
        ),
      );
    }
    if (data.containsKey('started_at_ms')) {
      context.handle(
        _startedAtMsMeta,
        startedAtMs.isAcceptableOrUnknown(
          data['started_at_ms']!,
          _startedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedAtMsMeta);
    }
    if (data.containsKey('ended_at_ms')) {
      context.handle(
        _endedAtMsMeta,
        endedAtMs.isAcceptableOrUnknown(data['ended_at_ms']!, _endedAtMsMeta),
      );
    }
    if (data.containsKey('duration_sec')) {
      context.handle(
        _durationSecMeta,
        durationSec.isAcceptableOrUnknown(
          data['duration_sec']!,
          _durationSecMeta,
        ),
      );
    }
    if (data.containsKey('total_volume_kg')) {
      context.handle(
        _totalVolumeKgMeta,
        totalVolumeKg.isAcceptableOrUnknown(
          data['total_volume_kg']!,
          _totalVolumeKgMeta,
        ),
      );
    }
    if (data.containsKey('estimated_kcal')) {
      context.handle(
        _estimatedKcalMeta,
        estimatedKcal.isAcceptableOrUnknown(
          data['estimated_kcal']!,
          _estimatedKcalMeta,
        ),
      );
    }
    if (data.containsKey('pr_count')) {
      context.handle(
        _prCountMeta,
        prCount.isAcceptableOrUnknown(data['pr_count']!, _prCountMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalWorkoutSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalWorkoutSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      ),
      workoutTemplateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_template_id'],
      ),
      startedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_ms'],
      )!,
      endedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at_ms'],
      ),
      durationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_sec'],
      ),
      totalVolumeKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_volume_kg'],
      )!,
      estimatedKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimated_kcal'],
      ),
      prCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pr_count'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $LocalWorkoutSessionsTable createAlias(String alias) {
    return $LocalWorkoutSessionsTable(attachedDatabase, alias);
  }
}

class LocalWorkoutSession extends DataClass
    implements Insertable<LocalWorkoutSession> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String userId;
  final String title;
  final String mode;
  final String status;
  final String? planId;
  final String? workoutTemplateId;
  final int startedAtMs;
  final int? endedAtMs;
  final int? durationSec;
  final double totalVolumeKg;
  final int? estimatedKcal;
  final int prCount;
  final String? notes;
  const LocalWorkoutSession({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    required this.userId,
    required this.title,
    required this.mode,
    required this.status,
    this.planId,
    this.workoutTemplateId,
    required this.startedAtMs,
    this.endedAtMs,
    this.durationSec,
    required this.totalVolumeKg,
    this.estimatedKcal,
    required this.prCount,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    map['user_id'] = Variable<String>(userId);
    map['title'] = Variable<String>(title);
    map['mode'] = Variable<String>(mode);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || planId != null) {
      map['plan_id'] = Variable<String>(planId);
    }
    if (!nullToAbsent || workoutTemplateId != null) {
      map['workout_template_id'] = Variable<String>(workoutTemplateId);
    }
    map['started_at_ms'] = Variable<int>(startedAtMs);
    if (!nullToAbsent || endedAtMs != null) {
      map['ended_at_ms'] = Variable<int>(endedAtMs);
    }
    if (!nullToAbsent || durationSec != null) {
      map['duration_sec'] = Variable<int>(durationSec);
    }
    map['total_volume_kg'] = Variable<double>(totalVolumeKg);
    if (!nullToAbsent || estimatedKcal != null) {
      map['estimated_kcal'] = Variable<int>(estimatedKcal);
    }
    map['pr_count'] = Variable<int>(prCount);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  LocalWorkoutSessionsCompanion toCompanion(bool nullToAbsent) {
    return LocalWorkoutSessionsCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      userId: Value(userId),
      title: Value(title),
      mode: Value(mode),
      status: Value(status),
      planId: planId == null && nullToAbsent
          ? const Value.absent()
          : Value(planId),
      workoutTemplateId: workoutTemplateId == null && nullToAbsent
          ? const Value.absent()
          : Value(workoutTemplateId),
      startedAtMs: Value(startedAtMs),
      endedAtMs: endedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAtMs),
      durationSec: durationSec == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSec),
      totalVolumeKg: Value(totalVolumeKg),
      estimatedKcal: estimatedKcal == null && nullToAbsent
          ? const Value.absent()
          : Value(estimatedKcal),
      prCount: Value(prCount),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory LocalWorkoutSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalWorkoutSession(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      userId: serializer.fromJson<String>(json['userId']),
      title: serializer.fromJson<String>(json['title']),
      mode: serializer.fromJson<String>(json['mode']),
      status: serializer.fromJson<String>(json['status']),
      planId: serializer.fromJson<String?>(json['planId']),
      workoutTemplateId: serializer.fromJson<String?>(
        json['workoutTemplateId'],
      ),
      startedAtMs: serializer.fromJson<int>(json['startedAtMs']),
      endedAtMs: serializer.fromJson<int?>(json['endedAtMs']),
      durationSec: serializer.fromJson<int?>(json['durationSec']),
      totalVolumeKg: serializer.fromJson<double>(json['totalVolumeKg']),
      estimatedKcal: serializer.fromJson<int?>(json['estimatedKcal']),
      prCount: serializer.fromJson<int>(json['prCount']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'userId': serializer.toJson<String>(userId),
      'title': serializer.toJson<String>(title),
      'mode': serializer.toJson<String>(mode),
      'status': serializer.toJson<String>(status),
      'planId': serializer.toJson<String?>(planId),
      'workoutTemplateId': serializer.toJson<String?>(workoutTemplateId),
      'startedAtMs': serializer.toJson<int>(startedAtMs),
      'endedAtMs': serializer.toJson<int?>(endedAtMs),
      'durationSec': serializer.toJson<int?>(durationSec),
      'totalVolumeKg': serializer.toJson<double>(totalVolumeKg),
      'estimatedKcal': serializer.toJson<int?>(estimatedKcal),
      'prCount': serializer.toJson<int>(prCount),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  LocalWorkoutSession copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    String? userId,
    String? title,
    String? mode,
    String? status,
    Value<String?> planId = const Value.absent(),
    Value<String?> workoutTemplateId = const Value.absent(),
    int? startedAtMs,
    Value<int?> endedAtMs = const Value.absent(),
    Value<int?> durationSec = const Value.absent(),
    double? totalVolumeKg,
    Value<int?> estimatedKcal = const Value.absent(),
    int? prCount,
    Value<String?> notes = const Value.absent(),
  }) => LocalWorkoutSession(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    userId: userId ?? this.userId,
    title: title ?? this.title,
    mode: mode ?? this.mode,
    status: status ?? this.status,
    planId: planId.present ? planId.value : this.planId,
    workoutTemplateId: workoutTemplateId.present
        ? workoutTemplateId.value
        : this.workoutTemplateId,
    startedAtMs: startedAtMs ?? this.startedAtMs,
    endedAtMs: endedAtMs.present ? endedAtMs.value : this.endedAtMs,
    durationSec: durationSec.present ? durationSec.value : this.durationSec,
    totalVolumeKg: totalVolumeKg ?? this.totalVolumeKg,
    estimatedKcal: estimatedKcal.present
        ? estimatedKcal.value
        : this.estimatedKcal,
    prCount: prCount ?? this.prCount,
    notes: notes.present ? notes.value : this.notes,
  );
  LocalWorkoutSession copyWithCompanion(LocalWorkoutSessionsCompanion data) {
    return LocalWorkoutSession(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      userId: data.userId.present ? data.userId.value : this.userId,
      title: data.title.present ? data.title.value : this.title,
      mode: data.mode.present ? data.mode.value : this.mode,
      status: data.status.present ? data.status.value : this.status,
      planId: data.planId.present ? data.planId.value : this.planId,
      workoutTemplateId: data.workoutTemplateId.present
          ? data.workoutTemplateId.value
          : this.workoutTemplateId,
      startedAtMs: data.startedAtMs.present
          ? data.startedAtMs.value
          : this.startedAtMs,
      endedAtMs: data.endedAtMs.present ? data.endedAtMs.value : this.endedAtMs,
      durationSec: data.durationSec.present
          ? data.durationSec.value
          : this.durationSec,
      totalVolumeKg: data.totalVolumeKg.present
          ? data.totalVolumeKg.value
          : this.totalVolumeKg,
      estimatedKcal: data.estimatedKcal.present
          ? data.estimatedKcal.value
          : this.estimatedKcal,
      prCount: data.prCount.present ? data.prCount.value : this.prCount,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalWorkoutSession(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('mode: $mode, ')
          ..write('status: $status, ')
          ..write('planId: $planId, ')
          ..write('workoutTemplateId: $workoutTemplateId, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('endedAtMs: $endedAtMs, ')
          ..write('durationSec: $durationSec, ')
          ..write('totalVolumeKg: $totalVolumeKg, ')
          ..write('estimatedKcal: $estimatedKcal, ')
          ..write('prCount: $prCount, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    title,
    mode,
    status,
    planId,
    workoutTemplateId,
    startedAtMs,
    endedAtMs,
    durationSec,
    totalVolumeKg,
    estimatedKcal,
    prCount,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalWorkoutSession &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.userId == this.userId &&
          other.title == this.title &&
          other.mode == this.mode &&
          other.status == this.status &&
          other.planId == this.planId &&
          other.workoutTemplateId == this.workoutTemplateId &&
          other.startedAtMs == this.startedAtMs &&
          other.endedAtMs == this.endedAtMs &&
          other.durationSec == this.durationSec &&
          other.totalVolumeKg == this.totalVolumeKg &&
          other.estimatedKcal == this.estimatedKcal &&
          other.prCount == this.prCount &&
          other.notes == this.notes);
}

class LocalWorkoutSessionsCompanion
    extends UpdateCompanion<LocalWorkoutSession> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String> userId;
  final Value<String> title;
  final Value<String> mode;
  final Value<String> status;
  final Value<String?> planId;
  final Value<String?> workoutTemplateId;
  final Value<int> startedAtMs;
  final Value<int?> endedAtMs;
  final Value<int?> durationSec;
  final Value<double> totalVolumeKg;
  final Value<int?> estimatedKcal;
  final Value<int> prCount;
  final Value<String?> notes;
  final Value<int> rowid;
  const LocalWorkoutSessionsCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.userId = const Value.absent(),
    this.title = const Value.absent(),
    this.mode = const Value.absent(),
    this.status = const Value.absent(),
    this.planId = const Value.absent(),
    this.workoutTemplateId = const Value.absent(),
    this.startedAtMs = const Value.absent(),
    this.endedAtMs = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.totalVolumeKg = const Value.absent(),
    this.estimatedKcal = const Value.absent(),
    this.prCount = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalWorkoutSessionsCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    required String userId,
    required String title,
    required String mode,
    required String status,
    this.planId = const Value.absent(),
    this.workoutTemplateId = const Value.absent(),
    required int startedAtMs,
    this.endedAtMs = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.totalVolumeKg = const Value.absent(),
    this.estimatedKcal = const Value.absent(),
    this.prCount = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       userId = Value(userId),
       title = Value(title),
       mode = Value(mode),
       status = Value(status),
       startedAtMs = Value(startedAtMs);
  static Insertable<LocalWorkoutSession> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? userId,
    Expression<String>? title,
    Expression<String>? mode,
    Expression<String>? status,
    Expression<String>? planId,
    Expression<String>? workoutTemplateId,
    Expression<int>? startedAtMs,
    Expression<int>? endedAtMs,
    Expression<int>? durationSec,
    Expression<double>? totalVolumeKg,
    Expression<int>? estimatedKcal,
    Expression<int>? prCount,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (userId != null) 'user_id': userId,
      if (title != null) 'title': title,
      if (mode != null) 'mode': mode,
      if (status != null) 'status': status,
      if (planId != null) 'plan_id': planId,
      if (workoutTemplateId != null) 'workout_template_id': workoutTemplateId,
      if (startedAtMs != null) 'started_at_ms': startedAtMs,
      if (endedAtMs != null) 'ended_at_ms': endedAtMs,
      if (durationSec != null) 'duration_sec': durationSec,
      if (totalVolumeKg != null) 'total_volume_kg': totalVolumeKg,
      if (estimatedKcal != null) 'estimated_kcal': estimatedKcal,
      if (prCount != null) 'pr_count': prCount,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalWorkoutSessionsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String>? userId,
    Value<String>? title,
    Value<String>? mode,
    Value<String>? status,
    Value<String?>? planId,
    Value<String?>? workoutTemplateId,
    Value<int>? startedAtMs,
    Value<int?>? endedAtMs,
    Value<int?>? durationSec,
    Value<double>? totalVolumeKg,
    Value<int?>? estimatedKcal,
    Value<int>? prCount,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return LocalWorkoutSessionsCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      mode: mode ?? this.mode,
      status: status ?? this.status,
      planId: planId ?? this.planId,
      workoutTemplateId: workoutTemplateId ?? this.workoutTemplateId,
      startedAtMs: startedAtMs ?? this.startedAtMs,
      endedAtMs: endedAtMs ?? this.endedAtMs,
      durationSec: durationSec ?? this.durationSec,
      totalVolumeKg: totalVolumeKg ?? this.totalVolumeKg,
      estimatedKcal: estimatedKcal ?? this.estimatedKcal,
      prCount: prCount ?? this.prCount,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (workoutTemplateId.present) {
      map['workout_template_id'] = Variable<String>(workoutTemplateId.value);
    }
    if (startedAtMs.present) {
      map['started_at_ms'] = Variable<int>(startedAtMs.value);
    }
    if (endedAtMs.present) {
      map['ended_at_ms'] = Variable<int>(endedAtMs.value);
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<int>(durationSec.value);
    }
    if (totalVolumeKg.present) {
      map['total_volume_kg'] = Variable<double>(totalVolumeKg.value);
    }
    if (estimatedKcal.present) {
      map['estimated_kcal'] = Variable<int>(estimatedKcal.value);
    }
    if (prCount.present) {
      map['pr_count'] = Variable<int>(prCount.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalWorkoutSessionsCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('mode: $mode, ')
          ..write('status: $status, ')
          ..write('planId: $planId, ')
          ..write('workoutTemplateId: $workoutTemplateId, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('endedAtMs: $endedAtMs, ')
          ..write('durationSec: $durationSec, ')
          ..write('totalVolumeKg: $totalVolumeKg, ')
          ..write('estimatedKcal: $estimatedKcal, ')
          ..write('prCount: $prCount, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalWorkoutSetsTable extends LocalWorkoutSets
    with TableInfo<$LocalWorkoutSetsTable, LocalWorkoutSet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalWorkoutSetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseOrderMeta = const VerificationMeta(
    'exerciseOrder',
  );
  @override
  late final GeneratedColumn<int> exerciseOrder = GeneratedColumn<int>(
    'exercise_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _setNumberMeta = const VerificationMeta(
    'setNumber',
  );
  @override
  late final GeneratedColumn<int> setNumber = GeneratedColumn<int>(
    'set_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecMeta = const VerificationMeta(
    'durationSec',
  );
  @override
  late final GeneratedColumn<int> durationSec = GeneratedColumn<int>(
    'duration_sec',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restPlannedSecMeta = const VerificationMeta(
    'restPlannedSec',
  );
  @override
  late final GeneratedColumn<int> restPlannedSec = GeneratedColumn<int>(
    'rest_planned_sec',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rpeMeta = const VerificationMeta('rpe');
  @override
  late final GeneratedColumn<double> rpe = GeneratedColumn<double>(
    'rpe',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isWarmupMeta = const VerificationMeta(
    'isWarmup',
  );
  @override
  late final GeneratedColumn<bool> isWarmup = GeneratedColumn<bool>(
    'is_warmup',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_warmup" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(false),
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(false),
  );
  static const VerificationMeta _isPrMeta = const VerificationMeta('isPr');
  @override
  late final GeneratedColumn<bool> isPr = GeneratedColumn<bool>(
    'is_pr',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pr" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    sessionId,
    exerciseId,
    exerciseOrder,
    setNumber,
    weightKg,
    reps,
    durationSec,
    restPlannedSec,
    rpe,
    isWarmup,
    isCompleted,
    isPr,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_workout_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalWorkoutSet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('exercise_order')) {
      context.handle(
        _exerciseOrderMeta,
        exerciseOrder.isAcceptableOrUnknown(
          data['exercise_order']!,
          _exerciseOrderMeta,
        ),
      );
    }
    if (data.containsKey('set_number')) {
      context.handle(
        _setNumberMeta,
        setNumber.isAcceptableOrUnknown(data['set_number']!, _setNumberMeta),
      );
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('duration_sec')) {
      context.handle(
        _durationSecMeta,
        durationSec.isAcceptableOrUnknown(
          data['duration_sec']!,
          _durationSecMeta,
        ),
      );
    }
    if (data.containsKey('rest_planned_sec')) {
      context.handle(
        _restPlannedSecMeta,
        restPlannedSec.isAcceptableOrUnknown(
          data['rest_planned_sec']!,
          _restPlannedSecMeta,
        ),
      );
    }
    if (data.containsKey('rpe')) {
      context.handle(
        _rpeMeta,
        rpe.isAcceptableOrUnknown(data['rpe']!, _rpeMeta),
      );
    }
    if (data.containsKey('is_warmup')) {
      context.handle(
        _isWarmupMeta,
        isWarmup.isAcceptableOrUnknown(data['is_warmup']!, _isWarmupMeta),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('is_pr')) {
      context.handle(
        _isPrMeta,
        isPr.isAcceptableOrUnknown(data['is_pr']!, _isPrMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalWorkoutSet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalWorkoutSet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      exerciseOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_order'],
      )!,
      setNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_number'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      ),
      durationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_sec'],
      ),
      restPlannedSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_planned_sec'],
      ),
      rpe: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rpe'],
      ),
      isWarmup: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_warmup'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      isPr: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pr'],
      )!,
    );
  }

  @override
  $LocalWorkoutSetsTable createAlias(String alias) {
    return $LocalWorkoutSetsTable(attachedDatabase, alias);
  }
}

class LocalWorkoutSet extends DataClass implements Insertable<LocalWorkoutSet> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String userId;
  final String sessionId;
  final String exerciseId;
  final int exerciseOrder;
  final int setNumber;
  final double? weightKg;
  final int? reps;
  final int? durationSec;
  final int? restPlannedSec;
  final double? rpe;
  final bool isWarmup;
  final bool isCompleted;
  final bool isPr;
  const LocalWorkoutSet({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    required this.userId,
    required this.sessionId,
    required this.exerciseId,
    required this.exerciseOrder,
    required this.setNumber,
    this.weightKg,
    this.reps,
    this.durationSec,
    this.restPlannedSec,
    this.rpe,
    required this.isWarmup,
    required this.isCompleted,
    required this.isPr,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    map['user_id'] = Variable<String>(userId);
    map['session_id'] = Variable<String>(sessionId);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['exercise_order'] = Variable<int>(exerciseOrder);
    map['set_number'] = Variable<int>(setNumber);
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<int>(reps);
    }
    if (!nullToAbsent || durationSec != null) {
      map['duration_sec'] = Variable<int>(durationSec);
    }
    if (!nullToAbsent || restPlannedSec != null) {
      map['rest_planned_sec'] = Variable<int>(restPlannedSec);
    }
    if (!nullToAbsent || rpe != null) {
      map['rpe'] = Variable<double>(rpe);
    }
    map['is_warmup'] = Variable<bool>(isWarmup);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['is_pr'] = Variable<bool>(isPr);
    return map;
  }

  LocalWorkoutSetsCompanion toCompanion(bool nullToAbsent) {
    return LocalWorkoutSetsCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      userId: Value(userId),
      sessionId: Value(sessionId),
      exerciseId: Value(exerciseId),
      exerciseOrder: Value(exerciseOrder),
      setNumber: Value(setNumber),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      durationSec: durationSec == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSec),
      restPlannedSec: restPlannedSec == null && nullToAbsent
          ? const Value.absent()
          : Value(restPlannedSec),
      rpe: rpe == null && nullToAbsent ? const Value.absent() : Value(rpe),
      isWarmup: Value(isWarmup),
      isCompleted: Value(isCompleted),
      isPr: Value(isPr),
    );
  }

  factory LocalWorkoutSet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalWorkoutSet(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      userId: serializer.fromJson<String>(json['userId']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      exerciseOrder: serializer.fromJson<int>(json['exerciseOrder']),
      setNumber: serializer.fromJson<int>(json['setNumber']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      reps: serializer.fromJson<int?>(json['reps']),
      durationSec: serializer.fromJson<int?>(json['durationSec']),
      restPlannedSec: serializer.fromJson<int?>(json['restPlannedSec']),
      rpe: serializer.fromJson<double?>(json['rpe']),
      isWarmup: serializer.fromJson<bool>(json['isWarmup']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      isPr: serializer.fromJson<bool>(json['isPr']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'userId': serializer.toJson<String>(userId),
      'sessionId': serializer.toJson<String>(sessionId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'exerciseOrder': serializer.toJson<int>(exerciseOrder),
      'setNumber': serializer.toJson<int>(setNumber),
      'weightKg': serializer.toJson<double?>(weightKg),
      'reps': serializer.toJson<int?>(reps),
      'durationSec': serializer.toJson<int?>(durationSec),
      'restPlannedSec': serializer.toJson<int?>(restPlannedSec),
      'rpe': serializer.toJson<double?>(rpe),
      'isWarmup': serializer.toJson<bool>(isWarmup),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'isPr': serializer.toJson<bool>(isPr),
    };
  }

  LocalWorkoutSet copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    String? userId,
    String? sessionId,
    String? exerciseId,
    int? exerciseOrder,
    int? setNumber,
    Value<double?> weightKg = const Value.absent(),
    Value<int?> reps = const Value.absent(),
    Value<int?> durationSec = const Value.absent(),
    Value<int?> restPlannedSec = const Value.absent(),
    Value<double?> rpe = const Value.absent(),
    bool? isWarmup,
    bool? isCompleted,
    bool? isPr,
  }) => LocalWorkoutSet(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    userId: userId ?? this.userId,
    sessionId: sessionId ?? this.sessionId,
    exerciseId: exerciseId ?? this.exerciseId,
    exerciseOrder: exerciseOrder ?? this.exerciseOrder,
    setNumber: setNumber ?? this.setNumber,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    reps: reps.present ? reps.value : this.reps,
    durationSec: durationSec.present ? durationSec.value : this.durationSec,
    restPlannedSec: restPlannedSec.present
        ? restPlannedSec.value
        : this.restPlannedSec,
    rpe: rpe.present ? rpe.value : this.rpe,
    isWarmup: isWarmup ?? this.isWarmup,
    isCompleted: isCompleted ?? this.isCompleted,
    isPr: isPr ?? this.isPr,
  );
  LocalWorkoutSet copyWithCompanion(LocalWorkoutSetsCompanion data) {
    return LocalWorkoutSet(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      userId: data.userId.present ? data.userId.value : this.userId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      exerciseOrder: data.exerciseOrder.present
          ? data.exerciseOrder.value
          : this.exerciseOrder,
      setNumber: data.setNumber.present ? data.setNumber.value : this.setNumber,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      reps: data.reps.present ? data.reps.value : this.reps,
      durationSec: data.durationSec.present
          ? data.durationSec.value
          : this.durationSec,
      restPlannedSec: data.restPlannedSec.present
          ? data.restPlannedSec.value
          : this.restPlannedSec,
      rpe: data.rpe.present ? data.rpe.value : this.rpe,
      isWarmup: data.isWarmup.present ? data.isWarmup.value : this.isWarmup,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      isPr: data.isPr.present ? data.isPr.value : this.isPr,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalWorkoutSet(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('exerciseOrder: $exerciseOrder, ')
          ..write('setNumber: $setNumber, ')
          ..write('weightKg: $weightKg, ')
          ..write('reps: $reps, ')
          ..write('durationSec: $durationSec, ')
          ..write('restPlannedSec: $restPlannedSec, ')
          ..write('rpe: $rpe, ')
          ..write('isWarmup: $isWarmup, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('isPr: $isPr')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    sessionId,
    exerciseId,
    exerciseOrder,
    setNumber,
    weightKg,
    reps,
    durationSec,
    restPlannedSec,
    rpe,
    isWarmup,
    isCompleted,
    isPr,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalWorkoutSet &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.userId == this.userId &&
          other.sessionId == this.sessionId &&
          other.exerciseId == this.exerciseId &&
          other.exerciseOrder == this.exerciseOrder &&
          other.setNumber == this.setNumber &&
          other.weightKg == this.weightKg &&
          other.reps == this.reps &&
          other.durationSec == this.durationSec &&
          other.restPlannedSec == this.restPlannedSec &&
          other.rpe == this.rpe &&
          other.isWarmup == this.isWarmup &&
          other.isCompleted == this.isCompleted &&
          other.isPr == this.isPr);
}

class LocalWorkoutSetsCompanion extends UpdateCompanion<LocalWorkoutSet> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String> userId;
  final Value<String> sessionId;
  final Value<String> exerciseId;
  final Value<int> exerciseOrder;
  final Value<int> setNumber;
  final Value<double?> weightKg;
  final Value<int?> reps;
  final Value<int?> durationSec;
  final Value<int?> restPlannedSec;
  final Value<double?> rpe;
  final Value<bool> isWarmup;
  final Value<bool> isCompleted;
  final Value<bool> isPr;
  final Value<int> rowid;
  const LocalWorkoutSetsCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.userId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.exerciseOrder = const Value.absent(),
    this.setNumber = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.reps = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.restPlannedSec = const Value.absent(),
    this.rpe = const Value.absent(),
    this.isWarmup = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.isPr = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalWorkoutSetsCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    required String userId,
    required String sessionId,
    required String exerciseId,
    this.exerciseOrder = const Value.absent(),
    this.setNumber = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.reps = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.restPlannedSec = const Value.absent(),
    this.rpe = const Value.absent(),
    this.isWarmup = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.isPr = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       userId = Value(userId),
       sessionId = Value(sessionId),
       exerciseId = Value(exerciseId);
  static Insertable<LocalWorkoutSet> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? userId,
    Expression<String>? sessionId,
    Expression<String>? exerciseId,
    Expression<int>? exerciseOrder,
    Expression<int>? setNumber,
    Expression<double>? weightKg,
    Expression<int>? reps,
    Expression<int>? durationSec,
    Expression<int>? restPlannedSec,
    Expression<double>? rpe,
    Expression<bool>? isWarmup,
    Expression<bool>? isCompleted,
    Expression<bool>? isPr,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (userId != null) 'user_id': userId,
      if (sessionId != null) 'session_id': sessionId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (exerciseOrder != null) 'exercise_order': exerciseOrder,
      if (setNumber != null) 'set_number': setNumber,
      if (weightKg != null) 'weight_kg': weightKg,
      if (reps != null) 'reps': reps,
      if (durationSec != null) 'duration_sec': durationSec,
      if (restPlannedSec != null) 'rest_planned_sec': restPlannedSec,
      if (rpe != null) 'rpe': rpe,
      if (isWarmup != null) 'is_warmup': isWarmup,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (isPr != null) 'is_pr': isPr,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalWorkoutSetsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String>? userId,
    Value<String>? sessionId,
    Value<String>? exerciseId,
    Value<int>? exerciseOrder,
    Value<int>? setNumber,
    Value<double?>? weightKg,
    Value<int?>? reps,
    Value<int?>? durationSec,
    Value<int?>? restPlannedSec,
    Value<double?>? rpe,
    Value<bool>? isWarmup,
    Value<bool>? isCompleted,
    Value<bool>? isPr,
    Value<int>? rowid,
  }) {
    return LocalWorkoutSetsCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      userId: userId ?? this.userId,
      sessionId: sessionId ?? this.sessionId,
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseOrder: exerciseOrder ?? this.exerciseOrder,
      setNumber: setNumber ?? this.setNumber,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      durationSec: durationSec ?? this.durationSec,
      restPlannedSec: restPlannedSec ?? this.restPlannedSec,
      rpe: rpe ?? this.rpe,
      isWarmup: isWarmup ?? this.isWarmup,
      isCompleted: isCompleted ?? this.isCompleted,
      isPr: isPr ?? this.isPr,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (exerciseOrder.present) {
      map['exercise_order'] = Variable<int>(exerciseOrder.value);
    }
    if (setNumber.present) {
      map['set_number'] = Variable<int>(setNumber.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<int>(durationSec.value);
    }
    if (restPlannedSec.present) {
      map['rest_planned_sec'] = Variable<int>(restPlannedSec.value);
    }
    if (rpe.present) {
      map['rpe'] = Variable<double>(rpe.value);
    }
    if (isWarmup.present) {
      map['is_warmup'] = Variable<bool>(isWarmup.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (isPr.present) {
      map['is_pr'] = Variable<bool>(isPr.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalWorkoutSetsCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('exerciseOrder: $exerciseOrder, ')
          ..write('setNumber: $setNumber, ')
          ..write('weightKg: $weightKg, ')
          ..write('reps: $reps, ')
          ..write('durationSec: $durationSec, ')
          ..write('restPlannedSec: $restPlannedSec, ')
          ..write('rpe: $rpe, ')
          ..write('isWarmup: $isWarmup, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('isPr: $isPr, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalPersonalRecordsTable extends LocalPersonalRecords
    with TableInfo<$LocalPersonalRecordsTable, LocalPersonalRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalPersonalRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordTypeMeta = const VerificationMeta(
    'recordType',
  );
  @override
  late final GeneratedColumn<String> recordType = GeneratedColumn<String>(
    'record_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueKgMeta = const VerificationMeta(
    'valueKg',
  );
  @override
  late final GeneratedColumn<double> valueKg = GeneratedColumn<double>(
    'value_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _achievedAtMsMeta = const VerificationMeta(
    'achievedAtMs',
  );
  @override
  late final GeneratedColumn<int> achievedAtMs = GeneratedColumn<int>(
    'achieved_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    exerciseId,
    sessionId,
    recordType,
    valueKg,
    achievedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_personal_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalPersonalRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('record_type')) {
      context.handle(
        _recordTypeMeta,
        recordType.isAcceptableOrUnknown(data['record_type']!, _recordTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_recordTypeMeta);
    }
    if (data.containsKey('value_kg')) {
      context.handle(
        _valueKgMeta,
        valueKg.isAcceptableOrUnknown(data['value_kg']!, _valueKgMeta),
      );
    } else if (isInserting) {
      context.missing(_valueKgMeta);
    }
    if (data.containsKey('achieved_at_ms')) {
      context.handle(
        _achievedAtMsMeta,
        achievedAtMs.isAcceptableOrUnknown(
          data['achieved_at_ms']!,
          _achievedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_achievedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalPersonalRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalPersonalRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      recordType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_type'],
      )!,
      valueKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value_kg'],
      )!,
      achievedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}achieved_at_ms'],
      )!,
    );
  }

  @override
  $LocalPersonalRecordsTable createAlias(String alias) {
    return $LocalPersonalRecordsTable(attachedDatabase, alias);
  }
}

class LocalPersonalRecord extends DataClass
    implements Insertable<LocalPersonalRecord> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String userId;
  final String exerciseId;
  final String sessionId;
  final String recordType;
  final double valueKg;
  final int achievedAtMs;
  const LocalPersonalRecord({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    required this.userId,
    required this.exerciseId,
    required this.sessionId,
    required this.recordType,
    required this.valueKg,
    required this.achievedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    map['user_id'] = Variable<String>(userId);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['session_id'] = Variable<String>(sessionId);
    map['record_type'] = Variable<String>(recordType);
    map['value_kg'] = Variable<double>(valueKg);
    map['achieved_at_ms'] = Variable<int>(achievedAtMs);
    return map;
  }

  LocalPersonalRecordsCompanion toCompanion(bool nullToAbsent) {
    return LocalPersonalRecordsCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      userId: Value(userId),
      exerciseId: Value(exerciseId),
      sessionId: Value(sessionId),
      recordType: Value(recordType),
      valueKg: Value(valueKg),
      achievedAtMs: Value(achievedAtMs),
    );
  }

  factory LocalPersonalRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalPersonalRecord(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      userId: serializer.fromJson<String>(json['userId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      recordType: serializer.fromJson<String>(json['recordType']),
      valueKg: serializer.fromJson<double>(json['valueKg']),
      achievedAtMs: serializer.fromJson<int>(json['achievedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'userId': serializer.toJson<String>(userId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'sessionId': serializer.toJson<String>(sessionId),
      'recordType': serializer.toJson<String>(recordType),
      'valueKg': serializer.toJson<double>(valueKg),
      'achievedAtMs': serializer.toJson<int>(achievedAtMs),
    };
  }

  LocalPersonalRecord copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    String? userId,
    String? exerciseId,
    String? sessionId,
    String? recordType,
    double? valueKg,
    int? achievedAtMs,
  }) => LocalPersonalRecord(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    userId: userId ?? this.userId,
    exerciseId: exerciseId ?? this.exerciseId,
    sessionId: sessionId ?? this.sessionId,
    recordType: recordType ?? this.recordType,
    valueKg: valueKg ?? this.valueKg,
    achievedAtMs: achievedAtMs ?? this.achievedAtMs,
  );
  LocalPersonalRecord copyWithCompanion(LocalPersonalRecordsCompanion data) {
    return LocalPersonalRecord(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      userId: data.userId.present ? data.userId.value : this.userId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      recordType: data.recordType.present
          ? data.recordType.value
          : this.recordType,
      valueKg: data.valueKg.present ? data.valueKg.value : this.valueKg,
      achievedAtMs: data.achievedAtMs.present
          ? data.achievedAtMs.value
          : this.achievedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalPersonalRecord(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('sessionId: $sessionId, ')
          ..write('recordType: $recordType, ')
          ..write('valueKg: $valueKg, ')
          ..write('achievedAtMs: $achievedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    exerciseId,
    sessionId,
    recordType,
    valueKg,
    achievedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalPersonalRecord &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.userId == this.userId &&
          other.exerciseId == this.exerciseId &&
          other.sessionId == this.sessionId &&
          other.recordType == this.recordType &&
          other.valueKg == this.valueKg &&
          other.achievedAtMs == this.achievedAtMs);
}

class LocalPersonalRecordsCompanion
    extends UpdateCompanion<LocalPersonalRecord> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String> userId;
  final Value<String> exerciseId;
  final Value<String> sessionId;
  final Value<String> recordType;
  final Value<double> valueKg;
  final Value<int> achievedAtMs;
  final Value<int> rowid;
  const LocalPersonalRecordsCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.userId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.recordType = const Value.absent(),
    this.valueKg = const Value.absent(),
    this.achievedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalPersonalRecordsCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    required String userId,
    required String exerciseId,
    required String sessionId,
    required String recordType,
    required double valueKg,
    required int achievedAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       userId = Value(userId),
       exerciseId = Value(exerciseId),
       sessionId = Value(sessionId),
       recordType = Value(recordType),
       valueKg = Value(valueKg),
       achievedAtMs = Value(achievedAtMs);
  static Insertable<LocalPersonalRecord> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? userId,
    Expression<String>? exerciseId,
    Expression<String>? sessionId,
    Expression<String>? recordType,
    Expression<double>? valueKg,
    Expression<int>? achievedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (userId != null) 'user_id': userId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (sessionId != null) 'session_id': sessionId,
      if (recordType != null) 'record_type': recordType,
      if (valueKg != null) 'value_kg': valueKg,
      if (achievedAtMs != null) 'achieved_at_ms': achievedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalPersonalRecordsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String>? userId,
    Value<String>? exerciseId,
    Value<String>? sessionId,
    Value<String>? recordType,
    Value<double>? valueKg,
    Value<int>? achievedAtMs,
    Value<int>? rowid,
  }) {
    return LocalPersonalRecordsCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      userId: userId ?? this.userId,
      exerciseId: exerciseId ?? this.exerciseId,
      sessionId: sessionId ?? this.sessionId,
      recordType: recordType ?? this.recordType,
      valueKg: valueKg ?? this.valueKg,
      achievedAtMs: achievedAtMs ?? this.achievedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (recordType.present) {
      map['record_type'] = Variable<String>(recordType.value);
    }
    if (valueKg.present) {
      map['value_kg'] = Variable<double>(valueKg.value);
    }
    if (achievedAtMs.present) {
      map['achieved_at_ms'] = Variable<int>(achievedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalPersonalRecordsCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('sessionId: $sessionId, ')
          ..write('recordType: $recordType, ')
          ..write('valueKg: $valueKg, ')
          ..write('achievedAtMs: $achievedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalDailyActivityMetricsTable extends LocalDailyActivityMetrics
    with TableInfo<$LocalDailyActivityMetricsTable, LocalDailyActivityMetric> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalDailyActivityMetricsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityDateIsoMeta = const VerificationMeta(
    'activityDateIso',
  );
  @override
  late final GeneratedColumn<String> activityDateIso = GeneratedColumn<String>(
    'activity_date_iso',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepsCountMeta = const VerificationMeta(
    'stepsCount',
  );
  @override
  late final GeneratedColumn<int> stepsCount = GeneratedColumn<int>(
    'steps_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _distanceMMeta = const VerificationMeta(
    'distanceM',
  );
  @override
  late final GeneratedColumn<int> distanceM = GeneratedColumn<int>(
    'distance_m',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _stepsKcalMeta = const VerificationMeta(
    'stepsKcal',
  );
  @override
  late final GeneratedColumn<int> stepsKcal = GeneratedColumn<int>(
    'steps_kcal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _activeMinutesMeta = const VerificationMeta(
    'activeMinutes',
  );
  @override
  late final GeneratedColumn<int> activeMinutes = GeneratedColumn<int>(
    'active_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _externalSourceMeta = const VerificationMeta(
    'externalSource',
  );
  @override
  late final GeneratedColumn<String> externalSource = GeneratedColumn<String>(
    'external_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('manual'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    activityDateIso,
    stepsCount,
    distanceM,
    stepsKcal,
    activeMinutes,
    externalSource,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_daily_activity_metrics';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalDailyActivityMetric> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('activity_date_iso')) {
      context.handle(
        _activityDateIsoMeta,
        activityDateIso.isAcceptableOrUnknown(
          data['activity_date_iso']!,
          _activityDateIsoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activityDateIsoMeta);
    }
    if (data.containsKey('steps_count')) {
      context.handle(
        _stepsCountMeta,
        stepsCount.isAcceptableOrUnknown(data['steps_count']!, _stepsCountMeta),
      );
    }
    if (data.containsKey('distance_m')) {
      context.handle(
        _distanceMMeta,
        distanceM.isAcceptableOrUnknown(data['distance_m']!, _distanceMMeta),
      );
    }
    if (data.containsKey('steps_kcal')) {
      context.handle(
        _stepsKcalMeta,
        stepsKcal.isAcceptableOrUnknown(data['steps_kcal']!, _stepsKcalMeta),
      );
    }
    if (data.containsKey('active_minutes')) {
      context.handle(
        _activeMinutesMeta,
        activeMinutes.isAcceptableOrUnknown(
          data['active_minutes']!,
          _activeMinutesMeta,
        ),
      );
    }
    if (data.containsKey('external_source')) {
      context.handle(
        _externalSourceMeta,
        externalSource.isAcceptableOrUnknown(
          data['external_source']!,
          _externalSourceMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalDailyActivityMetric map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalDailyActivityMetric(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      activityDateIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_date_iso'],
      )!,
      stepsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steps_count'],
      )!,
      distanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}distance_m'],
      )!,
      stepsKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steps_kcal'],
      )!,
      activeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_minutes'],
      )!,
      externalSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_source'],
      )!,
    );
  }

  @override
  $LocalDailyActivityMetricsTable createAlias(String alias) {
    return $LocalDailyActivityMetricsTable(attachedDatabase, alias);
  }
}

class LocalDailyActivityMetric extends DataClass
    implements Insertable<LocalDailyActivityMetric> {
  final String id;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;
  final int version;
  final String userId;
  final String activityDateIso;
  final int stepsCount;
  final int distanceM;
  final int stepsKcal;
  final int activeMinutes;
  final String externalSource;
  const LocalDailyActivityMetric({
    required this.id,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.version,
    required this.userId,
    required this.activityDateIso,
    required this.stepsCount,
    required this.distanceM,
    required this.stepsKcal,
    required this.activeMinutes,
    required this.externalSource,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['version'] = Variable<int>(version);
    map['user_id'] = Variable<String>(userId);
    map['activity_date_iso'] = Variable<String>(activityDateIso);
    map['steps_count'] = Variable<int>(stepsCount);
    map['distance_m'] = Variable<int>(distanceM);
    map['steps_kcal'] = Variable<int>(stepsKcal);
    map['active_minutes'] = Variable<int>(activeMinutes);
    map['external_source'] = Variable<String>(externalSource);
    return map;
  }

  LocalDailyActivityMetricsCompanion toCompanion(bool nullToAbsent) {
    return LocalDailyActivityMetricsCompanion(
      id: Value(id),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      version: Value(version),
      userId: Value(userId),
      activityDateIso: Value(activityDateIso),
      stepsCount: Value(stepsCount),
      distanceM: Value(distanceM),
      stepsKcal: Value(stepsKcal),
      activeMinutes: Value(activeMinutes),
      externalSource: Value(externalSource),
    );
  }

  factory LocalDailyActivityMetric.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalDailyActivityMetric(
      id: serializer.fromJson<String>(json['id']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      version: serializer.fromJson<int>(json['version']),
      userId: serializer.fromJson<String>(json['userId']),
      activityDateIso: serializer.fromJson<String>(json['activityDateIso']),
      stepsCount: serializer.fromJson<int>(json['stepsCount']),
      distanceM: serializer.fromJson<int>(json['distanceM']),
      stepsKcal: serializer.fromJson<int>(json['stepsKcal']),
      activeMinutes: serializer.fromJson<int>(json['activeMinutes']),
      externalSource: serializer.fromJson<String>(json['externalSource']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'version': serializer.toJson<int>(version),
      'userId': serializer.toJson<String>(userId),
      'activityDateIso': serializer.toJson<String>(activityDateIso),
      'stepsCount': serializer.toJson<int>(stepsCount),
      'distanceM': serializer.toJson<int>(distanceM),
      'stepsKcal': serializer.toJson<int>(stepsKcal),
      'activeMinutes': serializer.toJson<int>(activeMinutes),
      'externalSource': serializer.toJson<String>(externalSource),
    };
  }

  LocalDailyActivityMetric copyWith({
    String? id,
    int? createdAtMs,
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    int? version,
    String? userId,
    String? activityDateIso,
    int? stepsCount,
    int? distanceM,
    int? stepsKcal,
    int? activeMinutes,
    String? externalSource,
  }) => LocalDailyActivityMetric(
    id: id ?? this.id,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    version: version ?? this.version,
    userId: userId ?? this.userId,
    activityDateIso: activityDateIso ?? this.activityDateIso,
    stepsCount: stepsCount ?? this.stepsCount,
    distanceM: distanceM ?? this.distanceM,
    stepsKcal: stepsKcal ?? this.stepsKcal,
    activeMinutes: activeMinutes ?? this.activeMinutes,
    externalSource: externalSource ?? this.externalSource,
  );
  LocalDailyActivityMetric copyWithCompanion(
    LocalDailyActivityMetricsCompanion data,
  ) {
    return LocalDailyActivityMetric(
      id: data.id.present ? data.id.value : this.id,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      version: data.version.present ? data.version.value : this.version,
      userId: data.userId.present ? data.userId.value : this.userId,
      activityDateIso: data.activityDateIso.present
          ? data.activityDateIso.value
          : this.activityDateIso,
      stepsCount: data.stepsCount.present
          ? data.stepsCount.value
          : this.stepsCount,
      distanceM: data.distanceM.present ? data.distanceM.value : this.distanceM,
      stepsKcal: data.stepsKcal.present ? data.stepsKcal.value : this.stepsKcal,
      activeMinutes: data.activeMinutes.present
          ? data.activeMinutes.value
          : this.activeMinutes,
      externalSource: data.externalSource.present
          ? data.externalSource.value
          : this.externalSource,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalDailyActivityMetric(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('activityDateIso: $activityDateIso, ')
          ..write('stepsCount: $stepsCount, ')
          ..write('distanceM: $distanceM, ')
          ..write('stepsKcal: $stepsKcal, ')
          ..write('activeMinutes: $activeMinutes, ')
          ..write('externalSource: $externalSource')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtMs,
    updatedAtMs,
    deletedAtMs,
    version,
    userId,
    activityDateIso,
    stepsCount,
    distanceM,
    stepsKcal,
    activeMinutes,
    externalSource,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalDailyActivityMetric &&
          other.id == this.id &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.version == this.version &&
          other.userId == this.userId &&
          other.activityDateIso == this.activityDateIso &&
          other.stepsCount == this.stepsCount &&
          other.distanceM == this.distanceM &&
          other.stepsKcal == this.stepsKcal &&
          other.activeMinutes == this.activeMinutes &&
          other.externalSource == this.externalSource);
}

class LocalDailyActivityMetricsCompanion
    extends UpdateCompanion<LocalDailyActivityMetric> {
  final Value<String> id;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> version;
  final Value<String> userId;
  final Value<String> activityDateIso;
  final Value<int> stepsCount;
  final Value<int> distanceM;
  final Value<int> stepsKcal;
  final Value<int> activeMinutes;
  final Value<String> externalSource;
  final Value<int> rowid;
  const LocalDailyActivityMetricsCompanion({
    this.id = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    this.userId = const Value.absent(),
    this.activityDateIso = const Value.absent(),
    this.stepsCount = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.stepsKcal = const Value.absent(),
    this.activeMinutes = const Value.absent(),
    this.externalSource = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalDailyActivityMetricsCompanion.insert({
    required String id,
    required int createdAtMs,
    required int updatedAtMs,
    this.deletedAtMs = const Value.absent(),
    this.version = const Value.absent(),
    required String userId,
    required String activityDateIso,
    this.stepsCount = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.stepsKcal = const Value.absent(),
    this.activeMinutes = const Value.absent(),
    this.externalSource = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       userId = Value(userId),
       activityDateIso = Value(activityDateIso);
  static Insertable<LocalDailyActivityMetric> custom({
    Expression<String>? id,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? version,
    Expression<String>? userId,
    Expression<String>? activityDateIso,
    Expression<int>? stepsCount,
    Expression<int>? distanceM,
    Expression<int>? stepsKcal,
    Expression<int>? activeMinutes,
    Expression<String>? externalSource,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (version != null) 'version': version,
      if (userId != null) 'user_id': userId,
      if (activityDateIso != null) 'activity_date_iso': activityDateIso,
      if (stepsCount != null) 'steps_count': stepsCount,
      if (distanceM != null) 'distance_m': distanceM,
      if (stepsKcal != null) 'steps_kcal': stepsKcal,
      if (activeMinutes != null) 'active_minutes': activeMinutes,
      if (externalSource != null) 'external_source': externalSource,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalDailyActivityMetricsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? version,
    Value<String>? userId,
    Value<String>? activityDateIso,
    Value<int>? stepsCount,
    Value<int>? distanceM,
    Value<int>? stepsKcal,
    Value<int>? activeMinutes,
    Value<String>? externalSource,
    Value<int>? rowid,
  }) {
    return LocalDailyActivityMetricsCompanion(
      id: id ?? this.id,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      version: version ?? this.version,
      userId: userId ?? this.userId,
      activityDateIso: activityDateIso ?? this.activityDateIso,
      stepsCount: stepsCount ?? this.stepsCount,
      distanceM: distanceM ?? this.distanceM,
      stepsKcal: stepsKcal ?? this.stepsKcal,
      activeMinutes: activeMinutes ?? this.activeMinutes,
      externalSource: externalSource ?? this.externalSource,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (activityDateIso.present) {
      map['activity_date_iso'] = Variable<String>(activityDateIso.value);
    }
    if (stepsCount.present) {
      map['steps_count'] = Variable<int>(stepsCount.value);
    }
    if (distanceM.present) {
      map['distance_m'] = Variable<int>(distanceM.value);
    }
    if (stepsKcal.present) {
      map['steps_kcal'] = Variable<int>(stepsKcal.value);
    }
    if (activeMinutes.present) {
      map['active_minutes'] = Variable<int>(activeMinutes.value);
    }
    if (externalSource.present) {
      map['external_source'] = Variable<String>(externalSource.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalDailyActivityMetricsCompanion(')
          ..write('id: $id, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('version: $version, ')
          ..write('userId: $userId, ')
          ..write('activityDateIso: $activityDateIso, ')
          ..write('stepsCount: $stepsCount, ')
          ..write('distanceM: $distanceM, ')
          ..write('stepsKcal: $stepsKcal, ')
          ..write('activeMinutes: $activeMinutes, ')
          ..write('externalSource: $externalSource, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, SyncOutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opTypeMeta = const VerificationMeta('opType');
  @override
  late final GeneratedColumn<String> opType = GeneratedColumn<String>(
    'op_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dependsOnEntityIdMeta = const VerificationMeta(
    'dependsOnEntityId',
  );
  @override
  late final GeneratedColumn<String> dependsOnEntityId =
      GeneratedColumn<String>(
        'depends_on_entity_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseVersionMeta = const VerificationMeta(
    'baseVersion',
  );
  @override
  late final GeneratedColumn<int> baseVersion = GeneratedColumn<int>(
    'base_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _clientUpdatedAtMsMeta = const VerificationMeta(
    'clientUpdatedAtMs',
  );
  @override
  late final GeneratedColumn<int> clientUpdatedAtMs = GeneratedColumn<int>(
    'client_updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('PENDING'),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    operationId,
    entityType,
    entityId,
    opType,
    dependsOnEntityId,
    payloadJson,
    baseVersion,
    clientUpdatedAtMs,
    retryCount,
    status,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('op_type')) {
      context.handle(
        _opTypeMeta,
        opType.isAcceptableOrUnknown(data['op_type']!, _opTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_opTypeMeta);
    }
    if (data.containsKey('depends_on_entity_id')) {
      context.handle(
        _dependsOnEntityIdMeta,
        dependsOnEntityId.isAcceptableOrUnknown(
          data['depends_on_entity_id']!,
          _dependsOnEntityIdMeta,
        ),
      );
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('base_version')) {
      context.handle(
        _baseVersionMeta,
        baseVersion.isAcceptableOrUnknown(
          data['base_version']!,
          _baseVersionMeta,
        ),
      );
    }
    if (data.containsKey('client_updated_at_ms')) {
      context.handle(
        _clientUpdatedAtMsMeta,
        clientUpdatedAtMs.isAcceptableOrUnknown(
          data['client_updated_at_ms']!,
          _clientUpdatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedAtMsMeta);
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {operationId};
  @override
  SyncOutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxData(
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      opType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_type'],
      )!,
      dependsOnEntityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}depends_on_entity_id'],
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      baseVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_version'],
      )!,
      clientUpdatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_updated_at_ms'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxData extends DataClass implements Insertable<SyncOutboxData> {
  final String operationId;
  final String entityType;
  final String entityId;
  final String opType;
  final String? dependsOnEntityId;
  final String payloadJson;
  final int baseVersion;
  final int clientUpdatedAtMs;
  final int retryCount;
  final String status;
  final String? lastError;
  const SyncOutboxData({
    required this.operationId,
    required this.entityType,
    required this.entityId,
    required this.opType,
    this.dependsOnEntityId,
    required this.payloadJson,
    required this.baseVersion,
    required this.clientUpdatedAtMs,
    required this.retryCount,
    required this.status,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['operation_id'] = Variable<String>(operationId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['op_type'] = Variable<String>(opType);
    if (!nullToAbsent || dependsOnEntityId != null) {
      map['depends_on_entity_id'] = Variable<String>(dependsOnEntityId);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    map['base_version'] = Variable<int>(baseVersion);
    map['client_updated_at_ms'] = Variable<int>(clientUpdatedAtMs);
    map['retry_count'] = Variable<int>(retryCount);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      operationId: Value(operationId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      opType: Value(opType),
      dependsOnEntityId: dependsOnEntityId == null && nullToAbsent
          ? const Value.absent()
          : Value(dependsOnEntityId),
      payloadJson: Value(payloadJson),
      baseVersion: Value(baseVersion),
      clientUpdatedAtMs: Value(clientUpdatedAtMs),
      retryCount: Value(retryCount),
      status: Value(status),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory SyncOutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxData(
      operationId: serializer.fromJson<String>(json['operationId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      opType: serializer.fromJson<String>(json['opType']),
      dependsOnEntityId: serializer.fromJson<String?>(
        json['dependsOnEntityId'],
      ),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      baseVersion: serializer.fromJson<int>(json['baseVersion']),
      clientUpdatedAtMs: serializer.fromJson<int>(json['clientUpdatedAtMs']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      status: serializer.fromJson<String>(json['status']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'operationId': serializer.toJson<String>(operationId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'opType': serializer.toJson<String>(opType),
      'dependsOnEntityId': serializer.toJson<String?>(dependsOnEntityId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'baseVersion': serializer.toJson<int>(baseVersion),
      'clientUpdatedAtMs': serializer.toJson<int>(clientUpdatedAtMs),
      'retryCount': serializer.toJson<int>(retryCount),
      'status': serializer.toJson<String>(status),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  SyncOutboxData copyWith({
    String? operationId,
    String? entityType,
    String? entityId,
    String? opType,
    Value<String?> dependsOnEntityId = const Value.absent(),
    String? payloadJson,
    int? baseVersion,
    int? clientUpdatedAtMs,
    int? retryCount,
    String? status,
    Value<String?> lastError = const Value.absent(),
  }) => SyncOutboxData(
    operationId: operationId ?? this.operationId,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    opType: opType ?? this.opType,
    dependsOnEntityId: dependsOnEntityId.present
        ? dependsOnEntityId.value
        : this.dependsOnEntityId,
    payloadJson: payloadJson ?? this.payloadJson,
    baseVersion: baseVersion ?? this.baseVersion,
    clientUpdatedAtMs: clientUpdatedAtMs ?? this.clientUpdatedAtMs,
    retryCount: retryCount ?? this.retryCount,
    status: status ?? this.status,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  SyncOutboxData copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxData(
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      opType: data.opType.present ? data.opType.value : this.opType,
      dependsOnEntityId: data.dependsOnEntityId.present
          ? data.dependsOnEntityId.value
          : this.dependsOnEntityId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      baseVersion: data.baseVersion.present
          ? data.baseVersion.value
          : this.baseVersion,
      clientUpdatedAtMs: data.clientUpdatedAtMs.present
          ? data.clientUpdatedAtMs.value
          : this.clientUpdatedAtMs,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      status: data.status.present ? data.status.value : this.status,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxData(')
          ..write('operationId: $operationId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('opType: $opType, ')
          ..write('dependsOnEntityId: $dependsOnEntityId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('clientUpdatedAtMs: $clientUpdatedAtMs, ')
          ..write('retryCount: $retryCount, ')
          ..write('status: $status, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    operationId,
    entityType,
    entityId,
    opType,
    dependsOnEntityId,
    payloadJson,
    baseVersion,
    clientUpdatedAtMs,
    retryCount,
    status,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxData &&
          other.operationId == this.operationId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.opType == this.opType &&
          other.dependsOnEntityId == this.dependsOnEntityId &&
          other.payloadJson == this.payloadJson &&
          other.baseVersion == this.baseVersion &&
          other.clientUpdatedAtMs == this.clientUpdatedAtMs &&
          other.retryCount == this.retryCount &&
          other.status == this.status &&
          other.lastError == this.lastError);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxData> {
  final Value<String> operationId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> opType;
  final Value<String?> dependsOnEntityId;
  final Value<String> payloadJson;
  final Value<int> baseVersion;
  final Value<int> clientUpdatedAtMs;
  final Value<int> retryCount;
  final Value<String> status;
  final Value<String?> lastError;
  final Value<int> rowid;
  const SyncOutboxCompanion({
    this.operationId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.opType = const Value.absent(),
    this.dependsOnEntityId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.clientUpdatedAtMs = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.status = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    required String operationId,
    required String entityType,
    required String entityId,
    required String opType,
    this.dependsOnEntityId = const Value.absent(),
    required String payloadJson,
    this.baseVersion = const Value.absent(),
    required int clientUpdatedAtMs,
    this.retryCount = const Value.absent(),
    this.status = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : operationId = Value(operationId),
       entityType = Value(entityType),
       entityId = Value(entityId),
       opType = Value(opType),
       payloadJson = Value(payloadJson),
       clientUpdatedAtMs = Value(clientUpdatedAtMs);
  static Insertable<SyncOutboxData> custom({
    Expression<String>? operationId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? opType,
    Expression<String>? dependsOnEntityId,
    Expression<String>? payloadJson,
    Expression<int>? baseVersion,
    Expression<int>? clientUpdatedAtMs,
    Expression<int>? retryCount,
    Expression<String>? status,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (operationId != null) 'operation_id': operationId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (opType != null) 'op_type': opType,
      if (dependsOnEntityId != null) 'depends_on_entity_id': dependsOnEntityId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (baseVersion != null) 'base_version': baseVersion,
      if (clientUpdatedAtMs != null) 'client_updated_at_ms': clientUpdatedAtMs,
      if (retryCount != null) 'retry_count': retryCount,
      if (status != null) 'status': status,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncOutboxCompanion copyWith({
    Value<String>? operationId,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? opType,
    Value<String?>? dependsOnEntityId,
    Value<String>? payloadJson,
    Value<int>? baseVersion,
    Value<int>? clientUpdatedAtMs,
    Value<int>? retryCount,
    Value<String>? status,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return SyncOutboxCompanion(
      operationId: operationId ?? this.operationId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      opType: opType ?? this.opType,
      dependsOnEntityId: dependsOnEntityId ?? this.dependsOnEntityId,
      payloadJson: payloadJson ?? this.payloadJson,
      baseVersion: baseVersion ?? this.baseVersion,
      clientUpdatedAtMs: clientUpdatedAtMs ?? this.clientUpdatedAtMs,
      retryCount: retryCount ?? this.retryCount,
      status: status ?? this.status,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (opType.present) {
      map['op_type'] = Variable<String>(opType.value);
    }
    if (dependsOnEntityId.present) {
      map['depends_on_entity_id'] = Variable<String>(dependsOnEntityId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (baseVersion.present) {
      map['base_version'] = Variable<int>(baseVersion.value);
    }
    if (clientUpdatedAtMs.present) {
      map['client_updated_at_ms'] = Variable<int>(clientUpdatedAtMs.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('operationId: $operationId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('opType: $opType, ')
          ..write('dependsOnEntityId: $dependsOnEntityId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('clientUpdatedAtMs: $clientUpdatedAtMs, ')
          ..write('retryCount: $retryCount, ')
          ..write('status: $status, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncMetadataTable extends SyncMetadata
    with TableInfo<$SyncMetadataTable, SyncMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetadataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _streamKeyMeta = const VerificationMeta(
    'streamKey',
  );
  @override
  late final GeneratedColumn<String> streamKey = GeneratedColumn<String>(
    'stream_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cursorTsMeta = const VerificationMeta(
    'cursorTs',
  );
  @override
  late final GeneratedColumn<String> cursorTs = GeneratedColumn<String>(
    'cursor_ts',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cursorIdMeta = const VerificationMeta(
    'cursorId',
  );
  @override
  late final GeneratedColumn<String> cursorId = GeneratedColumn<String>(
    'cursor_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exercisesCatalogEtagMeta =
      const VerificationMeta('exercisesCatalogEtag');
  @override
  late final GeneratedColumn<String> exercisesCatalogEtag =
      GeneratedColumn<String>(
        'exercises_catalog_etag',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _foodsCatalogEtagMeta = const VerificationMeta(
    'foodsCatalogEtag',
  );
  @override
  late final GeneratedColumn<String> foodsCatalogEtag = GeneratedColumn<String>(
    'foods_catalog_etag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPulledAtMsMeta = const VerificationMeta(
    'lastPulledAtMs',
  );
  @override
  late final GeneratedColumn<int> lastPulledAtMs = GeneratedColumn<int>(
    'last_pulled_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPushedAtMsMeta = const VerificationMeta(
    'lastPushedAtMs',
  );
  @override
  late final GeneratedColumn<int> lastPushedAtMs = GeneratedColumn<int>(
    'last_pushed_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    streamKey,
    cursorTs,
    cursorId,
    exercisesCatalogEtag,
    foodsCatalogEtag,
    lastPulledAtMs,
    lastPushedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncMetadataData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('stream_key')) {
      context.handle(
        _streamKeyMeta,
        streamKey.isAcceptableOrUnknown(data['stream_key']!, _streamKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_streamKeyMeta);
    }
    if (data.containsKey('cursor_ts')) {
      context.handle(
        _cursorTsMeta,
        cursorTs.isAcceptableOrUnknown(data['cursor_ts']!, _cursorTsMeta),
      );
    }
    if (data.containsKey('cursor_id')) {
      context.handle(
        _cursorIdMeta,
        cursorId.isAcceptableOrUnknown(data['cursor_id']!, _cursorIdMeta),
      );
    }
    if (data.containsKey('exercises_catalog_etag')) {
      context.handle(
        _exercisesCatalogEtagMeta,
        exercisesCatalogEtag.isAcceptableOrUnknown(
          data['exercises_catalog_etag']!,
          _exercisesCatalogEtagMeta,
        ),
      );
    }
    if (data.containsKey('foods_catalog_etag')) {
      context.handle(
        _foodsCatalogEtagMeta,
        foodsCatalogEtag.isAcceptableOrUnknown(
          data['foods_catalog_etag']!,
          _foodsCatalogEtagMeta,
        ),
      );
    }
    if (data.containsKey('last_pulled_at_ms')) {
      context.handle(
        _lastPulledAtMsMeta,
        lastPulledAtMs.isAcceptableOrUnknown(
          data['last_pulled_at_ms']!,
          _lastPulledAtMsMeta,
        ),
      );
    }
    if (data.containsKey('last_pushed_at_ms')) {
      context.handle(
        _lastPushedAtMsMeta,
        lastPushedAtMs.isAcceptableOrUnknown(
          data['last_pushed_at_ms']!,
          _lastPushedAtMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {streamKey};
  @override
  SyncMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetadataData(
      streamKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stream_key'],
      )!,
      cursorTs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cursor_ts'],
      ),
      cursorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cursor_id'],
      ),
      exercisesCatalogEtag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercises_catalog_etag'],
      ),
      foodsCatalogEtag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}foods_catalog_etag'],
      ),
      lastPulledAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_pulled_at_ms'],
      ),
      lastPushedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_pushed_at_ms'],
      ),
    );
  }

  @override
  $SyncMetadataTable createAlias(String alias) {
    return $SyncMetadataTable(attachedDatabase, alias);
  }
}

class SyncMetadataData extends DataClass
    implements Insertable<SyncMetadataData> {
  final String streamKey;
  final String? cursorTs;
  final String? cursorId;
  final String? exercisesCatalogEtag;
  final String? foodsCatalogEtag;
  final int? lastPulledAtMs;
  final int? lastPushedAtMs;
  const SyncMetadataData({
    required this.streamKey,
    this.cursorTs,
    this.cursorId,
    this.exercisesCatalogEtag,
    this.foodsCatalogEtag,
    this.lastPulledAtMs,
    this.lastPushedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['stream_key'] = Variable<String>(streamKey);
    if (!nullToAbsent || cursorTs != null) {
      map['cursor_ts'] = Variable<String>(cursorTs);
    }
    if (!nullToAbsent || cursorId != null) {
      map['cursor_id'] = Variable<String>(cursorId);
    }
    if (!nullToAbsent || exercisesCatalogEtag != null) {
      map['exercises_catalog_etag'] = Variable<String>(exercisesCatalogEtag);
    }
    if (!nullToAbsent || foodsCatalogEtag != null) {
      map['foods_catalog_etag'] = Variable<String>(foodsCatalogEtag);
    }
    if (!nullToAbsent || lastPulledAtMs != null) {
      map['last_pulled_at_ms'] = Variable<int>(lastPulledAtMs);
    }
    if (!nullToAbsent || lastPushedAtMs != null) {
      map['last_pushed_at_ms'] = Variable<int>(lastPushedAtMs);
    }
    return map;
  }

  SyncMetadataCompanion toCompanion(bool nullToAbsent) {
    return SyncMetadataCompanion(
      streamKey: Value(streamKey),
      cursorTs: cursorTs == null && nullToAbsent
          ? const Value.absent()
          : Value(cursorTs),
      cursorId: cursorId == null && nullToAbsent
          ? const Value.absent()
          : Value(cursorId),
      exercisesCatalogEtag: exercisesCatalogEtag == null && nullToAbsent
          ? const Value.absent()
          : Value(exercisesCatalogEtag),
      foodsCatalogEtag: foodsCatalogEtag == null && nullToAbsent
          ? const Value.absent()
          : Value(foodsCatalogEtag),
      lastPulledAtMs: lastPulledAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPulledAtMs),
      lastPushedAtMs: lastPushedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPushedAtMs),
    );
  }

  factory SyncMetadataData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetadataData(
      streamKey: serializer.fromJson<String>(json['streamKey']),
      cursorTs: serializer.fromJson<String?>(json['cursorTs']),
      cursorId: serializer.fromJson<String?>(json['cursorId']),
      exercisesCatalogEtag: serializer.fromJson<String?>(
        json['exercisesCatalogEtag'],
      ),
      foodsCatalogEtag: serializer.fromJson<String?>(json['foodsCatalogEtag']),
      lastPulledAtMs: serializer.fromJson<int?>(json['lastPulledAtMs']),
      lastPushedAtMs: serializer.fromJson<int?>(json['lastPushedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'streamKey': serializer.toJson<String>(streamKey),
      'cursorTs': serializer.toJson<String?>(cursorTs),
      'cursorId': serializer.toJson<String?>(cursorId),
      'exercisesCatalogEtag': serializer.toJson<String?>(exercisesCatalogEtag),
      'foodsCatalogEtag': serializer.toJson<String?>(foodsCatalogEtag),
      'lastPulledAtMs': serializer.toJson<int?>(lastPulledAtMs),
      'lastPushedAtMs': serializer.toJson<int?>(lastPushedAtMs),
    };
  }

  SyncMetadataData copyWith({
    String? streamKey,
    Value<String?> cursorTs = const Value.absent(),
    Value<String?> cursorId = const Value.absent(),
    Value<String?> exercisesCatalogEtag = const Value.absent(),
    Value<String?> foodsCatalogEtag = const Value.absent(),
    Value<int?> lastPulledAtMs = const Value.absent(),
    Value<int?> lastPushedAtMs = const Value.absent(),
  }) => SyncMetadataData(
    streamKey: streamKey ?? this.streamKey,
    cursorTs: cursorTs.present ? cursorTs.value : this.cursorTs,
    cursorId: cursorId.present ? cursorId.value : this.cursorId,
    exercisesCatalogEtag: exercisesCatalogEtag.present
        ? exercisesCatalogEtag.value
        : this.exercisesCatalogEtag,
    foodsCatalogEtag: foodsCatalogEtag.present
        ? foodsCatalogEtag.value
        : this.foodsCatalogEtag,
    lastPulledAtMs: lastPulledAtMs.present
        ? lastPulledAtMs.value
        : this.lastPulledAtMs,
    lastPushedAtMs: lastPushedAtMs.present
        ? lastPushedAtMs.value
        : this.lastPushedAtMs,
  );
  SyncMetadataData copyWithCompanion(SyncMetadataCompanion data) {
    return SyncMetadataData(
      streamKey: data.streamKey.present ? data.streamKey.value : this.streamKey,
      cursorTs: data.cursorTs.present ? data.cursorTs.value : this.cursorTs,
      cursorId: data.cursorId.present ? data.cursorId.value : this.cursorId,
      exercisesCatalogEtag: data.exercisesCatalogEtag.present
          ? data.exercisesCatalogEtag.value
          : this.exercisesCatalogEtag,
      foodsCatalogEtag: data.foodsCatalogEtag.present
          ? data.foodsCatalogEtag.value
          : this.foodsCatalogEtag,
      lastPulledAtMs: data.lastPulledAtMs.present
          ? data.lastPulledAtMs.value
          : this.lastPulledAtMs,
      lastPushedAtMs: data.lastPushedAtMs.present
          ? data.lastPushedAtMs.value
          : this.lastPushedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataData(')
          ..write('streamKey: $streamKey, ')
          ..write('cursorTs: $cursorTs, ')
          ..write('cursorId: $cursorId, ')
          ..write('exercisesCatalogEtag: $exercisesCatalogEtag, ')
          ..write('foodsCatalogEtag: $foodsCatalogEtag, ')
          ..write('lastPulledAtMs: $lastPulledAtMs, ')
          ..write('lastPushedAtMs: $lastPushedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    streamKey,
    cursorTs,
    cursorId,
    exercisesCatalogEtag,
    foodsCatalogEtag,
    lastPulledAtMs,
    lastPushedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetadataData &&
          other.streamKey == this.streamKey &&
          other.cursorTs == this.cursorTs &&
          other.cursorId == this.cursorId &&
          other.exercisesCatalogEtag == this.exercisesCatalogEtag &&
          other.foodsCatalogEtag == this.foodsCatalogEtag &&
          other.lastPulledAtMs == this.lastPulledAtMs &&
          other.lastPushedAtMs == this.lastPushedAtMs);
}

class SyncMetadataCompanion extends UpdateCompanion<SyncMetadataData> {
  final Value<String> streamKey;
  final Value<String?> cursorTs;
  final Value<String?> cursorId;
  final Value<String?> exercisesCatalogEtag;
  final Value<String?> foodsCatalogEtag;
  final Value<int?> lastPulledAtMs;
  final Value<int?> lastPushedAtMs;
  final Value<int> rowid;
  const SyncMetadataCompanion({
    this.streamKey = const Value.absent(),
    this.cursorTs = const Value.absent(),
    this.cursorId = const Value.absent(),
    this.exercisesCatalogEtag = const Value.absent(),
    this.foodsCatalogEtag = const Value.absent(),
    this.lastPulledAtMs = const Value.absent(),
    this.lastPushedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetadataCompanion.insert({
    required String streamKey,
    this.cursorTs = const Value.absent(),
    this.cursorId = const Value.absent(),
    this.exercisesCatalogEtag = const Value.absent(),
    this.foodsCatalogEtag = const Value.absent(),
    this.lastPulledAtMs = const Value.absent(),
    this.lastPushedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : streamKey = Value(streamKey);
  static Insertable<SyncMetadataData> custom({
    Expression<String>? streamKey,
    Expression<String>? cursorTs,
    Expression<String>? cursorId,
    Expression<String>? exercisesCatalogEtag,
    Expression<String>? foodsCatalogEtag,
    Expression<int>? lastPulledAtMs,
    Expression<int>? lastPushedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (streamKey != null) 'stream_key': streamKey,
      if (cursorTs != null) 'cursor_ts': cursorTs,
      if (cursorId != null) 'cursor_id': cursorId,
      if (exercisesCatalogEtag != null)
        'exercises_catalog_etag': exercisesCatalogEtag,
      if (foodsCatalogEtag != null) 'foods_catalog_etag': foodsCatalogEtag,
      if (lastPulledAtMs != null) 'last_pulled_at_ms': lastPulledAtMs,
      if (lastPushedAtMs != null) 'last_pushed_at_ms': lastPushedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMetadataCompanion copyWith({
    Value<String>? streamKey,
    Value<String?>? cursorTs,
    Value<String?>? cursorId,
    Value<String?>? exercisesCatalogEtag,
    Value<String?>? foodsCatalogEtag,
    Value<int?>? lastPulledAtMs,
    Value<int?>? lastPushedAtMs,
    Value<int>? rowid,
  }) {
    return SyncMetadataCompanion(
      streamKey: streamKey ?? this.streamKey,
      cursorTs: cursorTs ?? this.cursorTs,
      cursorId: cursorId ?? this.cursorId,
      exercisesCatalogEtag: exercisesCatalogEtag ?? this.exercisesCatalogEtag,
      foodsCatalogEtag: foodsCatalogEtag ?? this.foodsCatalogEtag,
      lastPulledAtMs: lastPulledAtMs ?? this.lastPulledAtMs,
      lastPushedAtMs: lastPushedAtMs ?? this.lastPushedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (streamKey.present) {
      map['stream_key'] = Variable<String>(streamKey.value);
    }
    if (cursorTs.present) {
      map['cursor_ts'] = Variable<String>(cursorTs.value);
    }
    if (cursorId.present) {
      map['cursor_id'] = Variable<String>(cursorId.value);
    }
    if (exercisesCatalogEtag.present) {
      map['exercises_catalog_etag'] = Variable<String>(
        exercisesCatalogEtag.value,
      );
    }
    if (foodsCatalogEtag.present) {
      map['foods_catalog_etag'] = Variable<String>(foodsCatalogEtag.value);
    }
    if (lastPulledAtMs.present) {
      map['last_pulled_at_ms'] = Variable<int>(lastPulledAtMs.value);
    }
    if (lastPushedAtMs.present) {
      map['last_pushed_at_ms'] = Variable<int>(lastPushedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataCompanion(')
          ..write('streamKey: $streamKey, ')
          ..write('cursorTs: $cursorTs, ')
          ..write('cursorId: $cursorId, ')
          ..write('exercisesCatalogEtag: $exercisesCatalogEtag, ')
          ..write('foodsCatalogEtag: $foodsCatalogEtag, ')
          ..write('lastPulledAtMs: $lastPulledAtMs, ')
          ..write('lastPushedAtMs: $lastPushedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalUsersTable localUsers = $LocalUsersTable(this);
  late final $LocalUserPreferencesTable localUserPreferences =
      $LocalUserPreferencesTable(this);
  late final $LocalUserMealSlotsTable localUserMealSlots =
      $LocalUserMealSlotsTable(this);
  late final $LocalNutritionGoalsTable localNutritionGoals =
      $LocalNutritionGoalsTable(this);
  late final $LocalWeightEntriesTable localWeightEntries =
      $LocalWeightEntriesTable(this);
  late final $LocalFoodsTable localFoods = $LocalFoodsTable(this);
  late final $LocalRecipesTable localRecipes = $LocalRecipesTable(this);
  late final $LocalRecipeIngredientsTable localRecipeIngredients =
      $LocalRecipeIngredientsTable(this);
  late final $LocalDiaryEntriesTable localDiaryEntries =
      $LocalDiaryEntriesTable(this);
  late final $LocalWaterLogsTable localWaterLogs = $LocalWaterLogsTable(this);
  late final $LocalExercisesTable localExercises = $LocalExercisesTable(this);
  late final $LocalTrainingPlansTable localTrainingPlans =
      $LocalTrainingPlansTable(this);
  late final $LocalTrainingPlanDaysTable localTrainingPlanDays =
      $LocalTrainingPlanDaysTable(this);
  late final $LocalWorkoutTemplatesTable localWorkoutTemplates =
      $LocalWorkoutTemplatesTable(this);
  late final $LocalWorkoutTemplateExercisesTable localWorkoutTemplateExercises =
      $LocalWorkoutTemplateExercisesTable(this);
  late final $LocalWorkoutSessionsTable localWorkoutSessions =
      $LocalWorkoutSessionsTable(this);
  late final $LocalWorkoutSetsTable localWorkoutSets = $LocalWorkoutSetsTable(
    this,
  );
  late final $LocalPersonalRecordsTable localPersonalRecords =
      $LocalPersonalRecordsTable(this);
  late final $LocalDailyActivityMetricsTable localDailyActivityMetrics =
      $LocalDailyActivityMetricsTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  late final $SyncMetadataTable syncMetadata = $SyncMetadataTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localUsers,
    localUserPreferences,
    localUserMealSlots,
    localNutritionGoals,
    localWeightEntries,
    localFoods,
    localRecipes,
    localRecipeIngredients,
    localDiaryEntries,
    localWaterLogs,
    localExercises,
    localTrainingPlans,
    localTrainingPlanDays,
    localWorkoutTemplates,
    localWorkoutTemplateExercises,
    localWorkoutSessions,
    localWorkoutSets,
    localPersonalRecords,
    localDailyActivityMetrics,
    syncOutbox,
    syncMetadata,
  ];
}

typedef $$LocalUsersTableCreateCompanionBuilder =
    LocalUsersCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      required String email,
      required String handle,
      required String displayName,
      Value<String> bio,
      Value<String> specialty,
      Value<String?> avatarPreset,
      Value<String?> avatarUrl,
      Value<String?> birthDateIso,
      Value<String?> biologicalSex,
      Value<double?> heightCm,
      Value<double?> startWeightKg,
      Value<double?> goalWeightKg,
      Value<String> planTier,
      Value<int?> maxCustomExercises,
      Value<int?> maxCustomWorkouts,
      Value<int?> entitlementValidUntilMs,
      Value<int> rowid,
    });
typedef $$LocalUsersTableUpdateCompanionBuilder =
    LocalUsersCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String> email,
      Value<String> handle,
      Value<String> displayName,
      Value<String> bio,
      Value<String> specialty,
      Value<String?> avatarPreset,
      Value<String?> avatarUrl,
      Value<String?> birthDateIso,
      Value<String?> biologicalSex,
      Value<double?> heightCm,
      Value<double?> startWeightKg,
      Value<double?> goalWeightKg,
      Value<String> planTier,
      Value<int?> maxCustomExercises,
      Value<int?> maxCustomWorkouts,
      Value<int?> entitlementValidUntilMs,
      Value<int> rowid,
    });

class $$LocalUsersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalUsersTable> {
  $$LocalUsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get handle => $composableBuilder(
    column: $table.handle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bio => $composableBuilder(
    column: $table.bio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get specialty => $composableBuilder(
    column: $table.specialty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarPreset => $composableBuilder(
    column: $table.avatarPreset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get birthDateIso => $composableBuilder(
    column: $table.birthDateIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get biologicalSex => $composableBuilder(
    column: $table.biologicalSex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startWeightKg => $composableBuilder(
    column: $table.startWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get goalWeightKg => $composableBuilder(
    column: $table.goalWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planTier => $composableBuilder(
    column: $table.planTier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxCustomExercises => $composableBuilder(
    column: $table.maxCustomExercises,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxCustomWorkouts => $composableBuilder(
    column: $table.maxCustomWorkouts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get entitlementValidUntilMs => $composableBuilder(
    column: $table.entitlementValidUntilMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalUsersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalUsersTable> {
  $$LocalUsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get handle => $composableBuilder(
    column: $table.handle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bio => $composableBuilder(
    column: $table.bio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get specialty => $composableBuilder(
    column: $table.specialty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarPreset => $composableBuilder(
    column: $table.avatarPreset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get birthDateIso => $composableBuilder(
    column: $table.birthDateIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get biologicalSex => $composableBuilder(
    column: $table.biologicalSex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startWeightKg => $composableBuilder(
    column: $table.startWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get goalWeightKg => $composableBuilder(
    column: $table.goalWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planTier => $composableBuilder(
    column: $table.planTier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxCustomExercises => $composableBuilder(
    column: $table.maxCustomExercises,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxCustomWorkouts => $composableBuilder(
    column: $table.maxCustomWorkouts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get entitlementValidUntilMs => $composableBuilder(
    column: $table.entitlementValidUntilMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalUsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalUsersTable> {
  $$LocalUsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get handle =>
      $composableBuilder(column: $table.handle, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bio =>
      $composableBuilder(column: $table.bio, builder: (column) => column);

  GeneratedColumn<String> get specialty =>
      $composableBuilder(column: $table.specialty, builder: (column) => column);

  GeneratedColumn<String> get avatarPreset => $composableBuilder(
    column: $table.avatarPreset,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);

  GeneratedColumn<String> get birthDateIso => $composableBuilder(
    column: $table.birthDateIso,
    builder: (column) => column,
  );

  GeneratedColumn<String> get biologicalSex => $composableBuilder(
    column: $table.biologicalSex,
    builder: (column) => column,
  );

  GeneratedColumn<double> get heightCm =>
      $composableBuilder(column: $table.heightCm, builder: (column) => column);

  GeneratedColumn<double> get startWeightKg => $composableBuilder(
    column: $table.startWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get goalWeightKg => $composableBuilder(
    column: $table.goalWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<String> get planTier =>
      $composableBuilder(column: $table.planTier, builder: (column) => column);

  GeneratedColumn<int> get maxCustomExercises => $composableBuilder(
    column: $table.maxCustomExercises,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxCustomWorkouts => $composableBuilder(
    column: $table.maxCustomWorkouts,
    builder: (column) => column,
  );

  GeneratedColumn<int> get entitlementValidUntilMs => $composableBuilder(
    column: $table.entitlementValidUntilMs,
    builder: (column) => column,
  );
}

class $$LocalUsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalUsersTable,
          LocalUser,
          $$LocalUsersTableFilterComposer,
          $$LocalUsersTableOrderingComposer,
          $$LocalUsersTableAnnotationComposer,
          $$LocalUsersTableCreateCompanionBuilder,
          $$LocalUsersTableUpdateCompanionBuilder,
          (
            LocalUser,
            BaseReferences<_$AppDatabase, $LocalUsersTable, LocalUser>,
          ),
          LocalUser,
          PrefetchHooks Function()
        > {
  $$LocalUsersTableTableManager(_$AppDatabase db, $LocalUsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalUsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalUsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalUsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> handle = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> bio = const Value.absent(),
                Value<String> specialty = const Value.absent(),
                Value<String?> avatarPreset = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<String?> birthDateIso = const Value.absent(),
                Value<String?> biologicalSex = const Value.absent(),
                Value<double?> heightCm = const Value.absent(),
                Value<double?> startWeightKg = const Value.absent(),
                Value<double?> goalWeightKg = const Value.absent(),
                Value<String> planTier = const Value.absent(),
                Value<int?> maxCustomExercises = const Value.absent(),
                Value<int?> maxCustomWorkouts = const Value.absent(),
                Value<int?> entitlementValidUntilMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalUsersCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                email: email,
                handle: handle,
                displayName: displayName,
                bio: bio,
                specialty: specialty,
                avatarPreset: avatarPreset,
                avatarUrl: avatarUrl,
                birthDateIso: birthDateIso,
                biologicalSex: biologicalSex,
                heightCm: heightCm,
                startWeightKg: startWeightKg,
                goalWeightKg: goalWeightKg,
                planTier: planTier,
                maxCustomExercises: maxCustomExercises,
                maxCustomWorkouts: maxCustomWorkouts,
                entitlementValidUntilMs: entitlementValidUntilMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String email,
                required String handle,
                required String displayName,
                Value<String> bio = const Value.absent(),
                Value<String> specialty = const Value.absent(),
                Value<String?> avatarPreset = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<String?> birthDateIso = const Value.absent(),
                Value<String?> biologicalSex = const Value.absent(),
                Value<double?> heightCm = const Value.absent(),
                Value<double?> startWeightKg = const Value.absent(),
                Value<double?> goalWeightKg = const Value.absent(),
                Value<String> planTier = const Value.absent(),
                Value<int?> maxCustomExercises = const Value.absent(),
                Value<int?> maxCustomWorkouts = const Value.absent(),
                Value<int?> entitlementValidUntilMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalUsersCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                email: email,
                handle: handle,
                displayName: displayName,
                bio: bio,
                specialty: specialty,
                avatarPreset: avatarPreset,
                avatarUrl: avatarUrl,
                birthDateIso: birthDateIso,
                biologicalSex: biologicalSex,
                heightCm: heightCm,
                startWeightKg: startWeightKg,
                goalWeightKg: goalWeightKg,
                planTier: planTier,
                maxCustomExercises: maxCustomExercises,
                maxCustomWorkouts: maxCustomWorkouts,
                entitlementValidUntilMs: entitlementValidUntilMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalUsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalUsersTable,
      LocalUser,
      $$LocalUsersTableFilterComposer,
      $$LocalUsersTableOrderingComposer,
      $$LocalUsersTableAnnotationComposer,
      $$LocalUsersTableCreateCompanionBuilder,
      $$LocalUsersTableUpdateCompanionBuilder,
      (LocalUser, BaseReferences<_$AppDatabase, $LocalUsersTable, LocalUser>),
      LocalUser,
      PrefetchHooks Function()
    >;
typedef $$LocalUserPreferencesTableCreateCompanionBuilder =
    LocalUserPreferencesCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      required String userId,
      Value<String> weightUnit,
      Value<String> heightUnit,
      Value<String> foodUnit,
      Value<String> energyUnit,
      Value<String> waterUnit,
      Value<String> timeFormat,
      Value<String> weekStart,
      Value<String> decimalSeparator,
      Value<int> defaultWaterStepMl,
      Value<bool> mealReminderEnabled,
      Value<String> mealReminderTime,
      Value<bool> waterReminderEnabled,
      Value<bool> healthSyncEnabled,
      Value<int> rowid,
    });
typedef $$LocalUserPreferencesTableUpdateCompanionBuilder =
    LocalUserPreferencesCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String> userId,
      Value<String> weightUnit,
      Value<String> heightUnit,
      Value<String> foodUnit,
      Value<String> energyUnit,
      Value<String> waterUnit,
      Value<String> timeFormat,
      Value<String> weekStart,
      Value<String> decimalSeparator,
      Value<int> defaultWaterStepMl,
      Value<bool> mealReminderEnabled,
      Value<String> mealReminderTime,
      Value<bool> waterReminderEnabled,
      Value<bool> healthSyncEnabled,
      Value<int> rowid,
    });

class $$LocalUserPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalUserPreferencesTable> {
  $$LocalUserPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get heightUnit => $composableBuilder(
    column: $table.heightUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get foodUnit => $composableBuilder(
    column: $table.foodUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get energyUnit => $composableBuilder(
    column: $table.energyUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get waterUnit => $composableBuilder(
    column: $table.waterUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeFormat => $composableBuilder(
    column: $table.timeFormat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get decimalSeparator => $composableBuilder(
    column: $table.decimalSeparator,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultWaterStepMl => $composableBuilder(
    column: $table.defaultWaterStepMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get mealReminderEnabled => $composableBuilder(
    column: $table.mealReminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mealReminderTime => $composableBuilder(
    column: $table.mealReminderTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get waterReminderEnabled => $composableBuilder(
    column: $table.waterReminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get healthSyncEnabled => $composableBuilder(
    column: $table.healthSyncEnabled,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalUserPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalUserPreferencesTable> {
  $$LocalUserPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get heightUnit => $composableBuilder(
    column: $table.heightUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get foodUnit => $composableBuilder(
    column: $table.foodUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get energyUnit => $composableBuilder(
    column: $table.energyUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get waterUnit => $composableBuilder(
    column: $table.waterUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeFormat => $composableBuilder(
    column: $table.timeFormat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get decimalSeparator => $composableBuilder(
    column: $table.decimalSeparator,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultWaterStepMl => $composableBuilder(
    column: $table.defaultWaterStepMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get mealReminderEnabled => $composableBuilder(
    column: $table.mealReminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mealReminderTime => $composableBuilder(
    column: $table.mealReminderTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get waterReminderEnabled => $composableBuilder(
    column: $table.waterReminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get healthSyncEnabled => $composableBuilder(
    column: $table.healthSyncEnabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalUserPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalUserPreferencesTable> {
  $$LocalUserPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get heightUnit => $composableBuilder(
    column: $table.heightUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get foodUnit =>
      $composableBuilder(column: $table.foodUnit, builder: (column) => column);

  GeneratedColumn<String> get energyUnit => $composableBuilder(
    column: $table.energyUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get waterUnit =>
      $composableBuilder(column: $table.waterUnit, builder: (column) => column);

  GeneratedColumn<String> get timeFormat => $composableBuilder(
    column: $table.timeFormat,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weekStart =>
      $composableBuilder(column: $table.weekStart, builder: (column) => column);

  GeneratedColumn<String> get decimalSeparator => $composableBuilder(
    column: $table.decimalSeparator,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultWaterStepMl => $composableBuilder(
    column: $table.defaultWaterStepMl,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get mealReminderEnabled => $composableBuilder(
    column: $table.mealReminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mealReminderTime => $composableBuilder(
    column: $table.mealReminderTime,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get waterReminderEnabled => $composableBuilder(
    column: $table.waterReminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get healthSyncEnabled => $composableBuilder(
    column: $table.healthSyncEnabled,
    builder: (column) => column,
  );
}

class $$LocalUserPreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalUserPreferencesTable,
          LocalUserPreference,
          $$LocalUserPreferencesTableFilterComposer,
          $$LocalUserPreferencesTableOrderingComposer,
          $$LocalUserPreferencesTableAnnotationComposer,
          $$LocalUserPreferencesTableCreateCompanionBuilder,
          $$LocalUserPreferencesTableUpdateCompanionBuilder,
          (
            LocalUserPreference,
            BaseReferences<
              _$AppDatabase,
              $LocalUserPreferencesTable,
              LocalUserPreference
            >,
          ),
          LocalUserPreference,
          PrefetchHooks Function()
        > {
  $$LocalUserPreferencesTableTableManager(
    _$AppDatabase db,
    $LocalUserPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalUserPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalUserPreferencesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalUserPreferencesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> weightUnit = const Value.absent(),
                Value<String> heightUnit = const Value.absent(),
                Value<String> foodUnit = const Value.absent(),
                Value<String> energyUnit = const Value.absent(),
                Value<String> waterUnit = const Value.absent(),
                Value<String> timeFormat = const Value.absent(),
                Value<String> weekStart = const Value.absent(),
                Value<String> decimalSeparator = const Value.absent(),
                Value<int> defaultWaterStepMl = const Value.absent(),
                Value<bool> mealReminderEnabled = const Value.absent(),
                Value<String> mealReminderTime = const Value.absent(),
                Value<bool> waterReminderEnabled = const Value.absent(),
                Value<bool> healthSyncEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalUserPreferencesCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                weightUnit: weightUnit,
                heightUnit: heightUnit,
                foodUnit: foodUnit,
                energyUnit: energyUnit,
                waterUnit: waterUnit,
                timeFormat: timeFormat,
                weekStart: weekStart,
                decimalSeparator: decimalSeparator,
                defaultWaterStepMl: defaultWaterStepMl,
                mealReminderEnabled: mealReminderEnabled,
                mealReminderTime: mealReminderTime,
                waterReminderEnabled: waterReminderEnabled,
                healthSyncEnabled: healthSyncEnabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String userId,
                Value<String> weightUnit = const Value.absent(),
                Value<String> heightUnit = const Value.absent(),
                Value<String> foodUnit = const Value.absent(),
                Value<String> energyUnit = const Value.absent(),
                Value<String> waterUnit = const Value.absent(),
                Value<String> timeFormat = const Value.absent(),
                Value<String> weekStart = const Value.absent(),
                Value<String> decimalSeparator = const Value.absent(),
                Value<int> defaultWaterStepMl = const Value.absent(),
                Value<bool> mealReminderEnabled = const Value.absent(),
                Value<String> mealReminderTime = const Value.absent(),
                Value<bool> waterReminderEnabled = const Value.absent(),
                Value<bool> healthSyncEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalUserPreferencesCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                weightUnit: weightUnit,
                heightUnit: heightUnit,
                foodUnit: foodUnit,
                energyUnit: energyUnit,
                waterUnit: waterUnit,
                timeFormat: timeFormat,
                weekStart: weekStart,
                decimalSeparator: decimalSeparator,
                defaultWaterStepMl: defaultWaterStepMl,
                mealReminderEnabled: mealReminderEnabled,
                mealReminderTime: mealReminderTime,
                waterReminderEnabled: waterReminderEnabled,
                healthSyncEnabled: healthSyncEnabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalUserPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalUserPreferencesTable,
      LocalUserPreference,
      $$LocalUserPreferencesTableFilterComposer,
      $$LocalUserPreferencesTableOrderingComposer,
      $$LocalUserPreferencesTableAnnotationComposer,
      $$LocalUserPreferencesTableCreateCompanionBuilder,
      $$LocalUserPreferencesTableUpdateCompanionBuilder,
      (
        LocalUserPreference,
        BaseReferences<
          _$AppDatabase,
          $LocalUserPreferencesTable,
          LocalUserPreference
        >,
      ),
      LocalUserPreference,
      PrefetchHooks Function()
    >;
typedef $$LocalUserMealSlotsTableCreateCompanionBuilder =
    LocalUserMealSlotsCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      required String userId,
      required int slotIndex,
      required String name,
      Value<int> rowid,
    });
typedef $$LocalUserMealSlotsTableUpdateCompanionBuilder =
    LocalUserMealSlotsCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String> userId,
      Value<int> slotIndex,
      Value<String> name,
      Value<int> rowid,
    });

class $$LocalUserMealSlotsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalUserMealSlotsTable> {
  $$LocalUserMealSlotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get slotIndex => $composableBuilder(
    column: $table.slotIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalUserMealSlotsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalUserMealSlotsTable> {
  $$LocalUserMealSlotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get slotIndex => $composableBuilder(
    column: $table.slotIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalUserMealSlotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalUserMealSlotsTable> {
  $$LocalUserMealSlotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get slotIndex =>
      $composableBuilder(column: $table.slotIndex, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$LocalUserMealSlotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalUserMealSlotsTable,
          LocalUserMealSlot,
          $$LocalUserMealSlotsTableFilterComposer,
          $$LocalUserMealSlotsTableOrderingComposer,
          $$LocalUserMealSlotsTableAnnotationComposer,
          $$LocalUserMealSlotsTableCreateCompanionBuilder,
          $$LocalUserMealSlotsTableUpdateCompanionBuilder,
          (
            LocalUserMealSlot,
            BaseReferences<
              _$AppDatabase,
              $LocalUserMealSlotsTable,
              LocalUserMealSlot
            >,
          ),
          LocalUserMealSlot,
          PrefetchHooks Function()
        > {
  $$LocalUserMealSlotsTableTableManager(
    _$AppDatabase db,
    $LocalUserMealSlotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalUserMealSlotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalUserMealSlotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalUserMealSlotsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<int> slotIndex = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalUserMealSlotsCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                slotIndex: slotIndex,
                name: name,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String userId,
                required int slotIndex,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => LocalUserMealSlotsCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                slotIndex: slotIndex,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalUserMealSlotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalUserMealSlotsTable,
      LocalUserMealSlot,
      $$LocalUserMealSlotsTableFilterComposer,
      $$LocalUserMealSlotsTableOrderingComposer,
      $$LocalUserMealSlotsTableAnnotationComposer,
      $$LocalUserMealSlotsTableCreateCompanionBuilder,
      $$LocalUserMealSlotsTableUpdateCompanionBuilder,
      (
        LocalUserMealSlot,
        BaseReferences<
          _$AppDatabase,
          $LocalUserMealSlotsTable,
          LocalUserMealSlot
        >,
      ),
      LocalUserMealSlot,
      PrefetchHooks Function()
    >;
typedef $$LocalNutritionGoalsTableCreateCompanionBuilder =
    LocalNutritionGoalsCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      required String userId,
      required int targetKcal,
      required int maintenanceKcal,
      Value<String> dietType,
      required int proteinPct,
      required int carbsPct,
      required int fatsPct,
      Value<String?> lockedMacro,
      Value<int> exerciseDaysPerWeek,
      Value<double> goalDeltaPct,
      Value<int> waterGoalMl,
      Value<int?> bmrKcal,
      Value<int> rowid,
    });
typedef $$LocalNutritionGoalsTableUpdateCompanionBuilder =
    LocalNutritionGoalsCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String> userId,
      Value<int> targetKcal,
      Value<int> maintenanceKcal,
      Value<String> dietType,
      Value<int> proteinPct,
      Value<int> carbsPct,
      Value<int> fatsPct,
      Value<String?> lockedMacro,
      Value<int> exerciseDaysPerWeek,
      Value<double> goalDeltaPct,
      Value<int> waterGoalMl,
      Value<int?> bmrKcal,
      Value<int> rowid,
    });

class $$LocalNutritionGoalsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalNutritionGoalsTable> {
  $$LocalNutritionGoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetKcal => $composableBuilder(
    column: $table.targetKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maintenanceKcal => $composableBuilder(
    column: $table.maintenanceKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dietType => $composableBuilder(
    column: $table.dietType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get proteinPct => $composableBuilder(
    column: $table.proteinPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get carbsPct => $composableBuilder(
    column: $table.carbsPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fatsPct => $composableBuilder(
    column: $table.fatsPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lockedMacro => $composableBuilder(
    column: $table.lockedMacro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get exerciseDaysPerWeek => $composableBuilder(
    column: $table.exerciseDaysPerWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get goalDeltaPct => $composableBuilder(
    column: $table.goalDeltaPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get waterGoalMl => $composableBuilder(
    column: $table.waterGoalMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bmrKcal => $composableBuilder(
    column: $table.bmrKcal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalNutritionGoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalNutritionGoalsTable> {
  $$LocalNutritionGoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetKcal => $composableBuilder(
    column: $table.targetKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maintenanceKcal => $composableBuilder(
    column: $table.maintenanceKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dietType => $composableBuilder(
    column: $table.dietType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get proteinPct => $composableBuilder(
    column: $table.proteinPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get carbsPct => $composableBuilder(
    column: $table.carbsPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fatsPct => $composableBuilder(
    column: $table.fatsPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lockedMacro => $composableBuilder(
    column: $table.lockedMacro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get exerciseDaysPerWeek => $composableBuilder(
    column: $table.exerciseDaysPerWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get goalDeltaPct => $composableBuilder(
    column: $table.goalDeltaPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get waterGoalMl => $composableBuilder(
    column: $table.waterGoalMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bmrKcal => $composableBuilder(
    column: $table.bmrKcal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalNutritionGoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalNutritionGoalsTable> {
  $$LocalNutritionGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get targetKcal => $composableBuilder(
    column: $table.targetKcal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maintenanceKcal => $composableBuilder(
    column: $table.maintenanceKcal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dietType =>
      $composableBuilder(column: $table.dietType, builder: (column) => column);

  GeneratedColumn<int> get proteinPct => $composableBuilder(
    column: $table.proteinPct,
    builder: (column) => column,
  );

  GeneratedColumn<int> get carbsPct =>
      $composableBuilder(column: $table.carbsPct, builder: (column) => column);

  GeneratedColumn<int> get fatsPct =>
      $composableBuilder(column: $table.fatsPct, builder: (column) => column);

  GeneratedColumn<String> get lockedMacro => $composableBuilder(
    column: $table.lockedMacro,
    builder: (column) => column,
  );

  GeneratedColumn<int> get exerciseDaysPerWeek => $composableBuilder(
    column: $table.exerciseDaysPerWeek,
    builder: (column) => column,
  );

  GeneratedColumn<double> get goalDeltaPct => $composableBuilder(
    column: $table.goalDeltaPct,
    builder: (column) => column,
  );

  GeneratedColumn<int> get waterGoalMl => $composableBuilder(
    column: $table.waterGoalMl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bmrKcal =>
      $composableBuilder(column: $table.bmrKcal, builder: (column) => column);
}

class $$LocalNutritionGoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalNutritionGoalsTable,
          LocalNutritionGoal,
          $$LocalNutritionGoalsTableFilterComposer,
          $$LocalNutritionGoalsTableOrderingComposer,
          $$LocalNutritionGoalsTableAnnotationComposer,
          $$LocalNutritionGoalsTableCreateCompanionBuilder,
          $$LocalNutritionGoalsTableUpdateCompanionBuilder,
          (
            LocalNutritionGoal,
            BaseReferences<
              _$AppDatabase,
              $LocalNutritionGoalsTable,
              LocalNutritionGoal
            >,
          ),
          LocalNutritionGoal,
          PrefetchHooks Function()
        > {
  $$LocalNutritionGoalsTableTableManager(
    _$AppDatabase db,
    $LocalNutritionGoalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalNutritionGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalNutritionGoalsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalNutritionGoalsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<int> targetKcal = const Value.absent(),
                Value<int> maintenanceKcal = const Value.absent(),
                Value<String> dietType = const Value.absent(),
                Value<int> proteinPct = const Value.absent(),
                Value<int> carbsPct = const Value.absent(),
                Value<int> fatsPct = const Value.absent(),
                Value<String?> lockedMacro = const Value.absent(),
                Value<int> exerciseDaysPerWeek = const Value.absent(),
                Value<double> goalDeltaPct = const Value.absent(),
                Value<int> waterGoalMl = const Value.absent(),
                Value<int?> bmrKcal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalNutritionGoalsCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                targetKcal: targetKcal,
                maintenanceKcal: maintenanceKcal,
                dietType: dietType,
                proteinPct: proteinPct,
                carbsPct: carbsPct,
                fatsPct: fatsPct,
                lockedMacro: lockedMacro,
                exerciseDaysPerWeek: exerciseDaysPerWeek,
                goalDeltaPct: goalDeltaPct,
                waterGoalMl: waterGoalMl,
                bmrKcal: bmrKcal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String userId,
                required int targetKcal,
                required int maintenanceKcal,
                Value<String> dietType = const Value.absent(),
                required int proteinPct,
                required int carbsPct,
                required int fatsPct,
                Value<String?> lockedMacro = const Value.absent(),
                Value<int> exerciseDaysPerWeek = const Value.absent(),
                Value<double> goalDeltaPct = const Value.absent(),
                Value<int> waterGoalMl = const Value.absent(),
                Value<int?> bmrKcal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalNutritionGoalsCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                targetKcal: targetKcal,
                maintenanceKcal: maintenanceKcal,
                dietType: dietType,
                proteinPct: proteinPct,
                carbsPct: carbsPct,
                fatsPct: fatsPct,
                lockedMacro: lockedMacro,
                exerciseDaysPerWeek: exerciseDaysPerWeek,
                goalDeltaPct: goalDeltaPct,
                waterGoalMl: waterGoalMl,
                bmrKcal: bmrKcal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalNutritionGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalNutritionGoalsTable,
      LocalNutritionGoal,
      $$LocalNutritionGoalsTableFilterComposer,
      $$LocalNutritionGoalsTableOrderingComposer,
      $$LocalNutritionGoalsTableAnnotationComposer,
      $$LocalNutritionGoalsTableCreateCompanionBuilder,
      $$LocalNutritionGoalsTableUpdateCompanionBuilder,
      (
        LocalNutritionGoal,
        BaseReferences<
          _$AppDatabase,
          $LocalNutritionGoalsTable,
          LocalNutritionGoal
        >,
      ),
      LocalNutritionGoal,
      PrefetchHooks Function()
    >;
typedef $$LocalWeightEntriesTableCreateCompanionBuilder =
    LocalWeightEntriesCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      required String userId,
      required double weightKg,
      required String loggedDateIso,
      required int recordedAtMs,
      Value<String> contextTag,
      Value<String?> note,
      Value<String> externalSource,
      Value<int> rowid,
    });
typedef $$LocalWeightEntriesTableUpdateCompanionBuilder =
    LocalWeightEntriesCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String> userId,
      Value<double> weightKg,
      Value<String> loggedDateIso,
      Value<int> recordedAtMs,
      Value<String> contextTag,
      Value<String?> note,
      Value<String> externalSource,
      Value<int> rowid,
    });

class $$LocalWeightEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalWeightEntriesTable> {
  $$LocalWeightEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loggedDateIso => $composableBuilder(
    column: $table.loggedDateIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordedAtMs => $composableBuilder(
    column: $table.recordedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contextTag => $composableBuilder(
    column: $table.contextTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalSource => $composableBuilder(
    column: $table.externalSource,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalWeightEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalWeightEntriesTable> {
  $$LocalWeightEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loggedDateIso => $composableBuilder(
    column: $table.loggedDateIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordedAtMs => $composableBuilder(
    column: $table.recordedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contextTag => $composableBuilder(
    column: $table.contextTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalSource => $composableBuilder(
    column: $table.externalSource,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalWeightEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalWeightEntriesTable> {
  $$LocalWeightEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<String> get loggedDateIso => $composableBuilder(
    column: $table.loggedDateIso,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recordedAtMs => $composableBuilder(
    column: $table.recordedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contextTag => $composableBuilder(
    column: $table.contextTag,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get externalSource => $composableBuilder(
    column: $table.externalSource,
    builder: (column) => column,
  );
}

class $$LocalWeightEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalWeightEntriesTable,
          LocalWeightEntry,
          $$LocalWeightEntriesTableFilterComposer,
          $$LocalWeightEntriesTableOrderingComposer,
          $$LocalWeightEntriesTableAnnotationComposer,
          $$LocalWeightEntriesTableCreateCompanionBuilder,
          $$LocalWeightEntriesTableUpdateCompanionBuilder,
          (
            LocalWeightEntry,
            BaseReferences<
              _$AppDatabase,
              $LocalWeightEntriesTable,
              LocalWeightEntry
            >,
          ),
          LocalWeightEntry,
          PrefetchHooks Function()
        > {
  $$LocalWeightEntriesTableTableManager(
    _$AppDatabase db,
    $LocalWeightEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalWeightEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalWeightEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalWeightEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<String> loggedDateIso = const Value.absent(),
                Value<int> recordedAtMs = const Value.absent(),
                Value<String> contextTag = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> externalSource = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWeightEntriesCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                weightKg: weightKg,
                loggedDateIso: loggedDateIso,
                recordedAtMs: recordedAtMs,
                contextTag: contextTag,
                note: note,
                externalSource: externalSource,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String userId,
                required double weightKg,
                required String loggedDateIso,
                required int recordedAtMs,
                Value<String> contextTag = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> externalSource = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWeightEntriesCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                weightKg: weightKg,
                loggedDateIso: loggedDateIso,
                recordedAtMs: recordedAtMs,
                contextTag: contextTag,
                note: note,
                externalSource: externalSource,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalWeightEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalWeightEntriesTable,
      LocalWeightEntry,
      $$LocalWeightEntriesTableFilterComposer,
      $$LocalWeightEntriesTableOrderingComposer,
      $$LocalWeightEntriesTableAnnotationComposer,
      $$LocalWeightEntriesTableCreateCompanionBuilder,
      $$LocalWeightEntriesTableUpdateCompanionBuilder,
      (
        LocalWeightEntry,
        BaseReferences<
          _$AppDatabase,
          $LocalWeightEntriesTable,
          LocalWeightEntry
        >,
      ),
      LocalWeightEntry,
      PrefetchHooks Function()
    >;
typedef $$LocalFoodsTableCreateCompanionBuilder =
    LocalFoodsCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String?> ownerUserId,
      required String name,
      Value<String?> brand,
      Value<String?> barcode,
      required String source,
      Value<double> baseAmountG,
      Value<double> defaultServingG,
      Value<String> servingLabel,
      required double kcal,
      required double proteinG,
      required double carbsG,
      required double fatsG,
      Value<double?> sugarsG,
      Value<double?> fiberG,
      Value<double?> saturatedFatG,
      Value<double?> monounsaturatedFatG,
      Value<double?> polyunsaturatedFatG,
      Value<double?> transFatG,
      Value<double?> saltG,
      Value<double?> sodiumMg,
      Value<double?> cholesterolMg,
      Value<int> rowid,
    });
typedef $$LocalFoodsTableUpdateCompanionBuilder =
    LocalFoodsCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String?> ownerUserId,
      Value<String> name,
      Value<String?> brand,
      Value<String?> barcode,
      Value<String> source,
      Value<double> baseAmountG,
      Value<double> defaultServingG,
      Value<String> servingLabel,
      Value<double> kcal,
      Value<double> proteinG,
      Value<double> carbsG,
      Value<double> fatsG,
      Value<double?> sugarsG,
      Value<double?> fiberG,
      Value<double?> saturatedFatG,
      Value<double?> monounsaturatedFatG,
      Value<double?> polyunsaturatedFatG,
      Value<double?> transFatG,
      Value<double?> saltG,
      Value<double?> sodiumMg,
      Value<double?> cholesterolMg,
      Value<int> rowid,
    });

class $$LocalFoodsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalFoodsTable> {
  $$LocalFoodsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get baseAmountG => $composableBuilder(
    column: $table.baseAmountG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get defaultServingG => $composableBuilder(
    column: $table.defaultServingG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get servingLabel => $composableBuilder(
    column: $table.servingLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatsG => $composableBuilder(
    column: $table.fatsG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sugarsG => $composableBuilder(
    column: $table.sugarsG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fiberG => $composableBuilder(
    column: $table.fiberG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get saturatedFatG => $composableBuilder(
    column: $table.saturatedFatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get monounsaturatedFatG => $composableBuilder(
    column: $table.monounsaturatedFatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get polyunsaturatedFatG => $composableBuilder(
    column: $table.polyunsaturatedFatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get transFatG => $composableBuilder(
    column: $table.transFatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get saltG => $composableBuilder(
    column: $table.saltG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sodiumMg => $composableBuilder(
    column: $table.sodiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cholesterolMg => $composableBuilder(
    column: $table.cholesterolMg,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalFoodsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalFoodsTable> {
  $$LocalFoodsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get baseAmountG => $composableBuilder(
    column: $table.baseAmountG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get defaultServingG => $composableBuilder(
    column: $table.defaultServingG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get servingLabel => $composableBuilder(
    column: $table.servingLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatsG => $composableBuilder(
    column: $table.fatsG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sugarsG => $composableBuilder(
    column: $table.sugarsG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fiberG => $composableBuilder(
    column: $table.fiberG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get saturatedFatG => $composableBuilder(
    column: $table.saturatedFatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get monounsaturatedFatG => $composableBuilder(
    column: $table.monounsaturatedFatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get polyunsaturatedFatG => $composableBuilder(
    column: $table.polyunsaturatedFatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get transFatG => $composableBuilder(
    column: $table.transFatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get saltG => $composableBuilder(
    column: $table.saltG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sodiumMg => $composableBuilder(
    column: $table.sodiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cholesterolMg => $composableBuilder(
    column: $table.cholesterolMg,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalFoodsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalFoodsTable> {
  $$LocalFoodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<double> get baseAmountG => $composableBuilder(
    column: $table.baseAmountG,
    builder: (column) => column,
  );

  GeneratedColumn<double> get defaultServingG => $composableBuilder(
    column: $table.defaultServingG,
    builder: (column) => column,
  );

  GeneratedColumn<String> get servingLabel => $composableBuilder(
    column: $table.servingLabel,
    builder: (column) => column,
  );

  GeneratedColumn<double> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<double> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<double> get carbsG =>
      $composableBuilder(column: $table.carbsG, builder: (column) => column);

  GeneratedColumn<double> get fatsG =>
      $composableBuilder(column: $table.fatsG, builder: (column) => column);

  GeneratedColumn<double> get sugarsG =>
      $composableBuilder(column: $table.sugarsG, builder: (column) => column);

  GeneratedColumn<double> get fiberG =>
      $composableBuilder(column: $table.fiberG, builder: (column) => column);

  GeneratedColumn<double> get saturatedFatG => $composableBuilder(
    column: $table.saturatedFatG,
    builder: (column) => column,
  );

  GeneratedColumn<double> get monounsaturatedFatG => $composableBuilder(
    column: $table.monounsaturatedFatG,
    builder: (column) => column,
  );

  GeneratedColumn<double> get polyunsaturatedFatG => $composableBuilder(
    column: $table.polyunsaturatedFatG,
    builder: (column) => column,
  );

  GeneratedColumn<double> get transFatG =>
      $composableBuilder(column: $table.transFatG, builder: (column) => column);

  GeneratedColumn<double> get saltG =>
      $composableBuilder(column: $table.saltG, builder: (column) => column);

  GeneratedColumn<double> get sodiumMg =>
      $composableBuilder(column: $table.sodiumMg, builder: (column) => column);

  GeneratedColumn<double> get cholesterolMg => $composableBuilder(
    column: $table.cholesterolMg,
    builder: (column) => column,
  );
}

class $$LocalFoodsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalFoodsTable,
          LocalFood,
          $$LocalFoodsTableFilterComposer,
          $$LocalFoodsTableOrderingComposer,
          $$LocalFoodsTableAnnotationComposer,
          $$LocalFoodsTableCreateCompanionBuilder,
          $$LocalFoodsTableUpdateCompanionBuilder,
          (
            LocalFood,
            BaseReferences<_$AppDatabase, $LocalFoodsTable, LocalFood>,
          ),
          LocalFood,
          PrefetchHooks Function()
        > {
  $$LocalFoodsTableTableManager(_$AppDatabase db, $LocalFoodsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalFoodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalFoodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalFoodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String?> ownerUserId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<double> baseAmountG = const Value.absent(),
                Value<double> defaultServingG = const Value.absent(),
                Value<String> servingLabel = const Value.absent(),
                Value<double> kcal = const Value.absent(),
                Value<double> proteinG = const Value.absent(),
                Value<double> carbsG = const Value.absent(),
                Value<double> fatsG = const Value.absent(),
                Value<double?> sugarsG = const Value.absent(),
                Value<double?> fiberG = const Value.absent(),
                Value<double?> saturatedFatG = const Value.absent(),
                Value<double?> monounsaturatedFatG = const Value.absent(),
                Value<double?> polyunsaturatedFatG = const Value.absent(),
                Value<double?> transFatG = const Value.absent(),
                Value<double?> saltG = const Value.absent(),
                Value<double?> sodiumMg = const Value.absent(),
                Value<double?> cholesterolMg = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalFoodsCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                ownerUserId: ownerUserId,
                name: name,
                brand: brand,
                barcode: barcode,
                source: source,
                baseAmountG: baseAmountG,
                defaultServingG: defaultServingG,
                servingLabel: servingLabel,
                kcal: kcal,
                proteinG: proteinG,
                carbsG: carbsG,
                fatsG: fatsG,
                sugarsG: sugarsG,
                fiberG: fiberG,
                saturatedFatG: saturatedFatG,
                monounsaturatedFatG: monounsaturatedFatG,
                polyunsaturatedFatG: polyunsaturatedFatG,
                transFatG: transFatG,
                saltG: saltG,
                sodiumMg: sodiumMg,
                cholesterolMg: cholesterolMg,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String?> ownerUserId = const Value.absent(),
                required String name,
                Value<String?> brand = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                required String source,
                Value<double> baseAmountG = const Value.absent(),
                Value<double> defaultServingG = const Value.absent(),
                Value<String> servingLabel = const Value.absent(),
                required double kcal,
                required double proteinG,
                required double carbsG,
                required double fatsG,
                Value<double?> sugarsG = const Value.absent(),
                Value<double?> fiberG = const Value.absent(),
                Value<double?> saturatedFatG = const Value.absent(),
                Value<double?> monounsaturatedFatG = const Value.absent(),
                Value<double?> polyunsaturatedFatG = const Value.absent(),
                Value<double?> transFatG = const Value.absent(),
                Value<double?> saltG = const Value.absent(),
                Value<double?> sodiumMg = const Value.absent(),
                Value<double?> cholesterolMg = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalFoodsCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                ownerUserId: ownerUserId,
                name: name,
                brand: brand,
                barcode: barcode,
                source: source,
                baseAmountG: baseAmountG,
                defaultServingG: defaultServingG,
                servingLabel: servingLabel,
                kcal: kcal,
                proteinG: proteinG,
                carbsG: carbsG,
                fatsG: fatsG,
                sugarsG: sugarsG,
                fiberG: fiberG,
                saturatedFatG: saturatedFatG,
                monounsaturatedFatG: monounsaturatedFatG,
                polyunsaturatedFatG: polyunsaturatedFatG,
                transFatG: transFatG,
                saltG: saltG,
                sodiumMg: sodiumMg,
                cholesterolMg: cholesterolMg,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalFoodsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalFoodsTable,
      LocalFood,
      $$LocalFoodsTableFilterComposer,
      $$LocalFoodsTableOrderingComposer,
      $$LocalFoodsTableAnnotationComposer,
      $$LocalFoodsTableCreateCompanionBuilder,
      $$LocalFoodsTableUpdateCompanionBuilder,
      (LocalFood, BaseReferences<_$AppDatabase, $LocalFoodsTable, LocalFood>),
      LocalFood,
      PrefetchHooks Function()
    >;
typedef $$LocalRecipesTableCreateCompanionBuilder =
    LocalRecipesCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      required String userId,
      required String name,
      Value<double> servingsYield,
      Value<int> rowid,
    });
typedef $$LocalRecipesTableUpdateCompanionBuilder =
    LocalRecipesCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String> userId,
      Value<String> name,
      Value<double> servingsYield,
      Value<int> rowid,
    });

class $$LocalRecipesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalRecipesTable> {
  $$LocalRecipesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get servingsYield => $composableBuilder(
    column: $table.servingsYield,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalRecipesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalRecipesTable> {
  $$LocalRecipesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get servingsYield => $composableBuilder(
    column: $table.servingsYield,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalRecipesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalRecipesTable> {
  $$LocalRecipesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get servingsYield => $composableBuilder(
    column: $table.servingsYield,
    builder: (column) => column,
  );
}

class $$LocalRecipesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalRecipesTable,
          LocalRecipe,
          $$LocalRecipesTableFilterComposer,
          $$LocalRecipesTableOrderingComposer,
          $$LocalRecipesTableAnnotationComposer,
          $$LocalRecipesTableCreateCompanionBuilder,
          $$LocalRecipesTableUpdateCompanionBuilder,
          (
            LocalRecipe,
            BaseReferences<_$AppDatabase, $LocalRecipesTable, LocalRecipe>,
          ),
          LocalRecipe,
          PrefetchHooks Function()
        > {
  $$LocalRecipesTableTableManager(_$AppDatabase db, $LocalRecipesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalRecipesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalRecipesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalRecipesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> servingsYield = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalRecipesCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                name: name,
                servingsYield: servingsYield,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String userId,
                required String name,
                Value<double> servingsYield = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalRecipesCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                name: name,
                servingsYield: servingsYield,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalRecipesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalRecipesTable,
      LocalRecipe,
      $$LocalRecipesTableFilterComposer,
      $$LocalRecipesTableOrderingComposer,
      $$LocalRecipesTableAnnotationComposer,
      $$LocalRecipesTableCreateCompanionBuilder,
      $$LocalRecipesTableUpdateCompanionBuilder,
      (
        LocalRecipe,
        BaseReferences<_$AppDatabase, $LocalRecipesTable, LocalRecipe>,
      ),
      LocalRecipe,
      PrefetchHooks Function()
    >;
typedef $$LocalRecipeIngredientsTableCreateCompanionBuilder =
    LocalRecipeIngredientsCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      required String recipeId,
      required String foodId,
      required double amountG,
      Value<int> position,
      Value<int> rowid,
    });
typedef $$LocalRecipeIngredientsTableUpdateCompanionBuilder =
    LocalRecipeIngredientsCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String> recipeId,
      Value<String> foodId,
      Value<double> amountG,
      Value<int> position,
      Value<int> rowid,
    });

class $$LocalRecipeIngredientsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalRecipeIngredientsTable> {
  $$LocalRecipeIngredientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipeId => $composableBuilder(
    column: $table.recipeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get foodId => $composableBuilder(
    column: $table.foodId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amountG => $composableBuilder(
    column: $table.amountG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalRecipeIngredientsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalRecipeIngredientsTable> {
  $$LocalRecipeIngredientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipeId => $composableBuilder(
    column: $table.recipeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get foodId => $composableBuilder(
    column: $table.foodId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amountG => $composableBuilder(
    column: $table.amountG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalRecipeIngredientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalRecipeIngredientsTable> {
  $$LocalRecipeIngredientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get recipeId =>
      $composableBuilder(column: $table.recipeId, builder: (column) => column);

  GeneratedColumn<String> get foodId =>
      $composableBuilder(column: $table.foodId, builder: (column) => column);

  GeneratedColumn<double> get amountG =>
      $composableBuilder(column: $table.amountG, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$LocalRecipeIngredientsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalRecipeIngredientsTable,
          LocalRecipeIngredient,
          $$LocalRecipeIngredientsTableFilterComposer,
          $$LocalRecipeIngredientsTableOrderingComposer,
          $$LocalRecipeIngredientsTableAnnotationComposer,
          $$LocalRecipeIngredientsTableCreateCompanionBuilder,
          $$LocalRecipeIngredientsTableUpdateCompanionBuilder,
          (
            LocalRecipeIngredient,
            BaseReferences<
              _$AppDatabase,
              $LocalRecipeIngredientsTable,
              LocalRecipeIngredient
            >,
          ),
          LocalRecipeIngredient,
          PrefetchHooks Function()
        > {
  $$LocalRecipeIngredientsTableTableManager(
    _$AppDatabase db,
    $LocalRecipeIngredientsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalRecipeIngredientsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalRecipeIngredientsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalRecipeIngredientsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> recipeId = const Value.absent(),
                Value<String> foodId = const Value.absent(),
                Value<double> amountG = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalRecipeIngredientsCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                recipeId: recipeId,
                foodId: foodId,
                amountG: amountG,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String recipeId,
                required String foodId,
                required double amountG,
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalRecipeIngredientsCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                recipeId: recipeId,
                foodId: foodId,
                amountG: amountG,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalRecipeIngredientsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalRecipeIngredientsTable,
      LocalRecipeIngredient,
      $$LocalRecipeIngredientsTableFilterComposer,
      $$LocalRecipeIngredientsTableOrderingComposer,
      $$LocalRecipeIngredientsTableAnnotationComposer,
      $$LocalRecipeIngredientsTableCreateCompanionBuilder,
      $$LocalRecipeIngredientsTableUpdateCompanionBuilder,
      (
        LocalRecipeIngredient,
        BaseReferences<
          _$AppDatabase,
          $LocalRecipeIngredientsTable,
          LocalRecipeIngredient
        >,
      ),
      LocalRecipeIngredient,
      PrefetchHooks Function()
    >;
typedef $$LocalDiaryEntriesTableCreateCompanionBuilder =
    LocalDiaryEntriesCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      required String userId,
      required String diaryDateIso,
      required String mealSlotId,
      Value<String?> foodId,
      Value<String?> recipeId,
      required String itemNameSnapshot,
      required double quantityG,
      Value<double?> servingsCount,
      required double kcal,
      required double proteinG,
      required double carbsG,
      required double fatsG,
      Value<int> rowid,
    });
typedef $$LocalDiaryEntriesTableUpdateCompanionBuilder =
    LocalDiaryEntriesCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String> userId,
      Value<String> diaryDateIso,
      Value<String> mealSlotId,
      Value<String?> foodId,
      Value<String?> recipeId,
      Value<String> itemNameSnapshot,
      Value<double> quantityG,
      Value<double?> servingsCount,
      Value<double> kcal,
      Value<double> proteinG,
      Value<double> carbsG,
      Value<double> fatsG,
      Value<int> rowid,
    });

class $$LocalDiaryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalDiaryEntriesTable> {
  $$LocalDiaryEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diaryDateIso => $composableBuilder(
    column: $table.diaryDateIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mealSlotId => $composableBuilder(
    column: $table.mealSlotId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get foodId => $composableBuilder(
    column: $table.foodId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipeId => $composableBuilder(
    column: $table.recipeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemNameSnapshot => $composableBuilder(
    column: $table.itemNameSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantityG => $composableBuilder(
    column: $table.quantityG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get servingsCount => $composableBuilder(
    column: $table.servingsCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatsG => $composableBuilder(
    column: $table.fatsG,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalDiaryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalDiaryEntriesTable> {
  $$LocalDiaryEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diaryDateIso => $composableBuilder(
    column: $table.diaryDateIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mealSlotId => $composableBuilder(
    column: $table.mealSlotId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get foodId => $composableBuilder(
    column: $table.foodId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipeId => $composableBuilder(
    column: $table.recipeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemNameSnapshot => $composableBuilder(
    column: $table.itemNameSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantityG => $composableBuilder(
    column: $table.quantityG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get servingsCount => $composableBuilder(
    column: $table.servingsCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatsG => $composableBuilder(
    column: $table.fatsG,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalDiaryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalDiaryEntriesTable> {
  $$LocalDiaryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get diaryDateIso => $composableBuilder(
    column: $table.diaryDateIso,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mealSlotId => $composableBuilder(
    column: $table.mealSlotId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get foodId =>
      $composableBuilder(column: $table.foodId, builder: (column) => column);

  GeneratedColumn<String> get recipeId =>
      $composableBuilder(column: $table.recipeId, builder: (column) => column);

  GeneratedColumn<String> get itemNameSnapshot => $composableBuilder(
    column: $table.itemNameSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantityG =>
      $composableBuilder(column: $table.quantityG, builder: (column) => column);

  GeneratedColumn<double> get servingsCount => $composableBuilder(
    column: $table.servingsCount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<double> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<double> get carbsG =>
      $composableBuilder(column: $table.carbsG, builder: (column) => column);

  GeneratedColumn<double> get fatsG =>
      $composableBuilder(column: $table.fatsG, builder: (column) => column);
}

class $$LocalDiaryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalDiaryEntriesTable,
          LocalDiaryEntry,
          $$LocalDiaryEntriesTableFilterComposer,
          $$LocalDiaryEntriesTableOrderingComposer,
          $$LocalDiaryEntriesTableAnnotationComposer,
          $$LocalDiaryEntriesTableCreateCompanionBuilder,
          $$LocalDiaryEntriesTableUpdateCompanionBuilder,
          (
            LocalDiaryEntry,
            BaseReferences<
              _$AppDatabase,
              $LocalDiaryEntriesTable,
              LocalDiaryEntry
            >,
          ),
          LocalDiaryEntry,
          PrefetchHooks Function()
        > {
  $$LocalDiaryEntriesTableTableManager(
    _$AppDatabase db,
    $LocalDiaryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalDiaryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalDiaryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalDiaryEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> diaryDateIso = const Value.absent(),
                Value<String> mealSlotId = const Value.absent(),
                Value<String?> foodId = const Value.absent(),
                Value<String?> recipeId = const Value.absent(),
                Value<String> itemNameSnapshot = const Value.absent(),
                Value<double> quantityG = const Value.absent(),
                Value<double?> servingsCount = const Value.absent(),
                Value<double> kcal = const Value.absent(),
                Value<double> proteinG = const Value.absent(),
                Value<double> carbsG = const Value.absent(),
                Value<double> fatsG = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalDiaryEntriesCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                diaryDateIso: diaryDateIso,
                mealSlotId: mealSlotId,
                foodId: foodId,
                recipeId: recipeId,
                itemNameSnapshot: itemNameSnapshot,
                quantityG: quantityG,
                servingsCount: servingsCount,
                kcal: kcal,
                proteinG: proteinG,
                carbsG: carbsG,
                fatsG: fatsG,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String userId,
                required String diaryDateIso,
                required String mealSlotId,
                Value<String?> foodId = const Value.absent(),
                Value<String?> recipeId = const Value.absent(),
                required String itemNameSnapshot,
                required double quantityG,
                Value<double?> servingsCount = const Value.absent(),
                required double kcal,
                required double proteinG,
                required double carbsG,
                required double fatsG,
                Value<int> rowid = const Value.absent(),
              }) => LocalDiaryEntriesCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                diaryDateIso: diaryDateIso,
                mealSlotId: mealSlotId,
                foodId: foodId,
                recipeId: recipeId,
                itemNameSnapshot: itemNameSnapshot,
                quantityG: quantityG,
                servingsCount: servingsCount,
                kcal: kcal,
                proteinG: proteinG,
                carbsG: carbsG,
                fatsG: fatsG,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalDiaryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalDiaryEntriesTable,
      LocalDiaryEntry,
      $$LocalDiaryEntriesTableFilterComposer,
      $$LocalDiaryEntriesTableOrderingComposer,
      $$LocalDiaryEntriesTableAnnotationComposer,
      $$LocalDiaryEntriesTableCreateCompanionBuilder,
      $$LocalDiaryEntriesTableUpdateCompanionBuilder,
      (
        LocalDiaryEntry,
        BaseReferences<_$AppDatabase, $LocalDiaryEntriesTable, LocalDiaryEntry>,
      ),
      LocalDiaryEntry,
      PrefetchHooks Function()
    >;
typedef $$LocalWaterLogsTableCreateCompanionBuilder =
    LocalWaterLogsCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      required String userId,
      required String diaryDateIso,
      required int amountMl,
      Value<int> stepUsedMl,
      Value<int> rowid,
    });
typedef $$LocalWaterLogsTableUpdateCompanionBuilder =
    LocalWaterLogsCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String> userId,
      Value<String> diaryDateIso,
      Value<int> amountMl,
      Value<int> stepUsedMl,
      Value<int> rowid,
    });

class $$LocalWaterLogsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalWaterLogsTable> {
  $$LocalWaterLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diaryDateIso => $composableBuilder(
    column: $table.diaryDateIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMl => $composableBuilder(
    column: $table.amountMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepUsedMl => $composableBuilder(
    column: $table.stepUsedMl,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalWaterLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalWaterLogsTable> {
  $$LocalWaterLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diaryDateIso => $composableBuilder(
    column: $table.diaryDateIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMl => $composableBuilder(
    column: $table.amountMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepUsedMl => $composableBuilder(
    column: $table.stepUsedMl,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalWaterLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalWaterLogsTable> {
  $$LocalWaterLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get diaryDateIso => $composableBuilder(
    column: $table.diaryDateIso,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountMl =>
      $composableBuilder(column: $table.amountMl, builder: (column) => column);

  GeneratedColumn<int> get stepUsedMl => $composableBuilder(
    column: $table.stepUsedMl,
    builder: (column) => column,
  );
}

class $$LocalWaterLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalWaterLogsTable,
          LocalWaterLog,
          $$LocalWaterLogsTableFilterComposer,
          $$LocalWaterLogsTableOrderingComposer,
          $$LocalWaterLogsTableAnnotationComposer,
          $$LocalWaterLogsTableCreateCompanionBuilder,
          $$LocalWaterLogsTableUpdateCompanionBuilder,
          (
            LocalWaterLog,
            BaseReferences<_$AppDatabase, $LocalWaterLogsTable, LocalWaterLog>,
          ),
          LocalWaterLog,
          PrefetchHooks Function()
        > {
  $$LocalWaterLogsTableTableManager(
    _$AppDatabase db,
    $LocalWaterLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalWaterLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalWaterLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalWaterLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> diaryDateIso = const Value.absent(),
                Value<int> amountMl = const Value.absent(),
                Value<int> stepUsedMl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWaterLogsCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                diaryDateIso: diaryDateIso,
                amountMl: amountMl,
                stepUsedMl: stepUsedMl,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String userId,
                required String diaryDateIso,
                required int amountMl,
                Value<int> stepUsedMl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWaterLogsCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                diaryDateIso: diaryDateIso,
                amountMl: amountMl,
                stepUsedMl: stepUsedMl,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalWaterLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalWaterLogsTable,
      LocalWaterLog,
      $$LocalWaterLogsTableFilterComposer,
      $$LocalWaterLogsTableOrderingComposer,
      $$LocalWaterLogsTableAnnotationComposer,
      $$LocalWaterLogsTableCreateCompanionBuilder,
      $$LocalWaterLogsTableUpdateCompanionBuilder,
      (
        LocalWaterLog,
        BaseReferences<_$AppDatabase, $LocalWaterLogsTable, LocalWaterLog>,
      ),
      LocalWaterLog,
      PrefetchHooks Function()
    >;
typedef $$LocalExercisesTableCreateCompanionBuilder =
    LocalExercisesCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String?> ownerUserId,
      Value<int?> wgerId,
      required String name,
      Value<String?> nameEs,
      Value<String?> nameEn,
      Value<String> category,
      required String source,
      required String equipment,
      required String primaryMuscle,
      Value<String> secondaryMusclesJson,
      Value<String> frontAnatomyZonesJson,
      Value<String> backAnatomyZonesJson,
      Value<String> trackingType,
      Value<String?> notes,
      Value<String?> cachedImagePath,
      Value<String> visualRefs,
      Value<int> rowid,
    });
typedef $$LocalExercisesTableUpdateCompanionBuilder =
    LocalExercisesCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String?> ownerUserId,
      Value<int?> wgerId,
      Value<String> name,
      Value<String?> nameEs,
      Value<String?> nameEn,
      Value<String> category,
      Value<String> source,
      Value<String> equipment,
      Value<String> primaryMuscle,
      Value<String> secondaryMusclesJson,
      Value<String> frontAnatomyZonesJson,
      Value<String> backAnatomyZonesJson,
      Value<String> trackingType,
      Value<String?> notes,
      Value<String?> cachedImagePath,
      Value<String> visualRefs,
      Value<int> rowid,
    });

class $$LocalExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalExercisesTable> {
  $$LocalExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wgerId => $composableBuilder(
    column: $table.wgerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEs => $composableBuilder(
    column: $table.nameEs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryMuscle => $composableBuilder(
    column: $table.primaryMuscle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get secondaryMusclesJson => $composableBuilder(
    column: $table.secondaryMusclesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frontAnatomyZonesJson => $composableBuilder(
    column: $table.frontAnatomyZonesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backAnatomyZonesJson => $composableBuilder(
    column: $table.backAnatomyZonesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackingType => $composableBuilder(
    column: $table.trackingType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cachedImagePath => $composableBuilder(
    column: $table.cachedImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visualRefs => $composableBuilder(
    column: $table.visualRefs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalExercisesTable> {
  $$LocalExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wgerId => $composableBuilder(
    column: $table.wgerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEs => $composableBuilder(
    column: $table.nameEs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryMuscle => $composableBuilder(
    column: $table.primaryMuscle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secondaryMusclesJson => $composableBuilder(
    column: $table.secondaryMusclesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frontAnatomyZonesJson => $composableBuilder(
    column: $table.frontAnatomyZonesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backAnatomyZonesJson => $composableBuilder(
    column: $table.backAnatomyZonesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackingType => $composableBuilder(
    column: $table.trackingType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cachedImagePath => $composableBuilder(
    column: $table.cachedImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visualRefs => $composableBuilder(
    column: $table.visualRefs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalExercisesTable> {
  $$LocalExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wgerId =>
      $composableBuilder(column: $table.wgerId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nameEs =>
      $composableBuilder(column: $table.nameEs, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<String> get primaryMuscle => $composableBuilder(
    column: $table.primaryMuscle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get secondaryMusclesJson => $composableBuilder(
    column: $table.secondaryMusclesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get frontAnatomyZonesJson => $composableBuilder(
    column: $table.frontAnatomyZonesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get backAnatomyZonesJson => $composableBuilder(
    column: $table.backAnatomyZonesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trackingType => $composableBuilder(
    column: $table.trackingType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get cachedImagePath => $composableBuilder(
    column: $table.cachedImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visualRefs => $composableBuilder(
    column: $table.visualRefs,
    builder: (column) => column,
  );
}

class $$LocalExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalExercisesTable,
          LocalExercise,
          $$LocalExercisesTableFilterComposer,
          $$LocalExercisesTableOrderingComposer,
          $$LocalExercisesTableAnnotationComposer,
          $$LocalExercisesTableCreateCompanionBuilder,
          $$LocalExercisesTableUpdateCompanionBuilder,
          (
            LocalExercise,
            BaseReferences<_$AppDatabase, $LocalExercisesTable, LocalExercise>,
          ),
          LocalExercise,
          PrefetchHooks Function()
        > {
  $$LocalExercisesTableTableManager(
    _$AppDatabase db,
    $LocalExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String?> ownerUserId = const Value.absent(),
                Value<int?> wgerId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> nameEs = const Value.absent(),
                Value<String?> nameEn = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> equipment = const Value.absent(),
                Value<String> primaryMuscle = const Value.absent(),
                Value<String> secondaryMusclesJson = const Value.absent(),
                Value<String> frontAnatomyZonesJson = const Value.absent(),
                Value<String> backAnatomyZonesJson = const Value.absent(),
                Value<String> trackingType = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> cachedImagePath = const Value.absent(),
                Value<String> visualRefs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalExercisesCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                ownerUserId: ownerUserId,
                wgerId: wgerId,
                name: name,
                nameEs: nameEs,
                nameEn: nameEn,
                category: category,
                source: source,
                equipment: equipment,
                primaryMuscle: primaryMuscle,
                secondaryMusclesJson: secondaryMusclesJson,
                frontAnatomyZonesJson: frontAnatomyZonesJson,
                backAnatomyZonesJson: backAnatomyZonesJson,
                trackingType: trackingType,
                notes: notes,
                cachedImagePath: cachedImagePath,
                visualRefs: visualRefs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String?> ownerUserId = const Value.absent(),
                Value<int?> wgerId = const Value.absent(),
                required String name,
                Value<String?> nameEs = const Value.absent(),
                Value<String?> nameEn = const Value.absent(),
                Value<String> category = const Value.absent(),
                required String source,
                required String equipment,
                required String primaryMuscle,
                Value<String> secondaryMusclesJson = const Value.absent(),
                Value<String> frontAnatomyZonesJson = const Value.absent(),
                Value<String> backAnatomyZonesJson = const Value.absent(),
                Value<String> trackingType = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> cachedImagePath = const Value.absent(),
                Value<String> visualRefs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalExercisesCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                ownerUserId: ownerUserId,
                wgerId: wgerId,
                name: name,
                nameEs: nameEs,
                nameEn: nameEn,
                category: category,
                source: source,
                equipment: equipment,
                primaryMuscle: primaryMuscle,
                secondaryMusclesJson: secondaryMusclesJson,
                frontAnatomyZonesJson: frontAnatomyZonesJson,
                backAnatomyZonesJson: backAnatomyZonesJson,
                trackingType: trackingType,
                notes: notes,
                cachedImagePath: cachedImagePath,
                visualRefs: visualRefs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalExercisesTable,
      LocalExercise,
      $$LocalExercisesTableFilterComposer,
      $$LocalExercisesTableOrderingComposer,
      $$LocalExercisesTableAnnotationComposer,
      $$LocalExercisesTableCreateCompanionBuilder,
      $$LocalExercisesTableUpdateCompanionBuilder,
      (
        LocalExercise,
        BaseReferences<_$AppDatabase, $LocalExercisesTable, LocalExercise>,
      ),
      LocalExercise,
      PrefetchHooks Function()
    >;
typedef $$LocalTrainingPlansTableCreateCompanionBuilder =
    LocalTrainingPlansCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String?> ownerUserId,
      required String name,
      required String source,
      required String goal,
      required String level,
      Value<bool> isActive,
      Value<int> rowid,
    });
typedef $$LocalTrainingPlansTableUpdateCompanionBuilder =
    LocalTrainingPlansCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String?> ownerUserId,
      Value<String> name,
      Value<String> source,
      Value<String> goal,
      Value<String> level,
      Value<bool> isActive,
      Value<int> rowid,
    });

class $$LocalTrainingPlansTableFilterComposer
    extends Composer<_$AppDatabase, $LocalTrainingPlansTable> {
  $$LocalTrainingPlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalTrainingPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalTrainingPlansTable> {
  $$LocalTrainingPlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalTrainingPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalTrainingPlansTable> {
  $$LocalTrainingPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);
}

class $$LocalTrainingPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalTrainingPlansTable,
          LocalTrainingPlan,
          $$LocalTrainingPlansTableFilterComposer,
          $$LocalTrainingPlansTableOrderingComposer,
          $$LocalTrainingPlansTableAnnotationComposer,
          $$LocalTrainingPlansTableCreateCompanionBuilder,
          $$LocalTrainingPlansTableUpdateCompanionBuilder,
          (
            LocalTrainingPlan,
            BaseReferences<
              _$AppDatabase,
              $LocalTrainingPlansTable,
              LocalTrainingPlan
            >,
          ),
          LocalTrainingPlan,
          PrefetchHooks Function()
        > {
  $$LocalTrainingPlansTableTableManager(
    _$AppDatabase db,
    $LocalTrainingPlansTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalTrainingPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalTrainingPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalTrainingPlansTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String?> ownerUserId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> goal = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalTrainingPlansCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                ownerUserId: ownerUserId,
                name: name,
                source: source,
                goal: goal,
                level: level,
                isActive: isActive,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String?> ownerUserId = const Value.absent(),
                required String name,
                required String source,
                required String goal,
                required String level,
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalTrainingPlansCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                ownerUserId: ownerUserId,
                name: name,
                source: source,
                goal: goal,
                level: level,
                isActive: isActive,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalTrainingPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalTrainingPlansTable,
      LocalTrainingPlan,
      $$LocalTrainingPlansTableFilterComposer,
      $$LocalTrainingPlansTableOrderingComposer,
      $$LocalTrainingPlansTableAnnotationComposer,
      $$LocalTrainingPlansTableCreateCompanionBuilder,
      $$LocalTrainingPlansTableUpdateCompanionBuilder,
      (
        LocalTrainingPlan,
        BaseReferences<
          _$AppDatabase,
          $LocalTrainingPlansTable,
          LocalTrainingPlan
        >,
      ),
      LocalTrainingPlan,
      PrefetchHooks Function()
    >;
typedef $$LocalTrainingPlanDaysTableCreateCompanionBuilder =
    LocalTrainingPlanDaysCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      required String planId,
      required int dayOfWeek,
      Value<bool> isRestDay,
      Value<String?> focusTitle,
      Value<int?> estimatedDurationMin,
      Value<String?> workoutTemplateId,
      Value<int> rowid,
    });
typedef $$LocalTrainingPlanDaysTableUpdateCompanionBuilder =
    LocalTrainingPlanDaysCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String> planId,
      Value<int> dayOfWeek,
      Value<bool> isRestDay,
      Value<String?> focusTitle,
      Value<int?> estimatedDurationMin,
      Value<String?> workoutTemplateId,
      Value<int> rowid,
    });

class $$LocalTrainingPlanDaysTableFilterComposer
    extends Composer<_$AppDatabase, $LocalTrainingPlanDaysTable> {
  $$LocalTrainingPlanDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planId => $composableBuilder(
    column: $table.planId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayOfWeek => $composableBuilder(
    column: $table.dayOfWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRestDay => $composableBuilder(
    column: $table.isRestDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get focusTitle => $composableBuilder(
    column: $table.focusTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estimatedDurationMin => $composableBuilder(
    column: $table.estimatedDurationMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workoutTemplateId => $composableBuilder(
    column: $table.workoutTemplateId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalTrainingPlanDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalTrainingPlanDaysTable> {
  $$LocalTrainingPlanDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planId => $composableBuilder(
    column: $table.planId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayOfWeek => $composableBuilder(
    column: $table.dayOfWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRestDay => $composableBuilder(
    column: $table.isRestDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get focusTitle => $composableBuilder(
    column: $table.focusTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estimatedDurationMin => $composableBuilder(
    column: $table.estimatedDurationMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workoutTemplateId => $composableBuilder(
    column: $table.workoutTemplateId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalTrainingPlanDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalTrainingPlanDaysTable> {
  $$LocalTrainingPlanDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get planId =>
      $composableBuilder(column: $table.planId, builder: (column) => column);

  GeneratedColumn<int> get dayOfWeek =>
      $composableBuilder(column: $table.dayOfWeek, builder: (column) => column);

  GeneratedColumn<bool> get isRestDay =>
      $composableBuilder(column: $table.isRestDay, builder: (column) => column);

  GeneratedColumn<String> get focusTitle => $composableBuilder(
    column: $table.focusTitle,
    builder: (column) => column,
  );

  GeneratedColumn<int> get estimatedDurationMin => $composableBuilder(
    column: $table.estimatedDurationMin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get workoutTemplateId => $composableBuilder(
    column: $table.workoutTemplateId,
    builder: (column) => column,
  );
}

class $$LocalTrainingPlanDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalTrainingPlanDaysTable,
          LocalTrainingPlanDay,
          $$LocalTrainingPlanDaysTableFilterComposer,
          $$LocalTrainingPlanDaysTableOrderingComposer,
          $$LocalTrainingPlanDaysTableAnnotationComposer,
          $$LocalTrainingPlanDaysTableCreateCompanionBuilder,
          $$LocalTrainingPlanDaysTableUpdateCompanionBuilder,
          (
            LocalTrainingPlanDay,
            BaseReferences<
              _$AppDatabase,
              $LocalTrainingPlanDaysTable,
              LocalTrainingPlanDay
            >,
          ),
          LocalTrainingPlanDay,
          PrefetchHooks Function()
        > {
  $$LocalTrainingPlanDaysTableTableManager(
    _$AppDatabase db,
    $LocalTrainingPlanDaysTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalTrainingPlanDaysTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalTrainingPlanDaysTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalTrainingPlanDaysTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> planId = const Value.absent(),
                Value<int> dayOfWeek = const Value.absent(),
                Value<bool> isRestDay = const Value.absent(),
                Value<String?> focusTitle = const Value.absent(),
                Value<int?> estimatedDurationMin = const Value.absent(),
                Value<String?> workoutTemplateId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalTrainingPlanDaysCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                planId: planId,
                dayOfWeek: dayOfWeek,
                isRestDay: isRestDay,
                focusTitle: focusTitle,
                estimatedDurationMin: estimatedDurationMin,
                workoutTemplateId: workoutTemplateId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String planId,
                required int dayOfWeek,
                Value<bool> isRestDay = const Value.absent(),
                Value<String?> focusTitle = const Value.absent(),
                Value<int?> estimatedDurationMin = const Value.absent(),
                Value<String?> workoutTemplateId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalTrainingPlanDaysCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                planId: planId,
                dayOfWeek: dayOfWeek,
                isRestDay: isRestDay,
                focusTitle: focusTitle,
                estimatedDurationMin: estimatedDurationMin,
                workoutTemplateId: workoutTemplateId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalTrainingPlanDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalTrainingPlanDaysTable,
      LocalTrainingPlanDay,
      $$LocalTrainingPlanDaysTableFilterComposer,
      $$LocalTrainingPlanDaysTableOrderingComposer,
      $$LocalTrainingPlanDaysTableAnnotationComposer,
      $$LocalTrainingPlanDaysTableCreateCompanionBuilder,
      $$LocalTrainingPlanDaysTableUpdateCompanionBuilder,
      (
        LocalTrainingPlanDay,
        BaseReferences<
          _$AppDatabase,
          $LocalTrainingPlanDaysTable,
          LocalTrainingPlanDay
        >,
      ),
      LocalTrainingPlanDay,
      PrefetchHooks Function()
    >;
typedef $$LocalWorkoutTemplatesTableCreateCompanionBuilder =
    LocalWorkoutTemplatesCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      required String userId,
      required String name,
      Value<String> focus,
      Value<int> estimatedDurationMin,
      Value<String?> clonedFromPostId,
      Value<int> rowid,
    });
typedef $$LocalWorkoutTemplatesTableUpdateCompanionBuilder =
    LocalWorkoutTemplatesCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String> userId,
      Value<String> name,
      Value<String> focus,
      Value<int> estimatedDurationMin,
      Value<String?> clonedFromPostId,
      Value<int> rowid,
    });

class $$LocalWorkoutTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalWorkoutTemplatesTable> {
  $$LocalWorkoutTemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get focus => $composableBuilder(
    column: $table.focus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estimatedDurationMin => $composableBuilder(
    column: $table.estimatedDurationMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clonedFromPostId => $composableBuilder(
    column: $table.clonedFromPostId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalWorkoutTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalWorkoutTemplatesTable> {
  $$LocalWorkoutTemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get focus => $composableBuilder(
    column: $table.focus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estimatedDurationMin => $composableBuilder(
    column: $table.estimatedDurationMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clonedFromPostId => $composableBuilder(
    column: $table.clonedFromPostId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalWorkoutTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalWorkoutTemplatesTable> {
  $$LocalWorkoutTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get focus =>
      $composableBuilder(column: $table.focus, builder: (column) => column);

  GeneratedColumn<int> get estimatedDurationMin => $composableBuilder(
    column: $table.estimatedDurationMin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get clonedFromPostId => $composableBuilder(
    column: $table.clonedFromPostId,
    builder: (column) => column,
  );
}

class $$LocalWorkoutTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalWorkoutTemplatesTable,
          LocalWorkoutTemplate,
          $$LocalWorkoutTemplatesTableFilterComposer,
          $$LocalWorkoutTemplatesTableOrderingComposer,
          $$LocalWorkoutTemplatesTableAnnotationComposer,
          $$LocalWorkoutTemplatesTableCreateCompanionBuilder,
          $$LocalWorkoutTemplatesTableUpdateCompanionBuilder,
          (
            LocalWorkoutTemplate,
            BaseReferences<
              _$AppDatabase,
              $LocalWorkoutTemplatesTable,
              LocalWorkoutTemplate
            >,
          ),
          LocalWorkoutTemplate,
          PrefetchHooks Function()
        > {
  $$LocalWorkoutTemplatesTableTableManager(
    _$AppDatabase db,
    $LocalWorkoutTemplatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalWorkoutTemplatesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalWorkoutTemplatesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalWorkoutTemplatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> focus = const Value.absent(),
                Value<int> estimatedDurationMin = const Value.absent(),
                Value<String?> clonedFromPostId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWorkoutTemplatesCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                name: name,
                focus: focus,
                estimatedDurationMin: estimatedDurationMin,
                clonedFromPostId: clonedFromPostId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String userId,
                required String name,
                Value<String> focus = const Value.absent(),
                Value<int> estimatedDurationMin = const Value.absent(),
                Value<String?> clonedFromPostId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWorkoutTemplatesCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                name: name,
                focus: focus,
                estimatedDurationMin: estimatedDurationMin,
                clonedFromPostId: clonedFromPostId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalWorkoutTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalWorkoutTemplatesTable,
      LocalWorkoutTemplate,
      $$LocalWorkoutTemplatesTableFilterComposer,
      $$LocalWorkoutTemplatesTableOrderingComposer,
      $$LocalWorkoutTemplatesTableAnnotationComposer,
      $$LocalWorkoutTemplatesTableCreateCompanionBuilder,
      $$LocalWorkoutTemplatesTableUpdateCompanionBuilder,
      (
        LocalWorkoutTemplate,
        BaseReferences<
          _$AppDatabase,
          $LocalWorkoutTemplatesTable,
          LocalWorkoutTemplate
        >,
      ),
      LocalWorkoutTemplate,
      PrefetchHooks Function()
    >;
typedef $$LocalWorkoutTemplateExercisesTableCreateCompanionBuilder =
    LocalWorkoutTemplateExercisesCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      required String workoutTemplateId,
      required String exerciseId,
      Value<int> position,
      Value<int> targetSets,
      Value<int?> targetRepsMin,
      Value<int?> targetRepsMax,
      Value<int> restSeconds,
      Value<int> rowid,
    });
typedef $$LocalWorkoutTemplateExercisesTableUpdateCompanionBuilder =
    LocalWorkoutTemplateExercisesCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String> workoutTemplateId,
      Value<String> exerciseId,
      Value<int> position,
      Value<int> targetSets,
      Value<int?> targetRepsMin,
      Value<int?> targetRepsMax,
      Value<int> restSeconds,
      Value<int> rowid,
    });

class $$LocalWorkoutTemplateExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalWorkoutTemplateExercisesTable> {
  $$LocalWorkoutTemplateExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workoutTemplateId => $composableBuilder(
    column: $table.workoutTemplateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetRepsMin => $composableBuilder(
    column: $table.targetRepsMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetRepsMax => $composableBuilder(
    column: $table.targetRepsMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalWorkoutTemplateExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalWorkoutTemplateExercisesTable> {
  $$LocalWorkoutTemplateExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workoutTemplateId => $composableBuilder(
    column: $table.workoutTemplateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetRepsMin => $composableBuilder(
    column: $table.targetRepsMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetRepsMax => $composableBuilder(
    column: $table.targetRepsMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalWorkoutTemplateExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalWorkoutTemplateExercisesTable> {
  $$LocalWorkoutTemplateExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get workoutTemplateId => $composableBuilder(
    column: $table.workoutTemplateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetRepsMin => $composableBuilder(
    column: $table.targetRepsMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetRepsMax => $composableBuilder(
    column: $table.targetRepsMax,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => column,
  );
}

class $$LocalWorkoutTemplateExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalWorkoutTemplateExercisesTable,
          LocalWorkoutTemplateExercise,
          $$LocalWorkoutTemplateExercisesTableFilterComposer,
          $$LocalWorkoutTemplateExercisesTableOrderingComposer,
          $$LocalWorkoutTemplateExercisesTableAnnotationComposer,
          $$LocalWorkoutTemplateExercisesTableCreateCompanionBuilder,
          $$LocalWorkoutTemplateExercisesTableUpdateCompanionBuilder,
          (
            LocalWorkoutTemplateExercise,
            BaseReferences<
              _$AppDatabase,
              $LocalWorkoutTemplateExercisesTable,
              LocalWorkoutTemplateExercise
            >,
          ),
          LocalWorkoutTemplateExercise,
          PrefetchHooks Function()
        > {
  $$LocalWorkoutTemplateExercisesTableTableManager(
    _$AppDatabase db,
    $LocalWorkoutTemplateExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalWorkoutTemplateExercisesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalWorkoutTemplateExercisesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalWorkoutTemplateExercisesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> workoutTemplateId = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> targetSets = const Value.absent(),
                Value<int?> targetRepsMin = const Value.absent(),
                Value<int?> targetRepsMax = const Value.absent(),
                Value<int> restSeconds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWorkoutTemplateExercisesCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                workoutTemplateId: workoutTemplateId,
                exerciseId: exerciseId,
                position: position,
                targetSets: targetSets,
                targetRepsMin: targetRepsMin,
                targetRepsMax: targetRepsMax,
                restSeconds: restSeconds,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String workoutTemplateId,
                required String exerciseId,
                Value<int> position = const Value.absent(),
                Value<int> targetSets = const Value.absent(),
                Value<int?> targetRepsMin = const Value.absent(),
                Value<int?> targetRepsMax = const Value.absent(),
                Value<int> restSeconds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWorkoutTemplateExercisesCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                workoutTemplateId: workoutTemplateId,
                exerciseId: exerciseId,
                position: position,
                targetSets: targetSets,
                targetRepsMin: targetRepsMin,
                targetRepsMax: targetRepsMax,
                restSeconds: restSeconds,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalWorkoutTemplateExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalWorkoutTemplateExercisesTable,
      LocalWorkoutTemplateExercise,
      $$LocalWorkoutTemplateExercisesTableFilterComposer,
      $$LocalWorkoutTemplateExercisesTableOrderingComposer,
      $$LocalWorkoutTemplateExercisesTableAnnotationComposer,
      $$LocalWorkoutTemplateExercisesTableCreateCompanionBuilder,
      $$LocalWorkoutTemplateExercisesTableUpdateCompanionBuilder,
      (
        LocalWorkoutTemplateExercise,
        BaseReferences<
          _$AppDatabase,
          $LocalWorkoutTemplateExercisesTable,
          LocalWorkoutTemplateExercise
        >,
      ),
      LocalWorkoutTemplateExercise,
      PrefetchHooks Function()
    >;
typedef $$LocalWorkoutSessionsTableCreateCompanionBuilder =
    LocalWorkoutSessionsCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      required String userId,
      required String title,
      required String mode,
      required String status,
      Value<String?> planId,
      Value<String?> workoutTemplateId,
      required int startedAtMs,
      Value<int?> endedAtMs,
      Value<int?> durationSec,
      Value<double> totalVolumeKg,
      Value<int?> estimatedKcal,
      Value<int> prCount,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$LocalWorkoutSessionsTableUpdateCompanionBuilder =
    LocalWorkoutSessionsCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String> userId,
      Value<String> title,
      Value<String> mode,
      Value<String> status,
      Value<String?> planId,
      Value<String?> workoutTemplateId,
      Value<int> startedAtMs,
      Value<int?> endedAtMs,
      Value<int?> durationSec,
      Value<double> totalVolumeKg,
      Value<int?> estimatedKcal,
      Value<int> prCount,
      Value<String?> notes,
      Value<int> rowid,
    });

class $$LocalWorkoutSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalWorkoutSessionsTable> {
  $$LocalWorkoutSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planId => $composableBuilder(
    column: $table.planId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workoutTemplateId => $composableBuilder(
    column: $table.workoutTemplateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endedAtMs => $composableBuilder(
    column: $table.endedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalVolumeKg => $composableBuilder(
    column: $table.totalVolumeKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estimatedKcal => $composableBuilder(
    column: $table.estimatedKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prCount => $composableBuilder(
    column: $table.prCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalWorkoutSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalWorkoutSessionsTable> {
  $$LocalWorkoutSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planId => $composableBuilder(
    column: $table.planId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workoutTemplateId => $composableBuilder(
    column: $table.workoutTemplateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAtMs => $composableBuilder(
    column: $table.endedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalVolumeKg => $composableBuilder(
    column: $table.totalVolumeKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estimatedKcal => $composableBuilder(
    column: $table.estimatedKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prCount => $composableBuilder(
    column: $table.prCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalWorkoutSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalWorkoutSessionsTable> {
  $$LocalWorkoutSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get planId =>
      $composableBuilder(column: $table.planId, builder: (column) => column);

  GeneratedColumn<String> get workoutTemplateId => $composableBuilder(
    column: $table.workoutTemplateId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endedAtMs =>
      $composableBuilder(column: $table.endedAtMs, builder: (column) => column);

  GeneratedColumn<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalVolumeKg => $composableBuilder(
    column: $table.totalVolumeKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get estimatedKcal => $composableBuilder(
    column: $table.estimatedKcal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get prCount =>
      $composableBuilder(column: $table.prCount, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$LocalWorkoutSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalWorkoutSessionsTable,
          LocalWorkoutSession,
          $$LocalWorkoutSessionsTableFilterComposer,
          $$LocalWorkoutSessionsTableOrderingComposer,
          $$LocalWorkoutSessionsTableAnnotationComposer,
          $$LocalWorkoutSessionsTableCreateCompanionBuilder,
          $$LocalWorkoutSessionsTableUpdateCompanionBuilder,
          (
            LocalWorkoutSession,
            BaseReferences<
              _$AppDatabase,
              $LocalWorkoutSessionsTable,
              LocalWorkoutSession
            >,
          ),
          LocalWorkoutSession,
          PrefetchHooks Function()
        > {
  $$LocalWorkoutSessionsTableTableManager(
    _$AppDatabase db,
    $LocalWorkoutSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalWorkoutSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalWorkoutSessionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalWorkoutSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> planId = const Value.absent(),
                Value<String?> workoutTemplateId = const Value.absent(),
                Value<int> startedAtMs = const Value.absent(),
                Value<int?> endedAtMs = const Value.absent(),
                Value<int?> durationSec = const Value.absent(),
                Value<double> totalVolumeKg = const Value.absent(),
                Value<int?> estimatedKcal = const Value.absent(),
                Value<int> prCount = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWorkoutSessionsCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                title: title,
                mode: mode,
                status: status,
                planId: planId,
                workoutTemplateId: workoutTemplateId,
                startedAtMs: startedAtMs,
                endedAtMs: endedAtMs,
                durationSec: durationSec,
                totalVolumeKg: totalVolumeKg,
                estimatedKcal: estimatedKcal,
                prCount: prCount,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String userId,
                required String title,
                required String mode,
                required String status,
                Value<String?> planId = const Value.absent(),
                Value<String?> workoutTemplateId = const Value.absent(),
                required int startedAtMs,
                Value<int?> endedAtMs = const Value.absent(),
                Value<int?> durationSec = const Value.absent(),
                Value<double> totalVolumeKg = const Value.absent(),
                Value<int?> estimatedKcal = const Value.absent(),
                Value<int> prCount = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWorkoutSessionsCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                title: title,
                mode: mode,
                status: status,
                planId: planId,
                workoutTemplateId: workoutTemplateId,
                startedAtMs: startedAtMs,
                endedAtMs: endedAtMs,
                durationSec: durationSec,
                totalVolumeKg: totalVolumeKg,
                estimatedKcal: estimatedKcal,
                prCount: prCount,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalWorkoutSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalWorkoutSessionsTable,
      LocalWorkoutSession,
      $$LocalWorkoutSessionsTableFilterComposer,
      $$LocalWorkoutSessionsTableOrderingComposer,
      $$LocalWorkoutSessionsTableAnnotationComposer,
      $$LocalWorkoutSessionsTableCreateCompanionBuilder,
      $$LocalWorkoutSessionsTableUpdateCompanionBuilder,
      (
        LocalWorkoutSession,
        BaseReferences<
          _$AppDatabase,
          $LocalWorkoutSessionsTable,
          LocalWorkoutSession
        >,
      ),
      LocalWorkoutSession,
      PrefetchHooks Function()
    >;
typedef $$LocalWorkoutSetsTableCreateCompanionBuilder =
    LocalWorkoutSetsCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      required String userId,
      required String sessionId,
      required String exerciseId,
      Value<int> exerciseOrder,
      Value<int> setNumber,
      Value<double?> weightKg,
      Value<int?> reps,
      Value<int?> durationSec,
      Value<int?> restPlannedSec,
      Value<double?> rpe,
      Value<bool> isWarmup,
      Value<bool> isCompleted,
      Value<bool> isPr,
      Value<int> rowid,
    });
typedef $$LocalWorkoutSetsTableUpdateCompanionBuilder =
    LocalWorkoutSetsCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String> userId,
      Value<String> sessionId,
      Value<String> exerciseId,
      Value<int> exerciseOrder,
      Value<int> setNumber,
      Value<double?> weightKg,
      Value<int?> reps,
      Value<int?> durationSec,
      Value<int?> restPlannedSec,
      Value<double?> rpe,
      Value<bool> isWarmup,
      Value<bool> isCompleted,
      Value<bool> isPr,
      Value<int> rowid,
    });

class $$LocalWorkoutSetsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalWorkoutSetsTable> {
  $$LocalWorkoutSetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get exerciseOrder => $composableBuilder(
    column: $table.exerciseOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setNumber => $composableBuilder(
    column: $table.setNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restPlannedSec => $composableBuilder(
    column: $table.restPlannedSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isWarmup => $composableBuilder(
    column: $table.isWarmup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPr => $composableBuilder(
    column: $table.isPr,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalWorkoutSetsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalWorkoutSetsTable> {
  $$LocalWorkoutSetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get exerciseOrder => $composableBuilder(
    column: $table.exerciseOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setNumber => $composableBuilder(
    column: $table.setNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restPlannedSec => $composableBuilder(
    column: $table.restPlannedSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isWarmup => $composableBuilder(
    column: $table.isWarmup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPr => $composableBuilder(
    column: $table.isPr,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalWorkoutSetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalWorkoutSetsTable> {
  $$LocalWorkoutSetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get exerciseOrder => $composableBuilder(
    column: $table.exerciseOrder,
    builder: (column) => column,
  );

  GeneratedColumn<int> get setNumber =>
      $composableBuilder(column: $table.setNumber, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restPlannedSec => $composableBuilder(
    column: $table.restPlannedSec,
    builder: (column) => column,
  );

  GeneratedColumn<double> get rpe =>
      $composableBuilder(column: $table.rpe, builder: (column) => column);

  GeneratedColumn<bool> get isWarmup =>
      $composableBuilder(column: $table.isWarmup, builder: (column) => column);

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPr =>
      $composableBuilder(column: $table.isPr, builder: (column) => column);
}

class $$LocalWorkoutSetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalWorkoutSetsTable,
          LocalWorkoutSet,
          $$LocalWorkoutSetsTableFilterComposer,
          $$LocalWorkoutSetsTableOrderingComposer,
          $$LocalWorkoutSetsTableAnnotationComposer,
          $$LocalWorkoutSetsTableCreateCompanionBuilder,
          $$LocalWorkoutSetsTableUpdateCompanionBuilder,
          (
            LocalWorkoutSet,
            BaseReferences<
              _$AppDatabase,
              $LocalWorkoutSetsTable,
              LocalWorkoutSet
            >,
          ),
          LocalWorkoutSet,
          PrefetchHooks Function()
        > {
  $$LocalWorkoutSetsTableTableManager(
    _$AppDatabase db,
    $LocalWorkoutSetsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalWorkoutSetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalWorkoutSetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalWorkoutSetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<int> exerciseOrder = const Value.absent(),
                Value<int> setNumber = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<int?> durationSec = const Value.absent(),
                Value<int?> restPlannedSec = const Value.absent(),
                Value<double?> rpe = const Value.absent(),
                Value<bool> isWarmup = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<bool> isPr = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWorkoutSetsCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                sessionId: sessionId,
                exerciseId: exerciseId,
                exerciseOrder: exerciseOrder,
                setNumber: setNumber,
                weightKg: weightKg,
                reps: reps,
                durationSec: durationSec,
                restPlannedSec: restPlannedSec,
                rpe: rpe,
                isWarmup: isWarmup,
                isCompleted: isCompleted,
                isPr: isPr,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String userId,
                required String sessionId,
                required String exerciseId,
                Value<int> exerciseOrder = const Value.absent(),
                Value<int> setNumber = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<int?> durationSec = const Value.absent(),
                Value<int?> restPlannedSec = const Value.absent(),
                Value<double?> rpe = const Value.absent(),
                Value<bool> isWarmup = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<bool> isPr = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWorkoutSetsCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                sessionId: sessionId,
                exerciseId: exerciseId,
                exerciseOrder: exerciseOrder,
                setNumber: setNumber,
                weightKg: weightKg,
                reps: reps,
                durationSec: durationSec,
                restPlannedSec: restPlannedSec,
                rpe: rpe,
                isWarmup: isWarmup,
                isCompleted: isCompleted,
                isPr: isPr,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalWorkoutSetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalWorkoutSetsTable,
      LocalWorkoutSet,
      $$LocalWorkoutSetsTableFilterComposer,
      $$LocalWorkoutSetsTableOrderingComposer,
      $$LocalWorkoutSetsTableAnnotationComposer,
      $$LocalWorkoutSetsTableCreateCompanionBuilder,
      $$LocalWorkoutSetsTableUpdateCompanionBuilder,
      (
        LocalWorkoutSet,
        BaseReferences<_$AppDatabase, $LocalWorkoutSetsTable, LocalWorkoutSet>,
      ),
      LocalWorkoutSet,
      PrefetchHooks Function()
    >;
typedef $$LocalPersonalRecordsTableCreateCompanionBuilder =
    LocalPersonalRecordsCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      required String userId,
      required String exerciseId,
      required String sessionId,
      required String recordType,
      required double valueKg,
      required int achievedAtMs,
      Value<int> rowid,
    });
typedef $$LocalPersonalRecordsTableUpdateCompanionBuilder =
    LocalPersonalRecordsCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String> userId,
      Value<String> exerciseId,
      Value<String> sessionId,
      Value<String> recordType,
      Value<double> valueKg,
      Value<int> achievedAtMs,
      Value<int> rowid,
    });

class $$LocalPersonalRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalPersonalRecordsTable> {
  $$LocalPersonalRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordType => $composableBuilder(
    column: $table.recordType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get valueKg => $composableBuilder(
    column: $table.valueKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get achievedAtMs => $composableBuilder(
    column: $table.achievedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalPersonalRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalPersonalRecordsTable> {
  $$LocalPersonalRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordType => $composableBuilder(
    column: $table.recordType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valueKg => $composableBuilder(
    column: $table.valueKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get achievedAtMs => $composableBuilder(
    column: $table.achievedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalPersonalRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalPersonalRecordsTable> {
  $$LocalPersonalRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get recordType => $composableBuilder(
    column: $table.recordType,
    builder: (column) => column,
  );

  GeneratedColumn<double> get valueKg =>
      $composableBuilder(column: $table.valueKg, builder: (column) => column);

  GeneratedColumn<int> get achievedAtMs => $composableBuilder(
    column: $table.achievedAtMs,
    builder: (column) => column,
  );
}

class $$LocalPersonalRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalPersonalRecordsTable,
          LocalPersonalRecord,
          $$LocalPersonalRecordsTableFilterComposer,
          $$LocalPersonalRecordsTableOrderingComposer,
          $$LocalPersonalRecordsTableAnnotationComposer,
          $$LocalPersonalRecordsTableCreateCompanionBuilder,
          $$LocalPersonalRecordsTableUpdateCompanionBuilder,
          (
            LocalPersonalRecord,
            BaseReferences<
              _$AppDatabase,
              $LocalPersonalRecordsTable,
              LocalPersonalRecord
            >,
          ),
          LocalPersonalRecord,
          PrefetchHooks Function()
        > {
  $$LocalPersonalRecordsTableTableManager(
    _$AppDatabase db,
    $LocalPersonalRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalPersonalRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalPersonalRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalPersonalRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> recordType = const Value.absent(),
                Value<double> valueKg = const Value.absent(),
                Value<int> achievedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalPersonalRecordsCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                exerciseId: exerciseId,
                sessionId: sessionId,
                recordType: recordType,
                valueKg: valueKg,
                achievedAtMs: achievedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String userId,
                required String exerciseId,
                required String sessionId,
                required String recordType,
                required double valueKg,
                required int achievedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => LocalPersonalRecordsCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                exerciseId: exerciseId,
                sessionId: sessionId,
                recordType: recordType,
                valueKg: valueKg,
                achievedAtMs: achievedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalPersonalRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalPersonalRecordsTable,
      LocalPersonalRecord,
      $$LocalPersonalRecordsTableFilterComposer,
      $$LocalPersonalRecordsTableOrderingComposer,
      $$LocalPersonalRecordsTableAnnotationComposer,
      $$LocalPersonalRecordsTableCreateCompanionBuilder,
      $$LocalPersonalRecordsTableUpdateCompanionBuilder,
      (
        LocalPersonalRecord,
        BaseReferences<
          _$AppDatabase,
          $LocalPersonalRecordsTable,
          LocalPersonalRecord
        >,
      ),
      LocalPersonalRecord,
      PrefetchHooks Function()
    >;
typedef $$LocalDailyActivityMetricsTableCreateCompanionBuilder =
    LocalDailyActivityMetricsCompanion Function({
      required String id,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      required String userId,
      required String activityDateIso,
      Value<int> stepsCount,
      Value<int> distanceM,
      Value<int> stepsKcal,
      Value<int> activeMinutes,
      Value<String> externalSource,
      Value<int> rowid,
    });
typedef $$LocalDailyActivityMetricsTableUpdateCompanionBuilder =
    LocalDailyActivityMetricsCompanion Function({
      Value<String> id,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<int> version,
      Value<String> userId,
      Value<String> activityDateIso,
      Value<int> stepsCount,
      Value<int> distanceM,
      Value<int> stepsKcal,
      Value<int> activeMinutes,
      Value<String> externalSource,
      Value<int> rowid,
    });

class $$LocalDailyActivityMetricsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalDailyActivityMetricsTable> {
  $$LocalDailyActivityMetricsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityDateIso => $composableBuilder(
    column: $table.activityDateIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepsCount => $composableBuilder(
    column: $table.stepsCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepsKcal => $composableBuilder(
    column: $table.stepsKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeMinutes => $composableBuilder(
    column: $table.activeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalSource => $composableBuilder(
    column: $table.externalSource,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalDailyActivityMetricsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalDailyActivityMetricsTable> {
  $$LocalDailyActivityMetricsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityDateIso => $composableBuilder(
    column: $table.activityDateIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepsCount => $composableBuilder(
    column: $table.stepsCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepsKcal => $composableBuilder(
    column: $table.stepsKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeMinutes => $composableBuilder(
    column: $table.activeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalSource => $composableBuilder(
    column: $table.externalSource,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalDailyActivityMetricsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalDailyActivityMetricsTable> {
  $$LocalDailyActivityMetricsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get activityDateIso => $composableBuilder(
    column: $table.activityDateIso,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stepsCount => $composableBuilder(
    column: $table.stepsCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get distanceM =>
      $composableBuilder(column: $table.distanceM, builder: (column) => column);

  GeneratedColumn<int> get stepsKcal =>
      $composableBuilder(column: $table.stepsKcal, builder: (column) => column);

  GeneratedColumn<int> get activeMinutes => $composableBuilder(
    column: $table.activeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get externalSource => $composableBuilder(
    column: $table.externalSource,
    builder: (column) => column,
  );
}

class $$LocalDailyActivityMetricsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalDailyActivityMetricsTable,
          LocalDailyActivityMetric,
          $$LocalDailyActivityMetricsTableFilterComposer,
          $$LocalDailyActivityMetricsTableOrderingComposer,
          $$LocalDailyActivityMetricsTableAnnotationComposer,
          $$LocalDailyActivityMetricsTableCreateCompanionBuilder,
          $$LocalDailyActivityMetricsTableUpdateCompanionBuilder,
          (
            LocalDailyActivityMetric,
            BaseReferences<
              _$AppDatabase,
              $LocalDailyActivityMetricsTable,
              LocalDailyActivityMetric
            >,
          ),
          LocalDailyActivityMetric,
          PrefetchHooks Function()
        > {
  $$LocalDailyActivityMetricsTableTableManager(
    _$AppDatabase db,
    $LocalDailyActivityMetricsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalDailyActivityMetricsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalDailyActivityMetricsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalDailyActivityMetricsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> activityDateIso = const Value.absent(),
                Value<int> stepsCount = const Value.absent(),
                Value<int> distanceM = const Value.absent(),
                Value<int> stepsKcal = const Value.absent(),
                Value<int> activeMinutes = const Value.absent(),
                Value<String> externalSource = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalDailyActivityMetricsCompanion(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                activityDateIso: activityDateIso,
                stepsCount: stepsCount,
                distanceM: distanceM,
                stepsKcal: stepsKcal,
                activeMinutes: activeMinutes,
                externalSource: externalSource,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String userId,
                required String activityDateIso,
                Value<int> stepsCount = const Value.absent(),
                Value<int> distanceM = const Value.absent(),
                Value<int> stepsKcal = const Value.absent(),
                Value<int> activeMinutes = const Value.absent(),
                Value<String> externalSource = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalDailyActivityMetricsCompanion.insert(
                id: id,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                version: version,
                userId: userId,
                activityDateIso: activityDateIso,
                stepsCount: stepsCount,
                distanceM: distanceM,
                stepsKcal: stepsKcal,
                activeMinutes: activeMinutes,
                externalSource: externalSource,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalDailyActivityMetricsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalDailyActivityMetricsTable,
      LocalDailyActivityMetric,
      $$LocalDailyActivityMetricsTableFilterComposer,
      $$LocalDailyActivityMetricsTableOrderingComposer,
      $$LocalDailyActivityMetricsTableAnnotationComposer,
      $$LocalDailyActivityMetricsTableCreateCompanionBuilder,
      $$LocalDailyActivityMetricsTableUpdateCompanionBuilder,
      (
        LocalDailyActivityMetric,
        BaseReferences<
          _$AppDatabase,
          $LocalDailyActivityMetricsTable,
          LocalDailyActivityMetric
        >,
      ),
      LocalDailyActivityMetric,
      PrefetchHooks Function()
    >;
typedef $$SyncOutboxTableCreateCompanionBuilder =
    SyncOutboxCompanion Function({
      required String operationId,
      required String entityType,
      required String entityId,
      required String opType,
      Value<String?> dependsOnEntityId,
      required String payloadJson,
      Value<int> baseVersion,
      required int clientUpdatedAtMs,
      Value<int> retryCount,
      Value<String> status,
      Value<String?> lastError,
      Value<int> rowid,
    });
typedef $$SyncOutboxTableUpdateCompanionBuilder =
    SyncOutboxCompanion Function({
      Value<String> operationId,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> opType,
      Value<String?> dependsOnEntityId,
      Value<String> payloadJson,
      Value<int> baseVersion,
      Value<int> clientUpdatedAtMs,
      Value<int> retryCount,
      Value<String> status,
      Value<String?> lastError,
      Value<int> rowid,
    });

class $$SyncOutboxTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opType => $composableBuilder(
    column: $table.opType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dependsOnEntityId => $composableBuilder(
    column: $table.dependsOnEntityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientUpdatedAtMs => $composableBuilder(
    column: $table.clientUpdatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opType => $composableBuilder(
    column: $table.opType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dependsOnEntityId => $composableBuilder(
    column: $table.dependsOnEntityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientUpdatedAtMs => $composableBuilder(
    column: $table.clientUpdatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get opType =>
      $composableBuilder(column: $table.opType, builder: (column) => column);

  GeneratedColumn<String> get dependsOnEntityId => $composableBuilder(
    column: $table.dependsOnEntityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get clientUpdatedAtMs => $composableBuilder(
    column: $table.clientUpdatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$SyncOutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOutboxTable,
          SyncOutboxData,
          $$SyncOutboxTableFilterComposer,
          $$SyncOutboxTableOrderingComposer,
          $$SyncOutboxTableAnnotationComposer,
          $$SyncOutboxTableCreateCompanionBuilder,
          $$SyncOutboxTableUpdateCompanionBuilder,
          (
            SyncOutboxData,
            BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>,
          ),
          SyncOutboxData,
          PrefetchHooks Function()
        > {
  $$SyncOutboxTableTableManager(_$AppDatabase db, $SyncOutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> operationId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> opType = const Value.absent(),
                Value<String?> dependsOnEntityId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> baseVersion = const Value.absent(),
                Value<int> clientUpdatedAtMs = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion(
                operationId: operationId,
                entityType: entityType,
                entityId: entityId,
                opType: opType,
                dependsOnEntityId: dependsOnEntityId,
                payloadJson: payloadJson,
                baseVersion: baseVersion,
                clientUpdatedAtMs: clientUpdatedAtMs,
                retryCount: retryCount,
                status: status,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String operationId,
                required String entityType,
                required String entityId,
                required String opType,
                Value<String?> dependsOnEntityId = const Value.absent(),
                required String payloadJson,
                Value<int> baseVersion = const Value.absent(),
                required int clientUpdatedAtMs,
                Value<int> retryCount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion.insert(
                operationId: operationId,
                entityType: entityType,
                entityId: entityId,
                opType: opType,
                dependsOnEntityId: dependsOnEntityId,
                payloadJson: payloadJson,
                baseVersion: baseVersion,
                clientUpdatedAtMs: clientUpdatedAtMs,
                retryCount: retryCount,
                status: status,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOutboxTable,
      SyncOutboxData,
      $$SyncOutboxTableFilterComposer,
      $$SyncOutboxTableOrderingComposer,
      $$SyncOutboxTableAnnotationComposer,
      $$SyncOutboxTableCreateCompanionBuilder,
      $$SyncOutboxTableUpdateCompanionBuilder,
      (
        SyncOutboxData,
        BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>,
      ),
      SyncOutboxData,
      PrefetchHooks Function()
    >;
typedef $$SyncMetadataTableCreateCompanionBuilder =
    SyncMetadataCompanion Function({
      required String streamKey,
      Value<String?> cursorTs,
      Value<String?> cursorId,
      Value<String?> exercisesCatalogEtag,
      Value<String?> foodsCatalogEtag,
      Value<int?> lastPulledAtMs,
      Value<int?> lastPushedAtMs,
      Value<int> rowid,
    });
typedef $$SyncMetadataTableUpdateCompanionBuilder =
    SyncMetadataCompanion Function({
      Value<String> streamKey,
      Value<String?> cursorTs,
      Value<String?> cursorId,
      Value<String?> exercisesCatalogEtag,
      Value<String?> foodsCatalogEtag,
      Value<int?> lastPulledAtMs,
      Value<int?> lastPushedAtMs,
      Value<int> rowid,
    });

class $$SyncMetadataTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get streamKey => $composableBuilder(
    column: $table.streamKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cursorTs => $composableBuilder(
    column: $table.cursorTs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cursorId => $composableBuilder(
    column: $table.cursorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exercisesCatalogEtag => $composableBuilder(
    column: $table.exercisesCatalogEtag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get foodsCatalogEtag => $composableBuilder(
    column: $table.foodsCatalogEtag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPulledAtMs => $composableBuilder(
    column: $table.lastPulledAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPushedAtMs => $composableBuilder(
    column: $table.lastPushedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncMetadataTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get streamKey => $composableBuilder(
    column: $table.streamKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cursorTs => $composableBuilder(
    column: $table.cursorTs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cursorId => $composableBuilder(
    column: $table.cursorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exercisesCatalogEtag => $composableBuilder(
    column: $table.exercisesCatalogEtag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get foodsCatalogEtag => $composableBuilder(
    column: $table.foodsCatalogEtag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPulledAtMs => $composableBuilder(
    column: $table.lastPulledAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPushedAtMs => $composableBuilder(
    column: $table.lastPushedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncMetadataTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get streamKey =>
      $composableBuilder(column: $table.streamKey, builder: (column) => column);

  GeneratedColumn<String> get cursorTs =>
      $composableBuilder(column: $table.cursorTs, builder: (column) => column);

  GeneratedColumn<String> get cursorId =>
      $composableBuilder(column: $table.cursorId, builder: (column) => column);

  GeneratedColumn<String> get exercisesCatalogEtag => $composableBuilder(
    column: $table.exercisesCatalogEtag,
    builder: (column) => column,
  );

  GeneratedColumn<String> get foodsCatalogEtag => $composableBuilder(
    column: $table.foodsCatalogEtag,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastPulledAtMs => $composableBuilder(
    column: $table.lastPulledAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastPushedAtMs => $composableBuilder(
    column: $table.lastPushedAtMs,
    builder: (column) => column,
  );
}

class $$SyncMetadataTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncMetadataTable,
          SyncMetadataData,
          $$SyncMetadataTableFilterComposer,
          $$SyncMetadataTableOrderingComposer,
          $$SyncMetadataTableAnnotationComposer,
          $$SyncMetadataTableCreateCompanionBuilder,
          $$SyncMetadataTableUpdateCompanionBuilder,
          (
            SyncMetadataData,
            BaseReferences<_$AppDatabase, $SyncMetadataTable, SyncMetadataData>,
          ),
          SyncMetadataData,
          PrefetchHooks Function()
        > {
  $$SyncMetadataTableTableManager(_$AppDatabase db, $SyncMetadataTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> streamKey = const Value.absent(),
                Value<String?> cursorTs = const Value.absent(),
                Value<String?> cursorId = const Value.absent(),
                Value<String?> exercisesCatalogEtag = const Value.absent(),
                Value<String?> foodsCatalogEtag = const Value.absent(),
                Value<int?> lastPulledAtMs = const Value.absent(),
                Value<int?> lastPushedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncMetadataCompanion(
                streamKey: streamKey,
                cursorTs: cursorTs,
                cursorId: cursorId,
                exercisesCatalogEtag: exercisesCatalogEtag,
                foodsCatalogEtag: foodsCatalogEtag,
                lastPulledAtMs: lastPulledAtMs,
                lastPushedAtMs: lastPushedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String streamKey,
                Value<String?> cursorTs = const Value.absent(),
                Value<String?> cursorId = const Value.absent(),
                Value<String?> exercisesCatalogEtag = const Value.absent(),
                Value<String?> foodsCatalogEtag = const Value.absent(),
                Value<int?> lastPulledAtMs = const Value.absent(),
                Value<int?> lastPushedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncMetadataCompanion.insert(
                streamKey: streamKey,
                cursorTs: cursorTs,
                cursorId: cursorId,
                exercisesCatalogEtag: exercisesCatalogEtag,
                foodsCatalogEtag: foodsCatalogEtag,
                lastPulledAtMs: lastPulledAtMs,
                lastPushedAtMs: lastPushedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncMetadataTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncMetadataTable,
      SyncMetadataData,
      $$SyncMetadataTableFilterComposer,
      $$SyncMetadataTableOrderingComposer,
      $$SyncMetadataTableAnnotationComposer,
      $$SyncMetadataTableCreateCompanionBuilder,
      $$SyncMetadataTableUpdateCompanionBuilder,
      (
        SyncMetadataData,
        BaseReferences<_$AppDatabase, $SyncMetadataTable, SyncMetadataData>,
      ),
      SyncMetadataData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalUsersTableTableManager get localUsers =>
      $$LocalUsersTableTableManager(_db, _db.localUsers);
  $$LocalUserPreferencesTableTableManager get localUserPreferences =>
      $$LocalUserPreferencesTableTableManager(_db, _db.localUserPreferences);
  $$LocalUserMealSlotsTableTableManager get localUserMealSlots =>
      $$LocalUserMealSlotsTableTableManager(_db, _db.localUserMealSlots);
  $$LocalNutritionGoalsTableTableManager get localNutritionGoals =>
      $$LocalNutritionGoalsTableTableManager(_db, _db.localNutritionGoals);
  $$LocalWeightEntriesTableTableManager get localWeightEntries =>
      $$LocalWeightEntriesTableTableManager(_db, _db.localWeightEntries);
  $$LocalFoodsTableTableManager get localFoods =>
      $$LocalFoodsTableTableManager(_db, _db.localFoods);
  $$LocalRecipesTableTableManager get localRecipes =>
      $$LocalRecipesTableTableManager(_db, _db.localRecipes);
  $$LocalRecipeIngredientsTableTableManager get localRecipeIngredients =>
      $$LocalRecipeIngredientsTableTableManager(
        _db,
        _db.localRecipeIngredients,
      );
  $$LocalDiaryEntriesTableTableManager get localDiaryEntries =>
      $$LocalDiaryEntriesTableTableManager(_db, _db.localDiaryEntries);
  $$LocalWaterLogsTableTableManager get localWaterLogs =>
      $$LocalWaterLogsTableTableManager(_db, _db.localWaterLogs);
  $$LocalExercisesTableTableManager get localExercises =>
      $$LocalExercisesTableTableManager(_db, _db.localExercises);
  $$LocalTrainingPlansTableTableManager get localTrainingPlans =>
      $$LocalTrainingPlansTableTableManager(_db, _db.localTrainingPlans);
  $$LocalTrainingPlanDaysTableTableManager get localTrainingPlanDays =>
      $$LocalTrainingPlanDaysTableTableManager(_db, _db.localTrainingPlanDays);
  $$LocalWorkoutTemplatesTableTableManager get localWorkoutTemplates =>
      $$LocalWorkoutTemplatesTableTableManager(_db, _db.localWorkoutTemplates);
  $$LocalWorkoutTemplateExercisesTableTableManager
  get localWorkoutTemplateExercises =>
      $$LocalWorkoutTemplateExercisesTableTableManager(
        _db,
        _db.localWorkoutTemplateExercises,
      );
  $$LocalWorkoutSessionsTableTableManager get localWorkoutSessions =>
      $$LocalWorkoutSessionsTableTableManager(_db, _db.localWorkoutSessions);
  $$LocalWorkoutSetsTableTableManager get localWorkoutSets =>
      $$LocalWorkoutSetsTableTableManager(_db, _db.localWorkoutSets);
  $$LocalPersonalRecordsTableTableManager get localPersonalRecords =>
      $$LocalPersonalRecordsTableTableManager(_db, _db.localPersonalRecords);
  $$LocalDailyActivityMetricsTableTableManager get localDailyActivityMetrics =>
      $$LocalDailyActivityMetricsTableTableManager(
        _db,
        _db.localDailyActivityMetrics,
      );
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
  $$SyncMetadataTableTableManager get syncMetadata =>
      $$SyncMetadataTableTableManager(_db, _db.syncMetadata);
}
