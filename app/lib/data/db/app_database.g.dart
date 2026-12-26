// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ExercisesTable extends Exercises
    with TableInfo<$ExercisesTable, ExerciseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  primaryMuscles = GeneratedColumn<String>(
    'primary_muscles',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($ExercisesTable.$converterprimaryMuscles);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  secondaryMuscles = GeneratedColumn<String>(
    'secondary_muscles',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($ExercisesTable.$convertersecondaryMuscles);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> equipment =
      GeneratedColumn<String>(
        'equipment',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($ExercisesTable.$converterequipment);
  static const VerificationMeta _videoUrlMeta = const VerificationMeta(
    'videoUrl',
  );
  @override
  late final GeneratedColumn<String> videoUrl = GeneratedColumn<String>(
    'video_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  substitutionIds = GeneratedColumn<String>(
    'substitution_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($ExercisesTable.$convertersubstitutionIds);
  @override
  late final GeneratedColumnWithTypeConverter<SetInputMode?, String> inputMode =
      GeneratedColumn<String>(
        'input_mode',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<SetInputMode?>($ExercisesTable.$converterinputModen);
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ExerciseSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('program'),
      ).withConverter<ExerciseSource>($ExercisesTable.$convertersource);
  static const VerificationMeta _libraryIdMeta = const VerificationMeta(
    'libraryId',
  );
  @override
  late final GeneratedColumn<String> libraryId = GeneratedColumn<String>(
    'library_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  instructions = GeneratedColumn<String>(
    'instructions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<String>>($ExercisesTable.$converterinstructions);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    primaryMuscles,
    secondaryMuscles,
    equipment,
    videoUrl,
    note,
    substitutionIds,
    inputMode,
    isCustom,
    isArchived,
    source,
    libraryId,
    instructions,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('video_url')) {
      context.handle(
        _videoUrlMeta,
        videoUrl.isAcceptableOrUnknown(data['video_url']!, _videoUrlMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('library_id')) {
      context.handle(
        _libraryIdMeta,
        libraryId.isAcceptableOrUnknown(data['library_id']!, _libraryIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExerciseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      primaryMuscles: $ExercisesTable.$converterprimaryMuscles.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}primary_muscles'],
        )!,
      ),
      secondaryMuscles: $ExercisesTable.$convertersecondaryMuscles.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}secondary_muscles'],
        )!,
      ),
      equipment: $ExercisesTable.$converterequipment.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}equipment'],
        )!,
      ),
      videoUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_url'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      substitutionIds: $ExercisesTable.$convertersubstitutionIds.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}substitution_ids'],
        )!,
      ),
      inputMode: $ExercisesTable.$converterinputModen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}input_mode'],
        ),
      ),
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      source: $ExercisesTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      libraryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}library_id'],
      ),
      instructions: $ExercisesTable.$converterinstructions.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}instructions'],
        )!,
      ),
    );
  }

  @override
  $ExercisesTable createAlias(String alias) {
    return $ExercisesTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterprimaryMuscles =
      const StringListConverter();
  static TypeConverter<List<String>, String> $convertersecondaryMuscles =
      const StringListConverter();
  static TypeConverter<List<String>, String> $converterequipment =
      const StringListConverter();
  static TypeConverter<List<String>, String> $convertersubstitutionIds =
      const StringListConverter();
  static JsonTypeConverter2<SetInputMode, String, String> $converterinputMode =
      const EnumNameConverter<SetInputMode>(SetInputMode.values);
  static JsonTypeConverter2<SetInputMode?, String?, String?>
  $converterinputModen = JsonTypeConverter2.asNullable($converterinputMode);
  static JsonTypeConverter2<ExerciseSource, String, String> $convertersource =
      const EnumNameConverter<ExerciseSource>(ExerciseSource.values);
  static TypeConverter<List<String>, String> $converterinstructions =
      const StringListConverter();
}

class ExerciseRow extends DataClass implements Insertable<ExerciseRow> {
  final String id;
  final String name;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final List<String> equipment;
  final String? videoUrl;
  final String? note;
  final List<String> substitutionIds;

  /// How its sets are recorded by default; `null` is weight and reps.
  final SetInputMode? inputMode;

  /// Made by the lifter, who may edit and delete it.
  final bool isCustom;

  /// Deleted by the lifter, kept for the workouts that refer to it.
  final bool isArchived;

  /// Where it comes from. One of the lifter's own also has [isCustom].
  final ExerciseSource source;

  /// The library exercise it is or was matched to: the id the bundled
  /// library gives it.
  final String? libraryId;

  /// How to do it, step by step.
  final List<String> instructions;
  const ExerciseRow({
    required this.id,
    required this.name,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.equipment,
    this.videoUrl,
    this.note,
    required this.substitutionIds,
    this.inputMode,
    required this.isCustom,
    required this.isArchived,
    required this.source,
    this.libraryId,
    required this.instructions,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    {
      map['primary_muscles'] = Variable<String>(
        $ExercisesTable.$converterprimaryMuscles.toSql(primaryMuscles),
      );
    }
    {
      map['secondary_muscles'] = Variable<String>(
        $ExercisesTable.$convertersecondaryMuscles.toSql(secondaryMuscles),
      );
    }
    {
      map['equipment'] = Variable<String>(
        $ExercisesTable.$converterequipment.toSql(equipment),
      );
    }
    if (!nullToAbsent || videoUrl != null) {
      map['video_url'] = Variable<String>(videoUrl);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    {
      map['substitution_ids'] = Variable<String>(
        $ExercisesTable.$convertersubstitutionIds.toSql(substitutionIds),
      );
    }
    if (!nullToAbsent || inputMode != null) {
      map['input_mode'] = Variable<String>(
        $ExercisesTable.$converterinputModen.toSql(inputMode),
      );
    }
    map['is_custom'] = Variable<bool>(isCustom);
    map['is_archived'] = Variable<bool>(isArchived);
    {
      map['source'] = Variable<String>(
        $ExercisesTable.$convertersource.toSql(source),
      );
    }
    if (!nullToAbsent || libraryId != null) {
      map['library_id'] = Variable<String>(libraryId);
    }
    {
      map['instructions'] = Variable<String>(
        $ExercisesTable.$converterinstructions.toSql(instructions),
      );
    }
    return map;
  }

  ExercisesCompanion toCompanion(bool nullToAbsent) {
    return ExercisesCompanion(
      id: Value(id),
      name: Value(name),
      primaryMuscles: Value(primaryMuscles),
      secondaryMuscles: Value(secondaryMuscles),
      equipment: Value(equipment),
      videoUrl: videoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(videoUrl),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      substitutionIds: Value(substitutionIds),
      inputMode: inputMode == null && nullToAbsent
          ? const Value.absent()
          : Value(inputMode),
      isCustom: Value(isCustom),
      isArchived: Value(isArchived),
      source: Value(source),
      libraryId: libraryId == null && nullToAbsent
          ? const Value.absent()
          : Value(libraryId),
      instructions: Value(instructions),
    );
  }

  factory ExerciseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      primaryMuscles: serializer.fromJson<List<String>>(json['primaryMuscles']),
      secondaryMuscles: serializer.fromJson<List<String>>(
        json['secondaryMuscles'],
      ),
      equipment: serializer.fromJson<List<String>>(json['equipment']),
      videoUrl: serializer.fromJson<String?>(json['videoUrl']),
      note: serializer.fromJson<String?>(json['note']),
      substitutionIds: serializer.fromJson<List<String>>(
        json['substitutionIds'],
      ),
      inputMode: $ExercisesTable.$converterinputModen.fromJson(
        serializer.fromJson<String?>(json['inputMode']),
      ),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      source: $ExercisesTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      libraryId: serializer.fromJson<String?>(json['libraryId']),
      instructions: serializer.fromJson<List<String>>(json['instructions']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'primaryMuscles': serializer.toJson<List<String>>(primaryMuscles),
      'secondaryMuscles': serializer.toJson<List<String>>(secondaryMuscles),
      'equipment': serializer.toJson<List<String>>(equipment),
      'videoUrl': serializer.toJson<String?>(videoUrl),
      'note': serializer.toJson<String?>(note),
      'substitutionIds': serializer.toJson<List<String>>(substitutionIds),
      'inputMode': serializer.toJson<String?>(
        $ExercisesTable.$converterinputModen.toJson(inputMode),
      ),
      'isCustom': serializer.toJson<bool>(isCustom),
      'isArchived': serializer.toJson<bool>(isArchived),
      'source': serializer.toJson<String>(
        $ExercisesTable.$convertersource.toJson(source),
      ),
      'libraryId': serializer.toJson<String?>(libraryId),
      'instructions': serializer.toJson<List<String>>(instructions),
    };
  }

  ExerciseRow copyWith({
    String? id,
    String? name,
    List<String>? primaryMuscles,
    List<String>? secondaryMuscles,
    List<String>? equipment,
    Value<String?> videoUrl = const Value.absent(),
    Value<String?> note = const Value.absent(),
    List<String>? substitutionIds,
    Value<SetInputMode?> inputMode = const Value.absent(),
    bool? isCustom,
    bool? isArchived,
    ExerciseSource? source,
    Value<String?> libraryId = const Value.absent(),
    List<String>? instructions,
  }) => ExerciseRow(
    id: id ?? this.id,
    name: name ?? this.name,
    primaryMuscles: primaryMuscles ?? this.primaryMuscles,
    secondaryMuscles: secondaryMuscles ?? this.secondaryMuscles,
    equipment: equipment ?? this.equipment,
    videoUrl: videoUrl.present ? videoUrl.value : this.videoUrl,
    note: note.present ? note.value : this.note,
    substitutionIds: substitutionIds ?? this.substitutionIds,
    inputMode: inputMode.present ? inputMode.value : this.inputMode,
    isCustom: isCustom ?? this.isCustom,
    isArchived: isArchived ?? this.isArchived,
    source: source ?? this.source,
    libraryId: libraryId.present ? libraryId.value : this.libraryId,
    instructions: instructions ?? this.instructions,
  );
  ExerciseRow copyWithCompanion(ExercisesCompanion data) {
    return ExerciseRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      primaryMuscles: data.primaryMuscles.present
          ? data.primaryMuscles.value
          : this.primaryMuscles,
      secondaryMuscles: data.secondaryMuscles.present
          ? data.secondaryMuscles.value
          : this.secondaryMuscles,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      videoUrl: data.videoUrl.present ? data.videoUrl.value : this.videoUrl,
      note: data.note.present ? data.note.value : this.note,
      substitutionIds: data.substitutionIds.present
          ? data.substitutionIds.value
          : this.substitutionIds,
      inputMode: data.inputMode.present ? data.inputMode.value : this.inputMode,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      source: data.source.present ? data.source.value : this.source,
      libraryId: data.libraryId.present ? data.libraryId.value : this.libraryId,
      instructions: data.instructions.present
          ? data.instructions.value
          : this.instructions,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('primaryMuscles: $primaryMuscles, ')
          ..write('secondaryMuscles: $secondaryMuscles, ')
          ..write('equipment: $equipment, ')
          ..write('videoUrl: $videoUrl, ')
          ..write('note: $note, ')
          ..write('substitutionIds: $substitutionIds, ')
          ..write('inputMode: $inputMode, ')
          ..write('isCustom: $isCustom, ')
          ..write('isArchived: $isArchived, ')
          ..write('source: $source, ')
          ..write('libraryId: $libraryId, ')
          ..write('instructions: $instructions')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    primaryMuscles,
    secondaryMuscles,
    equipment,
    videoUrl,
    note,
    substitutionIds,
    inputMode,
    isCustom,
    isArchived,
    source,
    libraryId,
    instructions,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.primaryMuscles == this.primaryMuscles &&
          other.secondaryMuscles == this.secondaryMuscles &&
          other.equipment == this.equipment &&
          other.videoUrl == this.videoUrl &&
          other.note == this.note &&
          other.substitutionIds == this.substitutionIds &&
          other.inputMode == this.inputMode &&
          other.isCustom == this.isCustom &&
          other.isArchived == this.isArchived &&
          other.source == this.source &&
          other.libraryId == this.libraryId &&
          other.instructions == this.instructions);
}

class ExercisesCompanion extends UpdateCompanion<ExerciseRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<List<String>> primaryMuscles;
  final Value<List<String>> secondaryMuscles;
  final Value<List<String>> equipment;
  final Value<String?> videoUrl;
  final Value<String?> note;
  final Value<List<String>> substitutionIds;
  final Value<SetInputMode?> inputMode;
  final Value<bool> isCustom;
  final Value<bool> isArchived;
  final Value<ExerciseSource> source;
  final Value<String?> libraryId;
  final Value<List<String>> instructions;
  final Value<int> rowid;
  const ExercisesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.primaryMuscles = const Value.absent(),
    this.secondaryMuscles = const Value.absent(),
    this.equipment = const Value.absent(),
    this.videoUrl = const Value.absent(),
    this.note = const Value.absent(),
    this.substitutionIds = const Value.absent(),
    this.inputMode = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.source = const Value.absent(),
    this.libraryId = const Value.absent(),
    this.instructions = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExercisesCompanion.insert({
    required String id,
    required String name,
    required List<String> primaryMuscles,
    required List<String> secondaryMuscles,
    required List<String> equipment,
    this.videoUrl = const Value.absent(),
    this.note = const Value.absent(),
    required List<String> substitutionIds,
    this.inputMode = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.source = const Value.absent(),
    this.libraryId = const Value.absent(),
    this.instructions = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       primaryMuscles = Value(primaryMuscles),
       secondaryMuscles = Value(secondaryMuscles),
       equipment = Value(equipment),
       substitutionIds = Value(substitutionIds);
  static Insertable<ExerciseRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? primaryMuscles,
    Expression<String>? secondaryMuscles,
    Expression<String>? equipment,
    Expression<String>? videoUrl,
    Expression<String>? note,
    Expression<String>? substitutionIds,
    Expression<String>? inputMode,
    Expression<bool>? isCustom,
    Expression<bool>? isArchived,
    Expression<String>? source,
    Expression<String>? libraryId,
    Expression<String>? instructions,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (primaryMuscles != null) 'primary_muscles': primaryMuscles,
      if (secondaryMuscles != null) 'secondary_muscles': secondaryMuscles,
      if (equipment != null) 'equipment': equipment,
      if (videoUrl != null) 'video_url': videoUrl,
      if (note != null) 'note': note,
      if (substitutionIds != null) 'substitution_ids': substitutionIds,
      if (inputMode != null) 'input_mode': inputMode,
      if (isCustom != null) 'is_custom': isCustom,
      if (isArchived != null) 'is_archived': isArchived,
      if (source != null) 'source': source,
      if (libraryId != null) 'library_id': libraryId,
      if (instructions != null) 'instructions': instructions,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExercisesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<List<String>>? primaryMuscles,
    Value<List<String>>? secondaryMuscles,
    Value<List<String>>? equipment,
    Value<String?>? videoUrl,
    Value<String?>? note,
    Value<List<String>>? substitutionIds,
    Value<SetInputMode?>? inputMode,
    Value<bool>? isCustom,
    Value<bool>? isArchived,
    Value<ExerciseSource>? source,
    Value<String?>? libraryId,
    Value<List<String>>? instructions,
    Value<int>? rowid,
  }) {
    return ExercisesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      primaryMuscles: primaryMuscles ?? this.primaryMuscles,
      secondaryMuscles: secondaryMuscles ?? this.secondaryMuscles,
      equipment: equipment ?? this.equipment,
      videoUrl: videoUrl ?? this.videoUrl,
      note: note ?? this.note,
      substitutionIds: substitutionIds ?? this.substitutionIds,
      inputMode: inputMode ?? this.inputMode,
      isCustom: isCustom ?? this.isCustom,
      isArchived: isArchived ?? this.isArchived,
      source: source ?? this.source,
      libraryId: libraryId ?? this.libraryId,
      instructions: instructions ?? this.instructions,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (primaryMuscles.present) {
      map['primary_muscles'] = Variable<String>(
        $ExercisesTable.$converterprimaryMuscles.toSql(primaryMuscles.value),
      );
    }
    if (secondaryMuscles.present) {
      map['secondary_muscles'] = Variable<String>(
        $ExercisesTable.$convertersecondaryMuscles.toSql(
          secondaryMuscles.value,
        ),
      );
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(
        $ExercisesTable.$converterequipment.toSql(equipment.value),
      );
    }
    if (videoUrl.present) {
      map['video_url'] = Variable<String>(videoUrl.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (substitutionIds.present) {
      map['substitution_ids'] = Variable<String>(
        $ExercisesTable.$convertersubstitutionIds.toSql(substitutionIds.value),
      );
    }
    if (inputMode.present) {
      map['input_mode'] = Variable<String>(
        $ExercisesTable.$converterinputModen.toSql(inputMode.value),
      );
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $ExercisesTable.$convertersource.toSql(source.value),
      );
    }
    if (libraryId.present) {
      map['library_id'] = Variable<String>(libraryId.value);
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(
        $ExercisesTable.$converterinstructions.toSql(instructions.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExercisesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('primaryMuscles: $primaryMuscles, ')
          ..write('secondaryMuscles: $secondaryMuscles, ')
          ..write('equipment: $equipment, ')
          ..write('videoUrl: $videoUrl, ')
          ..write('note: $note, ')
          ..write('substitutionIds: $substitutionIds, ')
          ..write('inputMode: $inputMode, ')
          ..write('isCustom: $isCustom, ')
          ..write('isArchived: $isArchived, ')
          ..write('source: $source, ')
          ..write('libraryId: $libraryId, ')
          ..write('instructions: $instructions, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProgramsTable extends Programs
    with TableInfo<$ProgramsTable, ProgramRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgramsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _documentMeta = const VerificationMeta(
    'document',
  );
  @override
  late final GeneratedColumn<String> document = GeneratedColumn<String>(
    'document',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalMeta = const VerificationMeta(
    'original',
  );
  @override
  late final GeneratedColumn<String> original = GeneratedColumn<String>(
    'original',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, document, original];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'programs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProgramRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('document')) {
      context.handle(
        _documentMeta,
        document.isAcceptableOrUnknown(data['document']!, _documentMeta),
      );
    } else if (isInserting) {
      context.missing(_documentMeta);
    }
    if (data.containsKey('original')) {
      context.handle(
        _originalMeta,
        original.isAcceptableOrUnknown(data['original']!, _originalMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProgramRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProgramRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      document: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document'],
      )!,
      original: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original'],
      ),
    );
  }

  @override
  $ProgramsTable createAlias(String alias) {
    return $ProgramsTable(attachedDatabase, alias);
  }
}

class ProgramRow extends DataClass implements Insertable<ProgramRow> {
  final String id;
  final String name;
  final String document;

  /// The document as it was brought in, kept so the lifter's edits can be
  /// taken back; `null` for a program the lifter made.
  final String? original;
  const ProgramRow({
    required this.id,
    required this.name,
    required this.document,
    this.original,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['document'] = Variable<String>(document);
    if (!nullToAbsent || original != null) {
      map['original'] = Variable<String>(original);
    }
    return map;
  }

  ProgramsCompanion toCompanion(bool nullToAbsent) {
    return ProgramsCompanion(
      id: Value(id),
      name: Value(name),
      document: Value(document),
      original: original == null && nullToAbsent
          ? const Value.absent()
          : Value(original),
    );
  }

  factory ProgramRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProgramRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      document: serializer.fromJson<String>(json['document']),
      original: serializer.fromJson<String?>(json['original']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'document': serializer.toJson<String>(document),
      'original': serializer.toJson<String?>(original),
    };
  }

  ProgramRow copyWith({
    String? id,
    String? name,
    String? document,
    Value<String?> original = const Value.absent(),
  }) => ProgramRow(
    id: id ?? this.id,
    name: name ?? this.name,
    document: document ?? this.document,
    original: original.present ? original.value : this.original,
  );
  ProgramRow copyWithCompanion(ProgramsCompanion data) {
    return ProgramRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      document: data.document.present ? data.document.value : this.document,
      original: data.original.present ? data.original.value : this.original,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProgramRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('document: $document, ')
          ..write('original: $original')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, document, original);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProgramRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.document == this.document &&
          other.original == this.original);
}

class ProgramsCompanion extends UpdateCompanion<ProgramRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> document;
  final Value<String?> original;
  final Value<int> rowid;
  const ProgramsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.document = const Value.absent(),
    this.original = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProgramsCompanion.insert({
    required String id,
    required String name,
    required String document,
    this.original = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       document = Value(document);
  static Insertable<ProgramRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? document,
    Expression<String>? original,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (document != null) 'document': document,
      if (original != null) 'original': original,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProgramsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? document,
    Value<String?>? original,
    Value<int>? rowid,
  }) {
    return ProgramsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      document: document ?? this.document,
      original: original ?? this.original,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (document.present) {
      map['document'] = Variable<String>(document.value);
    }
    if (original.present) {
      map['original'] = Variable<String>(original.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProgramsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('document: $document, ')
          ..write('original: $original, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProgramRunsTable extends ProgramRuns
    with TableInfo<$ProgramRunsTable, ProgramRunRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgramRunsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _programIdMeta = const VerificationMeta(
    'programId',
  );
  @override
  late final GeneratedColumn<String> programId = GeneratedColumn<String>(
    'program_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES programs (id)',
    ),
  );
  static const VerificationMeta _cycleMeta = const VerificationMeta('cycle');
  @override
  late final GeneratedColumn<int> cycle = GeneratedColumn<int>(
    'cycle',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta(
    'pausedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pausedAt = GeneratedColumn<DateTime>(
    'paused_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextWeekNumberMeta = const VerificationMeta(
    'nextWeekNumber',
  );
  @override
  late final GeneratedColumn<int> nextWeekNumber = GeneratedColumn<int>(
    'next_week_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextDayIdMeta = const VerificationMeta(
    'nextDayId',
  );
  @override
  late final GeneratedColumn<String> nextDayId = GeneratedColumn<String>(
    'next_day_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextSetAtMeta = const VerificationMeta(
    'nextSetAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextSetAt = GeneratedColumn<DateTime>(
    'next_set_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _skippedDaysMeta = const VerificationMeta(
    'skippedDays',
  );
  @override
  late final GeneratedColumn<String> skippedDays = GeneratedColumn<String>(
    'skipped_days',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    programId,
    cycle,
    isActive,
    startedAt,
    pausedAt,
    nextWeekNumber,
    nextDayId,
    nextSetAt,
    skippedDays,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'program_runs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProgramRunRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('program_id')) {
      context.handle(
        _programIdMeta,
        programId.isAcceptableOrUnknown(data['program_id']!, _programIdMeta),
      );
    } else if (isInserting) {
      context.missing(_programIdMeta);
    }
    if (data.containsKey('cycle')) {
      context.handle(
        _cycleMeta,
        cycle.isAcceptableOrUnknown(data['cycle']!, _cycleMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    } else if (isInserting) {
      context.missing(_isActiveMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('paused_at')) {
      context.handle(
        _pausedAtMeta,
        pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta),
      );
    }
    if (data.containsKey('next_week_number')) {
      context.handle(
        _nextWeekNumberMeta,
        nextWeekNumber.isAcceptableOrUnknown(
          data['next_week_number']!,
          _nextWeekNumberMeta,
        ),
      );
    }
    if (data.containsKey('next_day_id')) {
      context.handle(
        _nextDayIdMeta,
        nextDayId.isAcceptableOrUnknown(data['next_day_id']!, _nextDayIdMeta),
      );
    }
    if (data.containsKey('next_set_at')) {
      context.handle(
        _nextSetAtMeta,
        nextSetAt.isAcceptableOrUnknown(data['next_set_at']!, _nextSetAtMeta),
      );
    }
    if (data.containsKey('skipped_days')) {
      context.handle(
        _skippedDaysMeta,
        skippedDays.isAcceptableOrUnknown(
          data['skipped_days']!,
          _skippedDaysMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {programId};
  @override
  ProgramRunRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProgramRunRow(
      programId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}program_id'],
      )!,
      cycle: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      pausedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paused_at'],
      ),
      nextWeekNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_week_number'],
      ),
      nextDayId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_day_id'],
      ),
      nextSetAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_set_at'],
      ),
      skippedDays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skipped_days'],
      )!,
    );
  }

  @override
  $ProgramRunsTable createAlias(String alias) {
    return $ProgramRunsTable(attachedDatabase, alias);
  }
}

class ProgramRunRow extends DataClass implements Insertable<ProgramRunRow> {
  final String programId;
  final int cycle;
  final bool isActive;
  final DateTime startedAt;
  final DateTime? pausedAt;

  /// The day the lifter moved "up next" to and when they did; all three
  /// are `null` while the run follows what was trained last.
  final int? nextWeekNumber;
  final String? nextDayId;
  final DateTime? nextSetAt;

  /// Days the lifter skipped, of every cycle, as the JSON list
  /// `skipped_days` syncs (schema 35, ADR 0007).
  final String skippedDays;
  const ProgramRunRow({
    required this.programId,
    required this.cycle,
    required this.isActive,
    required this.startedAt,
    this.pausedAt,
    this.nextWeekNumber,
    this.nextDayId,
    this.nextSetAt,
    required this.skippedDays,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['program_id'] = Variable<String>(programId);
    map['cycle'] = Variable<int>(cycle);
    map['is_active'] = Variable<bool>(isActive);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || pausedAt != null) {
      map['paused_at'] = Variable<DateTime>(pausedAt);
    }
    if (!nullToAbsent || nextWeekNumber != null) {
      map['next_week_number'] = Variable<int>(nextWeekNumber);
    }
    if (!nullToAbsent || nextDayId != null) {
      map['next_day_id'] = Variable<String>(nextDayId);
    }
    if (!nullToAbsent || nextSetAt != null) {
      map['next_set_at'] = Variable<DateTime>(nextSetAt);
    }
    map['skipped_days'] = Variable<String>(skippedDays);
    return map;
  }

  ProgramRunsCompanion toCompanion(bool nullToAbsent) {
    return ProgramRunsCompanion(
      programId: Value(programId),
      cycle: Value(cycle),
      isActive: Value(isActive),
      startedAt: Value(startedAt),
      pausedAt: pausedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedAt),
      nextWeekNumber: nextWeekNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(nextWeekNumber),
      nextDayId: nextDayId == null && nullToAbsent
          ? const Value.absent()
          : Value(nextDayId),
      nextSetAt: nextSetAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextSetAt),
      skippedDays: Value(skippedDays),
    );
  }

  factory ProgramRunRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProgramRunRow(
      programId: serializer.fromJson<String>(json['programId']),
      cycle: serializer.fromJson<int>(json['cycle']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      pausedAt: serializer.fromJson<DateTime?>(json['pausedAt']),
      nextWeekNumber: serializer.fromJson<int?>(json['nextWeekNumber']),
      nextDayId: serializer.fromJson<String?>(json['nextDayId']),
      nextSetAt: serializer.fromJson<DateTime?>(json['nextSetAt']),
      skippedDays: serializer.fromJson<String>(json['skippedDays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'programId': serializer.toJson<String>(programId),
      'cycle': serializer.toJson<int>(cycle),
      'isActive': serializer.toJson<bool>(isActive),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'pausedAt': serializer.toJson<DateTime?>(pausedAt),
      'nextWeekNumber': serializer.toJson<int?>(nextWeekNumber),
      'nextDayId': serializer.toJson<String?>(nextDayId),
      'nextSetAt': serializer.toJson<DateTime?>(nextSetAt),
      'skippedDays': serializer.toJson<String>(skippedDays),
    };
  }

  ProgramRunRow copyWith({
    String? programId,
    int? cycle,
    bool? isActive,
    DateTime? startedAt,
    Value<DateTime?> pausedAt = const Value.absent(),
    Value<int?> nextWeekNumber = const Value.absent(),
    Value<String?> nextDayId = const Value.absent(),
    Value<DateTime?> nextSetAt = const Value.absent(),
    String? skippedDays,
  }) => ProgramRunRow(
    programId: programId ?? this.programId,
    cycle: cycle ?? this.cycle,
    isActive: isActive ?? this.isActive,
    startedAt: startedAt ?? this.startedAt,
    pausedAt: pausedAt.present ? pausedAt.value : this.pausedAt,
    nextWeekNumber: nextWeekNumber.present
        ? nextWeekNumber.value
        : this.nextWeekNumber,
    nextDayId: nextDayId.present ? nextDayId.value : this.nextDayId,
    nextSetAt: nextSetAt.present ? nextSetAt.value : this.nextSetAt,
    skippedDays: skippedDays ?? this.skippedDays,
  );
  ProgramRunRow copyWithCompanion(ProgramRunsCompanion data) {
    return ProgramRunRow(
      programId: data.programId.present ? data.programId.value : this.programId,
      cycle: data.cycle.present ? data.cycle.value : this.cycle,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      pausedAt: data.pausedAt.present ? data.pausedAt.value : this.pausedAt,
      nextWeekNumber: data.nextWeekNumber.present
          ? data.nextWeekNumber.value
          : this.nextWeekNumber,
      nextDayId: data.nextDayId.present ? data.nextDayId.value : this.nextDayId,
      nextSetAt: data.nextSetAt.present ? data.nextSetAt.value : this.nextSetAt,
      skippedDays: data.skippedDays.present
          ? data.skippedDays.value
          : this.skippedDays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProgramRunRow(')
          ..write('programId: $programId, ')
          ..write('cycle: $cycle, ')
          ..write('isActive: $isActive, ')
          ..write('startedAt: $startedAt, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('nextWeekNumber: $nextWeekNumber, ')
          ..write('nextDayId: $nextDayId, ')
          ..write('nextSetAt: $nextSetAt, ')
          ..write('skippedDays: $skippedDays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    programId,
    cycle,
    isActive,
    startedAt,
    pausedAt,
    nextWeekNumber,
    nextDayId,
    nextSetAt,
    skippedDays,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProgramRunRow &&
          other.programId == this.programId &&
          other.cycle == this.cycle &&
          other.isActive == this.isActive &&
          other.startedAt == this.startedAt &&
          other.pausedAt == this.pausedAt &&
          other.nextWeekNumber == this.nextWeekNumber &&
          other.nextDayId == this.nextDayId &&
          other.nextSetAt == this.nextSetAt &&
          other.skippedDays == this.skippedDays);
}

class ProgramRunsCompanion extends UpdateCompanion<ProgramRunRow> {
  final Value<String> programId;
  final Value<int> cycle;
  final Value<bool> isActive;
  final Value<DateTime> startedAt;
  final Value<DateTime?> pausedAt;
  final Value<int?> nextWeekNumber;
  final Value<String?> nextDayId;
  final Value<DateTime?> nextSetAt;
  final Value<String> skippedDays;
  final Value<int> rowid;
  const ProgramRunsCompanion({
    this.programId = const Value.absent(),
    this.cycle = const Value.absent(),
    this.isActive = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.nextWeekNumber = const Value.absent(),
    this.nextDayId = const Value.absent(),
    this.nextSetAt = const Value.absent(),
    this.skippedDays = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProgramRunsCompanion.insert({
    required String programId,
    required int cycle,
    required bool isActive,
    required DateTime startedAt,
    this.pausedAt = const Value.absent(),
    this.nextWeekNumber = const Value.absent(),
    this.nextDayId = const Value.absent(),
    this.nextSetAt = const Value.absent(),
    this.skippedDays = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : programId = Value(programId),
       cycle = Value(cycle),
       isActive = Value(isActive),
       startedAt = Value(startedAt);
  static Insertable<ProgramRunRow> custom({
    Expression<String>? programId,
    Expression<int>? cycle,
    Expression<bool>? isActive,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? pausedAt,
    Expression<int>? nextWeekNumber,
    Expression<String>? nextDayId,
    Expression<DateTime>? nextSetAt,
    Expression<String>? skippedDays,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (programId != null) 'program_id': programId,
      if (cycle != null) 'cycle': cycle,
      if (isActive != null) 'is_active': isActive,
      if (startedAt != null) 'started_at': startedAt,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (nextWeekNumber != null) 'next_week_number': nextWeekNumber,
      if (nextDayId != null) 'next_day_id': nextDayId,
      if (nextSetAt != null) 'next_set_at': nextSetAt,
      if (skippedDays != null) 'skipped_days': skippedDays,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProgramRunsCompanion copyWith({
    Value<String>? programId,
    Value<int>? cycle,
    Value<bool>? isActive,
    Value<DateTime>? startedAt,
    Value<DateTime?>? pausedAt,
    Value<int?>? nextWeekNumber,
    Value<String?>? nextDayId,
    Value<DateTime?>? nextSetAt,
    Value<String>? skippedDays,
    Value<int>? rowid,
  }) {
    return ProgramRunsCompanion(
      programId: programId ?? this.programId,
      cycle: cycle ?? this.cycle,
      isActive: isActive ?? this.isActive,
      startedAt: startedAt ?? this.startedAt,
      pausedAt: pausedAt ?? this.pausedAt,
      nextWeekNumber: nextWeekNumber ?? this.nextWeekNumber,
      nextDayId: nextDayId ?? this.nextDayId,
      nextSetAt: nextSetAt ?? this.nextSetAt,
      skippedDays: skippedDays ?? this.skippedDays,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (programId.present) {
      map['program_id'] = Variable<String>(programId.value);
    }
    if (cycle.present) {
      map['cycle'] = Variable<int>(cycle.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<DateTime>(pausedAt.value);
    }
    if (nextWeekNumber.present) {
      map['next_week_number'] = Variable<int>(nextWeekNumber.value);
    }
    if (nextDayId.present) {
      map['next_day_id'] = Variable<String>(nextDayId.value);
    }
    if (nextSetAt.present) {
      map['next_set_at'] = Variable<DateTime>(nextSetAt.value);
    }
    if (skippedDays.present) {
      map['skipped_days'] = Variable<String>(skippedDays.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProgramRunsCompanion(')
          ..write('programId: $programId, ')
          ..write('cycle: $cycle, ')
          ..write('isActive: $isActive, ')
          ..write('startedAt: $startedAt, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('nextWeekNumber: $nextWeekNumber, ')
          ..write('nextDayId: $nextDayId, ')
          ..write('nextSetAt: $nextSetAt, ')
          ..write('skippedDays: $skippedDays, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SlotChangesTable extends SlotChanges
    with TableInfo<$SlotChangesTable, SlotChangeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SlotChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _programIdMeta = const VerificationMeta(
    'programId',
  );
  @override
  late final GeneratedColumn<String> programId = GeneratedColumn<String>(
    'program_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES programs (id)',
    ),
  );
  static const VerificationMeta _slotIdMeta = const VerificationMeta('slotId');
  @override
  late final GeneratedColumn<String> slotId = GeneratedColumn<String>(
    'slot_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cycleMeta = const VerificationMeta('cycle');
  @override
  late final GeneratedColumn<int> cycle = GeneratedColumn<int>(
    'cycle',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekNumberMeta = const VerificationMeta(
    'weekNumber',
  );
  @override
  late final GeneratedColumn<int> weekNumber = GeneratedColumn<int>(
    'week_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayIdMeta = const VerificationMeta('dayId');
  @override
  late final GeneratedColumn<String> dayId = GeneratedColumn<String>(
    'day_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _patchMeta = const VerificationMeta('patch');
  @override
  late final GeneratedColumn<String> patch = GeneratedColumn<String>(
    'patch',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _changedAtMeta = const VerificationMeta(
    'changedAt',
  );
  @override
  late final GeneratedColumn<DateTime> changedAt = GeneratedColumn<DateTime>(
    'changed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    programId,
    slotId,
    cycle,
    weekNumber,
    dayId,
    patch,
    changedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'slot_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<SlotChangeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('program_id')) {
      context.handle(
        _programIdMeta,
        programId.isAcceptableOrUnknown(data['program_id']!, _programIdMeta),
      );
    } else if (isInserting) {
      context.missing(_programIdMeta);
    }
    if (data.containsKey('slot_id')) {
      context.handle(
        _slotIdMeta,
        slotId.isAcceptableOrUnknown(data['slot_id']!, _slotIdMeta),
      );
    } else if (isInserting) {
      context.missing(_slotIdMeta);
    }
    if (data.containsKey('cycle')) {
      context.handle(
        _cycleMeta,
        cycle.isAcceptableOrUnknown(data['cycle']!, _cycleMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleMeta);
    }
    if (data.containsKey('week_number')) {
      context.handle(
        _weekNumberMeta,
        weekNumber.isAcceptableOrUnknown(data['week_number']!, _weekNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_weekNumberMeta);
    }
    if (data.containsKey('day_id')) {
      context.handle(
        _dayIdMeta,
        dayId.isAcceptableOrUnknown(data['day_id']!, _dayIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dayIdMeta);
    }
    if (data.containsKey('patch')) {
      context.handle(
        _patchMeta,
        patch.isAcceptableOrUnknown(data['patch']!, _patchMeta),
      );
    }
    if (data.containsKey('changed_at')) {
      context.handle(
        _changedAtMeta,
        changedAt.isAcceptableOrUnknown(data['changed_at']!, _changedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SlotChangeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SlotChangeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      programId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}program_id'],
      )!,
      slotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot_id'],
      )!,
      cycle: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle'],
      )!,
      weekNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_number'],
      )!,
      dayId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_id'],
      )!,
      patch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patch'],
      ),
      changedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}changed_at'],
      ),
    );
  }

  @override
  $SlotChangesTable createAlias(String alias) {
    return $SlotChangesTable(attachedDatabase, alias);
  }
}

class SlotChangeRow extends DataClass implements Insertable<SlotChangeRow> {
  final String id;
  final String programId;
  final String slotId;
  final int cycle;
  final int weekNumber;
  final String dayId;

  /// JSON merge patch; `null` goes back to the program's own plan.
  final String? patch;
  final DateTime? changedAt;
  const SlotChangeRow({
    required this.id,
    required this.programId,
    required this.slotId,
    required this.cycle,
    required this.weekNumber,
    required this.dayId,
    this.patch,
    this.changedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['program_id'] = Variable<String>(programId);
    map['slot_id'] = Variable<String>(slotId);
    map['cycle'] = Variable<int>(cycle);
    map['week_number'] = Variable<int>(weekNumber);
    map['day_id'] = Variable<String>(dayId);
    if (!nullToAbsent || patch != null) {
      map['patch'] = Variable<String>(patch);
    }
    if (!nullToAbsent || changedAt != null) {
      map['changed_at'] = Variable<DateTime>(changedAt);
    }
    return map;
  }

  SlotChangesCompanion toCompanion(bool nullToAbsent) {
    return SlotChangesCompanion(
      id: Value(id),
      programId: Value(programId),
      slotId: Value(slotId),
      cycle: Value(cycle),
      weekNumber: Value(weekNumber),
      dayId: Value(dayId),
      patch: patch == null && nullToAbsent
          ? const Value.absent()
          : Value(patch),
      changedAt: changedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(changedAt),
    );
  }

  factory SlotChangeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SlotChangeRow(
      id: serializer.fromJson<String>(json['id']),
      programId: serializer.fromJson<String>(json['programId']),
      slotId: serializer.fromJson<String>(json['slotId']),
      cycle: serializer.fromJson<int>(json['cycle']),
      weekNumber: serializer.fromJson<int>(json['weekNumber']),
      dayId: serializer.fromJson<String>(json['dayId']),
      patch: serializer.fromJson<String?>(json['patch']),
      changedAt: serializer.fromJson<DateTime?>(json['changedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'programId': serializer.toJson<String>(programId),
      'slotId': serializer.toJson<String>(slotId),
      'cycle': serializer.toJson<int>(cycle),
      'weekNumber': serializer.toJson<int>(weekNumber),
      'dayId': serializer.toJson<String>(dayId),
      'patch': serializer.toJson<String?>(patch),
      'changedAt': serializer.toJson<DateTime?>(changedAt),
    };
  }

  SlotChangeRow copyWith({
    String? id,
    String? programId,
    String? slotId,
    int? cycle,
    int? weekNumber,
    String? dayId,
    Value<String?> patch = const Value.absent(),
    Value<DateTime?> changedAt = const Value.absent(),
  }) => SlotChangeRow(
    id: id ?? this.id,
    programId: programId ?? this.programId,
    slotId: slotId ?? this.slotId,
    cycle: cycle ?? this.cycle,
    weekNumber: weekNumber ?? this.weekNumber,
    dayId: dayId ?? this.dayId,
    patch: patch.present ? patch.value : this.patch,
    changedAt: changedAt.present ? changedAt.value : this.changedAt,
  );
  SlotChangeRow copyWithCompanion(SlotChangesCompanion data) {
    return SlotChangeRow(
      id: data.id.present ? data.id.value : this.id,
      programId: data.programId.present ? data.programId.value : this.programId,
      slotId: data.slotId.present ? data.slotId.value : this.slotId,
      cycle: data.cycle.present ? data.cycle.value : this.cycle,
      weekNumber: data.weekNumber.present
          ? data.weekNumber.value
          : this.weekNumber,
      dayId: data.dayId.present ? data.dayId.value : this.dayId,
      patch: data.patch.present ? data.patch.value : this.patch,
      changedAt: data.changedAt.present ? data.changedAt.value : this.changedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SlotChangeRow(')
          ..write('id: $id, ')
          ..write('programId: $programId, ')
          ..write('slotId: $slotId, ')
          ..write('cycle: $cycle, ')
          ..write('weekNumber: $weekNumber, ')
          ..write('dayId: $dayId, ')
          ..write('patch: $patch, ')
          ..write('changedAt: $changedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    programId,
    slotId,
    cycle,
    weekNumber,
    dayId,
    patch,
    changedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SlotChangeRow &&
          other.id == this.id &&
          other.programId == this.programId &&
          other.slotId == this.slotId &&
          other.cycle == this.cycle &&
          other.weekNumber == this.weekNumber &&
          other.dayId == this.dayId &&
          other.patch == this.patch &&
          other.changedAt == this.changedAt);
}

class SlotChangesCompanion extends UpdateCompanion<SlotChangeRow> {
  final Value<String> id;
  final Value<String> programId;
  final Value<String> slotId;
  final Value<int> cycle;
  final Value<int> weekNumber;
  final Value<String> dayId;
  final Value<String?> patch;
  final Value<DateTime?> changedAt;
  final Value<int> rowid;
  const SlotChangesCompanion({
    this.id = const Value.absent(),
    this.programId = const Value.absent(),
    this.slotId = const Value.absent(),
    this.cycle = const Value.absent(),
    this.weekNumber = const Value.absent(),
    this.dayId = const Value.absent(),
    this.patch = const Value.absent(),
    this.changedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SlotChangesCompanion.insert({
    required String id,
    required String programId,
    required String slotId,
    required int cycle,
    required int weekNumber,
    required String dayId,
    this.patch = const Value.absent(),
    this.changedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       programId = Value(programId),
       slotId = Value(slotId),
       cycle = Value(cycle),
       weekNumber = Value(weekNumber),
       dayId = Value(dayId);
  static Insertable<SlotChangeRow> custom({
    Expression<String>? id,
    Expression<String>? programId,
    Expression<String>? slotId,
    Expression<int>? cycle,
    Expression<int>? weekNumber,
    Expression<String>? dayId,
    Expression<String>? patch,
    Expression<DateTime>? changedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (programId != null) 'program_id': programId,
      if (slotId != null) 'slot_id': slotId,
      if (cycle != null) 'cycle': cycle,
      if (weekNumber != null) 'week_number': weekNumber,
      if (dayId != null) 'day_id': dayId,
      if (patch != null) 'patch': patch,
      if (changedAt != null) 'changed_at': changedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SlotChangesCompanion copyWith({
    Value<String>? id,
    Value<String>? programId,
    Value<String>? slotId,
    Value<int>? cycle,
    Value<int>? weekNumber,
    Value<String>? dayId,
    Value<String?>? patch,
    Value<DateTime?>? changedAt,
    Value<int>? rowid,
  }) {
    return SlotChangesCompanion(
      id: id ?? this.id,
      programId: programId ?? this.programId,
      slotId: slotId ?? this.slotId,
      cycle: cycle ?? this.cycle,
      weekNumber: weekNumber ?? this.weekNumber,
      dayId: dayId ?? this.dayId,
      patch: patch ?? this.patch,
      changedAt: changedAt ?? this.changedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (programId.present) {
      map['program_id'] = Variable<String>(programId.value);
    }
    if (slotId.present) {
      map['slot_id'] = Variable<String>(slotId.value);
    }
    if (cycle.present) {
      map['cycle'] = Variable<int>(cycle.value);
    }
    if (weekNumber.present) {
      map['week_number'] = Variable<int>(weekNumber.value);
    }
    if (dayId.present) {
      map['day_id'] = Variable<String>(dayId.value);
    }
    if (patch.present) {
      map['patch'] = Variable<String>(patch.value);
    }
    if (changedAt.present) {
      map['changed_at'] = Variable<DateTime>(changedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SlotChangesCompanion(')
          ..write('id: $id, ')
          ..write('programId: $programId, ')
          ..write('slotId: $slotId, ')
          ..write('cycle: $cycle, ')
          ..write('weekNumber: $weekNumber, ')
          ..write('dayId: $dayId, ')
          ..write('patch: $patch, ')
          ..write('changedAt: $changedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutinesTable extends Routines
    with TableInfo<$RoutinesTable, RoutineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _documentMeta = const VerificationMeta(
    'document',
  );
  @override
  late final GeneratedColumn<String> document = GeneratedColumn<String>(
    'document',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<String> folderId = GeneratedColumn<String>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    document,
    sortOrder,
    createdAt,
    updatedAt,
    folderId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routines';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('document')) {
      context.handle(
        _documentMeta,
        document.isAcceptableOrUnknown(data['document']!, _documentMeta),
      );
    } else if (isInserting) {
      context.missing(_documentMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      document: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_id'],
      ),
    );
  }

  @override
  $RoutinesTable createAlias(String alias) {
    return $RoutinesTable(attachedDatabase, alias);
  }
}

class RoutineRow extends DataClass implements Insertable<RoutineRow> {
  final String id;
  final String name;
  final String document;

  /// Place in the lifter's list, from 0. Routines of one folder keep the
  /// order these numbers give them.
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// The folder the routine is filed in (schema 19); `null` for none. No
  /// foreign key: a folder deleted on another device leaves the routine
  /// unfiled until the deletion arrives.
  final String? folderId;
  const RoutineRow({
    required this.id,
    required this.name,
    required this.document,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
    this.folderId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['document'] = Variable<String>(document);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<String>(folderId);
    }
    return map;
  }

  RoutinesCompanion toCompanion(bool nullToAbsent) {
    return RoutinesCompanion(
      id: Value(id),
      name: Value(name),
      document: Value(document),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
    );
  }

  factory RoutineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      document: serializer.fromJson<String>(json['document']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      folderId: serializer.fromJson<String?>(json['folderId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'document': serializer.toJson<String>(document),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'folderId': serializer.toJson<String?>(folderId),
    };
  }

  RoutineRow copyWith({
    String? id,
    String? name,
    String? document,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<String?> folderId = const Value.absent(),
  }) => RoutineRow(
    id: id ?? this.id,
    name: name ?? this.name,
    document: document ?? this.document,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    folderId: folderId.present ? folderId.value : this.folderId,
  );
  RoutineRow copyWithCompanion(RoutinesCompanion data) {
    return RoutineRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      document: data.document.present ? data.document.value : this.document,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('document: $document, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('folderId: $folderId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    document,
    sortOrder,
    createdAt,
    updatedAt,
    folderId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.document == this.document &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.folderId == this.folderId);
}

class RoutinesCompanion extends UpdateCompanion<RoutineRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> document;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String?> folderId;
  final Value<int> rowid;
  const RoutinesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.document = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.folderId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutinesCompanion.insert({
    required String id,
    required String name,
    required String document,
    required int sortOrder,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.folderId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       document = Value(document),
       sortOrder = Value(sortOrder),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<RoutineRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? document,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? folderId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (document != null) 'document': document,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (folderId != null) 'folder_id': folderId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutinesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? document,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String?>? folderId,
    Value<int>? rowid,
  }) {
    return RoutinesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      document: document ?? this.document,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      folderId: folderId ?? this.folderId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (document.present) {
      map['document'] = Variable<String>(document.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<String>(folderId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutinesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('document: $document, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('folderId: $folderId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutineFoldersTable extends RoutineFolders
    with TableInfo<$RoutineFoldersTable, RoutineFolderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineFoldersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineFolderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineFolderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineFolderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RoutineFoldersTable createAlias(String alias) {
    return $RoutineFoldersTable(attachedDatabase, alias);
  }
}

class RoutineFolderRow extends DataClass
    implements Insertable<RoutineFolderRow> {
  final String id;
  final String name;

  /// Place among the folders, from 0.
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  const RoutineFolderRow({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RoutineFoldersCompanion toCompanion(bool nullToAbsent) {
    return RoutineFoldersCompanion(
      id: Value(id),
      name: Value(name),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory RoutineFolderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineFolderRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RoutineFolderRow copyWith({
    String? id,
    String? name,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => RoutineFolderRow(
    id: id ?? this.id,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RoutineFolderRow copyWithCompanion(RoutineFoldersCompanion data) {
    return RoutineFolderRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineFolderRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, sortOrder, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineFolderRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RoutineFoldersCompanion extends UpdateCompanion<RoutineFolderRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const RoutineFoldersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutineFoldersCompanion.insert({
    required String id,
    required String name,
    required int sortOrder,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       sortOrder = Value(sortOrder),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<RoutineFolderRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutineFoldersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return RoutineFoldersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineFoldersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutsTable extends Workouts
    with TableInfo<$WorkoutsTable, WorkoutRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
  static const VerificationMeta _programIdMeta = const VerificationMeta(
    'programId',
  );
  @override
  late final GeneratedColumn<String> programId = GeneratedColumn<String>(
    'program_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cycleMeta = const VerificationMeta('cycle');
  @override
  late final GeneratedColumn<int> cycle = GeneratedColumn<int>(
    'cycle',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weekNumberMeta = const VerificationMeta(
    'weekNumber',
  );
  @override
  late final GeneratedColumn<int> weekNumber = GeneratedColumn<int>(
    'week_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dayIdMeta = const VerificationMeta('dayId');
  @override
  late final GeneratedColumn<String> dayId = GeneratedColumn<String>(
    'day_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planMeta = const VerificationMeta('plan');
  @override
  late final GeneratedColumn<String> plan = GeneratedColumn<String>(
    'plan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exerciseOrderMeta = const VerificationMeta(
    'exerciseOrder',
  );
  @override
  late final GeneratedColumn<String> exerciseOrder = GeneratedColumn<String>(
    'exercise_order',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _slotPatchesMeta = const VerificationMeta(
    'slotPatches',
  );
  @override
  late final GeneratedColumn<String> slotPatches = GeneratedColumn<String>(
    'slot_patches',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _importedFromMeta = const VerificationMeta(
    'importedFrom',
  );
  @override
  late final GeneratedColumn<String> importedFrom = GeneratedColumn<String>(
    'imported_from',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readinessMeta = const VerificationMeta(
    'readiness',
  );
  @override
  late final GeneratedColumn<String> readiness = GeneratedColumn<String>(
    'readiness',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _pausedSecondsMeta = const VerificationMeta(
    'pausedSeconds',
  );
  @override
  late final GeneratedColumn<int> pausedSeconds = GeneratedColumn<int>(
    'paused_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta(
    'pausedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pausedAt = GeneratedColumn<DateTime>(
    'paused_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAt,
    completedAt,
    programId,
    cycle,
    weekNumber,
    dayId,
    plan,
    routineId,
    name,
    exerciseOrder,
    slotPatches,
    importedFrom,
    readiness,
    note,
    pausedSeconds,
    pausedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workouts';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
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
    if (data.containsKey('program_id')) {
      context.handle(
        _programIdMeta,
        programId.isAcceptableOrUnknown(data['program_id']!, _programIdMeta),
      );
    }
    if (data.containsKey('cycle')) {
      context.handle(
        _cycleMeta,
        cycle.isAcceptableOrUnknown(data['cycle']!, _cycleMeta),
      );
    }
    if (data.containsKey('week_number')) {
      context.handle(
        _weekNumberMeta,
        weekNumber.isAcceptableOrUnknown(data['week_number']!, _weekNumberMeta),
      );
    }
    if (data.containsKey('day_id')) {
      context.handle(
        _dayIdMeta,
        dayId.isAcceptableOrUnknown(data['day_id']!, _dayIdMeta),
      );
    }
    if (data.containsKey('plan')) {
      context.handle(
        _planMeta,
        plan.isAcceptableOrUnknown(data['plan']!, _planMeta),
      );
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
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
    if (data.containsKey('slot_patches')) {
      context.handle(
        _slotPatchesMeta,
        slotPatches.isAcceptableOrUnknown(
          data['slot_patches']!,
          _slotPatchesMeta,
        ),
      );
    }
    if (data.containsKey('imported_from')) {
      context.handle(
        _importedFromMeta,
        importedFrom.isAcceptableOrUnknown(
          data['imported_from']!,
          _importedFromMeta,
        ),
      );
    }
    if (data.containsKey('readiness')) {
      context.handle(
        _readinessMeta,
        readiness.isAcceptableOrUnknown(data['readiness']!, _readinessMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('paused_seconds')) {
      context.handle(
        _pausedSecondsMeta,
        pausedSeconds.isAcceptableOrUnknown(
          data['paused_seconds']!,
          _pausedSecondsMeta,
        ),
      );
    }
    if (data.containsKey('paused_at')) {
      context.handle(
        _pausedAtMeta,
        pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      programId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}program_id'],
      ),
      cycle: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle'],
      ),
      weekNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_number'],
      ),
      dayId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_id'],
      ),
      plan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan'],
      ),
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      exerciseOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_order'],
      ),
      slotPatches: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot_patches'],
      ),
      importedFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}imported_from'],
      ),
      readiness: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}readiness'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      pausedSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paused_seconds'],
      )!,
      pausedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paused_at'],
      ),
    );
  }

  @override
  $WorkoutsTable createAlias(String alias) {
    return $WorkoutsTable(attachedDatabase, alias);
  }
}

class WorkoutRow extends DataClass implements Insertable<WorkoutRow> {
  final String id;
  final DateTime startedAt;
  final DateTime? completedAt;

  /// Position in a program run; all four are `null` for a free workout.
  final String? programId;
  final int? cycle;
  final int? weekNumber;
  final String? dayId;

  /// The plan a free workout carries with it: the `Routine` document it
  /// started from, changed as the lifter adds and removes exercises and
  /// sets. `null` for a day of a program run and for a workout that never
  /// had a plan.
  final String? plan;

  /// The stored routine a free workout was started from, if any. The
  /// routine may be gone by now; the workout keeps its own [plan].
  final String? routineId;

  /// What a free workout is called, mostly the name of its routine.
  final String? name;

  /// The lifter's own order of a program day's exercises in this workout,
  /// as a JSON list of places; `null` keeps the plan's order.
  final String? exerciseOrder;

  /// Changes the lifter made to a program day's exercises for this
  /// workout only, as a JSON object of slot id to slot merge patch;
  /// `null` for none.
  final String? slotPatches;

  /// The health store another app recorded this workout in
  /// (`apple_health`, `health_connect`); `null` for one logged here.
  final String? importedFrom;

  /// The workout's Readiness mark (READINESS_PLAN.md §11.8) as a JSON
  /// object: level, band, score and what the applier changed; `null` for
  /// an ordinary workout.
  final String? readiness;

  /// The lifter's note on the whole workout; `null` for none.
  final String? note;

  /// Seconds the workout stood paused in pauses already ended; the
  /// workout's time leaves them out.
  final int pausedSeconds;

  /// When the pause going on now began; `null` while the workout runs.
  final DateTime? pausedAt;
  const WorkoutRow({
    required this.id,
    required this.startedAt,
    this.completedAt,
    this.programId,
    this.cycle,
    this.weekNumber,
    this.dayId,
    this.plan,
    this.routineId,
    this.name,
    this.exerciseOrder,
    this.slotPatches,
    this.importedFrom,
    this.readiness,
    this.note,
    required this.pausedSeconds,
    this.pausedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || programId != null) {
      map['program_id'] = Variable<String>(programId);
    }
    if (!nullToAbsent || cycle != null) {
      map['cycle'] = Variable<int>(cycle);
    }
    if (!nullToAbsent || weekNumber != null) {
      map['week_number'] = Variable<int>(weekNumber);
    }
    if (!nullToAbsent || dayId != null) {
      map['day_id'] = Variable<String>(dayId);
    }
    if (!nullToAbsent || plan != null) {
      map['plan'] = Variable<String>(plan);
    }
    if (!nullToAbsent || routineId != null) {
      map['routine_id'] = Variable<String>(routineId);
    }
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || exerciseOrder != null) {
      map['exercise_order'] = Variable<String>(exerciseOrder);
    }
    if (!nullToAbsent || slotPatches != null) {
      map['slot_patches'] = Variable<String>(slotPatches);
    }
    if (!nullToAbsent || importedFrom != null) {
      map['imported_from'] = Variable<String>(importedFrom);
    }
    if (!nullToAbsent || readiness != null) {
      map['readiness'] = Variable<String>(readiness);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['paused_seconds'] = Variable<int>(pausedSeconds);
    if (!nullToAbsent || pausedAt != null) {
      map['paused_at'] = Variable<DateTime>(pausedAt);
    }
    return map;
  }

  WorkoutsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutsCompanion(
      id: Value(id),
      startedAt: Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      programId: programId == null && nullToAbsent
          ? const Value.absent()
          : Value(programId),
      cycle: cycle == null && nullToAbsent
          ? const Value.absent()
          : Value(cycle),
      weekNumber: weekNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(weekNumber),
      dayId: dayId == null && nullToAbsent
          ? const Value.absent()
          : Value(dayId),
      plan: plan == null && nullToAbsent ? const Value.absent() : Value(plan),
      routineId: routineId == null && nullToAbsent
          ? const Value.absent()
          : Value(routineId),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      exerciseOrder: exerciseOrder == null && nullToAbsent
          ? const Value.absent()
          : Value(exerciseOrder),
      slotPatches: slotPatches == null && nullToAbsent
          ? const Value.absent()
          : Value(slotPatches),
      importedFrom: importedFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(importedFrom),
      readiness: readiness == null && nullToAbsent
          ? const Value.absent()
          : Value(readiness),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      pausedSeconds: Value(pausedSeconds),
      pausedAt: pausedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedAt),
    );
  }

  factory WorkoutRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutRow(
      id: serializer.fromJson<String>(json['id']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      programId: serializer.fromJson<String?>(json['programId']),
      cycle: serializer.fromJson<int?>(json['cycle']),
      weekNumber: serializer.fromJson<int?>(json['weekNumber']),
      dayId: serializer.fromJson<String?>(json['dayId']),
      plan: serializer.fromJson<String?>(json['plan']),
      routineId: serializer.fromJson<String?>(json['routineId']),
      name: serializer.fromJson<String?>(json['name']),
      exerciseOrder: serializer.fromJson<String?>(json['exerciseOrder']),
      slotPatches: serializer.fromJson<String?>(json['slotPatches']),
      importedFrom: serializer.fromJson<String?>(json['importedFrom']),
      readiness: serializer.fromJson<String?>(json['readiness']),
      note: serializer.fromJson<String?>(json['note']),
      pausedSeconds: serializer.fromJson<int>(json['pausedSeconds']),
      pausedAt: serializer.fromJson<DateTime?>(json['pausedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'programId': serializer.toJson<String?>(programId),
      'cycle': serializer.toJson<int?>(cycle),
      'weekNumber': serializer.toJson<int?>(weekNumber),
      'dayId': serializer.toJson<String?>(dayId),
      'plan': serializer.toJson<String?>(plan),
      'routineId': serializer.toJson<String?>(routineId),
      'name': serializer.toJson<String?>(name),
      'exerciseOrder': serializer.toJson<String?>(exerciseOrder),
      'slotPatches': serializer.toJson<String?>(slotPatches),
      'importedFrom': serializer.toJson<String?>(importedFrom),
      'readiness': serializer.toJson<String?>(readiness),
      'note': serializer.toJson<String?>(note),
      'pausedSeconds': serializer.toJson<int>(pausedSeconds),
      'pausedAt': serializer.toJson<DateTime?>(pausedAt),
    };
  }

  WorkoutRow copyWith({
    String? id,
    DateTime? startedAt,
    Value<DateTime?> completedAt = const Value.absent(),
    Value<String?> programId = const Value.absent(),
    Value<int?> cycle = const Value.absent(),
    Value<int?> weekNumber = const Value.absent(),
    Value<String?> dayId = const Value.absent(),
    Value<String?> plan = const Value.absent(),
    Value<String?> routineId = const Value.absent(),
    Value<String?> name = const Value.absent(),
    Value<String?> exerciseOrder = const Value.absent(),
    Value<String?> slotPatches = const Value.absent(),
    Value<String?> importedFrom = const Value.absent(),
    Value<String?> readiness = const Value.absent(),
    Value<String?> note = const Value.absent(),
    int? pausedSeconds,
    Value<DateTime?> pausedAt = const Value.absent(),
  }) => WorkoutRow(
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    programId: programId.present ? programId.value : this.programId,
    cycle: cycle.present ? cycle.value : this.cycle,
    weekNumber: weekNumber.present ? weekNumber.value : this.weekNumber,
    dayId: dayId.present ? dayId.value : this.dayId,
    plan: plan.present ? plan.value : this.plan,
    routineId: routineId.present ? routineId.value : this.routineId,
    name: name.present ? name.value : this.name,
    exerciseOrder: exerciseOrder.present
        ? exerciseOrder.value
        : this.exerciseOrder,
    slotPatches: slotPatches.present ? slotPatches.value : this.slotPatches,
    importedFrom: importedFrom.present ? importedFrom.value : this.importedFrom,
    readiness: readiness.present ? readiness.value : this.readiness,
    note: note.present ? note.value : this.note,
    pausedSeconds: pausedSeconds ?? this.pausedSeconds,
    pausedAt: pausedAt.present ? pausedAt.value : this.pausedAt,
  );
  WorkoutRow copyWithCompanion(WorkoutsCompanion data) {
    return WorkoutRow(
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      programId: data.programId.present ? data.programId.value : this.programId,
      cycle: data.cycle.present ? data.cycle.value : this.cycle,
      weekNumber: data.weekNumber.present
          ? data.weekNumber.value
          : this.weekNumber,
      dayId: data.dayId.present ? data.dayId.value : this.dayId,
      plan: data.plan.present ? data.plan.value : this.plan,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      name: data.name.present ? data.name.value : this.name,
      exerciseOrder: data.exerciseOrder.present
          ? data.exerciseOrder.value
          : this.exerciseOrder,
      slotPatches: data.slotPatches.present
          ? data.slotPatches.value
          : this.slotPatches,
      importedFrom: data.importedFrom.present
          ? data.importedFrom.value
          : this.importedFrom,
      readiness: data.readiness.present ? data.readiness.value : this.readiness,
      note: data.note.present ? data.note.value : this.note,
      pausedSeconds: data.pausedSeconds.present
          ? data.pausedSeconds.value
          : this.pausedSeconds,
      pausedAt: data.pausedAt.present ? data.pausedAt.value : this.pausedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutRow(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('programId: $programId, ')
          ..write('cycle: $cycle, ')
          ..write('weekNumber: $weekNumber, ')
          ..write('dayId: $dayId, ')
          ..write('plan: $plan, ')
          ..write('routineId: $routineId, ')
          ..write('name: $name, ')
          ..write('exerciseOrder: $exerciseOrder, ')
          ..write('slotPatches: $slotPatches, ')
          ..write('importedFrom: $importedFrom, ')
          ..write('readiness: $readiness, ')
          ..write('note: $note, ')
          ..write('pausedSeconds: $pausedSeconds, ')
          ..write('pausedAt: $pausedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startedAt,
    completedAt,
    programId,
    cycle,
    weekNumber,
    dayId,
    plan,
    routineId,
    name,
    exerciseOrder,
    slotPatches,
    importedFrom,
    readiness,
    note,
    pausedSeconds,
    pausedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutRow &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.programId == this.programId &&
          other.cycle == this.cycle &&
          other.weekNumber == this.weekNumber &&
          other.dayId == this.dayId &&
          other.plan == this.plan &&
          other.routineId == this.routineId &&
          other.name == this.name &&
          other.exerciseOrder == this.exerciseOrder &&
          other.slotPatches == this.slotPatches &&
          other.importedFrom == this.importedFrom &&
          other.readiness == this.readiness &&
          other.note == this.note &&
          other.pausedSeconds == this.pausedSeconds &&
          other.pausedAt == this.pausedAt);
}

class WorkoutsCompanion extends UpdateCompanion<WorkoutRow> {
  final Value<String> id;
  final Value<DateTime> startedAt;
  final Value<DateTime?> completedAt;
  final Value<String?> programId;
  final Value<int?> cycle;
  final Value<int?> weekNumber;
  final Value<String?> dayId;
  final Value<String?> plan;
  final Value<String?> routineId;
  final Value<String?> name;
  final Value<String?> exerciseOrder;
  final Value<String?> slotPatches;
  final Value<String?> importedFrom;
  final Value<String?> readiness;
  final Value<String?> note;
  final Value<int> pausedSeconds;
  final Value<DateTime?> pausedAt;
  final Value<int> rowid;
  const WorkoutsCompanion({
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.programId = const Value.absent(),
    this.cycle = const Value.absent(),
    this.weekNumber = const Value.absent(),
    this.dayId = const Value.absent(),
    this.plan = const Value.absent(),
    this.routineId = const Value.absent(),
    this.name = const Value.absent(),
    this.exerciseOrder = const Value.absent(),
    this.slotPatches = const Value.absent(),
    this.importedFrom = const Value.absent(),
    this.readiness = const Value.absent(),
    this.note = const Value.absent(),
    this.pausedSeconds = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutsCompanion.insert({
    required String id,
    required DateTime startedAt,
    this.completedAt = const Value.absent(),
    this.programId = const Value.absent(),
    this.cycle = const Value.absent(),
    this.weekNumber = const Value.absent(),
    this.dayId = const Value.absent(),
    this.plan = const Value.absent(),
    this.routineId = const Value.absent(),
    this.name = const Value.absent(),
    this.exerciseOrder = const Value.absent(),
    this.slotPatches = const Value.absent(),
    this.importedFrom = const Value.absent(),
    this.readiness = const Value.absent(),
    this.note = const Value.absent(),
    this.pausedSeconds = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startedAt = Value(startedAt);
  static Insertable<WorkoutRow> custom({
    Expression<String>? id,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<String>? programId,
    Expression<int>? cycle,
    Expression<int>? weekNumber,
    Expression<String>? dayId,
    Expression<String>? plan,
    Expression<String>? routineId,
    Expression<String>? name,
    Expression<String>? exerciseOrder,
    Expression<String>? slotPatches,
    Expression<String>? importedFrom,
    Expression<String>? readiness,
    Expression<String>? note,
    Expression<int>? pausedSeconds,
    Expression<DateTime>? pausedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (programId != null) 'program_id': programId,
      if (cycle != null) 'cycle': cycle,
      if (weekNumber != null) 'week_number': weekNumber,
      if (dayId != null) 'day_id': dayId,
      if (plan != null) 'plan': plan,
      if (routineId != null) 'routine_id': routineId,
      if (name != null) 'name': name,
      if (exerciseOrder != null) 'exercise_order': exerciseOrder,
      if (slotPatches != null) 'slot_patches': slotPatches,
      if (importedFrom != null) 'imported_from': importedFrom,
      if (readiness != null) 'readiness': readiness,
      if (note != null) 'note': note,
      if (pausedSeconds != null) 'paused_seconds': pausedSeconds,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? startedAt,
    Value<DateTime?>? completedAt,
    Value<String?>? programId,
    Value<int?>? cycle,
    Value<int?>? weekNumber,
    Value<String?>? dayId,
    Value<String?>? plan,
    Value<String?>? routineId,
    Value<String?>? name,
    Value<String?>? exerciseOrder,
    Value<String?>? slotPatches,
    Value<String?>? importedFrom,
    Value<String?>? readiness,
    Value<String?>? note,
    Value<int>? pausedSeconds,
    Value<DateTime?>? pausedAt,
    Value<int>? rowid,
  }) {
    return WorkoutsCompanion(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      programId: programId ?? this.programId,
      cycle: cycle ?? this.cycle,
      weekNumber: weekNumber ?? this.weekNumber,
      dayId: dayId ?? this.dayId,
      plan: plan ?? this.plan,
      routineId: routineId ?? this.routineId,
      name: name ?? this.name,
      exerciseOrder: exerciseOrder ?? this.exerciseOrder,
      slotPatches: slotPatches ?? this.slotPatches,
      importedFrom: importedFrom ?? this.importedFrom,
      readiness: readiness ?? this.readiness,
      note: note ?? this.note,
      pausedSeconds: pausedSeconds ?? this.pausedSeconds,
      pausedAt: pausedAt ?? this.pausedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (programId.present) {
      map['program_id'] = Variable<String>(programId.value);
    }
    if (cycle.present) {
      map['cycle'] = Variable<int>(cycle.value);
    }
    if (weekNumber.present) {
      map['week_number'] = Variable<int>(weekNumber.value);
    }
    if (dayId.present) {
      map['day_id'] = Variable<String>(dayId.value);
    }
    if (plan.present) {
      map['plan'] = Variable<String>(plan.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (exerciseOrder.present) {
      map['exercise_order'] = Variable<String>(exerciseOrder.value);
    }
    if (slotPatches.present) {
      map['slot_patches'] = Variable<String>(slotPatches.value);
    }
    if (importedFrom.present) {
      map['imported_from'] = Variable<String>(importedFrom.value);
    }
    if (readiness.present) {
      map['readiness'] = Variable<String>(readiness.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (pausedSeconds.present) {
      map['paused_seconds'] = Variable<int>(pausedSeconds.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<DateTime>(pausedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutsCompanion(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('programId: $programId, ')
          ..write('cycle: $cycle, ')
          ..write('weekNumber: $weekNumber, ')
          ..write('dayId: $dayId, ')
          ..write('plan: $plan, ')
          ..write('routineId: $routineId, ')
          ..write('name: $name, ')
          ..write('exerciseOrder: $exerciseOrder, ')
          ..write('slotPatches: $slotPatches, ')
          ..write('importedFrom: $importedFrom, ')
          ..write('readiness: $readiness, ')
          ..write('note: $note, ')
          ..write('pausedSeconds: $pausedSeconds, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutExercisesTable extends WorkoutExercises
    with TableInfo<$WorkoutExercisesTable, WorkoutExerciseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<String> workoutId = GeneratedColumn<String>(
    'workout_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workouts (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _slotIdMeta = const VerificationMeta('slotId');
  @override
  late final GeneratedColumn<String> slotId = GeneratedColumn<String>(
    'slot_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _skippedMeta = const VerificationMeta(
    'skipped',
  );
  @override
  late final GeneratedColumn<bool> skipped = GeneratedColumn<bool>(
    'skipped',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("skipped" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _extraSetsMeta = const VerificationMeta(
    'extraSets',
  );
  @override
  late final GeneratedColumn<String> extraSets = GeneratedColumn<String>(
    'extra_sets',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _removedSetsMeta = const VerificationMeta(
    'removedSets',
  );
  @override
  late final GeneratedColumn<String> removedSets = GeneratedColumn<String>(
    'removed_sets',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    id,
    workoutId,
    position,
    exerciseId,
    slotId,
    skipped,
    extraSets,
    removedSets,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutExerciseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('slot_id')) {
      context.handle(
        _slotIdMeta,
        slotId.isAcceptableOrUnknown(data['slot_id']!, _slotIdMeta),
      );
    }
    if (data.containsKey('skipped')) {
      context.handle(
        _skippedMeta,
        skipped.isAcceptableOrUnknown(data['skipped']!, _skippedMeta),
      );
    }
    if (data.containsKey('extra_sets')) {
      context.handle(
        _extraSetsMeta,
        extraSets.isAcceptableOrUnknown(data['extra_sets']!, _extraSetsMeta),
      );
    }
    if (data.containsKey('removed_sets')) {
      context.handle(
        _removedSetsMeta,
        removedSets.isAcceptableOrUnknown(
          data['removed_sets']!,
          _removedSetsMeta,
        ),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutExerciseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutExerciseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      slotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot_id'],
      ),
      skipped: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}skipped'],
      )!,
      extraSets: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extra_sets'],
      ),
      removedSets: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}removed_sets'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $WorkoutExercisesTable createAlias(String alias) {
    return $WorkoutExercisesTable(attachedDatabase, alias);
  }
}

class WorkoutExerciseRow extends DataClass
    implements Insertable<WorkoutExerciseRow> {
  final String id;
  final String workoutId;
  final int position;
  final String exerciseId;
  final String? slotId;

  /// The lifter passed on the exercise in this workout.
  final bool skipped;

  /// Sets added on top of the plan: a JSON object of set type to count.
  final String? extraSets;

  /// Sets taken out of this workout (schema 22): a JSON object of set
  /// type to the indexes taken out; none is `null`.
  final String? removedSets;

  /// When the lifter completed the exercise with planned sets still open
  /// (schema 21); `null` otherwise.
  final DateTime? completedAt;
  const WorkoutExerciseRow({
    required this.id,
    required this.workoutId,
    required this.position,
    required this.exerciseId,
    this.slotId,
    required this.skipped,
    this.extraSets,
    this.removedSets,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['workout_id'] = Variable<String>(workoutId);
    map['position'] = Variable<int>(position);
    map['exercise_id'] = Variable<String>(exerciseId);
    if (!nullToAbsent || slotId != null) {
      map['slot_id'] = Variable<String>(slotId);
    }
    map['skipped'] = Variable<bool>(skipped);
    if (!nullToAbsent || extraSets != null) {
      map['extra_sets'] = Variable<String>(extraSets);
    }
    if (!nullToAbsent || removedSets != null) {
      map['removed_sets'] = Variable<String>(removedSets);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  WorkoutExercisesCompanion toCompanion(bool nullToAbsent) {
    return WorkoutExercisesCompanion(
      id: Value(id),
      workoutId: Value(workoutId),
      position: Value(position),
      exerciseId: Value(exerciseId),
      slotId: slotId == null && nullToAbsent
          ? const Value.absent()
          : Value(slotId),
      skipped: Value(skipped),
      extraSets: extraSets == null && nullToAbsent
          ? const Value.absent()
          : Value(extraSets),
      removedSets: removedSets == null && nullToAbsent
          ? const Value.absent()
          : Value(removedSets),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory WorkoutExerciseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutExerciseRow(
      id: serializer.fromJson<String>(json['id']),
      workoutId: serializer.fromJson<String>(json['workoutId']),
      position: serializer.fromJson<int>(json['position']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      slotId: serializer.fromJson<String?>(json['slotId']),
      skipped: serializer.fromJson<bool>(json['skipped']),
      extraSets: serializer.fromJson<String?>(json['extraSets']),
      removedSets: serializer.fromJson<String?>(json['removedSets']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'workoutId': serializer.toJson<String>(workoutId),
      'position': serializer.toJson<int>(position),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'slotId': serializer.toJson<String?>(slotId),
      'skipped': serializer.toJson<bool>(skipped),
      'extraSets': serializer.toJson<String?>(extraSets),
      'removedSets': serializer.toJson<String?>(removedSets),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  WorkoutExerciseRow copyWith({
    String? id,
    String? workoutId,
    int? position,
    String? exerciseId,
    Value<String?> slotId = const Value.absent(),
    bool? skipped,
    Value<String?> extraSets = const Value.absent(),
    Value<String?> removedSets = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
  }) => WorkoutExerciseRow(
    id: id ?? this.id,
    workoutId: workoutId ?? this.workoutId,
    position: position ?? this.position,
    exerciseId: exerciseId ?? this.exerciseId,
    slotId: slotId.present ? slotId.value : this.slotId,
    skipped: skipped ?? this.skipped,
    extraSets: extraSets.present ? extraSets.value : this.extraSets,
    removedSets: removedSets.present ? removedSets.value : this.removedSets,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  WorkoutExerciseRow copyWithCompanion(WorkoutExercisesCompanion data) {
    return WorkoutExerciseRow(
      id: data.id.present ? data.id.value : this.id,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      position: data.position.present ? data.position.value : this.position,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      slotId: data.slotId.present ? data.slotId.value : this.slotId,
      skipped: data.skipped.present ? data.skipped.value : this.skipped,
      extraSets: data.extraSets.present ? data.extraSets.value : this.extraSets,
      removedSets: data.removedSets.present
          ? data.removedSets.value
          : this.removedSets,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutExerciseRow(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('position: $position, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('slotId: $slotId, ')
          ..write('skipped: $skipped, ')
          ..write('extraSets: $extraSets, ')
          ..write('removedSets: $removedSets, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workoutId,
    position,
    exerciseId,
    slotId,
    skipped,
    extraSets,
    removedSets,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutExerciseRow &&
          other.id == this.id &&
          other.workoutId == this.workoutId &&
          other.position == this.position &&
          other.exerciseId == this.exerciseId &&
          other.slotId == this.slotId &&
          other.skipped == this.skipped &&
          other.extraSets == this.extraSets &&
          other.removedSets == this.removedSets &&
          other.completedAt == this.completedAt);
}

class WorkoutExercisesCompanion extends UpdateCompanion<WorkoutExerciseRow> {
  final Value<String> id;
  final Value<String> workoutId;
  final Value<int> position;
  final Value<String> exerciseId;
  final Value<String?> slotId;
  final Value<bool> skipped;
  final Value<String?> extraSets;
  final Value<String?> removedSets;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const WorkoutExercisesCompanion({
    this.id = const Value.absent(),
    this.workoutId = const Value.absent(),
    this.position = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.slotId = const Value.absent(),
    this.skipped = const Value.absent(),
    this.extraSets = const Value.absent(),
    this.removedSets = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutExercisesCompanion.insert({
    required String id,
    required String workoutId,
    required int position,
    required String exerciseId,
    this.slotId = const Value.absent(),
    this.skipped = const Value.absent(),
    this.extraSets = const Value.absent(),
    this.removedSets = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       workoutId = Value(workoutId),
       position = Value(position),
       exerciseId = Value(exerciseId);
  static Insertable<WorkoutExerciseRow> custom({
    Expression<String>? id,
    Expression<String>? workoutId,
    Expression<int>? position,
    Expression<String>? exerciseId,
    Expression<String>? slotId,
    Expression<bool>? skipped,
    Expression<String>? extraSets,
    Expression<String>? removedSets,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workoutId != null) 'workout_id': workoutId,
      if (position != null) 'position': position,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (slotId != null) 'slot_id': slotId,
      if (skipped != null) 'skipped': skipped,
      if (extraSets != null) 'extra_sets': extraSets,
      if (removedSets != null) 'removed_sets': removedSets,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutExercisesCompanion copyWith({
    Value<String>? id,
    Value<String>? workoutId,
    Value<int>? position,
    Value<String>? exerciseId,
    Value<String?>? slotId,
    Value<bool>? skipped,
    Value<String?>? extraSets,
    Value<String?>? removedSets,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return WorkoutExercisesCompanion(
      id: id ?? this.id,
      workoutId: workoutId ?? this.workoutId,
      position: position ?? this.position,
      exerciseId: exerciseId ?? this.exerciseId,
      slotId: slotId ?? this.slotId,
      skipped: skipped ?? this.skipped,
      extraSets: extraSets ?? this.extraSets,
      removedSets: removedSets ?? this.removedSets,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<String>(workoutId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (slotId.present) {
      map['slot_id'] = Variable<String>(slotId.value);
    }
    if (skipped.present) {
      map['skipped'] = Variable<bool>(skipped.value);
    }
    if (extraSets.present) {
      map['extra_sets'] = Variable<String>(extraSets.value);
    }
    if (removedSets.present) {
      map['removed_sets'] = Variable<String>(removedSets.value);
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
    return (StringBuffer('WorkoutExercisesCompanion(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('position: $position, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('slotId: $slotId, ')
          ..write('skipped: $skipped, ')
          ..write('extraSets: $extraSets, ')
          ..write('removedSets: $removedSets, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LoggedSetsTable extends LoggedSets
    with TableInfo<$LoggedSetsTable, LoggedSetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoggedSetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workoutExerciseIdMeta = const VerificationMeta(
    'workoutExerciseId',
  );
  @override
  late final GeneratedColumn<String> workoutExerciseId =
      GeneratedColumn<String>(
        'workout_exercise_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES workout_exercises (id) ON DELETE CASCADE',
        ),
      );
  @override
  late final GeneratedColumnWithTypeConverter<SetType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SetType>($LoggedSetsTable.$convertertype);
  static const VerificationMeta _setIndexMeta = const VerificationMeta(
    'setIndex',
  );
  @override
  late final GeneratedColumn<int> setIndex = GeneratedColumn<int>(
    'set_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
    'weight',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightTextMeta = const VerificationMeta(
    'weightText',
  );
  @override
  late final GeneratedColumn<String> weightText = GeneratedColumn<String>(
    'weight_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rirMeta = const VerificationMeta('rir');
  @override
  late final GeneratedColumn<double> rir = GeneratedColumn<double>(
    'rir',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restSecondsActualMeta = const VerificationMeta(
    'restSecondsActual',
  );
  @override
  late final GeneratedColumn<int> restSecondsActual = GeneratedColumn<int>(
    'rest_seconds_actual',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  @override
  late final GeneratedColumn<DateTime> loggedAt = GeneratedColumn<DateTime>(
    'logged_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
    'modified_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metersMeta = const VerificationMeta('meters');
  @override
  late final GeneratedColumn<double> meters = GeneratedColumn<double>(
    'meters',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cardioMeta = const VerificationMeta('cardio');
  @override
  late final GeneratedColumn<String> cardio = GeneratedColumn<String>(
    'cardio',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workoutExerciseId,
    type,
    setIndex,
    weight,
    weightText,
    reps,
    seconds,
    rir,
    restSecondsActual,
    loggedAt,
    modifiedAt,
    meters,
    cardio,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'logged_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoggedSetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('workout_exercise_id')) {
      context.handle(
        _workoutExerciseIdMeta,
        workoutExerciseId.isAcceptableOrUnknown(
          data['workout_exercise_id']!,
          _workoutExerciseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workoutExerciseIdMeta);
    }
    if (data.containsKey('set_index')) {
      context.handle(
        _setIndexMeta,
        setIndex.isAcceptableOrUnknown(data['set_index']!, _setIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_setIndexMeta);
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    }
    if (data.containsKey('weight_text')) {
      context.handle(
        _weightTextMeta,
        weightText.isAcceptableOrUnknown(data['weight_text']!, _weightTextMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    }
    if (data.containsKey('rir')) {
      context.handle(
        _rirMeta,
        rir.isAcceptableOrUnknown(data['rir']!, _rirMeta),
      );
    }
    if (data.containsKey('rest_seconds_actual')) {
      context.handle(
        _restSecondsActualMeta,
        restSecondsActual.isAcceptableOrUnknown(
          data['rest_seconds_actual']!,
          _restSecondsActualMeta,
        ),
      );
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMeta);
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    }
    if (data.containsKey('meters')) {
      context.handle(
        _metersMeta,
        meters.isAcceptableOrUnknown(data['meters']!, _metersMeta),
      );
    }
    if (data.containsKey('cardio')) {
      context.handle(
        _cardioMeta,
        cardio.isAcceptableOrUnknown(data['cardio']!, _cardioMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {workoutExerciseId, type, setIndex},
  ];
  @override
  LoggedSetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoggedSetRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      workoutExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_exercise_id'],
      )!,
      type: $LoggedSetsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      setIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_index'],
      )!,
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight'],
      ),
      weightText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weight_text'],
      ),
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      ),
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      ),
      rir: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rir'],
      ),
      restSecondsActual: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_seconds_actual'],
      ),
      loggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}logged_at'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified_at'],
      ),
      meters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}meters'],
      ),
      cardio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cardio'],
      ),
    );
  }

  @override
  $LoggedSetsTable createAlias(String alias) {
    return $LoggedSetsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SetType, String, String> $convertertype =
      const EnumNameConverter<SetType>(SetType.values);
}

class LoggedSetRow extends DataClass implements Insertable<LoggedSetRow> {
  final String id;
  final String workoutExerciseId;
  final SetType type;

  /// Position among the sets of the same [type] of its exercise, from 0.
  final int setIndex;
  final double? weight;
  final String? weightText;
  final int? reps;

  /// How long a static hold was kept; for an exercise logged by distance,
  /// how long the set took.
  final int? seconds;
  final double? rir;
  final int? restSecondsActual;
  final DateTime loggedAt;
  final DateTime? modifiedAt;

  /// The distance covered in metres, for an exercise logged by distance.
  /// Added in schema 12, so it sits after the others.
  final double? meters;

  /// Incline, level, heart rate and the like of a cardio set, as a JSON
  /// object (`CardioMetrics`). Added in schema 16.
  final String? cardio;
  const LoggedSetRow({
    required this.id,
    required this.workoutExerciseId,
    required this.type,
    required this.setIndex,
    this.weight,
    this.weightText,
    this.reps,
    this.seconds,
    this.rir,
    this.restSecondsActual,
    required this.loggedAt,
    this.modifiedAt,
    this.meters,
    this.cardio,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['workout_exercise_id'] = Variable<String>(workoutExerciseId);
    {
      map['type'] = Variable<String>(
        $LoggedSetsTable.$convertertype.toSql(type),
      );
    }
    map['set_index'] = Variable<int>(setIndex);
    if (!nullToAbsent || weight != null) {
      map['weight'] = Variable<double>(weight);
    }
    if (!nullToAbsent || weightText != null) {
      map['weight_text'] = Variable<String>(weightText);
    }
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<int>(reps);
    }
    if (!nullToAbsent || seconds != null) {
      map['seconds'] = Variable<int>(seconds);
    }
    if (!nullToAbsent || rir != null) {
      map['rir'] = Variable<double>(rir);
    }
    if (!nullToAbsent || restSecondsActual != null) {
      map['rest_seconds_actual'] = Variable<int>(restSecondsActual);
    }
    map['logged_at'] = Variable<DateTime>(loggedAt);
    if (!nullToAbsent || modifiedAt != null) {
      map['modified_at'] = Variable<DateTime>(modifiedAt);
    }
    if (!nullToAbsent || meters != null) {
      map['meters'] = Variable<double>(meters);
    }
    if (!nullToAbsent || cardio != null) {
      map['cardio'] = Variable<String>(cardio);
    }
    return map;
  }

  LoggedSetsCompanion toCompanion(bool nullToAbsent) {
    return LoggedSetsCompanion(
      id: Value(id),
      workoutExerciseId: Value(workoutExerciseId),
      type: Value(type),
      setIndex: Value(setIndex),
      weight: weight == null && nullToAbsent
          ? const Value.absent()
          : Value(weight),
      weightText: weightText == null && nullToAbsent
          ? const Value.absent()
          : Value(weightText),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      seconds: seconds == null && nullToAbsent
          ? const Value.absent()
          : Value(seconds),
      rir: rir == null && nullToAbsent ? const Value.absent() : Value(rir),
      restSecondsActual: restSecondsActual == null && nullToAbsent
          ? const Value.absent()
          : Value(restSecondsActual),
      loggedAt: Value(loggedAt),
      modifiedAt: modifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(modifiedAt),
      meters: meters == null && nullToAbsent
          ? const Value.absent()
          : Value(meters),
      cardio: cardio == null && nullToAbsent
          ? const Value.absent()
          : Value(cardio),
    );
  }

  factory LoggedSetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoggedSetRow(
      id: serializer.fromJson<String>(json['id']),
      workoutExerciseId: serializer.fromJson<String>(json['workoutExerciseId']),
      type: $LoggedSetsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      setIndex: serializer.fromJson<int>(json['setIndex']),
      weight: serializer.fromJson<double?>(json['weight']),
      weightText: serializer.fromJson<String?>(json['weightText']),
      reps: serializer.fromJson<int?>(json['reps']),
      seconds: serializer.fromJson<int?>(json['seconds']),
      rir: serializer.fromJson<double?>(json['rir']),
      restSecondsActual: serializer.fromJson<int?>(json['restSecondsActual']),
      loggedAt: serializer.fromJson<DateTime>(json['loggedAt']),
      modifiedAt: serializer.fromJson<DateTime?>(json['modifiedAt']),
      meters: serializer.fromJson<double?>(json['meters']),
      cardio: serializer.fromJson<String?>(json['cardio']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'workoutExerciseId': serializer.toJson<String>(workoutExerciseId),
      'type': serializer.toJson<String>(
        $LoggedSetsTable.$convertertype.toJson(type),
      ),
      'setIndex': serializer.toJson<int>(setIndex),
      'weight': serializer.toJson<double?>(weight),
      'weightText': serializer.toJson<String?>(weightText),
      'reps': serializer.toJson<int?>(reps),
      'seconds': serializer.toJson<int?>(seconds),
      'rir': serializer.toJson<double?>(rir),
      'restSecondsActual': serializer.toJson<int?>(restSecondsActual),
      'loggedAt': serializer.toJson<DateTime>(loggedAt),
      'modifiedAt': serializer.toJson<DateTime?>(modifiedAt),
      'meters': serializer.toJson<double?>(meters),
      'cardio': serializer.toJson<String?>(cardio),
    };
  }

  LoggedSetRow copyWith({
    String? id,
    String? workoutExerciseId,
    SetType? type,
    int? setIndex,
    Value<double?> weight = const Value.absent(),
    Value<String?> weightText = const Value.absent(),
    Value<int?> reps = const Value.absent(),
    Value<int?> seconds = const Value.absent(),
    Value<double?> rir = const Value.absent(),
    Value<int?> restSecondsActual = const Value.absent(),
    DateTime? loggedAt,
    Value<DateTime?> modifiedAt = const Value.absent(),
    Value<double?> meters = const Value.absent(),
    Value<String?> cardio = const Value.absent(),
  }) => LoggedSetRow(
    id: id ?? this.id,
    workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
    type: type ?? this.type,
    setIndex: setIndex ?? this.setIndex,
    weight: weight.present ? weight.value : this.weight,
    weightText: weightText.present ? weightText.value : this.weightText,
    reps: reps.present ? reps.value : this.reps,
    seconds: seconds.present ? seconds.value : this.seconds,
    rir: rir.present ? rir.value : this.rir,
    restSecondsActual: restSecondsActual.present
        ? restSecondsActual.value
        : this.restSecondsActual,
    loggedAt: loggedAt ?? this.loggedAt,
    modifiedAt: modifiedAt.present ? modifiedAt.value : this.modifiedAt,
    meters: meters.present ? meters.value : this.meters,
    cardio: cardio.present ? cardio.value : this.cardio,
  );
  LoggedSetRow copyWithCompanion(LoggedSetsCompanion data) {
    return LoggedSetRow(
      id: data.id.present ? data.id.value : this.id,
      workoutExerciseId: data.workoutExerciseId.present
          ? data.workoutExerciseId.value
          : this.workoutExerciseId,
      type: data.type.present ? data.type.value : this.type,
      setIndex: data.setIndex.present ? data.setIndex.value : this.setIndex,
      weight: data.weight.present ? data.weight.value : this.weight,
      weightText: data.weightText.present
          ? data.weightText.value
          : this.weightText,
      reps: data.reps.present ? data.reps.value : this.reps,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      rir: data.rir.present ? data.rir.value : this.rir,
      restSecondsActual: data.restSecondsActual.present
          ? data.restSecondsActual.value
          : this.restSecondsActual,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
      meters: data.meters.present ? data.meters.value : this.meters,
      cardio: data.cardio.present ? data.cardio.value : this.cardio,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoggedSetRow(')
          ..write('id: $id, ')
          ..write('workoutExerciseId: $workoutExerciseId, ')
          ..write('type: $type, ')
          ..write('setIndex: $setIndex, ')
          ..write('weight: $weight, ')
          ..write('weightText: $weightText, ')
          ..write('reps: $reps, ')
          ..write('seconds: $seconds, ')
          ..write('rir: $rir, ')
          ..write('restSecondsActual: $restSecondsActual, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('meters: $meters, ')
          ..write('cardio: $cardio')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workoutExerciseId,
    type,
    setIndex,
    weight,
    weightText,
    reps,
    seconds,
    rir,
    restSecondsActual,
    loggedAt,
    modifiedAt,
    meters,
    cardio,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoggedSetRow &&
          other.id == this.id &&
          other.workoutExerciseId == this.workoutExerciseId &&
          other.type == this.type &&
          other.setIndex == this.setIndex &&
          other.weight == this.weight &&
          other.weightText == this.weightText &&
          other.reps == this.reps &&
          other.seconds == this.seconds &&
          other.rir == this.rir &&
          other.restSecondsActual == this.restSecondsActual &&
          other.loggedAt == this.loggedAt &&
          other.modifiedAt == this.modifiedAt &&
          other.meters == this.meters &&
          other.cardio == this.cardio);
}

class LoggedSetsCompanion extends UpdateCompanion<LoggedSetRow> {
  final Value<String> id;
  final Value<String> workoutExerciseId;
  final Value<SetType> type;
  final Value<int> setIndex;
  final Value<double?> weight;
  final Value<String?> weightText;
  final Value<int?> reps;
  final Value<int?> seconds;
  final Value<double?> rir;
  final Value<int?> restSecondsActual;
  final Value<DateTime> loggedAt;
  final Value<DateTime?> modifiedAt;
  final Value<double?> meters;
  final Value<String?> cardio;
  final Value<int> rowid;
  const LoggedSetsCompanion({
    this.id = const Value.absent(),
    this.workoutExerciseId = const Value.absent(),
    this.type = const Value.absent(),
    this.setIndex = const Value.absent(),
    this.weight = const Value.absent(),
    this.weightText = const Value.absent(),
    this.reps = const Value.absent(),
    this.seconds = const Value.absent(),
    this.rir = const Value.absent(),
    this.restSecondsActual = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.meters = const Value.absent(),
    this.cardio = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LoggedSetsCompanion.insert({
    required String id,
    required String workoutExerciseId,
    required SetType type,
    required int setIndex,
    this.weight = const Value.absent(),
    this.weightText = const Value.absent(),
    this.reps = const Value.absent(),
    this.seconds = const Value.absent(),
    this.rir = const Value.absent(),
    this.restSecondsActual = const Value.absent(),
    required DateTime loggedAt,
    this.modifiedAt = const Value.absent(),
    this.meters = const Value.absent(),
    this.cardio = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       workoutExerciseId = Value(workoutExerciseId),
       type = Value(type),
       setIndex = Value(setIndex),
       loggedAt = Value(loggedAt);
  static Insertable<LoggedSetRow> custom({
    Expression<String>? id,
    Expression<String>? workoutExerciseId,
    Expression<String>? type,
    Expression<int>? setIndex,
    Expression<double>? weight,
    Expression<String>? weightText,
    Expression<int>? reps,
    Expression<int>? seconds,
    Expression<double>? rir,
    Expression<int>? restSecondsActual,
    Expression<DateTime>? loggedAt,
    Expression<DateTime>? modifiedAt,
    Expression<double>? meters,
    Expression<String>? cardio,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workoutExerciseId != null) 'workout_exercise_id': workoutExerciseId,
      if (type != null) 'type': type,
      if (setIndex != null) 'set_index': setIndex,
      if (weight != null) 'weight': weight,
      if (weightText != null) 'weight_text': weightText,
      if (reps != null) 'reps': reps,
      if (seconds != null) 'seconds': seconds,
      if (rir != null) 'rir': rir,
      if (restSecondsActual != null) 'rest_seconds_actual': restSecondsActual,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (meters != null) 'meters': meters,
      if (cardio != null) 'cardio': cardio,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LoggedSetsCompanion copyWith({
    Value<String>? id,
    Value<String>? workoutExerciseId,
    Value<SetType>? type,
    Value<int>? setIndex,
    Value<double?>? weight,
    Value<String?>? weightText,
    Value<int?>? reps,
    Value<int?>? seconds,
    Value<double?>? rir,
    Value<int?>? restSecondsActual,
    Value<DateTime>? loggedAt,
    Value<DateTime?>? modifiedAt,
    Value<double?>? meters,
    Value<String?>? cardio,
    Value<int>? rowid,
  }) {
    return LoggedSetsCompanion(
      id: id ?? this.id,
      workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
      type: type ?? this.type,
      setIndex: setIndex ?? this.setIndex,
      weight: weight ?? this.weight,
      weightText: weightText ?? this.weightText,
      reps: reps ?? this.reps,
      seconds: seconds ?? this.seconds,
      rir: rir ?? this.rir,
      restSecondsActual: restSecondsActual ?? this.restSecondsActual,
      loggedAt: loggedAt ?? this.loggedAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      meters: meters ?? this.meters,
      cardio: cardio ?? this.cardio,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (workoutExerciseId.present) {
      map['workout_exercise_id'] = Variable<String>(workoutExerciseId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $LoggedSetsTable.$convertertype.toSql(type.value),
      );
    }
    if (setIndex.present) {
      map['set_index'] = Variable<int>(setIndex.value);
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (weightText.present) {
      map['weight_text'] = Variable<String>(weightText.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (rir.present) {
      map['rir'] = Variable<double>(rir.value);
    }
    if (restSecondsActual.present) {
      map['rest_seconds_actual'] = Variable<int>(restSecondsActual.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<DateTime>(loggedAt.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<DateTime>(modifiedAt.value);
    }
    if (meters.present) {
      map['meters'] = Variable<double>(meters.value);
    }
    if (cardio.present) {
      map['cardio'] = Variable<String>(cardio.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoggedSetsCompanion(')
          ..write('id: $id, ')
          ..write('workoutExerciseId: $workoutExerciseId, ')
          ..write('type: $type, ')
          ..write('setIndex: $setIndex, ')
          ..write('weight: $weight, ')
          ..write('weightText: $weightText, ')
          ..write('reps: $reps, ')
          ..write('seconds: $seconds, ')
          ..write('rir: $rir, ')
          ..write('restSecondsActual: $restSecondsActual, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('meters: $meters, ')
          ..write('cardio: $cardio, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExerciseNotesTable extends ExerciseNotes
    with TableInfo<$ExerciseNotesTable, ExerciseNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<DateTime> editedAt = GeneratedColumn<DateTime>(
    'edited_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _programIdMeta = const VerificationMeta(
    'programId',
  );
  @override
  late final GeneratedColumn<String> programId = GeneratedColumn<String>(
    'program_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cycleMeta = const VerificationMeta('cycle');
  @override
  late final GeneratedColumn<int> cycle = GeneratedColumn<int>(
    'cycle',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weekNumberMeta = const VerificationMeta(
    'weekNumber',
  );
  @override
  late final GeneratedColumn<int> weekNumber = GeneratedColumn<int>(
    'week_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dayIdMeta = const VerificationMeta('dayId');
  @override
  late final GeneratedColumn<String> dayId = GeneratedColumn<String>(
    'day_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    exerciseId,
    body,
    createdAt,
    editedAt,
    programId,
    cycle,
    weekNumber,
    dayId,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    }
    if (data.containsKey('program_id')) {
      context.handle(
        _programIdMeta,
        programId.isAcceptableOrUnknown(data['program_id']!, _programIdMeta),
      );
    }
    if (data.containsKey('cycle')) {
      context.handle(
        _cycleMeta,
        cycle.isAcceptableOrUnknown(data['cycle']!, _cycleMeta),
      );
    }
    if (data.containsKey('week_number')) {
      context.handle(
        _weekNumberMeta,
        weekNumber.isAcceptableOrUnknown(data['week_number']!, _weekNumberMeta),
      );
    }
    if (data.containsKey('day_id')) {
      context.handle(
        _dayIdMeta,
        dayId.isAcceptableOrUnknown(data['day_id']!, _dayIdMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExerciseNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseNoteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}edited_at'],
      ),
      programId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}program_id'],
      ),
      cycle: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle'],
      ),
      weekNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_number'],
      ),
      dayId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_id'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      ),
    );
  }

  @override
  $ExerciseNotesTable createAlias(String alias) {
    return $ExerciseNotesTable(attachedDatabase, alias);
  }
}

class ExerciseNoteRow extends DataClass implements Insertable<ExerciseNoteRow> {
  final String id;
  final String exerciseId;
  final String body;
  final DateTime createdAt;
  final DateTime? editedAt;
  final String? programId;
  final int? cycle;
  final int? weekNumber;
  final String? dayId;

  /// The note's place among the exercise's notes, `0` first; null for one
  /// never placed (`ExerciseNote.sortOrder`).
  final int? sortOrder;
  const ExerciseNoteRow({
    required this.id,
    required this.exerciseId,
    required this.body,
    required this.createdAt,
    this.editedAt,
    this.programId,
    this.cycle,
    this.weekNumber,
    this.dayId,
    this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['body'] = Variable<String>(body);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || editedAt != null) {
      map['edited_at'] = Variable<DateTime>(editedAt);
    }
    if (!nullToAbsent || programId != null) {
      map['program_id'] = Variable<String>(programId);
    }
    if (!nullToAbsent || cycle != null) {
      map['cycle'] = Variable<int>(cycle);
    }
    if (!nullToAbsent || weekNumber != null) {
      map['week_number'] = Variable<int>(weekNumber);
    }
    if (!nullToAbsent || dayId != null) {
      map['day_id'] = Variable<String>(dayId);
    }
    if (!nullToAbsent || sortOrder != null) {
      map['sort_order'] = Variable<int>(sortOrder);
    }
    return map;
  }

  ExerciseNotesCompanion toCompanion(bool nullToAbsent) {
    return ExerciseNotesCompanion(
      id: Value(id),
      exerciseId: Value(exerciseId),
      body: Value(body),
      createdAt: Value(createdAt),
      editedAt: editedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(editedAt),
      programId: programId == null && nullToAbsent
          ? const Value.absent()
          : Value(programId),
      cycle: cycle == null && nullToAbsent
          ? const Value.absent()
          : Value(cycle),
      weekNumber: weekNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(weekNumber),
      dayId: dayId == null && nullToAbsent
          ? const Value.absent()
          : Value(dayId),
      sortOrder: sortOrder == null && nullToAbsent
          ? const Value.absent()
          : Value(sortOrder),
    );
  }

  factory ExerciseNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseNoteRow(
      id: serializer.fromJson<String>(json['id']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      body: serializer.fromJson<String>(json['body']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      editedAt: serializer.fromJson<DateTime?>(json['editedAt']),
      programId: serializer.fromJson<String?>(json['programId']),
      cycle: serializer.fromJson<int?>(json['cycle']),
      weekNumber: serializer.fromJson<int?>(json['weekNumber']),
      dayId: serializer.fromJson<String?>(json['dayId']),
      sortOrder: serializer.fromJson<int?>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'body': serializer.toJson<String>(body),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'editedAt': serializer.toJson<DateTime?>(editedAt),
      'programId': serializer.toJson<String?>(programId),
      'cycle': serializer.toJson<int?>(cycle),
      'weekNumber': serializer.toJson<int?>(weekNumber),
      'dayId': serializer.toJson<String?>(dayId),
      'sortOrder': serializer.toJson<int?>(sortOrder),
    };
  }

  ExerciseNoteRow copyWith({
    String? id,
    String? exerciseId,
    String? body,
    DateTime? createdAt,
    Value<DateTime?> editedAt = const Value.absent(),
    Value<String?> programId = const Value.absent(),
    Value<int?> cycle = const Value.absent(),
    Value<int?> weekNumber = const Value.absent(),
    Value<String?> dayId = const Value.absent(),
    Value<int?> sortOrder = const Value.absent(),
  }) => ExerciseNoteRow(
    id: id ?? this.id,
    exerciseId: exerciseId ?? this.exerciseId,
    body: body ?? this.body,
    createdAt: createdAt ?? this.createdAt,
    editedAt: editedAt.present ? editedAt.value : this.editedAt,
    programId: programId.present ? programId.value : this.programId,
    cycle: cycle.present ? cycle.value : this.cycle,
    weekNumber: weekNumber.present ? weekNumber.value : this.weekNumber,
    dayId: dayId.present ? dayId.value : this.dayId,
    sortOrder: sortOrder.present ? sortOrder.value : this.sortOrder,
  );
  ExerciseNoteRow copyWithCompanion(ExerciseNotesCompanion data) {
    return ExerciseNoteRow(
      id: data.id.present ? data.id.value : this.id,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      body: data.body.present ? data.body.value : this.body,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      programId: data.programId.present ? data.programId.value : this.programId,
      cycle: data.cycle.present ? data.cycle.value : this.cycle,
      weekNumber: data.weekNumber.present
          ? data.weekNumber.value
          : this.weekNumber,
      dayId: data.dayId.present ? data.dayId.value : this.dayId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseNoteRow(')
          ..write('id: $id, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('programId: $programId, ')
          ..write('cycle: $cycle, ')
          ..write('weekNumber: $weekNumber, ')
          ..write('dayId: $dayId, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    exerciseId,
    body,
    createdAt,
    editedAt,
    programId,
    cycle,
    weekNumber,
    dayId,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseNoteRow &&
          other.id == this.id &&
          other.exerciseId == this.exerciseId &&
          other.body == this.body &&
          other.createdAt == this.createdAt &&
          other.editedAt == this.editedAt &&
          other.programId == this.programId &&
          other.cycle == this.cycle &&
          other.weekNumber == this.weekNumber &&
          other.dayId == this.dayId &&
          other.sortOrder == this.sortOrder);
}

class ExerciseNotesCompanion extends UpdateCompanion<ExerciseNoteRow> {
  final Value<String> id;
  final Value<String> exerciseId;
  final Value<String> body;
  final Value<DateTime> createdAt;
  final Value<DateTime?> editedAt;
  final Value<String?> programId;
  final Value<int?> cycle;
  final Value<int?> weekNumber;
  final Value<String?> dayId;
  final Value<int?> sortOrder;
  final Value<int> rowid;
  const ExerciseNotesCompanion({
    this.id = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.body = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.programId = const Value.absent(),
    this.cycle = const Value.absent(),
    this.weekNumber = const Value.absent(),
    this.dayId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExerciseNotesCompanion.insert({
    required String id,
    required String exerciseId,
    required String body,
    required DateTime createdAt,
    this.editedAt = const Value.absent(),
    this.programId = const Value.absent(),
    this.cycle = const Value.absent(),
    this.weekNumber = const Value.absent(),
    this.dayId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       exerciseId = Value(exerciseId),
       body = Value(body),
       createdAt = Value(createdAt);
  static Insertable<ExerciseNoteRow> custom({
    Expression<String>? id,
    Expression<String>? exerciseId,
    Expression<String>? body,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? editedAt,
    Expression<String>? programId,
    Expression<int>? cycle,
    Expression<int>? weekNumber,
    Expression<String>? dayId,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (body != null) 'body': body,
      if (createdAt != null) 'created_at': createdAt,
      if (editedAt != null) 'edited_at': editedAt,
      if (programId != null) 'program_id': programId,
      if (cycle != null) 'cycle': cycle,
      if (weekNumber != null) 'week_number': weekNumber,
      if (dayId != null) 'day_id': dayId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExerciseNotesCompanion copyWith({
    Value<String>? id,
    Value<String>? exerciseId,
    Value<String>? body,
    Value<DateTime>? createdAt,
    Value<DateTime?>? editedAt,
    Value<String?>? programId,
    Value<int?>? cycle,
    Value<int?>? weekNumber,
    Value<String?>? dayId,
    Value<int?>? sortOrder,
    Value<int>? rowid,
  }) {
    return ExerciseNotesCompanion(
      id: id ?? this.id,
      exerciseId: exerciseId ?? this.exerciseId,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      editedAt: editedAt ?? this.editedAt,
      programId: programId ?? this.programId,
      cycle: cycle ?? this.cycle,
      weekNumber: weekNumber ?? this.weekNumber,
      dayId: dayId ?? this.dayId,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<DateTime>(editedAt.value);
    }
    if (programId.present) {
      map['program_id'] = Variable<String>(programId.value);
    }
    if (cycle.present) {
      map['cycle'] = Variable<int>(cycle.value);
    }
    if (weekNumber.present) {
      map['week_number'] = Variable<int>(weekNumber.value);
    }
    if (dayId.present) {
      map['day_id'] = Variable<String>(dayId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseNotesCompanion(')
          ..write('id: $id, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('programId: $programId, ')
          ..write('cycle: $cycle, ')
          ..write('weekNumber: $weekNumber, ')
          ..write('dayId: $dayId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProgressResetsTable extends ProgressResets
    with TableInfo<$ProgressResetsTable, ProgressResetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgressResetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _resetAtMeta = const VerificationMeta(
    'resetAt',
  );
  @override
  late final GeneratedColumn<DateTime> resetAt = GeneratedColumn<DateTime>(
    'reset_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [exerciseId, resetAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'progress_resets';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProgressResetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('reset_at')) {
      context.handle(
        _resetAtMeta,
        resetAt.isAcceptableOrUnknown(data['reset_at']!, _resetAtMeta),
      );
    } else if (isInserting) {
      context.missing(_resetAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {exerciseId};
  @override
  ProgressResetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProgressResetRow(
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      resetAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reset_at'],
      )!,
    );
  }

  @override
  $ProgressResetsTable createAlias(String alias) {
    return $ProgressResetsTable(attachedDatabase, alias);
  }
}

class ProgressResetRow extends DataClass
    implements Insertable<ProgressResetRow> {
  final String exerciseId;
  final DateTime resetAt;
  const ProgressResetRow({required this.exerciseId, required this.resetAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exercise_id'] = Variable<String>(exerciseId);
    map['reset_at'] = Variable<DateTime>(resetAt);
    return map;
  }

  ProgressResetsCompanion toCompanion(bool nullToAbsent) {
    return ProgressResetsCompanion(
      exerciseId: Value(exerciseId),
      resetAt: Value(resetAt),
    );
  }

  factory ProgressResetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProgressResetRow(
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      resetAt: serializer.fromJson<DateTime>(json['resetAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'exerciseId': serializer.toJson<String>(exerciseId),
      'resetAt': serializer.toJson<DateTime>(resetAt),
    };
  }

  ProgressResetRow copyWith({String? exerciseId, DateTime? resetAt}) =>
      ProgressResetRow(
        exerciseId: exerciseId ?? this.exerciseId,
        resetAt: resetAt ?? this.resetAt,
      );
  ProgressResetRow copyWithCompanion(ProgressResetsCompanion data) {
    return ProgressResetRow(
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      resetAt: data.resetAt.present ? data.resetAt.value : this.resetAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProgressResetRow(')
          ..write('exerciseId: $exerciseId, ')
          ..write('resetAt: $resetAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(exerciseId, resetAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProgressResetRow &&
          other.exerciseId == this.exerciseId &&
          other.resetAt == this.resetAt);
}

class ProgressResetsCompanion extends UpdateCompanion<ProgressResetRow> {
  final Value<String> exerciseId;
  final Value<DateTime> resetAt;
  final Value<int> rowid;
  const ProgressResetsCompanion({
    this.exerciseId = const Value.absent(),
    this.resetAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProgressResetsCompanion.insert({
    required String exerciseId,
    required DateTime resetAt,
    this.rowid = const Value.absent(),
  }) : exerciseId = Value(exerciseId),
       resetAt = Value(resetAt);
  static Insertable<ProgressResetRow> custom({
    Expression<String>? exerciseId,
    Expression<DateTime>? resetAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (resetAt != null) 'reset_at': resetAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProgressResetsCompanion copyWith({
    Value<String>? exerciseId,
    Value<DateTime>? resetAt,
    Value<int>? rowid,
  }) {
    return ProgressResetsCompanion(
      exerciseId: exerciseId ?? this.exerciseId,
      resetAt: resetAt ?? this.resetAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (resetAt.present) {
      map['reset_at'] = Variable<DateTime>(resetAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProgressResetsCompanion(')
          ..write('exerciseId: $exerciseId, ')
          ..write('resetAt: $resetAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String key;
  final String value;
  const AppSettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSettingRow copyWith({String? key, String? value}) =>
      AppSettingRow(key: key ?? this.key, value: value ?? this.value);
  AppSettingRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GymsTable extends Gyms with TableInfo<$GymsTable, GymRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GymsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> equipment =
      GeneratedColumn<String>(
        'equipment',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($GymsTable.$converterequipment);
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _weightsMeta = const VerificationMeta(
    'weights',
  );
  @override
  late final GeneratedColumn<String> weights = GeneratedColumn<String>(
    'weights',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    equipment,
    position,
    note,
    weights,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gyms';
  @override
  VerificationContext validateIntegrity(
    Insertable<GymRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('weights')) {
      context.handle(
        _weightsMeta,
        weights.isAcceptableOrUnknown(data['weights']!, _weightsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GymRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GymRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      equipment: $GymsTable.$converterequipment.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}equipment'],
        )!,
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      weights: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weights'],
      ),
    );
  }

  @override
  $GymsTable createAlias(String alias) {
    return $GymsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterequipment =
      const StringListConverter();
}

class GymRow extends DataClass implements Insertable<GymRow> {
  final String id;
  final String name;

  /// Ids of the equipment catalogue, as a JSON list.
  final List<String> equipment;

  /// Where the gym stands in the lifter's list, from 0.
  final int position;
  final String? note;

  /// The weights the gym has (`GymWeights` as JSON); `null` when it said
  /// nothing.
  final String? weights;
  const GymRow({
    required this.id,
    required this.name,
    required this.equipment,
    required this.position,
    this.note,
    this.weights,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    {
      map['equipment'] = Variable<String>(
        $GymsTable.$converterequipment.toSql(equipment),
      );
    }
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || weights != null) {
      map['weights'] = Variable<String>(weights);
    }
    return map;
  }

  GymsCompanion toCompanion(bool nullToAbsent) {
    return GymsCompanion(
      id: Value(id),
      name: Value(name),
      equipment: Value(equipment),
      position: Value(position),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      weights: weights == null && nullToAbsent
          ? const Value.absent()
          : Value(weights),
    );
  }

  factory GymRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GymRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      equipment: serializer.fromJson<List<String>>(json['equipment']),
      position: serializer.fromJson<int>(json['position']),
      note: serializer.fromJson<String?>(json['note']),
      weights: serializer.fromJson<String?>(json['weights']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'equipment': serializer.toJson<List<String>>(equipment),
      'position': serializer.toJson<int>(position),
      'note': serializer.toJson<String?>(note),
      'weights': serializer.toJson<String?>(weights),
    };
  }

  GymRow copyWith({
    String? id,
    String? name,
    List<String>? equipment,
    int? position,
    Value<String?> note = const Value.absent(),
    Value<String?> weights = const Value.absent(),
  }) => GymRow(
    id: id ?? this.id,
    name: name ?? this.name,
    equipment: equipment ?? this.equipment,
    position: position ?? this.position,
    note: note.present ? note.value : this.note,
    weights: weights.present ? weights.value : this.weights,
  );
  GymRow copyWithCompanion(GymsCompanion data) {
    return GymRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      position: data.position.present ? data.position.value : this.position,
      note: data.note.present ? data.note.value : this.note,
      weights: data.weights.present ? data.weights.value : this.weights,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GymRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('equipment: $equipment, ')
          ..write('position: $position, ')
          ..write('note: $note, ')
          ..write('weights: $weights')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, equipment, position, note, weights);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GymRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.equipment == this.equipment &&
          other.position == this.position &&
          other.note == this.note &&
          other.weights == this.weights);
}

class GymsCompanion extends UpdateCompanion<GymRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<List<String>> equipment;
  final Value<int> position;
  final Value<String?> note;
  final Value<String?> weights;
  final Value<int> rowid;
  const GymsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.equipment = const Value.absent(),
    this.position = const Value.absent(),
    this.note = const Value.absent(),
    this.weights = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GymsCompanion.insert({
    required String id,
    required String name,
    required List<String> equipment,
    required int position,
    this.note = const Value.absent(),
    this.weights = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       equipment = Value(equipment),
       position = Value(position);
  static Insertable<GymRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? equipment,
    Expression<int>? position,
    Expression<String>? note,
    Expression<String>? weights,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (equipment != null) 'equipment': equipment,
      if (position != null) 'position': position,
      if (note != null) 'note': note,
      if (weights != null) 'weights': weights,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GymsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<List<String>>? equipment,
    Value<int>? position,
    Value<String?>? note,
    Value<String?>? weights,
    Value<int>? rowid,
  }) {
    return GymsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      equipment: equipment ?? this.equipment,
      position: position ?? this.position,
      note: note ?? this.note,
      weights: weights ?? this.weights,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(
        $GymsTable.$converterequipment.toSql(equipment.value),
      );
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (weights.present) {
      map['weights'] = Variable<String>(weights.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GymsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('equipment: $equipment, ')
          ..write('position: $position, ')
          ..write('note: $note, ')
          ..write('weights: $weights, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WeekPlanDaysTable extends WeekPlanDays
    with TableInfo<$WeekPlanDaysTable, WeekPlanDayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeekPlanDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [weekday, routineId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'week_plan_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeekPlanDayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {weekday};
  @override
  WeekPlanDayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeekPlanDayRow(
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
    );
  }

  @override
  $WeekPlanDaysTable createAlias(String alias) {
    return $WeekPlanDaysTable(attachedDatabase, alias);
  }
}

class WeekPlanDayRow extends DataClass implements Insertable<WeekPlanDayRow> {
  /// 1 is Monday, 7 is Sunday.
  final int weekday;

  /// The routine trained that day; no foreign key, the routine may go and
  /// the day then reads as a rest day.
  final String routineId;
  const WeekPlanDayRow({required this.weekday, required this.routineId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['weekday'] = Variable<int>(weekday);
    map['routine_id'] = Variable<String>(routineId);
    return map;
  }

  WeekPlanDaysCompanion toCompanion(bool nullToAbsent) {
    return WeekPlanDaysCompanion(
      weekday: Value(weekday),
      routineId: Value(routineId),
    );
  }

  factory WeekPlanDayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeekPlanDayRow(
      weekday: serializer.fromJson<int>(json['weekday']),
      routineId: serializer.fromJson<String>(json['routineId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'weekday': serializer.toJson<int>(weekday),
      'routineId': serializer.toJson<String>(routineId),
    };
  }

  WeekPlanDayRow copyWith({int? weekday, String? routineId}) => WeekPlanDayRow(
    weekday: weekday ?? this.weekday,
    routineId: routineId ?? this.routineId,
  );
  WeekPlanDayRow copyWithCompanion(WeekPlanDaysCompanion data) {
    return WeekPlanDayRow(
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeekPlanDayRow(')
          ..write('weekday: $weekday, ')
          ..write('routineId: $routineId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(weekday, routineId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeekPlanDayRow &&
          other.weekday == this.weekday &&
          other.routineId == this.routineId);
}

class WeekPlanDaysCompanion extends UpdateCompanion<WeekPlanDayRow> {
  final Value<int> weekday;
  final Value<String> routineId;
  const WeekPlanDaysCompanion({
    this.weekday = const Value.absent(),
    this.routineId = const Value.absent(),
  });
  WeekPlanDaysCompanion.insert({
    this.weekday = const Value.absent(),
    required String routineId,
  }) : routineId = Value(routineId);
  static Insertable<WeekPlanDayRow> custom({
    Expression<int>? weekday,
    Expression<String>? routineId,
  }) {
    return RawValuesInsertable({
      if (weekday != null) 'weekday': weekday,
      if (routineId != null) 'routine_id': routineId,
    });
  }

  WeekPlanDaysCompanion copyWith({
    Value<int>? weekday,
    Value<String>? routineId,
  }) {
    return WeekPlanDaysCompanion(
      weekday: weekday ?? this.weekday,
      routineId: routineId ?? this.routineId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeekPlanDaysCompanion(')
          ..write('weekday: $weekday, ')
          ..write('routineId: $routineId')
          ..write(')'))
        .toString();
  }
}

class $DayMovesTable extends DayMoves
    with TableInfo<$DayMovesTable, DayMoveRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayMovesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromDayMeta = const VerificationMeta(
    'fromDay',
  );
  @override
  late final GeneratedColumn<String> fromDay = GeneratedColumn<String>(
    'from_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toDayMeta = const VerificationMeta('toDay');
  @override
  late final GeneratedColumn<String> toDay = GeneratedColumn<String>(
    'to_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _movedAtMeta = const VerificationMeta(
    'movedAt',
  );
  @override
  late final GeneratedColumn<DateTime> movedAt = GeneratedColumn<DateTime>(
    'moved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, fromDay, toDay, movedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_moves';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayMoveRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('from_day')) {
      context.handle(
        _fromDayMeta,
        fromDay.isAcceptableOrUnknown(data['from_day']!, _fromDayMeta),
      );
    } else if (isInserting) {
      context.missing(_fromDayMeta);
    }
    if (data.containsKey('to_day')) {
      context.handle(
        _toDayMeta,
        toDay.isAcceptableOrUnknown(data['to_day']!, _toDayMeta),
      );
    } else if (isInserting) {
      context.missing(_toDayMeta);
    }
    if (data.containsKey('moved_at')) {
      context.handle(
        _movedAtMeta,
        movedAt.isAcceptableOrUnknown(data['moved_at']!, _movedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_movedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DayMoveRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayMoveRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fromDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_day'],
      )!,
      toDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_day'],
      )!,
      movedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}moved_at'],
      )!,
    );
  }

  @override
  $DayMovesTable createAlias(String alias) {
    return $DayMovesTable(attachedDatabase, alias);
  }
}

class DayMoveRow extends DataClass implements Insertable<DayMoveRow> {
  final String id;
  final String fromDay;
  final String toDay;

  /// Moves of a week apply in the order they were made.
  final DateTime movedAt;
  const DayMoveRow({
    required this.id,
    required this.fromDay,
    required this.toDay,
    required this.movedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['from_day'] = Variable<String>(fromDay);
    map['to_day'] = Variable<String>(toDay);
    map['moved_at'] = Variable<DateTime>(movedAt);
    return map;
  }

  DayMovesCompanion toCompanion(bool nullToAbsent) {
    return DayMovesCompanion(
      id: Value(id),
      fromDay: Value(fromDay),
      toDay: Value(toDay),
      movedAt: Value(movedAt),
    );
  }

  factory DayMoveRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayMoveRow(
      id: serializer.fromJson<String>(json['id']),
      fromDay: serializer.fromJson<String>(json['fromDay']),
      toDay: serializer.fromJson<String>(json['toDay']),
      movedAt: serializer.fromJson<DateTime>(json['movedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fromDay': serializer.toJson<String>(fromDay),
      'toDay': serializer.toJson<String>(toDay),
      'movedAt': serializer.toJson<DateTime>(movedAt),
    };
  }

  DayMoveRow copyWith({
    String? id,
    String? fromDay,
    String? toDay,
    DateTime? movedAt,
  }) => DayMoveRow(
    id: id ?? this.id,
    fromDay: fromDay ?? this.fromDay,
    toDay: toDay ?? this.toDay,
    movedAt: movedAt ?? this.movedAt,
  );
  DayMoveRow copyWithCompanion(DayMovesCompanion data) {
    return DayMoveRow(
      id: data.id.present ? data.id.value : this.id,
      fromDay: data.fromDay.present ? data.fromDay.value : this.fromDay,
      toDay: data.toDay.present ? data.toDay.value : this.toDay,
      movedAt: data.movedAt.present ? data.movedAt.value : this.movedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayMoveRow(')
          ..write('id: $id, ')
          ..write('fromDay: $fromDay, ')
          ..write('toDay: $toDay, ')
          ..write('movedAt: $movedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fromDay, toDay, movedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayMoveRow &&
          other.id == this.id &&
          other.fromDay == this.fromDay &&
          other.toDay == this.toDay &&
          other.movedAt == this.movedAt);
}

class DayMovesCompanion extends UpdateCompanion<DayMoveRow> {
  final Value<String> id;
  final Value<String> fromDay;
  final Value<String> toDay;
  final Value<DateTime> movedAt;
  final Value<int> rowid;
  const DayMovesCompanion({
    this.id = const Value.absent(),
    this.fromDay = const Value.absent(),
    this.toDay = const Value.absent(),
    this.movedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayMovesCompanion.insert({
    required String id,
    required String fromDay,
    required String toDay,
    required DateTime movedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fromDay = Value(fromDay),
       toDay = Value(toDay),
       movedAt = Value(movedAt);
  static Insertable<DayMoveRow> custom({
    Expression<String>? id,
    Expression<String>? fromDay,
    Expression<String>? toDay,
    Expression<DateTime>? movedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fromDay != null) 'from_day': fromDay,
      if (toDay != null) 'to_day': toDay,
      if (movedAt != null) 'moved_at': movedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayMovesCompanion copyWith({
    Value<String>? id,
    Value<String>? fromDay,
    Value<String>? toDay,
    Value<DateTime>? movedAt,
    Value<int>? rowid,
  }) {
    return DayMovesCompanion(
      id: id ?? this.id,
      fromDay: fromDay ?? this.fromDay,
      toDay: toDay ?? this.toDay,
      movedAt: movedAt ?? this.movedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fromDay.present) {
      map['from_day'] = Variable<String>(fromDay.value);
    }
    if (toDay.present) {
      map['to_day'] = Variable<String>(toDay.value);
    }
    if (movedAt.present) {
      map['moved_at'] = Variable<DateTime>(movedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayMovesCompanion(')
          ..write('id: $id, ')
          ..write('fromDay: $fromDay, ')
          ..write('toDay: $toDay, ')
          ..write('movedAt: $movedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlannedSessionsTable extends PlannedSessions
    with TableInfo<$PlannedSessionsTable, PlannedSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlannedSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _documentMeta = const VerificationMeta(
    'document',
  );
  @override
  late final GeneratedColumn<String> document = GeneratedColumn<String>(
    'document',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    day,
    kind,
    sortOrder,
    document,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'planned_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlannedSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('document')) {
      context.handle(
        _documentMeta,
        document.isAcceptableOrUnknown(data['document']!, _documentMeta),
      );
    } else if (isInserting) {
      context.missing(_documentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlannedSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlannedSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      document: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PlannedSessionsTable createAlias(String alias) {
    return $PlannedSessionsTable(attachedDatabase, alias);
  }
}

class PlannedSessionRow extends DataClass
    implements Insertable<PlannedSessionRow> {
  final String id;

  /// `2026-12-05`.
  final String day;

  /// `strength`, `cardio` or `rest`.
  final String kind;

  /// Place among the items of its day, from 0.
  final int sortOrder;

  /// JSON object of the item's details.
  final String document;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PlannedSessionRow({
    required this.id,
    required this.day,
    required this.kind,
    required this.sortOrder,
    required this.document,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['day'] = Variable<String>(day);
    map['kind'] = Variable<String>(kind);
    map['sort_order'] = Variable<int>(sortOrder);
    map['document'] = Variable<String>(document);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PlannedSessionsCompanion toCompanion(bool nullToAbsent) {
    return PlannedSessionsCompanion(
      id: Value(id),
      day: Value(day),
      kind: Value(kind),
      sortOrder: Value(sortOrder),
      document: Value(document),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PlannedSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlannedSessionRow(
      id: serializer.fromJson<String>(json['id']),
      day: serializer.fromJson<String>(json['day']),
      kind: serializer.fromJson<String>(json['kind']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      document: serializer.fromJson<String>(json['document']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'day': serializer.toJson<String>(day),
      'kind': serializer.toJson<String>(kind),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'document': serializer.toJson<String>(document),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PlannedSessionRow copyWith({
    String? id,
    String? day,
    String? kind,
    int? sortOrder,
    String? document,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PlannedSessionRow(
    id: id ?? this.id,
    day: day ?? this.day,
    kind: kind ?? this.kind,
    sortOrder: sortOrder ?? this.sortOrder,
    document: document ?? this.document,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PlannedSessionRow copyWithCompanion(PlannedSessionsCompanion data) {
    return PlannedSessionRow(
      id: data.id.present ? data.id.value : this.id,
      day: data.day.present ? data.day.value : this.day,
      kind: data.kind.present ? data.kind.value : this.kind,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      document: data.document.present ? data.document.value : this.document,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlannedSessionRow(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('kind: $kind, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('document: $document, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, day, kind, sortOrder, document, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlannedSessionRow &&
          other.id == this.id &&
          other.day == this.day &&
          other.kind == this.kind &&
          other.sortOrder == this.sortOrder &&
          other.document == this.document &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PlannedSessionsCompanion extends UpdateCompanion<PlannedSessionRow> {
  final Value<String> id;
  final Value<String> day;
  final Value<String> kind;
  final Value<int> sortOrder;
  final Value<String> document;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PlannedSessionsCompanion({
    this.id = const Value.absent(),
    this.day = const Value.absent(),
    this.kind = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.document = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlannedSessionsCompanion.insert({
    required String id,
    required String day,
    required String kind,
    this.sortOrder = const Value.absent(),
    required String document,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       day = Value(day),
       kind = Value(kind),
       document = Value(document),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PlannedSessionRow> custom({
    Expression<String>? id,
    Expression<String>? day,
    Expression<String>? kind,
    Expression<int>? sortOrder,
    Expression<String>? document,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (day != null) 'day': day,
      if (kind != null) 'kind': kind,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (document != null) 'document': document,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlannedSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? day,
    Value<String>? kind,
    Value<int>? sortOrder,
    Value<String>? document,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PlannedSessionsCompanion(
      id: id ?? this.id,
      day: day ?? this.day,
      kind: kind ?? this.kind,
      sortOrder: sortOrder ?? this.sortOrder,
      document: document ?? this.document,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (document.present) {
      map['document'] = Variable<String>(document.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlannedSessionsCompanion(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('kind: $kind, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('document: $document, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DayNotesTable extends DayNotes
    with TableInfo<$DayNotesTable, DayNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plannedSessionIdMeta = const VerificationMeta(
    'plannedSessionId',
  );
  @override
  late final GeneratedColumn<String> plannedSessionId = GeneratedColumn<String>(
    'planned_session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorIdMeta = const VerificationMeta(
    'authorId',
  );
  @override
  late final GeneratedColumn<String> authorId = GeneratedColumn<String>(
    'author_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorNameMeta = const VerificationMeta(
    'authorName',
  );
  @override
  late final GeneratedColumn<String> authorName = GeneratedColumn<String>(
    'author_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _writtenAtMeta = const VerificationMeta(
    'writtenAt',
  );
  @override
  late final GeneratedColumn<DateTime> writtenAt = GeneratedColumn<DateTime>(
    'written_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<DateTime> readAt = GeneratedColumn<DateTime>(
    'read_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    day,
    plannedSessionId,
    body,
    authorId,
    authorName,
    writtenAt,
    readAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('planned_session_id')) {
      context.handle(
        _plannedSessionIdMeta,
        plannedSessionId.isAcceptableOrUnknown(
          data['planned_session_id']!,
          _plannedSessionIdMeta,
        ),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('author_id')) {
      context.handle(
        _authorIdMeta,
        authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_authorIdMeta);
    }
    if (data.containsKey('author_name')) {
      context.handle(
        _authorNameMeta,
        authorName.isAcceptableOrUnknown(data['author_name']!, _authorNameMeta),
      );
    }
    if (data.containsKey('written_at')) {
      context.handle(
        _writtenAtMeta,
        writtenAt.isAcceptableOrUnknown(data['written_at']!, _writtenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_writtenAtMeta);
    }
    if (data.containsKey('read_at')) {
      context.handle(
        _readAtMeta,
        readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DayNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayNoteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      plannedSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}planned_session_id'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_id'],
      )!,
      authorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_name'],
      ),
      writtenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}written_at'],
      )!,
      readAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}read_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DayNotesTable createAlias(String alias) {
    return $DayNotesTable(attachedDatabase, alias);
  }
}

class DayNoteRow extends DataClass implements Insertable<DayNoteRow> {
  final String id;

  /// `2026-12-21`.
  final String day;

  /// The planned session of [day] the note is about; `null` for the day.
  final String? plannedSessionId;
  final String body;

  /// The coach's user id and their name when they wrote it.
  final String authorId;
  final String? authorName;
  final DateTime writtenAt;

  /// When the lifter marked the note read; a new text clears it.
  final DateTime? readAt;

  /// When the server last wrote the row.
  final DateTime updatedAt;
  const DayNoteRow({
    required this.id,
    required this.day,
    this.plannedSessionId,
    required this.body,
    required this.authorId,
    this.authorName,
    required this.writtenAt,
    this.readAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['day'] = Variable<String>(day);
    if (!nullToAbsent || plannedSessionId != null) {
      map['planned_session_id'] = Variable<String>(plannedSessionId);
    }
    map['body'] = Variable<String>(body);
    map['author_id'] = Variable<String>(authorId);
    if (!nullToAbsent || authorName != null) {
      map['author_name'] = Variable<String>(authorName);
    }
    map['written_at'] = Variable<DateTime>(writtenAt);
    if (!nullToAbsent || readAt != null) {
      map['read_at'] = Variable<DateTime>(readAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DayNotesCompanion toCompanion(bool nullToAbsent) {
    return DayNotesCompanion(
      id: Value(id),
      day: Value(day),
      plannedSessionId: plannedSessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(plannedSessionId),
      body: Value(body),
      authorId: Value(authorId),
      authorName: authorName == null && nullToAbsent
          ? const Value.absent()
          : Value(authorName),
      writtenAt: Value(writtenAt),
      readAt: readAt == null && nullToAbsent
          ? const Value.absent()
          : Value(readAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DayNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayNoteRow(
      id: serializer.fromJson<String>(json['id']),
      day: serializer.fromJson<String>(json['day']),
      plannedSessionId: serializer.fromJson<String?>(json['plannedSessionId']),
      body: serializer.fromJson<String>(json['body']),
      authorId: serializer.fromJson<String>(json['authorId']),
      authorName: serializer.fromJson<String?>(json['authorName']),
      writtenAt: serializer.fromJson<DateTime>(json['writtenAt']),
      readAt: serializer.fromJson<DateTime?>(json['readAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'day': serializer.toJson<String>(day),
      'plannedSessionId': serializer.toJson<String?>(plannedSessionId),
      'body': serializer.toJson<String>(body),
      'authorId': serializer.toJson<String>(authorId),
      'authorName': serializer.toJson<String?>(authorName),
      'writtenAt': serializer.toJson<DateTime>(writtenAt),
      'readAt': serializer.toJson<DateTime?>(readAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DayNoteRow copyWith({
    String? id,
    String? day,
    Value<String?> plannedSessionId = const Value.absent(),
    String? body,
    String? authorId,
    Value<String?> authorName = const Value.absent(),
    DateTime? writtenAt,
    Value<DateTime?> readAt = const Value.absent(),
    DateTime? updatedAt,
  }) => DayNoteRow(
    id: id ?? this.id,
    day: day ?? this.day,
    plannedSessionId: plannedSessionId.present
        ? plannedSessionId.value
        : this.plannedSessionId,
    body: body ?? this.body,
    authorId: authorId ?? this.authorId,
    authorName: authorName.present ? authorName.value : this.authorName,
    writtenAt: writtenAt ?? this.writtenAt,
    readAt: readAt.present ? readAt.value : this.readAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DayNoteRow copyWithCompanion(DayNotesCompanion data) {
    return DayNoteRow(
      id: data.id.present ? data.id.value : this.id,
      day: data.day.present ? data.day.value : this.day,
      plannedSessionId: data.plannedSessionId.present
          ? data.plannedSessionId.value
          : this.plannedSessionId,
      body: data.body.present ? data.body.value : this.body,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      authorName: data.authorName.present
          ? data.authorName.value
          : this.authorName,
      writtenAt: data.writtenAt.present ? data.writtenAt.value : this.writtenAt,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayNoteRow(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('plannedSessionId: $plannedSessionId, ')
          ..write('body: $body, ')
          ..write('authorId: $authorId, ')
          ..write('authorName: $authorName, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('readAt: $readAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    day,
    plannedSessionId,
    body,
    authorId,
    authorName,
    writtenAt,
    readAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayNoteRow &&
          other.id == this.id &&
          other.day == this.day &&
          other.plannedSessionId == this.plannedSessionId &&
          other.body == this.body &&
          other.authorId == this.authorId &&
          other.authorName == this.authorName &&
          other.writtenAt == this.writtenAt &&
          other.readAt == this.readAt &&
          other.updatedAt == this.updatedAt);
}

class DayNotesCompanion extends UpdateCompanion<DayNoteRow> {
  final Value<String> id;
  final Value<String> day;
  final Value<String?> plannedSessionId;
  final Value<String> body;
  final Value<String> authorId;
  final Value<String?> authorName;
  final Value<DateTime> writtenAt;
  final Value<DateTime?> readAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DayNotesCompanion({
    this.id = const Value.absent(),
    this.day = const Value.absent(),
    this.plannedSessionId = const Value.absent(),
    this.body = const Value.absent(),
    this.authorId = const Value.absent(),
    this.authorName = const Value.absent(),
    this.writtenAt = const Value.absent(),
    this.readAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayNotesCompanion.insert({
    required String id,
    required String day,
    this.plannedSessionId = const Value.absent(),
    required String body,
    required String authorId,
    this.authorName = const Value.absent(),
    required DateTime writtenAt,
    this.readAt = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       day = Value(day),
       body = Value(body),
       authorId = Value(authorId),
       writtenAt = Value(writtenAt),
       updatedAt = Value(updatedAt);
  static Insertable<DayNoteRow> custom({
    Expression<String>? id,
    Expression<String>? day,
    Expression<String>? plannedSessionId,
    Expression<String>? body,
    Expression<String>? authorId,
    Expression<String>? authorName,
    Expression<DateTime>? writtenAt,
    Expression<DateTime>? readAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (day != null) 'day': day,
      if (plannedSessionId != null) 'planned_session_id': plannedSessionId,
      if (body != null) 'body': body,
      if (authorId != null) 'author_id': authorId,
      if (authorName != null) 'author_name': authorName,
      if (writtenAt != null) 'written_at': writtenAt,
      if (readAt != null) 'read_at': readAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayNotesCompanion copyWith({
    Value<String>? id,
    Value<String>? day,
    Value<String?>? plannedSessionId,
    Value<String>? body,
    Value<String>? authorId,
    Value<String?>? authorName,
    Value<DateTime>? writtenAt,
    Value<DateTime?>? readAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DayNotesCompanion(
      id: id ?? this.id,
      day: day ?? this.day,
      plannedSessionId: plannedSessionId ?? this.plannedSessionId,
      body: body ?? this.body,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      writtenAt: writtenAt ?? this.writtenAt,
      readAt: readAt ?? this.readAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (plannedSessionId.present) {
      map['planned_session_id'] = Variable<String>(plannedSessionId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (authorName.present) {
      map['author_name'] = Variable<String>(authorName.value);
    }
    if (writtenAt.present) {
      map['written_at'] = Variable<DateTime>(writtenAt.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<DateTime>(readAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayNotesCompanion(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('plannedSessionId: $plannedSessionId, ')
          ..write('body: $body, ')
          ..write('authorId: $authorId, ')
          ..write('authorName: $authorName, ')
          ..write('writtenAt: $writtenAt, ')
          ..write('readAt: $readAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BodyWeightsTable extends BodyWeights
    with TableInfo<$BodyWeightsTable, BodyWeightRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodyWeightsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _kilogramsMeta = const VerificationMeta(
    'kilograms',
  );
  @override
  late final GeneratedColumn<double> kilograms = GeneratedColumn<double>(
    'kilograms',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, day, kilograms];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'body_weights';
  @override
  VerificationContext validateIntegrity(
    Insertable<BodyWeightRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('kilograms')) {
      context.handle(
        _kilogramsMeta,
        kilograms.isAcceptableOrUnknown(data['kilograms']!, _kilogramsMeta),
      );
    } else if (isInserting) {
      context.missing(_kilogramsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BodyWeightRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyWeightRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      kilograms: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}kilograms'],
      )!,
    );
  }

  @override
  $BodyWeightsTable createAlias(String alias) {
    return $BodyWeightsTable(attachedDatabase, alias);
  }
}

class BodyWeightRow extends DataClass implements Insertable<BodyWeightRow> {
  final String id;

  /// `2026-12-05`.
  final String day;
  final double kilograms;
  const BodyWeightRow({
    required this.id,
    required this.day,
    required this.kilograms,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['day'] = Variable<String>(day);
    map['kilograms'] = Variable<double>(kilograms);
    return map;
  }

  BodyWeightsCompanion toCompanion(bool nullToAbsent) {
    return BodyWeightsCompanion(
      id: Value(id),
      day: Value(day),
      kilograms: Value(kilograms),
    );
  }

  factory BodyWeightRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BodyWeightRow(
      id: serializer.fromJson<String>(json['id']),
      day: serializer.fromJson<String>(json['day']),
      kilograms: serializer.fromJson<double>(json['kilograms']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'day': serializer.toJson<String>(day),
      'kilograms': serializer.toJson<double>(kilograms),
    };
  }

  BodyWeightRow copyWith({String? id, String? day, double? kilograms}) =>
      BodyWeightRow(
        id: id ?? this.id,
        day: day ?? this.day,
        kilograms: kilograms ?? this.kilograms,
      );
  BodyWeightRow copyWithCompanion(BodyWeightsCompanion data) {
    return BodyWeightRow(
      id: data.id.present ? data.id.value : this.id,
      day: data.day.present ? data.day.value : this.day,
      kilograms: data.kilograms.present ? data.kilograms.value : this.kilograms,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BodyWeightRow(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('kilograms: $kilograms')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, day, kilograms);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BodyWeightRow &&
          other.id == this.id &&
          other.day == this.day &&
          other.kilograms == this.kilograms);
}

class BodyWeightsCompanion extends UpdateCompanion<BodyWeightRow> {
  final Value<String> id;
  final Value<String> day;
  final Value<double> kilograms;
  final Value<int> rowid;
  const BodyWeightsCompanion({
    this.id = const Value.absent(),
    this.day = const Value.absent(),
    this.kilograms = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BodyWeightsCompanion.insert({
    required String id,
    required String day,
    required double kilograms,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       day = Value(day),
       kilograms = Value(kilograms);
  static Insertable<BodyWeightRow> custom({
    Expression<String>? id,
    Expression<String>? day,
    Expression<double>? kilograms,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (day != null) 'day': day,
      if (kilograms != null) 'kilograms': kilograms,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BodyWeightsCompanion copyWith({
    Value<String>? id,
    Value<String>? day,
    Value<double>? kilograms,
    Value<int>? rowid,
  }) {
    return BodyWeightsCompanion(
      id: id ?? this.id,
      day: day ?? this.day,
      kilograms: kilograms ?? this.kilograms,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (kilograms.present) {
      map['kilograms'] = Variable<double>(kilograms.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BodyWeightsCompanion(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('kilograms: $kilograms, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BodyMeasurementsTable extends BodyMeasurements
    with TableInfo<$BodyMeasurementsTable, BodyMeasurementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodyMeasurementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, day, kind, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'body_measurements';
  @override
  VerificationContext validateIntegrity(
    Insertable<BodyMeasurementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {day, kind},
  ];
  @override
  BodyMeasurementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyMeasurementRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $BodyMeasurementsTable createAlias(String alias) {
    return $BodyMeasurementsTable(attachedDatabase, alias);
  }
}

class BodyMeasurementRow extends DataClass
    implements Insertable<BodyMeasurementRow> {
  final String id;

  /// `2026-12-05`.
  final String day;

  /// `waist`, `body_fat`, … (`MeasurementKind.wire`).
  final String kind;
  final double value;
  const BodyMeasurementRow({
    required this.id,
    required this.day,
    required this.kind,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['day'] = Variable<String>(day);
    map['kind'] = Variable<String>(kind);
    map['value'] = Variable<double>(value);
    return map;
  }

  BodyMeasurementsCompanion toCompanion(bool nullToAbsent) {
    return BodyMeasurementsCompanion(
      id: Value(id),
      day: Value(day),
      kind: Value(kind),
      value: Value(value),
    );
  }

  factory BodyMeasurementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BodyMeasurementRow(
      id: serializer.fromJson<String>(json['id']),
      day: serializer.fromJson<String>(json['day']),
      kind: serializer.fromJson<String>(json['kind']),
      value: serializer.fromJson<double>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'day': serializer.toJson<String>(day),
      'kind': serializer.toJson<String>(kind),
      'value': serializer.toJson<double>(value),
    };
  }

  BodyMeasurementRow copyWith({
    String? id,
    String? day,
    String? kind,
    double? value,
  }) => BodyMeasurementRow(
    id: id ?? this.id,
    day: day ?? this.day,
    kind: kind ?? this.kind,
    value: value ?? this.value,
  );
  BodyMeasurementRow copyWithCompanion(BodyMeasurementsCompanion data) {
    return BodyMeasurementRow(
      id: data.id.present ? data.id.value : this.id,
      day: data.day.present ? data.day.value : this.day,
      kind: data.kind.present ? data.kind.value : this.kind,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BodyMeasurementRow(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('kind: $kind, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, day, kind, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BodyMeasurementRow &&
          other.id == this.id &&
          other.day == this.day &&
          other.kind == this.kind &&
          other.value == this.value);
}

class BodyMeasurementsCompanion extends UpdateCompanion<BodyMeasurementRow> {
  final Value<String> id;
  final Value<String> day;
  final Value<String> kind;
  final Value<double> value;
  final Value<int> rowid;
  const BodyMeasurementsCompanion({
    this.id = const Value.absent(),
    this.day = const Value.absent(),
    this.kind = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BodyMeasurementsCompanion.insert({
    required String id,
    required String day,
    required String kind,
    required double value,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       day = Value(day),
       kind = Value(kind),
       value = Value(value);
  static Insertable<BodyMeasurementRow> custom({
    Expression<String>? id,
    Expression<String>? day,
    Expression<String>? kind,
    Expression<double>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (day != null) 'day': day,
      if (kind != null) 'kind': kind,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BodyMeasurementsCompanion copyWith({
    Value<String>? id,
    Value<String>? day,
    Value<String>? kind,
    Value<double>? value,
    Value<int>? rowid,
  }) {
    return BodyMeasurementsCompanion(
      id: id ?? this.id,
      day: day ?? this.day,
      kind: kind ?? this.kind,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BodyMeasurementsCompanion(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('kind: $kind, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProgressPhotosTable extends ProgressPhotos
    with TableInfo<$ProgressPhotosTable, ProgressPhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgressPhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _poseMeta = const VerificationMeta('pose');
  @override
  late final GeneratedColumn<String> pose = GeneratedColumn<String>(
    'pose',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, day, fileName, pose, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'progress_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProgressPhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('pose')) {
      context.handle(
        _poseMeta,
        pose.isAcceptableOrUnknown(data['pose']!, _poseMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProgressPhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProgressPhotoRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      pose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pose'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $ProgressPhotosTable createAlias(String alias) {
    return $ProgressPhotosTable(attachedDatabase, alias);
  }
}

class ProgressPhotoRow extends DataClass
    implements Insertable<ProgressPhotoRow> {
  final String id;

  /// `2026-12-05`.
  final String day;

  /// The file's name in the photo folder.
  final String fileName;

  /// `front`, `side`, `back`, or `null`.
  final String? pose;
  final DateTime addedAt;
  const ProgressPhotoRow({
    required this.id,
    required this.day,
    required this.fileName,
    this.pose,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['day'] = Variable<String>(day);
    map['file_name'] = Variable<String>(fileName);
    if (!nullToAbsent || pose != null) {
      map['pose'] = Variable<String>(pose);
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  ProgressPhotosCompanion toCompanion(bool nullToAbsent) {
    return ProgressPhotosCompanion(
      id: Value(id),
      day: Value(day),
      fileName: Value(fileName),
      pose: pose == null && nullToAbsent ? const Value.absent() : Value(pose),
      addedAt: Value(addedAt),
    );
  }

  factory ProgressPhotoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProgressPhotoRow(
      id: serializer.fromJson<String>(json['id']),
      day: serializer.fromJson<String>(json['day']),
      fileName: serializer.fromJson<String>(json['fileName']),
      pose: serializer.fromJson<String?>(json['pose']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'day': serializer.toJson<String>(day),
      'fileName': serializer.toJson<String>(fileName),
      'pose': serializer.toJson<String?>(pose),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  ProgressPhotoRow copyWith({
    String? id,
    String? day,
    String? fileName,
    Value<String?> pose = const Value.absent(),
    DateTime? addedAt,
  }) => ProgressPhotoRow(
    id: id ?? this.id,
    day: day ?? this.day,
    fileName: fileName ?? this.fileName,
    pose: pose.present ? pose.value : this.pose,
    addedAt: addedAt ?? this.addedAt,
  );
  ProgressPhotoRow copyWithCompanion(ProgressPhotosCompanion data) {
    return ProgressPhotoRow(
      id: data.id.present ? data.id.value : this.id,
      day: data.day.present ? data.day.value : this.day,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      pose: data.pose.present ? data.pose.value : this.pose,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProgressPhotoRow(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('fileName: $fileName, ')
          ..write('pose: $pose, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, day, fileName, pose, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProgressPhotoRow &&
          other.id == this.id &&
          other.day == this.day &&
          other.fileName == this.fileName &&
          other.pose == this.pose &&
          other.addedAt == this.addedAt);
}

class ProgressPhotosCompanion extends UpdateCompanion<ProgressPhotoRow> {
  final Value<String> id;
  final Value<String> day;
  final Value<String> fileName;
  final Value<String?> pose;
  final Value<DateTime> addedAt;
  final Value<int> rowid;
  const ProgressPhotosCompanion({
    this.id = const Value.absent(),
    this.day = const Value.absent(),
    this.fileName = const Value.absent(),
    this.pose = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProgressPhotosCompanion.insert({
    required String id,
    required String day,
    required String fileName,
    this.pose = const Value.absent(),
    required DateTime addedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       day = Value(day),
       fileName = Value(fileName),
       addedAt = Value(addedAt);
  static Insertable<ProgressPhotoRow> custom({
    Expression<String>? id,
    Expression<String>? day,
    Expression<String>? fileName,
    Expression<String>? pose,
    Expression<DateTime>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (day != null) 'day': day,
      if (fileName != null) 'file_name': fileName,
      if (pose != null) 'pose': pose,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProgressPhotosCompanion copyWith({
    Value<String>? id,
    Value<String>? day,
    Value<String>? fileName,
    Value<String?>? pose,
    Value<DateTime>? addedAt,
    Value<int>? rowid,
  }) {
    return ProgressPhotosCompanion(
      id: id ?? this.id,
      day: day ?? this.day,
      fileName: fileName ?? this.fileName,
      pose: pose ?? this.pose,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (pose.present) {
      map['pose'] = Variable<String>(pose.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProgressPhotosCompanion(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('fileName: $fileName, ')
          ..write('pose: $pose, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExercisePhotosTable extends ExercisePhotos
    with TableInfo<$ExercisePhotosTable, ExercisePhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExercisePhotosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [exerciseId, fileName, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExercisePhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {exerciseId};
  @override
  ExercisePhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExercisePhotoRow(
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $ExercisePhotosTable createAlias(String alias) {
    return $ExercisePhotosTable(attachedDatabase, alias);
  }
}

class ExercisePhotoRow extends DataClass
    implements Insertable<ExercisePhotoRow> {
  final String exerciseId;

  /// The file's name in the photo folder.
  final String fileName;
  final DateTime addedAt;
  const ExercisePhotoRow({
    required this.exerciseId,
    required this.fileName,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exercise_id'] = Variable<String>(exerciseId);
    map['file_name'] = Variable<String>(fileName);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  ExercisePhotosCompanion toCompanion(bool nullToAbsent) {
    return ExercisePhotosCompanion(
      exerciseId: Value(exerciseId),
      fileName: Value(fileName),
      addedAt: Value(addedAt),
    );
  }

  factory ExercisePhotoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExercisePhotoRow(
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      fileName: serializer.fromJson<String>(json['fileName']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'exerciseId': serializer.toJson<String>(exerciseId),
      'fileName': serializer.toJson<String>(fileName),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  ExercisePhotoRow copyWith({
    String? exerciseId,
    String? fileName,
    DateTime? addedAt,
  }) => ExercisePhotoRow(
    exerciseId: exerciseId ?? this.exerciseId,
    fileName: fileName ?? this.fileName,
    addedAt: addedAt ?? this.addedAt,
  );
  ExercisePhotoRow copyWithCompanion(ExercisePhotosCompanion data) {
    return ExercisePhotoRow(
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExercisePhotoRow(')
          ..write('exerciseId: $exerciseId, ')
          ..write('fileName: $fileName, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(exerciseId, fileName, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExercisePhotoRow &&
          other.exerciseId == this.exerciseId &&
          other.fileName == this.fileName &&
          other.addedAt == this.addedAt);
}

class ExercisePhotosCompanion extends UpdateCompanion<ExercisePhotoRow> {
  final Value<String> exerciseId;
  final Value<String> fileName;
  final Value<DateTime> addedAt;
  final Value<int> rowid;
  const ExercisePhotosCompanion({
    this.exerciseId = const Value.absent(),
    this.fileName = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExercisePhotosCompanion.insert({
    required String exerciseId,
    required String fileName,
    required DateTime addedAt,
    this.rowid = const Value.absent(),
  }) : exerciseId = Value(exerciseId),
       fileName = Value(fileName),
       addedAt = Value(addedAt);
  static Insertable<ExercisePhotoRow> custom({
    Expression<String>? exerciseId,
    Expression<String>? fileName,
    Expression<DateTime>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (fileName != null) 'file_name': fileName,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExercisePhotosCompanion copyWith({
    Value<String>? exerciseId,
    Value<String>? fileName,
    Value<DateTime>? addedAt,
    Value<int>? rowid,
  }) {
    return ExercisePhotosCompanion(
      exerciseId: exerciseId ?? this.exerciseId,
      fileName: fileName ?? this.fileName,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExercisePhotosCompanion(')
          ..write('exerciseId: $exerciseId, ')
          ..write('fileName: $fileName, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HealthRecordsTable extends HealthRecords
    with TableInfo<$HealthRecordsTable, HealthRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refMeta = const VerificationMeta('ref');
  @override
  late final GeneratedColumn<String> ref = GeneratedColumn<String>(
    'ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kind, ref, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthRecordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('ref')) {
      context.handle(
        _refMeta,
        ref.isAcceptableOrUnknown(data['ref']!, _refMeta),
      );
    } else if (isInserting) {
      context.missing(_refMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind, ref};
  @override
  HealthRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthRecordRow(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      ref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $HealthRecordsTable createAlias(String alias) {
    return $HealthRecordsTable(attachedDatabase, alias);
  }
}

class HealthRecordRow extends DataClass implements Insertable<HealthRecordRow> {
  /// `HealthRecordKind.name`.
  final String kind;

  /// The app's id of what was written, or the store's id of what was read.
  final String ref;
  final DateTime at;
  const HealthRecordRow({
    required this.kind,
    required this.ref,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['ref'] = Variable<String>(ref);
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  HealthRecordsCompanion toCompanion(bool nullToAbsent) {
    return HealthRecordsCompanion(
      kind: Value(kind),
      ref: Value(ref),
      at: Value(at),
    );
  }

  factory HealthRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthRecordRow(
      kind: serializer.fromJson<String>(json['kind']),
      ref: serializer.fromJson<String>(json['ref']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'ref': serializer.toJson<String>(ref),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  HealthRecordRow copyWith({String? kind, String? ref, DateTime? at}) =>
      HealthRecordRow(
        kind: kind ?? this.kind,
        ref: ref ?? this.ref,
        at: at ?? this.at,
      );
  HealthRecordRow copyWithCompanion(HealthRecordsCompanion data) {
    return HealthRecordRow(
      kind: data.kind.present ? data.kind.value : this.kind,
      ref: data.ref.present ? data.ref.value : this.ref,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthRecordRow(')
          ..write('kind: $kind, ')
          ..write('ref: $ref, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kind, ref, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthRecordRow &&
          other.kind == this.kind &&
          other.ref == this.ref &&
          other.at == this.at);
}

class HealthRecordsCompanion extends UpdateCompanion<HealthRecordRow> {
  final Value<String> kind;
  final Value<String> ref;
  final Value<DateTime> at;
  final Value<int> rowid;
  const HealthRecordsCompanion({
    this.kind = const Value.absent(),
    this.ref = const Value.absent(),
    this.at = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthRecordsCompanion.insert({
    required String kind,
    required String ref,
    required DateTime at,
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       ref = Value(ref),
       at = Value(at);
  static Insertable<HealthRecordRow> custom({
    Expression<String>? kind,
    Expression<String>? ref,
    Expression<DateTime>? at,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (ref != null) 'ref': ref,
      if (at != null) 'at': at,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthRecordsCompanion copyWith({
    Value<String>? kind,
    Value<String>? ref,
    Value<DateTime>? at,
    Value<int>? rowid,
  }) {
    return HealthRecordsCompanion(
      kind: kind ?? this.kind,
      ref: ref ?? this.ref,
      at: at ?? this.at,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (ref.present) {
      map['ref'] = Variable<String>(ref.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthRecordsCompanion(')
          ..write('kind: $kind, ')
          ..write('ref: $ref, ')
          ..write('at: $at, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HealthBodySamplesTable extends HealthBodySamples
    with TableInfo<$HealthBodySamplesTable, HealthBodySampleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthBodySamplesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sampleIdMeta = const VerificationMeta(
    'sampleId',
  );
  @override
  late final GeneratedColumn<String> sampleId = GeneratedColumn<String>(
    'sample_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metricMeta = const VerificationMeta('metric');
  @override
  late final GeneratedColumn<String> metric = GeneratedColumn<String>(
    'metric',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [sampleId, metric, at, value, source];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_body_samples';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthBodySampleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sample_id')) {
      context.handle(
        _sampleIdMeta,
        sampleId.isAcceptableOrUnknown(data['sample_id']!, _sampleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sampleIdMeta);
    }
    if (data.containsKey('metric')) {
      context.handle(
        _metricMeta,
        metric.isAcceptableOrUnknown(data['metric']!, _metricMeta),
      );
    } else if (isInserting) {
      context.missing(_metricMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sampleId};
  @override
  HealthBodySampleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthBodySampleRow(
      sampleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sample_id'],
      )!,
      metric: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
    );
  }

  @override
  $HealthBodySamplesTable createAlias(String alias) {
    return $HealthBodySamplesTable(attachedDatabase, alias);
  }
}

class HealthBodySampleRow extends DataClass
    implements Insertable<HealthBodySampleRow> {
  /// The store's id of the sample.
  final String sampleId;

  /// `HealthBodyMetric.name`.
  final String metric;
  final DateTime at;

  /// Kilograms, or percent for body fat.
  final double value;

  /// The app or device that recorded it.
  final String? source;
  const HealthBodySampleRow({
    required this.sampleId,
    required this.metric,
    required this.at,
    required this.value,
    this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sample_id'] = Variable<String>(sampleId);
    map['metric'] = Variable<String>(metric);
    map['at'] = Variable<DateTime>(at);
    map['value'] = Variable<double>(value);
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    return map;
  }

  HealthBodySamplesCompanion toCompanion(bool nullToAbsent) {
    return HealthBodySamplesCompanion(
      sampleId: Value(sampleId),
      metric: Value(metric),
      at: Value(at),
      value: Value(value),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
    );
  }

  factory HealthBodySampleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthBodySampleRow(
      sampleId: serializer.fromJson<String>(json['sampleId']),
      metric: serializer.fromJson<String>(json['metric']),
      at: serializer.fromJson<DateTime>(json['at']),
      value: serializer.fromJson<double>(json['value']),
      source: serializer.fromJson<String?>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sampleId': serializer.toJson<String>(sampleId),
      'metric': serializer.toJson<String>(metric),
      'at': serializer.toJson<DateTime>(at),
      'value': serializer.toJson<double>(value),
      'source': serializer.toJson<String?>(source),
    };
  }

  HealthBodySampleRow copyWith({
    String? sampleId,
    String? metric,
    DateTime? at,
    double? value,
    Value<String?> source = const Value.absent(),
  }) => HealthBodySampleRow(
    sampleId: sampleId ?? this.sampleId,
    metric: metric ?? this.metric,
    at: at ?? this.at,
    value: value ?? this.value,
    source: source.present ? source.value : this.source,
  );
  HealthBodySampleRow copyWithCompanion(HealthBodySamplesCompanion data) {
    return HealthBodySampleRow(
      sampleId: data.sampleId.present ? data.sampleId.value : this.sampleId,
      metric: data.metric.present ? data.metric.value : this.metric,
      at: data.at.present ? data.at.value : this.at,
      value: data.value.present ? data.value.value : this.value,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthBodySampleRow(')
          ..write('sampleId: $sampleId, ')
          ..write('metric: $metric, ')
          ..write('at: $at, ')
          ..write('value: $value, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sampleId, metric, at, value, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthBodySampleRow &&
          other.sampleId == this.sampleId &&
          other.metric == this.metric &&
          other.at == this.at &&
          other.value == this.value &&
          other.source == this.source);
}

class HealthBodySamplesCompanion extends UpdateCompanion<HealthBodySampleRow> {
  final Value<String> sampleId;
  final Value<String> metric;
  final Value<DateTime> at;
  final Value<double> value;
  final Value<String?> source;
  final Value<int> rowid;
  const HealthBodySamplesCompanion({
    this.sampleId = const Value.absent(),
    this.metric = const Value.absent(),
    this.at = const Value.absent(),
    this.value = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthBodySamplesCompanion.insert({
    required String sampleId,
    required String metric,
    required DateTime at,
    required double value,
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sampleId = Value(sampleId),
       metric = Value(metric),
       at = Value(at),
       value = Value(value);
  static Insertable<HealthBodySampleRow> custom({
    Expression<String>? sampleId,
    Expression<String>? metric,
    Expression<DateTime>? at,
    Expression<double>? value,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sampleId != null) 'sample_id': sampleId,
      if (metric != null) 'metric': metric,
      if (at != null) 'at': at,
      if (value != null) 'value': value,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthBodySamplesCompanion copyWith({
    Value<String>? sampleId,
    Value<String>? metric,
    Value<DateTime>? at,
    Value<double>? value,
    Value<String?>? source,
    Value<int>? rowid,
  }) {
    return HealthBodySamplesCompanion(
      sampleId: sampleId ?? this.sampleId,
      metric: metric ?? this.metric,
      at: at ?? this.at,
      value: value ?? this.value,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sampleId.present) {
      map['sample_id'] = Variable<String>(sampleId.value);
    }
    if (metric.present) {
      map['metric'] = Variable<String>(metric.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthBodySamplesCompanion(')
          ..write('sampleId: $sampleId, ')
          ..write('metric: $metric, ')
          ..write('at: $at, ')
          ..write('value: $value, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardioRoutesTable extends CardioRoutes
    with TableInfo<$CardioRoutesTable, CardioRouteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardioRoutesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<String> workoutId = GeneratedColumn<String>(
    'workout_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workouts (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<Uint8List> points = GeneratedColumn<Uint8List>(
    'points',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workoutId,
    exerciseId,
    recordedAt,
    points,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cardio_routes';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardioRouteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('points')) {
      context.handle(
        _pointsMeta,
        points.isAcceptableOrUnknown(data['points']!, _pointsMeta),
      );
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workoutId, exerciseId};
  @override
  CardioRouteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardioRouteRow(
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      points: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}points'],
      )!,
    );
  }

  @override
  $CardioRoutesTable createAlias(String alias) {
    return $CardioRoutesTable(attachedDatabase, alias);
  }
}

class CardioRouteRow extends DataClass implements Insertable<CardioRouteRow> {
  final String workoutId;
  final String exerciseId;
  final DateTime recordedAt;

  /// The route in `RouteCodec`'s compact form.
  final Uint8List points;
  const CardioRouteRow({
    required this.workoutId,
    required this.exerciseId,
    required this.recordedAt,
    required this.points,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workout_id'] = Variable<String>(workoutId);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['points'] = Variable<Uint8List>(points);
    return map;
  }

  CardioRoutesCompanion toCompanion(bool nullToAbsent) {
    return CardioRoutesCompanion(
      workoutId: Value(workoutId),
      exerciseId: Value(exerciseId),
      recordedAt: Value(recordedAt),
      points: Value(points),
    );
  }

  factory CardioRouteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardioRouteRow(
      workoutId: serializer.fromJson<String>(json['workoutId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      points: serializer.fromJson<Uint8List>(json['points']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workoutId': serializer.toJson<String>(workoutId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'points': serializer.toJson<Uint8List>(points),
    };
  }

  CardioRouteRow copyWith({
    String? workoutId,
    String? exerciseId,
    DateTime? recordedAt,
    Uint8List? points,
  }) => CardioRouteRow(
    workoutId: workoutId ?? this.workoutId,
    exerciseId: exerciseId ?? this.exerciseId,
    recordedAt: recordedAt ?? this.recordedAt,
    points: points ?? this.points,
  );
  CardioRouteRow copyWithCompanion(CardioRoutesCompanion data) {
    return CardioRouteRow(
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      points: data.points.present ? data.points.value : this.points,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardioRouteRow(')
          ..write('workoutId: $workoutId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('points: $points')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workoutId,
    exerciseId,
    recordedAt,
    $driftBlobEquality.hash(points),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardioRouteRow &&
          other.workoutId == this.workoutId &&
          other.exerciseId == this.exerciseId &&
          other.recordedAt == this.recordedAt &&
          $driftBlobEquality.equals(other.points, this.points));
}

class CardioRoutesCompanion extends UpdateCompanion<CardioRouteRow> {
  final Value<String> workoutId;
  final Value<String> exerciseId;
  final Value<DateTime> recordedAt;
  final Value<Uint8List> points;
  final Value<int> rowid;
  const CardioRoutesCompanion({
    this.workoutId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.points = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardioRoutesCompanion.insert({
    required String workoutId,
    required String exerciseId,
    required DateTime recordedAt,
    required Uint8List points,
    this.rowid = const Value.absent(),
  }) : workoutId = Value(workoutId),
       exerciseId = Value(exerciseId),
       recordedAt = Value(recordedAt),
       points = Value(points);
  static Insertable<CardioRouteRow> custom({
    Expression<String>? workoutId,
    Expression<String>? exerciseId,
    Expression<DateTime>? recordedAt,
    Expression<Uint8List>? points,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workoutId != null) 'workout_id': workoutId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (points != null) 'points': points,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardioRoutesCompanion copyWith({
    Value<String>? workoutId,
    Value<String>? exerciseId,
    Value<DateTime>? recordedAt,
    Value<Uint8List>? points,
    Value<int>? rowid,
  }) {
    return CardioRoutesCompanion(
      workoutId: workoutId ?? this.workoutId,
      exerciseId: exerciseId ?? this.exerciseId,
      recordedAt: recordedAt ?? this.recordedAt,
      points: points ?? this.points,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workoutId.present) {
      map['workout_id'] = Variable<String>(workoutId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (points.present) {
      map['points'] = Variable<Uint8List>(points.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardioRoutesCompanion(')
          ..write('workoutId: $workoutId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('points: $points, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, SyncOutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _collectionMeta = const VerificationMeta(
    'collection',
  );
  @override
  late final GeneratedColumn<String> collection = GeneratedColumn<String>(
    'collection',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowIdMeta = const VerificationMeta('rowId');
  @override
  late final GeneratedColumn<String> rowId = GeneratedColumn<String>(
    'row_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _changedAtMeta = const VerificationMeta(
    'changedAt',
  );
  @override
  late final GeneratedColumn<String> changedAt = GeneratedColumn<String>(
    'changed_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    collection,
    rowId,
    parentId,
    changedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('collection')) {
      context.handle(
        _collectionMeta,
        collection.isAcceptableOrUnknown(data['collection']!, _collectionMeta),
      );
    } else if (isInserting) {
      context.missing(_collectionMeta);
    }
    if (data.containsKey('row_id')) {
      context.handle(
        _rowIdMeta,
        rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rowIdMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('changed_at')) {
      context.handle(
        _changedAtMeta,
        changedAt.isAcceptableOrUnknown(data['changed_at']!, _changedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_changedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {collection, rowId};
  @override
  SyncOutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxRow(
      collection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection'],
      )!,
      rowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}row_id'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      changedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}changed_at'],
      )!,
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxRow extends DataClass implements Insertable<SyncOutboxRow> {
  /// The server's name of the row's collection (`logged_sets`).
  final String collection;
  final String rowId;

  /// Where the row hung when it was last written, so a deletion still
  /// knows its parent.
  final String? parentId;

  /// When it last changed, UTC with six fraction digits, as the server
  /// writes moments.
  final String changedAt;
  const SyncOutboxRow({
    required this.collection,
    required this.rowId,
    this.parentId,
    required this.changedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['collection'] = Variable<String>(collection);
    map['row_id'] = Variable<String>(rowId);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['changed_at'] = Variable<String>(changedAt);
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      collection: Value(collection),
      rowId: Value(rowId),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      changedAt: Value(changedAt),
    );
  }

  factory SyncOutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxRow(
      collection: serializer.fromJson<String>(json['collection']),
      rowId: serializer.fromJson<String>(json['rowId']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      changedAt: serializer.fromJson<String>(json['changedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'collection': serializer.toJson<String>(collection),
      'rowId': serializer.toJson<String>(rowId),
      'parentId': serializer.toJson<String?>(parentId),
      'changedAt': serializer.toJson<String>(changedAt),
    };
  }

  SyncOutboxRow copyWith({
    String? collection,
    String? rowId,
    Value<String?> parentId = const Value.absent(),
    String? changedAt,
  }) => SyncOutboxRow(
    collection: collection ?? this.collection,
    rowId: rowId ?? this.rowId,
    parentId: parentId.present ? parentId.value : this.parentId,
    changedAt: changedAt ?? this.changedAt,
  );
  SyncOutboxRow copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxRow(
      collection: data.collection.present
          ? data.collection.value
          : this.collection,
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      changedAt: data.changedAt.present ? data.changedAt.value : this.changedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxRow(')
          ..write('collection: $collection, ')
          ..write('rowId: $rowId, ')
          ..write('parentId: $parentId, ')
          ..write('changedAt: $changedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(collection, rowId, parentId, changedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxRow &&
          other.collection == this.collection &&
          other.rowId == this.rowId &&
          other.parentId == this.parentId &&
          other.changedAt == this.changedAt);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxRow> {
  final Value<String> collection;
  final Value<String> rowId;
  final Value<String?> parentId;
  final Value<String> changedAt;
  final Value<int> rowid;
  const SyncOutboxCompanion({
    this.collection = const Value.absent(),
    this.rowId = const Value.absent(),
    this.parentId = const Value.absent(),
    this.changedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    required String collection,
    required String rowId,
    this.parentId = const Value.absent(),
    required String changedAt,
    this.rowid = const Value.absent(),
  }) : collection = Value(collection),
       rowId = Value(rowId),
       changedAt = Value(changedAt);
  static Insertable<SyncOutboxRow> custom({
    Expression<String>? collection,
    Expression<String>? rowId,
    Expression<String>? parentId,
    Expression<String>? changedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (collection != null) 'collection': collection,
      if (rowId != null) 'row_id': rowId,
      if (parentId != null) 'parent_id': parentId,
      if (changedAt != null) 'changed_at': changedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncOutboxCompanion copyWith({
    Value<String>? collection,
    Value<String>? rowId,
    Value<String?>? parentId,
    Value<String>? changedAt,
    Value<int>? rowid,
  }) {
    return SyncOutboxCompanion(
      collection: collection ?? this.collection,
      rowId: rowId ?? this.rowId,
      parentId: parentId ?? this.parentId,
      changedAt: changedAt ?? this.changedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (collection.present) {
      map['collection'] = Variable<String>(collection.value);
    }
    if (rowId.present) {
      map['row_id'] = Variable<String>(rowId.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (changedAt.present) {
      map['changed_at'] = Variable<String>(changedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('collection: $collection, ')
          ..write('rowId: $rowId, ')
          ..write('parentId: $parentId, ')
          ..write('changedAt: $changedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncAccountsTable extends SyncAccounts
    with TableInfo<$SyncAccountsTable, SyncAccountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncAccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cursorMeta = const VerificationMeta('cursor');
  @override
  late final GeneratedColumn<int> cursor = GeneratedColumn<int>(
    'cursor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sendsHealthMeta = const VerificationMeta(
    'sendsHealth',
  );
  @override
  late final GeneratedColumn<bool> sendsHealth = GeneratedColumn<bool>(
    'sends_health',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sends_health" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    cursor,
    lastSyncedAt,
    sendsHealth,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncAccountRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('cursor')) {
      context.handle(
        _cursorMeta,
        cursor.isAcceptableOrUnknown(data['cursor']!, _cursorMeta),
      );
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    if (data.containsKey('sends_health')) {
      context.handle(
        _sendsHealthMeta,
        sendsHealth.isAcceptableOrUnknown(
          data['sends_health']!,
          _sendsHealthMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  SyncAccountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncAccountRow(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      cursor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cursor'],
      )!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      ),
      sendsHealth: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sends_health'],
      ),
    );
  }

  @override
  $SyncAccountsTable createAlias(String alias) {
    return $SyncAccountsTable(attachedDatabase, alias);
  }
}

class SyncAccountRow extends DataClass implements Insertable<SyncAccountRow> {
  final String userId;

  /// The server's change counter as of the last page pulled.
  final int cursor;
  final DateTime? lastSyncedAt;

  /// Whether the lifter's health data goes up too; `null` until the lifter
  /// has said, which counts as no.
  final bool? sendsHealth;
  const SyncAccountRow({
    required this.userId,
    required this.cursor,
    this.lastSyncedAt,
    this.sendsHealth,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['cursor'] = Variable<int>(cursor);
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    if (!nullToAbsent || sendsHealth != null) {
      map['sends_health'] = Variable<bool>(sendsHealth);
    }
    return map;
  }

  SyncAccountsCompanion toCompanion(bool nullToAbsent) {
    return SyncAccountsCompanion(
      userId: Value(userId),
      cursor: Value(cursor),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      sendsHealth: sendsHealth == null && nullToAbsent
          ? const Value.absent()
          : Value(sendsHealth),
    );
  }

  factory SyncAccountRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncAccountRow(
      userId: serializer.fromJson<String>(json['userId']),
      cursor: serializer.fromJson<int>(json['cursor']),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
      sendsHealth: serializer.fromJson<bool?>(json['sendsHealth']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'cursor': serializer.toJson<int>(cursor),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
      'sendsHealth': serializer.toJson<bool?>(sendsHealth),
    };
  }

  SyncAccountRow copyWith({
    String? userId,
    int? cursor,
    Value<DateTime?> lastSyncedAt = const Value.absent(),
    Value<bool?> sendsHealth = const Value.absent(),
  }) => SyncAccountRow(
    userId: userId ?? this.userId,
    cursor: cursor ?? this.cursor,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
    sendsHealth: sendsHealth.present ? sendsHealth.value : this.sendsHealth,
  );
  SyncAccountRow copyWithCompanion(SyncAccountsCompanion data) {
    return SyncAccountRow(
      userId: data.userId.present ? data.userId.value : this.userId,
      cursor: data.cursor.present ? data.cursor.value : this.cursor,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      sendsHealth: data.sendsHealth.present
          ? data.sendsHealth.value
          : this.sendsHealth,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncAccountRow(')
          ..write('userId: $userId, ')
          ..write('cursor: $cursor, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('sendsHealth: $sendsHealth')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, cursor, lastSyncedAt, sendsHealth);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncAccountRow &&
          other.userId == this.userId &&
          other.cursor == this.cursor &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.sendsHealth == this.sendsHealth);
}

class SyncAccountsCompanion extends UpdateCompanion<SyncAccountRow> {
  final Value<String> userId;
  final Value<int> cursor;
  final Value<DateTime?> lastSyncedAt;
  final Value<bool?> sendsHealth;
  final Value<int> rowid;
  const SyncAccountsCompanion({
    this.userId = const Value.absent(),
    this.cursor = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.sendsHealth = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncAccountsCompanion.insert({
    required String userId,
    this.cursor = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.sendsHealth = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userId = Value(userId);
  static Insertable<SyncAccountRow> custom({
    Expression<String>? userId,
    Expression<int>? cursor,
    Expression<DateTime>? lastSyncedAt,
    Expression<bool>? sendsHealth,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (cursor != null) 'cursor': cursor,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (sendsHealth != null) 'sends_health': sendsHealth,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncAccountsCompanion copyWith({
    Value<String>? userId,
    Value<int>? cursor,
    Value<DateTime?>? lastSyncedAt,
    Value<bool?>? sendsHealth,
    Value<int>? rowid,
  }) {
    return SyncAccountsCompanion(
      userId: userId ?? this.userId,
      cursor: cursor ?? this.cursor,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      sendsHealth: sendsHealth ?? this.sendsHealth,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (cursor.present) {
      map['cursor'] = Variable<int>(cursor.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (sendsHealth.present) {
      map['sends_health'] = Variable<bool>(sendsHealth.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncAccountsCompanion(')
          ..write('userId: $userId, ')
          ..write('cursor: $cursor, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('sendsHealth: $sendsHealth, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncParkedTable extends SyncParked
    with TableInfo<$SyncParkedTable, SyncParkedRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncParkedTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _collectionMeta = const VerificationMeta(
    'collection',
  );
  @override
  late final GeneratedColumn<String> collection = GeneratedColumn<String>(
    'collection',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowIdMeta = const VerificationMeta('rowId');
  @override
  late final GeneratedColumn<String> rowId = GeneratedColumn<String>(
    'row_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [collection, rowId, updatedAt, data];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_parked';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncParkedRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('collection')) {
      context.handle(
        _collectionMeta,
        collection.isAcceptableOrUnknown(data['collection']!, _collectionMeta),
      );
    } else if (isInserting) {
      context.missing(_collectionMeta);
    }
    if (data.containsKey('row_id')) {
      context.handle(
        _rowIdMeta,
        rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rowIdMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {collection, rowId};
  @override
  SyncParkedRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncParkedRow(
      collection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection'],
      )!,
      rowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}row_id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data'],
      )!,
    );
  }

  @override
  $SyncParkedTable createAlias(String alias) {
    return $SyncParkedTable(attachedDatabase, alias);
  }
}

class SyncParkedRow extends DataClass implements Insertable<SyncParkedRow> {
  final String collection;
  final String rowId;
  final String updatedAt;

  /// The row's data as JSON.
  final String data;
  const SyncParkedRow({
    required this.collection,
    required this.rowId,
    required this.updatedAt,
    required this.data,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['collection'] = Variable<String>(collection);
    map['row_id'] = Variable<String>(rowId);
    map['updated_at'] = Variable<String>(updatedAt);
    map['data'] = Variable<String>(data);
    return map;
  }

  SyncParkedCompanion toCompanion(bool nullToAbsent) {
    return SyncParkedCompanion(
      collection: Value(collection),
      rowId: Value(rowId),
      updatedAt: Value(updatedAt),
      data: Value(data),
    );
  }

  factory SyncParkedRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncParkedRow(
      collection: serializer.fromJson<String>(json['collection']),
      rowId: serializer.fromJson<String>(json['rowId']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      data: serializer.fromJson<String>(json['data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'collection': serializer.toJson<String>(collection),
      'rowId': serializer.toJson<String>(rowId),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'data': serializer.toJson<String>(data),
    };
  }

  SyncParkedRow copyWith({
    String? collection,
    String? rowId,
    String? updatedAt,
    String? data,
  }) => SyncParkedRow(
    collection: collection ?? this.collection,
    rowId: rowId ?? this.rowId,
    updatedAt: updatedAt ?? this.updatedAt,
    data: data ?? this.data,
  );
  SyncParkedRow copyWithCompanion(SyncParkedCompanion data) {
    return SyncParkedRow(
      collection: data.collection.present
          ? data.collection.value
          : this.collection,
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      data: data.data.present ? data.data.value : this.data,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncParkedRow(')
          ..write('collection: $collection, ')
          ..write('rowId: $rowId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(collection, rowId, updatedAt, data);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncParkedRow &&
          other.collection == this.collection &&
          other.rowId == this.rowId &&
          other.updatedAt == this.updatedAt &&
          other.data == this.data);
}

class SyncParkedCompanion extends UpdateCompanion<SyncParkedRow> {
  final Value<String> collection;
  final Value<String> rowId;
  final Value<String> updatedAt;
  final Value<String> data;
  final Value<int> rowid;
  const SyncParkedCompanion({
    this.collection = const Value.absent(),
    this.rowId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.data = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncParkedCompanion.insert({
    required String collection,
    required String rowId,
    required String updatedAt,
    required String data,
    this.rowid = const Value.absent(),
  }) : collection = Value(collection),
       rowId = Value(rowId),
       updatedAt = Value(updatedAt),
       data = Value(data);
  static Insertable<SyncParkedRow> custom({
    Expression<String>? collection,
    Expression<String>? rowId,
    Expression<String>? updatedAt,
    Expression<String>? data,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (collection != null) 'collection': collection,
      if (rowId != null) 'row_id': rowId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (data != null) 'data': data,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncParkedCompanion copyWith({
    Value<String>? collection,
    Value<String>? rowId,
    Value<String>? updatedAt,
    Value<String>? data,
    Value<int>? rowid,
  }) {
    return SyncParkedCompanion(
      collection: collection ?? this.collection,
      rowId: rowId ?? this.rowId,
      updatedAt: updatedAt ?? this.updatedAt,
      data: data ?? this.data,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (collection.present) {
      map['collection'] = Variable<String>(collection.value);
    }
    if (rowId.present) {
      map['row_id'] = Variable<String>(rowId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncParkedCompanion(')
          ..write('collection: $collection, ')
          ..write('rowId: $rowId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('data: $data, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncPausesTable extends SyncPauses
    with TableInfo<$SyncPausesTable, SyncPauseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncPausesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_pauses';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncPauseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncPauseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncPauseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
    );
  }

  @override
  $SyncPausesTable createAlias(String alias) {
    return $SyncPausesTable(attachedDatabase, alias);
  }
}

class SyncPauseRow extends DataClass implements Insertable<SyncPauseRow> {
  final int id;
  const SyncPauseRow({required this.id});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    return map;
  }

  SyncPausesCompanion toCompanion(bool nullToAbsent) {
    return SyncPausesCompanion(id: Value(id));
  }

  factory SyncPauseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncPauseRow(id: serializer.fromJson<int>(json['id']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'id': serializer.toJson<int>(id)};
  }

  SyncPauseRow copyWith({int? id}) => SyncPauseRow(id: id ?? this.id);
  SyncPauseRow copyWithCompanion(SyncPausesCompanion data) {
    return SyncPauseRow(id: data.id.present ? data.id.value : this.id);
  }

  @override
  String toString() {
    return (StringBuffer('SyncPauseRow(')
          ..write('id: $id')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => id.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is SyncPauseRow && other.id == this.id);
}

class SyncPausesCompanion extends UpdateCompanion<SyncPauseRow> {
  final Value<int> id;
  const SyncPausesCompanion({this.id = const Value.absent()});
  SyncPausesCompanion.insert({this.id = const Value.absent()});
  static Insertable<SyncPauseRow> custom({Expression<int>? id}) {
    return RawValuesInsertable({if (id != null) 'id': id});
  }

  SyncPausesCompanion copyWith({Value<int>? id}) {
    return SyncPausesCompanion(id: id ?? this.id);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncPausesCompanion(')
          ..write('id: $id')
          ..write(')'))
        .toString();
  }
}

class $WellnessDaysTable extends WellnessDays
    with TableInfo<$WellnessDaysTable, WellnessDayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WellnessDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentMeta = const VerificationMeta(
    'document',
  );
  @override
  late final GeneratedColumn<String> document = GeneratedColumn<String>(
    'document',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, document, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wellness_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<WellnessDayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('document')) {
      context.handle(
        _documentMeta,
        document.isAcceptableOrUnknown(data['document']!, _documentMeta),
      );
    } else if (isInserting) {
      context.missing(_documentMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WellnessDayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WellnessDayRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      document: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WellnessDaysTable createAlias(String alias) {
    return $WellnessDaysTable(attachedDatabase, alias);
  }
}

class WellnessDayRow extends DataClass implements Insertable<WellnessDayRow> {
  /// The day, `2026-12-13`.
  final String id;

  /// The `WellnessDay` as JSON.
  final String document;
  final DateTime updatedAt;
  const WellnessDayRow({
    required this.id,
    required this.document,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['document'] = Variable<String>(document);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WellnessDaysCompanion toCompanion(bool nullToAbsent) {
    return WellnessDaysCompanion(
      id: Value(id),
      document: Value(document),
      updatedAt: Value(updatedAt),
    );
  }

  factory WellnessDayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WellnessDayRow(
      id: serializer.fromJson<String>(json['id']),
      document: serializer.fromJson<String>(json['document']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'document': serializer.toJson<String>(document),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WellnessDayRow copyWith({
    String? id,
    String? document,
    DateTime? updatedAt,
  }) => WellnessDayRow(
    id: id ?? this.id,
    document: document ?? this.document,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WellnessDayRow copyWithCompanion(WellnessDaysCompanion data) {
    return WellnessDayRow(
      id: data.id.present ? data.id.value : this.id,
      document: data.document.present ? data.document.value : this.document,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WellnessDayRow(')
          ..write('id: $id, ')
          ..write('document: $document, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, document, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WellnessDayRow &&
          other.id == this.id &&
          other.document == this.document &&
          other.updatedAt == this.updatedAt);
}

class WellnessDaysCompanion extends UpdateCompanion<WellnessDayRow> {
  final Value<String> id;
  final Value<String> document;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WellnessDaysCompanion({
    this.id = const Value.absent(),
    this.document = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WellnessDaysCompanion.insert({
    required String id,
    required String document,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       document = Value(document),
       updatedAt = Value(updatedAt);
  static Insertable<WellnessDayRow> custom({
    Expression<String>? id,
    Expression<String>? document,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (document != null) 'document': document,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WellnessDaysCompanion copyWith({
    Value<String>? id,
    Value<String>? document,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WellnessDaysCompanion(
      id: id ?? this.id,
      document: document ?? this.document,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (document.present) {
      map['document'] = Variable<String>(document.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WellnessDaysCompanion(')
          ..write('id: $id, ')
          ..write('document: $document, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WellnessCheckInsTable extends WellnessCheckIns
    with TableInfo<$WellnessCheckInsTable, WellnessCheckInRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WellnessCheckInsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentMeta = const VerificationMeta(
    'document',
  );
  @override
  late final GeneratedColumn<String> document = GeneratedColumn<String>(
    'document',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, document, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wellness_check_ins';
  @override
  VerificationContext validateIntegrity(
    Insertable<WellnessCheckInRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('document')) {
      context.handle(
        _documentMeta,
        document.isAcceptableOrUnknown(data['document']!, _documentMeta),
      );
    } else if (isInserting) {
      context.missing(_documentMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WellnessCheckInRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WellnessCheckInRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      document: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WellnessCheckInsTable createAlias(String alias) {
    return $WellnessCheckInsTable(attachedDatabase, alias);
  }
}

class WellnessCheckInRow extends DataClass
    implements Insertable<WellnessCheckInRow> {
  /// The day the lifter woke up on, `2026-12-13`.
  final String id;

  /// The `CheckIn` as JSON.
  final String document;
  final DateTime updatedAt;
  const WellnessCheckInRow({
    required this.id,
    required this.document,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['document'] = Variable<String>(document);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WellnessCheckInsCompanion toCompanion(bool nullToAbsent) {
    return WellnessCheckInsCompanion(
      id: Value(id),
      document: Value(document),
      updatedAt: Value(updatedAt),
    );
  }

  factory WellnessCheckInRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WellnessCheckInRow(
      id: serializer.fromJson<String>(json['id']),
      document: serializer.fromJson<String>(json['document']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'document': serializer.toJson<String>(document),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WellnessCheckInRow copyWith({
    String? id,
    String? document,
    DateTime? updatedAt,
  }) => WellnessCheckInRow(
    id: id ?? this.id,
    document: document ?? this.document,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WellnessCheckInRow copyWithCompanion(WellnessCheckInsCompanion data) {
    return WellnessCheckInRow(
      id: data.id.present ? data.id.value : this.id,
      document: data.document.present ? data.document.value : this.document,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WellnessCheckInRow(')
          ..write('id: $id, ')
          ..write('document: $document, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, document, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WellnessCheckInRow &&
          other.id == this.id &&
          other.document == this.document &&
          other.updatedAt == this.updatedAt);
}

class WellnessCheckInsCompanion extends UpdateCompanion<WellnessCheckInRow> {
  final Value<String> id;
  final Value<String> document;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WellnessCheckInsCompanion({
    this.id = const Value.absent(),
    this.document = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WellnessCheckInsCompanion.insert({
    required String id,
    required String document,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       document = Value(document),
       updatedAt = Value(updatedAt);
  static Insertable<WellnessCheckInRow> custom({
    Expression<String>? id,
    Expression<String>? document,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (document != null) 'document': document,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WellnessCheckInsCompanion copyWith({
    Value<String>? id,
    Value<String>? document,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WellnessCheckInsCompanion(
      id: id ?? this.id,
      document: document ?? this.document,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (document.present) {
      map['document'] = Variable<String>(document.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WellnessCheckInsCompanion(')
          ..write('id: $id, ')
          ..write('document: $document, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ExercisesTable exercises = $ExercisesTable(this);
  late final $ProgramsTable programs = $ProgramsTable(this);
  late final $ProgramRunsTable programRuns = $ProgramRunsTable(this);
  late final $SlotChangesTable slotChanges = $SlotChangesTable(this);
  late final $RoutinesTable routines = $RoutinesTable(this);
  late final $RoutineFoldersTable routineFolders = $RoutineFoldersTable(this);
  late final $WorkoutsTable workouts = $WorkoutsTable(this);
  late final $WorkoutExercisesTable workoutExercises = $WorkoutExercisesTable(
    this,
  );
  late final $LoggedSetsTable loggedSets = $LoggedSetsTable(this);
  late final $ExerciseNotesTable exerciseNotes = $ExerciseNotesTable(this);
  late final $ProgressResetsTable progressResets = $ProgressResetsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $GymsTable gyms = $GymsTable(this);
  late final $WeekPlanDaysTable weekPlanDays = $WeekPlanDaysTable(this);
  late final $DayMovesTable dayMoves = $DayMovesTable(this);
  late final $PlannedSessionsTable plannedSessions = $PlannedSessionsTable(
    this,
  );
  late final $DayNotesTable dayNotes = $DayNotesTable(this);
  late final $BodyWeightsTable bodyWeights = $BodyWeightsTable(this);
  late final $BodyMeasurementsTable bodyMeasurements = $BodyMeasurementsTable(
    this,
  );
  late final $ProgressPhotosTable progressPhotos = $ProgressPhotosTable(this);
  late final $ExercisePhotosTable exercisePhotos = $ExercisePhotosTable(this);
  late final $HealthRecordsTable healthRecords = $HealthRecordsTable(this);
  late final $HealthBodySamplesTable healthBodySamples =
      $HealthBodySamplesTable(this);
  late final $CardioRoutesTable cardioRoutes = $CardioRoutesTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  late final $SyncAccountsTable syncAccounts = $SyncAccountsTable(this);
  late final $SyncParkedTable syncParked = $SyncParkedTable(this);
  late final $SyncPausesTable syncPauses = $SyncPausesTable(this);
  late final $WellnessDaysTable wellnessDays = $WellnessDaysTable(this);
  late final $WellnessCheckInsTable wellnessCheckIns = $WellnessCheckInsTable(
    this,
  );
  late final Index workoutsByRun = Index(
    'workouts_by_run',
    'CREATE INDEX workouts_by_run ON workouts (program_id, cycle)',
  );
  late final Index workoutsByStart = Index(
    'workouts_by_start',
    'CREATE INDEX workouts_by_start ON workouts (started_at)',
  );
  late final Index workoutExercisesByWorkout = Index(
    'workout_exercises_by_workout',
    'CREATE INDEX workout_exercises_by_workout ON workout_exercises (workout_id)',
  );
  late final Index workoutExercisesByExercise = Index(
    'workout_exercises_by_exercise',
    'CREATE INDEX workout_exercises_by_exercise ON workout_exercises (exercise_id)',
  );
  late final Index exerciseNotesByExercise = Index(
    'exercise_notes_by_exercise',
    'CREATE INDEX exercise_notes_by_exercise ON exercise_notes (exercise_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    exercises,
    programs,
    programRuns,
    slotChanges,
    routines,
    routineFolders,
    workouts,
    workoutExercises,
    loggedSets,
    exerciseNotes,
    progressResets,
    appSettings,
    gyms,
    weekPlanDays,
    dayMoves,
    plannedSessions,
    dayNotes,
    bodyWeights,
    bodyMeasurements,
    progressPhotos,
    exercisePhotos,
    healthRecords,
    healthBodySamples,
    cardioRoutes,
    syncOutbox,
    syncAccounts,
    syncParked,
    syncPauses,
    wellnessDays,
    wellnessCheckIns,
    workoutsByRun,
    workoutsByStart,
    workoutExercisesByWorkout,
    workoutExercisesByExercise,
    exerciseNotesByExercise,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workouts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('workout_exercises', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_exercises',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('logged_sets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workouts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cardio_routes', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$ExercisesTableCreateCompanionBuilder = ExercisesCompanion Function({
  required String id,
  required String name,
  required List<String> primaryMuscles,
  required List<String> secondaryMuscles,
  required List<String> equipment,
  Value<String?> videoUrl,
  Value<String?> note,
  required List<String> substitutionIds,
  Value<SetInputMode?> inputMode,
  Value<bool> isCustom,
  Value<bool> isArchived,
  Value<ExerciseSource> source,
  Value<String?> libraryId,
  Value<List<String>> instructions,
  Value<int> rowid,
});
typedef $$ExercisesTableUpdateCompanionBuilder = ExercisesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<List<String>> primaryMuscles,
  Value<List<String>> secondaryMuscles,
  Value<List<String>> equipment,
  Value<String?> videoUrl,
  Value<String?> note,
  Value<List<String>> substitutionIds,
  Value<SetInputMode?> inputMode,
  Value<bool> isCustom,
  Value<bool> isArchived,
  Value<ExerciseSource> source,
  Value<String?> libraryId,
  Value<List<String>> instructions,
  Value<int> rowid,
});

class $$ExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $ExercisesTable> {
  $$ExercisesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get primaryMuscles => $composableBuilder(
    column: $table.primaryMuscles,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get secondaryMuscles => $composableBuilder(
    column: $table.secondaryMuscles,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get videoUrl => $composableBuilder(
    column: $table.videoUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get substitutionIds => $composableBuilder(
    column: $table.substitutionIds,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<SetInputMode?, SetInputMode, String>
  get inputMode => $composableBuilder(
    column: $table.inputMode,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ExerciseSource, ExerciseSource, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get libraryId => $composableBuilder(
    column: $table.libraryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$ExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExercisesTable> {
  $$ExercisesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryMuscles => $composableBuilder(
    column: $table.primaryMuscles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secondaryMuscles => $composableBuilder(
    column: $table.secondaryMuscles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoUrl => $composableBuilder(
    column: $table.videoUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get substitutionIds => $composableBuilder(
    column: $table.substitutionIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inputMode => $composableBuilder(
    column: $table.inputMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get libraryId => $composableBuilder(
    column: $table.libraryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExercisesTable> {
  $$ExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get primaryMuscles =>
      $composableBuilder(
        column: $table.primaryMuscles,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<String>, String> get secondaryMuscles =>
      $composableBuilder(
        column: $table.secondaryMuscles,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<String>, String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<String> get videoUrl =>
      $composableBuilder(column: $table.videoUrl, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get substitutionIds =>
      $composableBuilder(
        column: $table.substitutionIds,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<SetInputMode?, String> get inputMode =>
      $composableBuilder(column: $table.inputMode, builder: (column) => column);

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ExerciseSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get libraryId =>
      $composableBuilder(column: $table.libraryId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get instructions =>
      $composableBuilder(
        column: $table.instructions,
        builder: (column) => column,
      );
}

class $$ExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExercisesTable,
          ExerciseRow,
          $$ExercisesTableFilterComposer,
          $$ExercisesTableOrderingComposer,
          $$ExercisesTableAnnotationComposer,
          $$ExercisesTableCreateCompanionBuilder,
          $$ExercisesTableUpdateCompanionBuilder,
          (
            ExerciseRow,
            BaseReferences<_$AppDatabase, $ExercisesTable, ExerciseRow>,
          ),
          ExerciseRow,
          PrefetchHooks Function()
        > {
  $$ExercisesTableTableManager(_$AppDatabase db, $ExercisesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<List<String>> primaryMuscles = const Value.absent(),
                Value<List<String>> secondaryMuscles = const Value.absent(),
                Value<List<String>> equipment = const Value.absent(),
                Value<String?> videoUrl = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<List<String>> substitutionIds = const Value.absent(),
                Value<SetInputMode?> inputMode = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<ExerciseSource> source = const Value.absent(),
                Value<String?> libraryId = const Value.absent(),
                Value<List<String>> instructions = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExercisesCompanion(
                id: id,
                name: name,
                primaryMuscles: primaryMuscles,
                secondaryMuscles: secondaryMuscles,
                equipment: equipment,
                videoUrl: videoUrl,
                note: note,
                substitutionIds: substitutionIds,
                inputMode: inputMode,
                isCustom: isCustom,
                isArchived: isArchived,
                source: source,
                libraryId: libraryId,
                instructions: instructions,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required List<String> primaryMuscles,
                required List<String> secondaryMuscles,
                required List<String> equipment,
                Value<String?> videoUrl = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required List<String> substitutionIds,
                Value<SetInputMode?> inputMode = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<ExerciseSource> source = const Value.absent(),
                Value<String?> libraryId = const Value.absent(),
                Value<List<String>> instructions = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExercisesCompanion.insert(
                id: id,
                name: name,
                primaryMuscles: primaryMuscles,
                secondaryMuscles: secondaryMuscles,
                equipment: equipment,
                videoUrl: videoUrl,
                note: note,
                substitutionIds: substitutionIds,
                inputMode: inputMode,
                isCustom: isCustom,
                isArchived: isArchived,
                source: source,
                libraryId: libraryId,
                instructions: instructions,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExercisesTable, ExerciseRow>(table),
                  BaseReferences<_$AppDatabase, $ExercisesTable, ExerciseRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExercisesTable,
      ExerciseRow,
      $$ExercisesTableFilterComposer,
      $$ExercisesTableOrderingComposer,
      $$ExercisesTableAnnotationComposer,
      $$ExercisesTableCreateCompanionBuilder,
      $$ExercisesTableUpdateCompanionBuilder,
      (
        ExerciseRow,
        BaseReferences<_$AppDatabase, $ExercisesTable, ExerciseRow>,
      ),
      ExerciseRow,
      PrefetchHooks Function()
    >;
typedef $$ProgramsTableCreateCompanionBuilder = ProgramsCompanion Function({
  required String id,
  required String name,
  required String document,
  Value<String?> original,
  Value<int> rowid,
});
typedef $$ProgramsTableUpdateCompanionBuilder = ProgramsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> document,
  Value<String?> original,
  Value<int> rowid,
});

final class $$ProgramsTableReferences
    extends BaseReferences<_$AppDatabase, $ProgramsTable, ProgramRow> {
  $$ProgramsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProgramRunsTable, List<ProgramRunRow>>
  _programRunsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.programRuns,
    aliasName: 'programs__id__program_runs__program_id',
  );

  $$ProgramRunsTableProcessedTableManager get programRunsRefs {
    final manager = $$ProgramRunsTableTableManager(
      $_db,
      $_db.programRuns,
    ).filter((f) => f.programId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_programRunsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SlotChangesTable, List<SlotChangeRow>>
  _slotChangesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.slotChanges,
    aliasName: 'programs__id__slot_changes__program_id',
  );

  $$SlotChangesTableProcessedTableManager get slotChangesRefs {
    final manager = $$SlotChangesTableTableManager(
      $_db,
      $_db.slotChanges,
    ).filter((f) => f.programId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_slotChangesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProgramsTableFilterComposer
    extends Composer<_$AppDatabase, $ProgramsTable> {
  $$ProgramsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get document => $composableBuilder(
    column: $table.document,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get original => $composableBuilder(
    column: $table.original,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> programRunsRefs(
    Expression<bool> Function($$ProgramRunsTableFilterComposer f) f,
  ) {
    final $$ProgramRunsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.programRuns,
      getReferencedColumn: (t) => t.programId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgramRunsTableFilterComposer(
            $db: $db,
            $table: $db.programRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> slotChangesRefs(
    Expression<bool> Function($$SlotChangesTableFilterComposer f) f,
  ) {
    final $$SlotChangesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.slotChanges,
      getReferencedColumn: (t) => t.programId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SlotChangesTableFilterComposer(
            $db: $db,
            $table: $db.slotChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProgramsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProgramsTable> {
  $$ProgramsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get document => $composableBuilder(
    column: $table.document,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get original => $composableBuilder(
    column: $table.original,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProgramsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProgramsTable> {
  $$ProgramsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get document =>
      $composableBuilder(column: $table.document, builder: (column) => column);

  GeneratedColumn<String> get original =>
      $composableBuilder(column: $table.original, builder: (column) => column);

  Expression<T> programRunsRefs<T extends Object>(
    Expression<T> Function($$ProgramRunsTableAnnotationComposer a) f,
  ) {
    final $$ProgramRunsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.programRuns,
      getReferencedColumn: (t) => t.programId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgramRunsTableAnnotationComposer(
            $db: $db,
            $table: $db.programRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> slotChangesRefs<T extends Object>(
    Expression<T> Function($$SlotChangesTableAnnotationComposer a) f,
  ) {
    final $$SlotChangesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.slotChanges,
      getReferencedColumn: (t) => t.programId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SlotChangesTableAnnotationComposer(
            $db: $db,
            $table: $db.slotChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProgramsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProgramsTable,
          ProgramRow,
          $$ProgramsTableFilterComposer,
          $$ProgramsTableOrderingComposer,
          $$ProgramsTableAnnotationComposer,
          $$ProgramsTableCreateCompanionBuilder,
          $$ProgramsTableUpdateCompanionBuilder,
          (ProgramRow, $$ProgramsTableReferences),
          ProgramRow,
          PrefetchHooks Function({bool programRunsRefs, bool slotChangesRefs})
        > {
  $$ProgramsTableTableManager(_$AppDatabase db, $ProgramsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProgramsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProgramsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProgramsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> document = const Value.absent(),
                Value<String?> original = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProgramsCompanion(
                id: id,
                name: name,
                document: document,
                original: original,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String document,
                Value<String?> original = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProgramsCompanion.insert(
                id: id,
                name: name,
                document: document,
                original: original,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProgramsTable, ProgramRow>(table),
                  $$ProgramsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({programRunsRefs = false, slotChangesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (programRunsRefs) db.programRuns,
                    if (slotChangesRefs) db.slotChanges,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (programRunsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProgramRow,
                          $ProgramsTable,
                          ProgramRunRow,
                          $ProgramRunsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProgramsTableReferences
                              ._programRunsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProgramsTableReferences(
                                db,
                                table,
                                p0,
                              ).programRunsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'program_id',
                          typedResults: items,
                        ),
                      if (slotChangesRefs)
                        await $_getPrefetchedDataByColumns<
                          ProgramRow,
                          $ProgramsTable,
                          SlotChangeRow,
                          $SlotChangesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProgramsTableReferences
                              ._slotChangesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProgramsTableReferences(
                                db,
                                table,
                                p0,
                              ).slotChangesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'program_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProgramsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProgramsTable,
      ProgramRow,
      $$ProgramsTableFilterComposer,
      $$ProgramsTableOrderingComposer,
      $$ProgramsTableAnnotationComposer,
      $$ProgramsTableCreateCompanionBuilder,
      $$ProgramsTableUpdateCompanionBuilder,
      (ProgramRow, $$ProgramsTableReferences),
      ProgramRow,
      PrefetchHooks Function({bool programRunsRefs, bool slotChangesRefs})
    >;
typedef $$ProgramRunsTableCreateCompanionBuilder =
    ProgramRunsCompanion Function({
      required String programId,
      required int cycle,
      required bool isActive,
      required DateTime startedAt,
      Value<DateTime?> pausedAt,
      Value<int?> nextWeekNumber,
      Value<String?> nextDayId,
      Value<DateTime?> nextSetAt,
      Value<String> skippedDays,
      Value<int> rowid,
    });
typedef $$ProgramRunsTableUpdateCompanionBuilder =
    ProgramRunsCompanion Function({
      Value<String> programId,
      Value<int> cycle,
      Value<bool> isActive,
      Value<DateTime> startedAt,
      Value<DateTime?> pausedAt,
      Value<int?> nextWeekNumber,
      Value<String?> nextDayId,
      Value<DateTime?> nextSetAt,
      Value<String> skippedDays,
      Value<int> rowid,
    });

final class $$ProgramRunsTableReferences
    extends BaseReferences<_$AppDatabase, $ProgramRunsTable, ProgramRunRow> {
  $$ProgramRunsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProgramsTable _programIdTable(_$AppDatabase db) =>
      db.programs.createAlias('program_runs__program_id__programs__id');

  $$ProgramsTableProcessedTableManager get programId {
    final $_column = $_itemColumn<String>('program_id')!;

    final manager = $$ProgramsTableTableManager(
      $_db,
      $_db.programs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_programIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProgramRunsTableFilterComposer
    extends Composer<_$AppDatabase, $ProgramRunsTable> {
  $$ProgramRunsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get cycle => $composableBuilder(
    column: $table.cycle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextWeekNumber => $composableBuilder(
    column: $table.nextWeekNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextDayId => $composableBuilder(
    column: $table.nextDayId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextSetAt => $composableBuilder(
    column: $table.nextSetAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skippedDays => $composableBuilder(
    column: $table.skippedDays,
    builder: (column) => ColumnFilters(column),
  );

  $$ProgramsTableFilterComposer get programId {
    final $$ProgramsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.programId,
      referencedTable: $db.programs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgramsTableFilterComposer(
            $db: $db,
            $table: $db.programs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgramRunsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProgramRunsTable> {
  $$ProgramRunsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get cycle => $composableBuilder(
    column: $table.cycle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextWeekNumber => $composableBuilder(
    column: $table.nextWeekNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextDayId => $composableBuilder(
    column: $table.nextDayId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextSetAt => $composableBuilder(
    column: $table.nextSetAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skippedDays => $composableBuilder(
    column: $table.skippedDays,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProgramsTableOrderingComposer get programId {
    final $$ProgramsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.programId,
      referencedTable: $db.programs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgramsTableOrderingComposer(
            $db: $db,
            $table: $db.programs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgramRunsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProgramRunsTable> {
  $$ProgramRunsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get cycle =>
      $composableBuilder(column: $table.cycle, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get pausedAt =>
      $composableBuilder(column: $table.pausedAt, builder: (column) => column);

  GeneratedColumn<int> get nextWeekNumber => $composableBuilder(
    column: $table.nextWeekNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nextDayId =>
      $composableBuilder(column: $table.nextDayId, builder: (column) => column);

  GeneratedColumn<DateTime> get nextSetAt =>
      $composableBuilder(column: $table.nextSetAt, builder: (column) => column);

  GeneratedColumn<String> get skippedDays => $composableBuilder(
    column: $table.skippedDays,
    builder: (column) => column,
  );

  $$ProgramsTableAnnotationComposer get programId {
    final $$ProgramsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.programId,
      referencedTable: $db.programs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgramsTableAnnotationComposer(
            $db: $db,
            $table: $db.programs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgramRunsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProgramRunsTable,
          ProgramRunRow,
          $$ProgramRunsTableFilterComposer,
          $$ProgramRunsTableOrderingComposer,
          $$ProgramRunsTableAnnotationComposer,
          $$ProgramRunsTableCreateCompanionBuilder,
          $$ProgramRunsTableUpdateCompanionBuilder,
          (ProgramRunRow, $$ProgramRunsTableReferences),
          ProgramRunRow,
          PrefetchHooks Function({bool programId})
        > {
  $$ProgramRunsTableTableManager(_$AppDatabase db, $ProgramRunsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProgramRunsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProgramRunsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProgramRunsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> programId = const Value.absent(),
                Value<int> cycle = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> pausedAt = const Value.absent(),
                Value<int?> nextWeekNumber = const Value.absent(),
                Value<String?> nextDayId = const Value.absent(),
                Value<DateTime?> nextSetAt = const Value.absent(),
                Value<String> skippedDays = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProgramRunsCompanion(
                programId: programId,
                cycle: cycle,
                isActive: isActive,
                startedAt: startedAt,
                pausedAt: pausedAt,
                nextWeekNumber: nextWeekNumber,
                nextDayId: nextDayId,
                nextSetAt: nextSetAt,
                skippedDays: skippedDays,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String programId,
                required int cycle,
                required bool isActive,
                required DateTime startedAt,
                Value<DateTime?> pausedAt = const Value.absent(),
                Value<int?> nextWeekNumber = const Value.absent(),
                Value<String?> nextDayId = const Value.absent(),
                Value<DateTime?> nextSetAt = const Value.absent(),
                Value<String> skippedDays = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProgramRunsCompanion.insert(
                programId: programId,
                cycle: cycle,
                isActive: isActive,
                startedAt: startedAt,
                pausedAt: pausedAt,
                nextWeekNumber: nextWeekNumber,
                nextDayId: nextDayId,
                nextSetAt: nextSetAt,
                skippedDays: skippedDays,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProgramRunsTable, ProgramRunRow>(table),
                  $$ProgramRunsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({programId = false}) {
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
                    if (programId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.programId,
                        referencedTable: $$ProgramRunsTableReferences
                            ._programIdTable(db),
                        referencedColumn: $$ProgramRunsTableReferences
                            ._programIdTable(db)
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

typedef $$ProgramRunsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProgramRunsTable,
      ProgramRunRow,
      $$ProgramRunsTableFilterComposer,
      $$ProgramRunsTableOrderingComposer,
      $$ProgramRunsTableAnnotationComposer,
      $$ProgramRunsTableCreateCompanionBuilder,
      $$ProgramRunsTableUpdateCompanionBuilder,
      (ProgramRunRow, $$ProgramRunsTableReferences),
      ProgramRunRow,
      PrefetchHooks Function({bool programId})
    >;
typedef $$SlotChangesTableCreateCompanionBuilder =
    SlotChangesCompanion Function({
      required String id,
      required String programId,
      required String slotId,
      required int cycle,
      required int weekNumber,
      required String dayId,
      Value<String?> patch,
      Value<DateTime?> changedAt,
      Value<int> rowid,
    });
typedef $$SlotChangesTableUpdateCompanionBuilder =
    SlotChangesCompanion Function({
      Value<String> id,
      Value<String> programId,
      Value<String> slotId,
      Value<int> cycle,
      Value<int> weekNumber,
      Value<String> dayId,
      Value<String?> patch,
      Value<DateTime?> changedAt,
      Value<int> rowid,
    });

final class $$SlotChangesTableReferences
    extends BaseReferences<_$AppDatabase, $SlotChangesTable, SlotChangeRow> {
  $$SlotChangesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProgramsTable _programIdTable(_$AppDatabase db) =>
      db.programs.createAlias('slot_changes__program_id__programs__id');

  $$ProgramsTableProcessedTableManager get programId {
    final $_column = $_itemColumn<String>('program_id')!;

    final manager = $$ProgramsTableTableManager(
      $_db,
      $_db.programs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_programIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SlotChangesTableFilterComposer
    extends Composer<_$AppDatabase, $SlotChangesTable> {
  $$SlotChangesTableFilterComposer({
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

  ColumnFilters<String> get slotId => $composableBuilder(
    column: $table.slotId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cycle => $composableBuilder(
    column: $table.cycle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekNumber => $composableBuilder(
    column: $table.weekNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dayId => $composableBuilder(
    column: $table.dayId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patch => $composableBuilder(
    column: $table.patch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProgramsTableFilterComposer get programId {
    final $$ProgramsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.programId,
      referencedTable: $db.programs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgramsTableFilterComposer(
            $db: $db,
            $table: $db.programs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SlotChangesTableOrderingComposer
    extends Composer<_$AppDatabase, $SlotChangesTable> {
  $$SlotChangesTableOrderingComposer({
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

  ColumnOrderings<String> get slotId => $composableBuilder(
    column: $table.slotId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cycle => $composableBuilder(
    column: $table.cycle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekNumber => $composableBuilder(
    column: $table.weekNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dayId => $composableBuilder(
    column: $table.dayId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patch => $composableBuilder(
    column: $table.patch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProgramsTableOrderingComposer get programId {
    final $$ProgramsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.programId,
      referencedTable: $db.programs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgramsTableOrderingComposer(
            $db: $db,
            $table: $db.programs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SlotChangesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SlotChangesTable> {
  $$SlotChangesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slotId =>
      $composableBuilder(column: $table.slotId, builder: (column) => column);

  GeneratedColumn<int> get cycle =>
      $composableBuilder(column: $table.cycle, builder: (column) => column);

  GeneratedColumn<int> get weekNumber => $composableBuilder(
    column: $table.weekNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dayId =>
      $composableBuilder(column: $table.dayId, builder: (column) => column);

  GeneratedColumn<String> get patch =>
      $composableBuilder(column: $table.patch, builder: (column) => column);

  GeneratedColumn<DateTime> get changedAt =>
      $composableBuilder(column: $table.changedAt, builder: (column) => column);

  $$ProgramsTableAnnotationComposer get programId {
    final $$ProgramsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.programId,
      referencedTable: $db.programs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgramsTableAnnotationComposer(
            $db: $db,
            $table: $db.programs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SlotChangesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SlotChangesTable,
          SlotChangeRow,
          $$SlotChangesTableFilterComposer,
          $$SlotChangesTableOrderingComposer,
          $$SlotChangesTableAnnotationComposer,
          $$SlotChangesTableCreateCompanionBuilder,
          $$SlotChangesTableUpdateCompanionBuilder,
          (SlotChangeRow, $$SlotChangesTableReferences),
          SlotChangeRow,
          PrefetchHooks Function({bool programId})
        > {
  $$SlotChangesTableTableManager(_$AppDatabase db, $SlotChangesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SlotChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SlotChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SlotChangesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> programId = const Value.absent(),
                Value<String> slotId = const Value.absent(),
                Value<int> cycle = const Value.absent(),
                Value<int> weekNumber = const Value.absent(),
                Value<String> dayId = const Value.absent(),
                Value<String?> patch = const Value.absent(),
                Value<DateTime?> changedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SlotChangesCompanion(
                id: id,
                programId: programId,
                slotId: slotId,
                cycle: cycle,
                weekNumber: weekNumber,
                dayId: dayId,
                patch: patch,
                changedAt: changedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String programId,
                required String slotId,
                required int cycle,
                required int weekNumber,
                required String dayId,
                Value<String?> patch = const Value.absent(),
                Value<DateTime?> changedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SlotChangesCompanion.insert(
                id: id,
                programId: programId,
                slotId: slotId,
                cycle: cycle,
                weekNumber: weekNumber,
                dayId: dayId,
                patch: patch,
                changedAt: changedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SlotChangesTable, SlotChangeRow>(table),
                  $$SlotChangesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({programId = false}) {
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
                    if (programId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.programId,
                        referencedTable: $$SlotChangesTableReferences
                            ._programIdTable(db),
                        referencedColumn: $$SlotChangesTableReferences
                            ._programIdTable(db)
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

typedef $$SlotChangesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SlotChangesTable,
      SlotChangeRow,
      $$SlotChangesTableFilterComposer,
      $$SlotChangesTableOrderingComposer,
      $$SlotChangesTableAnnotationComposer,
      $$SlotChangesTableCreateCompanionBuilder,
      $$SlotChangesTableUpdateCompanionBuilder,
      (SlotChangeRow, $$SlotChangesTableReferences),
      SlotChangeRow,
      PrefetchHooks Function({bool programId})
    >;
typedef $$RoutinesTableCreateCompanionBuilder = RoutinesCompanion Function({
  required String id,
  required String name,
  required String document,
  required int sortOrder,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<String?> folderId,
  Value<int> rowid,
});
typedef $$RoutinesTableUpdateCompanionBuilder = RoutinesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> document,
  Value<int> sortOrder,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String?> folderId,
  Value<int> rowid,
});

class $$RoutinesTableFilterComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get document => $composableBuilder(
    column: $table.document,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RoutinesTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get document => $composableBuilder(
    column: $table.document,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoutinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get document =>
      $composableBuilder(column: $table.document, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get folderId =>
      $composableBuilder(column: $table.folderId, builder: (column) => column);
}

class $$RoutinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutinesTable,
          RoutineRow,
          $$RoutinesTableFilterComposer,
          $$RoutinesTableOrderingComposer,
          $$RoutinesTableAnnotationComposer,
          $$RoutinesTableCreateCompanionBuilder,
          $$RoutinesTableUpdateCompanionBuilder,
          (
            RoutineRow,
            BaseReferences<_$AppDatabase, $RoutinesTable, RoutineRow>,
          ),
          RoutineRow,
          PrefetchHooks Function()
        > {
  $$RoutinesTableTableManager(_$AppDatabase db, $RoutinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> document = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutinesCompanion(
                id: id,
                name: name,
                document: document,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                folderId: folderId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String document,
                required int sortOrder,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String?> folderId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutinesCompanion.insert(
                id: id,
                name: name,
                document: document,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                folderId: folderId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutinesTable, RoutineRow>(table),
                  BaseReferences<_$AppDatabase, $RoutinesTable, RoutineRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoutinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutinesTable,
      RoutineRow,
      $$RoutinesTableFilterComposer,
      $$RoutinesTableOrderingComposer,
      $$RoutinesTableAnnotationComposer,
      $$RoutinesTableCreateCompanionBuilder,
      $$RoutinesTableUpdateCompanionBuilder,
      (RoutineRow, BaseReferences<_$AppDatabase, $RoutinesTable, RoutineRow>),
      RoutineRow,
      PrefetchHooks Function()
    >;
typedef $$RoutineFoldersTableCreateCompanionBuilder =
    RoutineFoldersCompanion Function({
      required String id,
      required String name,
      required int sortOrder,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$RoutineFoldersTableUpdateCompanionBuilder =
    RoutineFoldersCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$RoutineFoldersTableFilterComposer
    extends Composer<_$AppDatabase, $RoutineFoldersTable> {
  $$RoutineFoldersTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RoutineFoldersTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutineFoldersTable> {
  $$RoutineFoldersTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoutineFoldersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutineFoldersTable> {
  $$RoutineFoldersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RoutineFoldersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineFoldersTable,
          RoutineFolderRow,
          $$RoutineFoldersTableFilterComposer,
          $$RoutineFoldersTableOrderingComposer,
          $$RoutineFoldersTableAnnotationComposer,
          $$RoutineFoldersTableCreateCompanionBuilder,
          $$RoutineFoldersTableUpdateCompanionBuilder,
          (
            RoutineFolderRow,
            BaseReferences<
              _$AppDatabase,
              $RoutineFoldersTable,
              RoutineFolderRow
            >,
          ),
          RoutineFolderRow,
          PrefetchHooks Function()
        > {
  $$RoutineFoldersTableTableManager(
    _$AppDatabase db,
    $RoutineFoldersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineFoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutineFoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutineFoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineFoldersCompanion(
                id: id,
                name: name,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int sortOrder,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => RoutineFoldersCompanion.insert(
                id: id,
                name: name,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutineFoldersTable, RoutineFolderRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RoutineFoldersTable,
                    RoutineFolderRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoutineFoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineFoldersTable,
      RoutineFolderRow,
      $$RoutineFoldersTableFilterComposer,
      $$RoutineFoldersTableOrderingComposer,
      $$RoutineFoldersTableAnnotationComposer,
      $$RoutineFoldersTableCreateCompanionBuilder,
      $$RoutineFoldersTableUpdateCompanionBuilder,
      (
        RoutineFolderRow,
        BaseReferences<_$AppDatabase, $RoutineFoldersTable, RoutineFolderRow>,
      ),
      RoutineFolderRow,
      PrefetchHooks Function()
    >;
typedef $$WorkoutsTableCreateCompanionBuilder = WorkoutsCompanion Function({
  required String id,
  required DateTime startedAt,
  Value<DateTime?> completedAt,
  Value<String?> programId,
  Value<int?> cycle,
  Value<int?> weekNumber,
  Value<String?> dayId,
  Value<String?> plan,
  Value<String?> routineId,
  Value<String?> name,
  Value<String?> exerciseOrder,
  Value<String?> slotPatches,
  Value<String?> importedFrom,
  Value<String?> readiness,
  Value<String?> note,
  Value<int> pausedSeconds,
  Value<DateTime?> pausedAt,
  Value<int> rowid,
});
typedef $$WorkoutsTableUpdateCompanionBuilder = WorkoutsCompanion Function({
  Value<String> id,
  Value<DateTime> startedAt,
  Value<DateTime?> completedAt,
  Value<String?> programId,
  Value<int?> cycle,
  Value<int?> weekNumber,
  Value<String?> dayId,
  Value<String?> plan,
  Value<String?> routineId,
  Value<String?> name,
  Value<String?> exerciseOrder,
  Value<String?> slotPatches,
  Value<String?> importedFrom,
  Value<String?> readiness,
  Value<String?> note,
  Value<int> pausedSeconds,
  Value<DateTime?> pausedAt,
  Value<int> rowid,
});

final class $$WorkoutsTableReferences
    extends BaseReferences<_$AppDatabase, $WorkoutsTable, WorkoutRow> {
  $$WorkoutsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WorkoutExercisesTable, List<WorkoutExerciseRow>>
  _workoutExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workoutExercises,
    aliasName: 'workouts__id__workout_exercises__workout_id',
  );

  $$WorkoutExercisesTableProcessedTableManager get workoutExercisesRefs {
    final manager = $$WorkoutExercisesTableTableManager(
      $_db,
      $_db.workoutExercises,
    ).filter((f) => f.workoutId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _workoutExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CardioRoutesTable, List<CardioRouteRow>>
  _cardioRoutesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cardioRoutes,
    aliasName: 'workouts__id__cardio_routes__workout_id',
  );

  $$CardioRoutesTableProcessedTableManager get cardioRoutesRefs {
    final manager = $$CardioRoutesTableTableManager(
      $_db,
      $_db.cardioRoutes,
    ).filter((f) => f.workoutId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cardioRoutesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutsTable> {
  $$WorkoutsTableFilterComposer({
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

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get programId => $composableBuilder(
    column: $table.programId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cycle => $composableBuilder(
    column: $table.cycle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekNumber => $composableBuilder(
    column: $table.weekNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dayId => $composableBuilder(
    column: $table.dayId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plan => $composableBuilder(
    column: $table.plan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseOrder => $composableBuilder(
    column: $table.exerciseOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slotPatches => $composableBuilder(
    column: $table.slotPatches,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get importedFrom => $composableBuilder(
    column: $table.importedFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get readiness => $composableBuilder(
    column: $table.readiness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pausedSeconds => $composableBuilder(
    column: $table.pausedSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> workoutExercisesRefs(
    Expression<bool> Function($$WorkoutExercisesTableFilterComposer f) f,
  ) {
    final $$WorkoutExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableFilterComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cardioRoutesRefs(
    Expression<bool> Function($$CardioRoutesTableFilterComposer f) f,
  ) {
    final $$CardioRoutesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardioRoutes,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardioRoutesTableFilterComposer(
            $db: $db,
            $table: $db.cardioRoutes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutsTable> {
  $$WorkoutsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get programId => $composableBuilder(
    column: $table.programId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cycle => $composableBuilder(
    column: $table.cycle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekNumber => $composableBuilder(
    column: $table.weekNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dayId => $composableBuilder(
    column: $table.dayId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plan => $composableBuilder(
    column: $table.plan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseOrder => $composableBuilder(
    column: $table.exerciseOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slotPatches => $composableBuilder(
    column: $table.slotPatches,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get importedFrom => $composableBuilder(
    column: $table.importedFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get readiness => $composableBuilder(
    column: $table.readiness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pausedSeconds => $composableBuilder(
    column: $table.pausedSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutsTable> {
  $$WorkoutsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get programId =>
      $composableBuilder(column: $table.programId, builder: (column) => column);

  GeneratedColumn<int> get cycle =>
      $composableBuilder(column: $table.cycle, builder: (column) => column);

  GeneratedColumn<int> get weekNumber => $composableBuilder(
    column: $table.weekNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dayId =>
      $composableBuilder(column: $table.dayId, builder: (column) => column);

  GeneratedColumn<String> get plan =>
      $composableBuilder(column: $table.plan, builder: (column) => column);

  GeneratedColumn<String> get routineId =>
      $composableBuilder(column: $table.routineId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get exerciseOrder => $composableBuilder(
    column: $table.exerciseOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get slotPatches => $composableBuilder(
    column: $table.slotPatches,
    builder: (column) => column,
  );

  GeneratedColumn<String> get importedFrom => $composableBuilder(
    column: $table.importedFrom,
    builder: (column) => column,
  );

  GeneratedColumn<String> get readiness =>
      $composableBuilder(column: $table.readiness, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get pausedSeconds => $composableBuilder(
    column: $table.pausedSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get pausedAt =>
      $composableBuilder(column: $table.pausedAt, builder: (column) => column);

  Expression<T> workoutExercisesRefs<T extends Object>(
    Expression<T> Function($$WorkoutExercisesTableAnnotationComposer a) f,
  ) {
    final $$WorkoutExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cardioRoutesRefs<T extends Object>(
    Expression<T> Function($$CardioRoutesTableAnnotationComposer a) f,
  ) {
    final $$CardioRoutesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardioRoutes,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardioRoutesTableAnnotationComposer(
            $db: $db,
            $table: $db.cardioRoutes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutsTable,
          WorkoutRow,
          $$WorkoutsTableFilterComposer,
          $$WorkoutsTableOrderingComposer,
          $$WorkoutsTableAnnotationComposer,
          $$WorkoutsTableCreateCompanionBuilder,
          $$WorkoutsTableUpdateCompanionBuilder,
          (WorkoutRow, $$WorkoutsTableReferences),
          WorkoutRow,
          PrefetchHooks Function({
            bool workoutExercisesRefs,
            bool cardioRoutesRefs,
          })
        > {
  $$WorkoutsTableTableManager(_$AppDatabase db, $WorkoutsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String?> programId = const Value.absent(),
                Value<int?> cycle = const Value.absent(),
                Value<int?> weekNumber = const Value.absent(),
                Value<String?> dayId = const Value.absent(),
                Value<String?> plan = const Value.absent(),
                Value<String?> routineId = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> exerciseOrder = const Value.absent(),
                Value<String?> slotPatches = const Value.absent(),
                Value<String?> importedFrom = const Value.absent(),
                Value<String?> readiness = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> pausedSeconds = const Value.absent(),
                Value<DateTime?> pausedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutsCompanion(
                id: id,
                startedAt: startedAt,
                completedAt: completedAt,
                programId: programId,
                cycle: cycle,
                weekNumber: weekNumber,
                dayId: dayId,
                plan: plan,
                routineId: routineId,
                name: name,
                exerciseOrder: exerciseOrder,
                slotPatches: slotPatches,
                importedFrom: importedFrom,
                readiness: readiness,
                note: note,
                pausedSeconds: pausedSeconds,
                pausedAt: pausedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime startedAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String?> programId = const Value.absent(),
                Value<int?> cycle = const Value.absent(),
                Value<int?> weekNumber = const Value.absent(),
                Value<String?> dayId = const Value.absent(),
                Value<String?> plan = const Value.absent(),
                Value<String?> routineId = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> exerciseOrder = const Value.absent(),
                Value<String?> slotPatches = const Value.absent(),
                Value<String?> importedFrom = const Value.absent(),
                Value<String?> readiness = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> pausedSeconds = const Value.absent(),
                Value<DateTime?> pausedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutsCompanion.insert(
                id: id,
                startedAt: startedAt,
                completedAt: completedAt,
                programId: programId,
                cycle: cycle,
                weekNumber: weekNumber,
                dayId: dayId,
                plan: plan,
                routineId: routineId,
                name: name,
                exerciseOrder: exerciseOrder,
                slotPatches: slotPatches,
                importedFrom: importedFrom,
                readiness: readiness,
                note: note,
                pausedSeconds: pausedSeconds,
                pausedAt: pausedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutsTable, WorkoutRow>(table),
                  $$WorkoutsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({workoutExercisesRefs = false, cardioRoutesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (workoutExercisesRefs) db.workoutExercises,
                    if (cardioRoutesRefs) db.cardioRoutes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (workoutExercisesRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkoutRow,
                          $WorkoutsTable,
                          WorkoutExerciseRow,
                          $WorkoutExercisesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutsTableReferences
                              ._workoutExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutsTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutExercisesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workout_id',
                          typedResults: items,
                        ),
                      if (cardioRoutesRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkoutRow,
                          $WorkoutsTable,
                          CardioRouteRow,
                          $CardioRoutesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutsTableReferences
                              ._cardioRoutesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutsTableReferences(
                                db,
                                table,
                                p0,
                              ).cardioRoutesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workout_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkoutsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutsTable,
      WorkoutRow,
      $$WorkoutsTableFilterComposer,
      $$WorkoutsTableOrderingComposer,
      $$WorkoutsTableAnnotationComposer,
      $$WorkoutsTableCreateCompanionBuilder,
      $$WorkoutsTableUpdateCompanionBuilder,
      (WorkoutRow, $$WorkoutsTableReferences),
      WorkoutRow,
      PrefetchHooks Function({bool workoutExercisesRefs, bool cardioRoutesRefs})
    >;
typedef $$WorkoutExercisesTableCreateCompanionBuilder =
    WorkoutExercisesCompanion Function({
      required String id,
      required String workoutId,
      required int position,
      required String exerciseId,
      Value<String?> slotId,
      Value<bool> skipped,
      Value<String?> extraSets,
      Value<String?> removedSets,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });
typedef $$WorkoutExercisesTableUpdateCompanionBuilder =
    WorkoutExercisesCompanion Function({
      Value<String> id,
      Value<String> workoutId,
      Value<int> position,
      Value<String> exerciseId,
      Value<String?> slotId,
      Value<bool> skipped,
      Value<String?> extraSets,
      Value<String?> removedSets,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });

final class $$WorkoutExercisesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $WorkoutExercisesTable,
          WorkoutExerciseRow
        > {
  $$WorkoutExercisesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutsTable _workoutIdTable(_$AppDatabase db) =>
      db.workouts.createAlias('workout_exercises__workout_id__workouts__id');

  $$WorkoutsTableProcessedTableManager get workoutId {
    final $_column = $_itemColumn<String>('workout_id')!;

    final manager = $$WorkoutsTableTableManager(
      $_db,
      $_db.workouts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LoggedSetsTable, List<LoggedSetRow>>
  _loggedSetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.loggedSets,
    aliasName: 'workout_exercises__id__logged_sets__workout_exercise_id',
  );

  $$LoggedSetsTableProcessedTableManager get loggedSetsRefs {
    final manager = $$LoggedSetsTableTableManager($_db, $_db.loggedSets).filter(
      (f) => f.workoutExerciseId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_loggedSetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutExercisesTable> {
  $$WorkoutExercisesTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slotId => $composableBuilder(
    column: $table.slotId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get skipped => $composableBuilder(
    column: $table.skipped,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extraSets => $composableBuilder(
    column: $table.extraSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get removedSets => $composableBuilder(
    column: $table.removedSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutsTableFilterComposer get workoutId {
    final $$WorkoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableFilterComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> loggedSetsRefs(
    Expression<bool> Function($$LoggedSetsTableFilterComposer f) f,
  ) {
    final $$LoggedSetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loggedSets,
      getReferencedColumn: (t) => t.workoutExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoggedSetsTableFilterComposer(
            $db: $db,
            $table: $db.loggedSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutExercisesTable> {
  $$WorkoutExercisesTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slotId => $composableBuilder(
    column: $table.slotId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get skipped => $composableBuilder(
    column: $table.skipped,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extraSets => $composableBuilder(
    column: $table.extraSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get removedSets => $composableBuilder(
    column: $table.removedSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutsTableOrderingComposer get workoutId {
    final $$WorkoutsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableOrderingComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutExercisesTable> {
  $$WorkoutExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get slotId =>
      $composableBuilder(column: $table.slotId, builder: (column) => column);

  GeneratedColumn<bool> get skipped =>
      $composableBuilder(column: $table.skipped, builder: (column) => column);

  GeneratedColumn<String> get extraSets =>
      $composableBuilder(column: $table.extraSets, builder: (column) => column);

  GeneratedColumn<String> get removedSets => $composableBuilder(
    column: $table.removedSets,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  $$WorkoutsTableAnnotationComposer get workoutId {
    final $$WorkoutsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableAnnotationComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> loggedSetsRefs<T extends Object>(
    Expression<T> Function($$LoggedSetsTableAnnotationComposer a) f,
  ) {
    final $$LoggedSetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loggedSets,
      getReferencedColumn: (t) => t.workoutExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoggedSetsTableAnnotationComposer(
            $db: $db,
            $table: $db.loggedSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutExercisesTable,
          WorkoutExerciseRow,
          $$WorkoutExercisesTableFilterComposer,
          $$WorkoutExercisesTableOrderingComposer,
          $$WorkoutExercisesTableAnnotationComposer,
          $$WorkoutExercisesTableCreateCompanionBuilder,
          $$WorkoutExercisesTableUpdateCompanionBuilder,
          (WorkoutExerciseRow, $$WorkoutExercisesTableReferences),
          WorkoutExerciseRow,
          PrefetchHooks Function({bool workoutId, bool loggedSetsRefs})
        > {
  $$WorkoutExercisesTableTableManager(
    _$AppDatabase db,
    $WorkoutExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> workoutId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<String?> slotId = const Value.absent(),
                Value<bool> skipped = const Value.absent(),
                Value<String?> extraSets = const Value.absent(),
                Value<String?> removedSets = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutExercisesCompanion(
                id: id,
                workoutId: workoutId,
                position: position,
                exerciseId: exerciseId,
                slotId: slotId,
                skipped: skipped,
                extraSets: extraSets,
                removedSets: removedSets,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String workoutId,
                required int position,
                required String exerciseId,
                Value<String?> slotId = const Value.absent(),
                Value<bool> skipped = const Value.absent(),
                Value<String?> extraSets = const Value.absent(),
                Value<String?> removedSets = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutExercisesCompanion.insert(
                id: id,
                workoutId: workoutId,
                position: position,
                exerciseId: exerciseId,
                slotId: slotId,
                skipped: skipped,
                extraSets: extraSets,
                removedSets: removedSets,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutExercisesTable, WorkoutExerciseRow>(
                    table,
                  ),
                  $$WorkoutExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workoutId = false, loggedSetsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (loggedSetsRefs) db.loggedSets],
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
                    if (workoutId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workoutId,
                        referencedTable: $$WorkoutExercisesTableReferences
                            ._workoutIdTable(db),
                        referencedColumn: $$WorkoutExercisesTableReferences
                            ._workoutIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (loggedSetsRefs)
                    await $_getPrefetchedDataByColumns<
                      WorkoutExerciseRow,
                      $WorkoutExercisesTable,
                      LoggedSetRow,
                      $LoggedSetsTable
                    >(
                      currentTable: table,
                      referencedTable: $$WorkoutExercisesTableReferences
                          ._loggedSetsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$WorkoutExercisesTableReferences(
                            db,
                            table,
                            p0,
                          ).loggedSetsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'workout_exercise_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$WorkoutExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutExercisesTable,
      WorkoutExerciseRow,
      $$WorkoutExercisesTableFilterComposer,
      $$WorkoutExercisesTableOrderingComposer,
      $$WorkoutExercisesTableAnnotationComposer,
      $$WorkoutExercisesTableCreateCompanionBuilder,
      $$WorkoutExercisesTableUpdateCompanionBuilder,
      (WorkoutExerciseRow, $$WorkoutExercisesTableReferences),
      WorkoutExerciseRow,
      PrefetchHooks Function({bool workoutId, bool loggedSetsRefs})
    >;
typedef $$LoggedSetsTableCreateCompanionBuilder = LoggedSetsCompanion Function({
  required String id,
  required String workoutExerciseId,
  required SetType type,
  required int setIndex,
  Value<double?> weight,
  Value<String?> weightText,
  Value<int?> reps,
  Value<int?> seconds,
  Value<double?> rir,
  Value<int?> restSecondsActual,
  required DateTime loggedAt,
  Value<DateTime?> modifiedAt,
  Value<double?> meters,
  Value<String?> cardio,
  Value<int> rowid,
});
typedef $$LoggedSetsTableUpdateCompanionBuilder = LoggedSetsCompanion Function({
  Value<String> id,
  Value<String> workoutExerciseId,
  Value<SetType> type,
  Value<int> setIndex,
  Value<double?> weight,
  Value<String?> weightText,
  Value<int?> reps,
  Value<int?> seconds,
  Value<double?> rir,
  Value<int?> restSecondsActual,
  Value<DateTime> loggedAt,
  Value<DateTime?> modifiedAt,
  Value<double?> meters,
  Value<String?> cardio,
  Value<int> rowid,
});

final class $$LoggedSetsTableReferences
    extends BaseReferences<_$AppDatabase, $LoggedSetsTable, LoggedSetRow> {
  $$LoggedSetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WorkoutExercisesTable _workoutExerciseIdTable(_$AppDatabase db) => db
      .workoutExercises
      .createAlias('logged_sets__workout_exercise_id__workout_exercises__id');

  $$WorkoutExercisesTableProcessedTableManager get workoutExerciseId {
    final $_column = $_itemColumn<String>('workout_exercise_id')!;

    final manager = $$WorkoutExercisesTableTableManager(
      $_db,
      $_db.workoutExercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutExerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LoggedSetsTableFilterComposer
    extends Composer<_$AppDatabase, $LoggedSetsTable> {
  $$LoggedSetsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<SetType, SetType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get setIndex => $composableBuilder(
    column: $table.setIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weightText => $composableBuilder(
    column: $table.weightText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rir => $composableBuilder(
    column: $table.rir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restSecondsActual => $composableBuilder(
    column: $table.restSecondsActual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get meters => $composableBuilder(
    column: $table.meters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardio => $composableBuilder(
    column: $table.cardio,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutExercisesTableFilterComposer get workoutExerciseId {
    final $$WorkoutExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutExerciseId,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableFilterComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoggedSetsTableOrderingComposer
    extends Composer<_$AppDatabase, $LoggedSetsTable> {
  $$LoggedSetsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setIndex => $composableBuilder(
    column: $table.setIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weightText => $composableBuilder(
    column: $table.weightText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rir => $composableBuilder(
    column: $table.rir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSecondsActual => $composableBuilder(
    column: $table.restSecondsActual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get meters => $composableBuilder(
    column: $table.meters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardio => $composableBuilder(
    column: $table.cardio,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutExercisesTableOrderingComposer get workoutExerciseId {
    final $$WorkoutExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutExerciseId,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoggedSetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoggedSetsTable> {
  $$LoggedSetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SetType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get setIndex =>
      $composableBuilder(column: $table.setIndex, builder: (column) => column);

  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<String> get weightText => $composableBuilder(
    column: $table.weightText,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<double> get rir =>
      $composableBuilder(column: $table.rir, builder: (column) => column);

  GeneratedColumn<int> get restSecondsActual => $composableBuilder(
    column: $table.restSecondsActual,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get meters =>
      $composableBuilder(column: $table.meters, builder: (column) => column);

  GeneratedColumn<String> get cardio =>
      $composableBuilder(column: $table.cardio, builder: (column) => column);

  $$WorkoutExercisesTableAnnotationComposer get workoutExerciseId {
    final $$WorkoutExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutExerciseId,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoggedSetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoggedSetsTable,
          LoggedSetRow,
          $$LoggedSetsTableFilterComposer,
          $$LoggedSetsTableOrderingComposer,
          $$LoggedSetsTableAnnotationComposer,
          $$LoggedSetsTableCreateCompanionBuilder,
          $$LoggedSetsTableUpdateCompanionBuilder,
          (LoggedSetRow, $$LoggedSetsTableReferences),
          LoggedSetRow,
          PrefetchHooks Function({bool workoutExerciseId})
        > {
  $$LoggedSetsTableTableManager(_$AppDatabase db, $LoggedSetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoggedSetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoggedSetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoggedSetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> workoutExerciseId = const Value.absent(),
                Value<SetType> type = const Value.absent(),
                Value<int> setIndex = const Value.absent(),
                Value<double?> weight = const Value.absent(),
                Value<String?> weightText = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<int?> seconds = const Value.absent(),
                Value<double?> rir = const Value.absent(),
                Value<int?> restSecondsActual = const Value.absent(),
                Value<DateTime> loggedAt = const Value.absent(),
                Value<DateTime?> modifiedAt = const Value.absent(),
                Value<double?> meters = const Value.absent(),
                Value<String?> cardio = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LoggedSetsCompanion(
                id: id,
                workoutExerciseId: workoutExerciseId,
                type: type,
                setIndex: setIndex,
                weight: weight,
                weightText: weightText,
                reps: reps,
                seconds: seconds,
                rir: rir,
                restSecondsActual: restSecondsActual,
                loggedAt: loggedAt,
                modifiedAt: modifiedAt,
                meters: meters,
                cardio: cardio,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String workoutExerciseId,
                required SetType type,
                required int setIndex,
                Value<double?> weight = const Value.absent(),
                Value<String?> weightText = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<int?> seconds = const Value.absent(),
                Value<double?> rir = const Value.absent(),
                Value<int?> restSecondsActual = const Value.absent(),
                required DateTime loggedAt,
                Value<DateTime?> modifiedAt = const Value.absent(),
                Value<double?> meters = const Value.absent(),
                Value<String?> cardio = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LoggedSetsCompanion.insert(
                id: id,
                workoutExerciseId: workoutExerciseId,
                type: type,
                setIndex: setIndex,
                weight: weight,
                weightText: weightText,
                reps: reps,
                seconds: seconds,
                rir: rir,
                restSecondsActual: restSecondsActual,
                loggedAt: loggedAt,
                modifiedAt: modifiedAt,
                meters: meters,
                cardio: cardio,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LoggedSetsTable, LoggedSetRow>(table),
                  $$LoggedSetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workoutExerciseId = false}) {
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
                    if (workoutExerciseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workoutExerciseId,
                        referencedTable: $$LoggedSetsTableReferences
                            ._workoutExerciseIdTable(db),
                        referencedColumn: $$LoggedSetsTableReferences
                            ._workoutExerciseIdTable(db)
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

typedef $$LoggedSetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoggedSetsTable,
      LoggedSetRow,
      $$LoggedSetsTableFilterComposer,
      $$LoggedSetsTableOrderingComposer,
      $$LoggedSetsTableAnnotationComposer,
      $$LoggedSetsTableCreateCompanionBuilder,
      $$LoggedSetsTableUpdateCompanionBuilder,
      (LoggedSetRow, $$LoggedSetsTableReferences),
      LoggedSetRow,
      PrefetchHooks Function({bool workoutExerciseId})
    >;
typedef $$ExerciseNotesTableCreateCompanionBuilder =
    ExerciseNotesCompanion Function({
      required String id,
      required String exerciseId,
      required String body,
      required DateTime createdAt,
      Value<DateTime?> editedAt,
      Value<String?> programId,
      Value<int?> cycle,
      Value<int?> weekNumber,
      Value<String?> dayId,
      Value<int?> sortOrder,
      Value<int> rowid,
    });
typedef $$ExerciseNotesTableUpdateCompanionBuilder =
    ExerciseNotesCompanion Function({
      Value<String> id,
      Value<String> exerciseId,
      Value<String> body,
      Value<DateTime> createdAt,
      Value<DateTime?> editedAt,
      Value<String?> programId,
      Value<int?> cycle,
      Value<int?> weekNumber,
      Value<String?> dayId,
      Value<int?> sortOrder,
      Value<int> rowid,
    });

class $$ExerciseNotesTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseNotesTable> {
  $$ExerciseNotesTableFilterComposer({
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

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get editedAt => $composableBuilder(
    column: $table.editedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get programId => $composableBuilder(
    column: $table.programId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cycle => $composableBuilder(
    column: $table.cycle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekNumber => $composableBuilder(
    column: $table.weekNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dayId => $composableBuilder(
    column: $table.dayId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExerciseNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseNotesTable> {
  $$ExerciseNotesTableOrderingComposer({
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

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get editedAt => $composableBuilder(
    column: $table.editedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get programId => $composableBuilder(
    column: $table.programId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cycle => $composableBuilder(
    column: $table.cycle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekNumber => $composableBuilder(
    column: $table.weekNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dayId => $composableBuilder(
    column: $table.dayId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExerciseNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseNotesTable> {
  $$ExerciseNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get editedAt =>
      $composableBuilder(column: $table.editedAt, builder: (column) => column);

  GeneratedColumn<String> get programId =>
      $composableBuilder(column: $table.programId, builder: (column) => column);

  GeneratedColumn<int> get cycle =>
      $composableBuilder(column: $table.cycle, builder: (column) => column);

  GeneratedColumn<int> get weekNumber => $composableBuilder(
    column: $table.weekNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dayId =>
      $composableBuilder(column: $table.dayId, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$ExerciseNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExerciseNotesTable,
          ExerciseNoteRow,
          $$ExerciseNotesTableFilterComposer,
          $$ExerciseNotesTableOrderingComposer,
          $$ExerciseNotesTableAnnotationComposer,
          $$ExerciseNotesTableCreateCompanionBuilder,
          $$ExerciseNotesTableUpdateCompanionBuilder,
          (
            ExerciseNoteRow,
            BaseReferences<_$AppDatabase, $ExerciseNotesTable, ExerciseNoteRow>,
          ),
          ExerciseNoteRow,
          PrefetchHooks Function()
        > {
  $$ExerciseNotesTableTableManager(_$AppDatabase db, $ExerciseNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExerciseNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExerciseNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> editedAt = const Value.absent(),
                Value<String?> programId = const Value.absent(),
                Value<int?> cycle = const Value.absent(),
                Value<int?> weekNumber = const Value.absent(),
                Value<String?> dayId = const Value.absent(),
                Value<int?> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseNotesCompanion(
                id: id,
                exerciseId: exerciseId,
                body: body,
                createdAt: createdAt,
                editedAt: editedAt,
                programId: programId,
                cycle: cycle,
                weekNumber: weekNumber,
                dayId: dayId,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String exerciseId,
                required String body,
                required DateTime createdAt,
                Value<DateTime?> editedAt = const Value.absent(),
                Value<String?> programId = const Value.absent(),
                Value<int?> cycle = const Value.absent(),
                Value<int?> weekNumber = const Value.absent(),
                Value<String?> dayId = const Value.absent(),
                Value<int?> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseNotesCompanion.insert(
                id: id,
                exerciseId: exerciseId,
                body: body,
                createdAt: createdAt,
                editedAt: editedAt,
                programId: programId,
                cycle: cycle,
                weekNumber: weekNumber,
                dayId: dayId,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExerciseNotesTable, ExerciseNoteRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExerciseNotesTable,
                    ExerciseNoteRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExerciseNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExerciseNotesTable,
      ExerciseNoteRow,
      $$ExerciseNotesTableFilterComposer,
      $$ExerciseNotesTableOrderingComposer,
      $$ExerciseNotesTableAnnotationComposer,
      $$ExerciseNotesTableCreateCompanionBuilder,
      $$ExerciseNotesTableUpdateCompanionBuilder,
      (
        ExerciseNoteRow,
        BaseReferences<_$AppDatabase, $ExerciseNotesTable, ExerciseNoteRow>,
      ),
      ExerciseNoteRow,
      PrefetchHooks Function()
    >;
typedef $$ProgressResetsTableCreateCompanionBuilder =
    ProgressResetsCompanion Function({
      required String exerciseId,
      required DateTime resetAt,
      Value<int> rowid,
    });
typedef $$ProgressResetsTableUpdateCompanionBuilder =
    ProgressResetsCompanion Function({
      Value<String> exerciseId,
      Value<DateTime> resetAt,
      Value<int> rowid,
    });

class $$ProgressResetsTableFilterComposer
    extends Composer<_$AppDatabase, $ProgressResetsTable> {
  $$ProgressResetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get resetAt => $composableBuilder(
    column: $table.resetAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProgressResetsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProgressResetsTable> {
  $$ProgressResetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get resetAt => $composableBuilder(
    column: $table.resetAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProgressResetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProgressResetsTable> {
  $$ProgressResetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get resetAt =>
      $composableBuilder(column: $table.resetAt, builder: (column) => column);
}

class $$ProgressResetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProgressResetsTable,
          ProgressResetRow,
          $$ProgressResetsTableFilterComposer,
          $$ProgressResetsTableOrderingComposer,
          $$ProgressResetsTableAnnotationComposer,
          $$ProgressResetsTableCreateCompanionBuilder,
          $$ProgressResetsTableUpdateCompanionBuilder,
          (
            ProgressResetRow,
            BaseReferences<
              _$AppDatabase,
              $ProgressResetsTable,
              ProgressResetRow
            >,
          ),
          ProgressResetRow,
          PrefetchHooks Function()
        > {
  $$ProgressResetsTableTableManager(
    _$AppDatabase db,
    $ProgressResetsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProgressResetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProgressResetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProgressResetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> exerciseId = const Value.absent(),
                Value<DateTime> resetAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProgressResetsCompanion(
                exerciseId: exerciseId,
                resetAt: resetAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String exerciseId,
                required DateTime resetAt,
                Value<int> rowid = const Value.absent(),
              }) => ProgressResetsCompanion.insert(
                exerciseId: exerciseId,
                resetAt: resetAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProgressResetsTable, ProgressResetRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ProgressResetsTable,
                    ProgressResetRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProgressResetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProgressResetsTable,
      ProgressResetRow,
      $$ProgressResetsTableFilterComposer,
      $$ProgressResetsTableOrderingComposer,
      $$ProgressResetsTableAnnotationComposer,
      $$ProgressResetsTableCreateCompanionBuilder,
      $$ProgressResetsTableUpdateCompanionBuilder,
      (
        ProgressResetRow,
        BaseReferences<_$AppDatabase, $ProgressResetsTable, ProgressResetRow>,
      ),
      ProgressResetRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
          ),
          AppSettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTable,
                    AppSettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;
typedef $$GymsTableCreateCompanionBuilder = GymsCompanion Function({
  required String id,
  required String name,
  required List<String> equipment,
  required int position,
  Value<String?> note,
  Value<String?> weights,
  Value<int> rowid,
});
typedef $$GymsTableUpdateCompanionBuilder = GymsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<List<String>> equipment,
  Value<int> position,
  Value<String?> note,
  Value<String?> weights,
  Value<int> rowid,
});

class $$GymsTableFilterComposer extends Composer<_$AppDatabase, $GymsTable> {
  $$GymsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weights => $composableBuilder(
    column: $table.weights,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GymsTableOrderingComposer extends Composer<_$AppDatabase, $GymsTable> {
  $$GymsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weights => $composableBuilder(
    column: $table.weights,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GymsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GymsTable> {
  $$GymsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get weights =>
      $composableBuilder(column: $table.weights, builder: (column) => column);
}

class $$GymsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GymsTable,
          GymRow,
          $$GymsTableFilterComposer,
          $$GymsTableOrderingComposer,
          $$GymsTableAnnotationComposer,
          $$GymsTableCreateCompanionBuilder,
          $$GymsTableUpdateCompanionBuilder,
          (GymRow, BaseReferences<_$AppDatabase, $GymsTable, GymRow>),
          GymRow,
          PrefetchHooks Function()
        > {
  $$GymsTableTableManager(_$AppDatabase db, $GymsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GymsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GymsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GymsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<List<String>> equipment = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> weights = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GymsCompanion(
                id: id,
                name: name,
                equipment: equipment,
                position: position,
                note: note,
                weights: weights,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required List<String> equipment,
                required int position,
                Value<String?> note = const Value.absent(),
                Value<String?> weights = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GymsCompanion.insert(
                id: id,
                name: name,
                equipment: equipment,
                position: position,
                note: note,
                weights: weights,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GymsTable, GymRow>(table),
                  BaseReferences<_$AppDatabase, $GymsTable, GymRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GymsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GymsTable,
      GymRow,
      $$GymsTableFilterComposer,
      $$GymsTableOrderingComposer,
      $$GymsTableAnnotationComposer,
      $$GymsTableCreateCompanionBuilder,
      $$GymsTableUpdateCompanionBuilder,
      (GymRow, BaseReferences<_$AppDatabase, $GymsTable, GymRow>),
      GymRow,
      PrefetchHooks Function()
    >;
typedef $$WeekPlanDaysTableCreateCompanionBuilder =
    WeekPlanDaysCompanion Function({
      Value<int> weekday,
      required String routineId,
    });
typedef $$WeekPlanDaysTableUpdateCompanionBuilder =
    WeekPlanDaysCompanion Function({
      Value<int> weekday,
      Value<String> routineId,
    });

class $$WeekPlanDaysTableFilterComposer
    extends Composer<_$AppDatabase, $WeekPlanDaysTable> {
  $$WeekPlanDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeekPlanDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $WeekPlanDaysTable> {
  $$WeekPlanDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeekPlanDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeekPlanDaysTable> {
  $$WeekPlanDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);

  GeneratedColumn<String> get routineId =>
      $composableBuilder(column: $table.routineId, builder: (column) => column);
}

class $$WeekPlanDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeekPlanDaysTable,
          WeekPlanDayRow,
          $$WeekPlanDaysTableFilterComposer,
          $$WeekPlanDaysTableOrderingComposer,
          $$WeekPlanDaysTableAnnotationComposer,
          $$WeekPlanDaysTableCreateCompanionBuilder,
          $$WeekPlanDaysTableUpdateCompanionBuilder,
          (
            WeekPlanDayRow,
            BaseReferences<_$AppDatabase, $WeekPlanDaysTable, WeekPlanDayRow>,
          ),
          WeekPlanDayRow,
          PrefetchHooks Function()
        > {
  $$WeekPlanDaysTableTableManager(_$AppDatabase db, $WeekPlanDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeekPlanDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeekPlanDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeekPlanDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> weekday = const Value.absent(),
            Value<String> routineId = const Value.absent(),
          }) => WeekPlanDaysCompanion(weekday: weekday, routineId: routineId),
          createCompanionCallback:
              ({
                Value<int> weekday = const Value.absent(),
                required String routineId,
              }) => WeekPlanDaysCompanion.insert(
                weekday: weekday,
                routineId: routineId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeekPlanDaysTable, WeekPlanDayRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WeekPlanDaysTable,
                    WeekPlanDayRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeekPlanDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeekPlanDaysTable,
      WeekPlanDayRow,
      $$WeekPlanDaysTableFilterComposer,
      $$WeekPlanDaysTableOrderingComposer,
      $$WeekPlanDaysTableAnnotationComposer,
      $$WeekPlanDaysTableCreateCompanionBuilder,
      $$WeekPlanDaysTableUpdateCompanionBuilder,
      (
        WeekPlanDayRow,
        BaseReferences<_$AppDatabase, $WeekPlanDaysTable, WeekPlanDayRow>,
      ),
      WeekPlanDayRow,
      PrefetchHooks Function()
    >;
typedef $$DayMovesTableCreateCompanionBuilder = DayMovesCompanion Function({
  required String id,
  required String fromDay,
  required String toDay,
  required DateTime movedAt,
  Value<int> rowid,
});
typedef $$DayMovesTableUpdateCompanionBuilder = DayMovesCompanion Function({
  Value<String> id,
  Value<String> fromDay,
  Value<String> toDay,
  Value<DateTime> movedAt,
  Value<int> rowid,
});

class $$DayMovesTableFilterComposer
    extends Composer<_$AppDatabase, $DayMovesTable> {
  $$DayMovesTableFilterComposer({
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

  ColumnFilters<String> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toDay => $composableBuilder(
    column: $table.toDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get movedAt => $composableBuilder(
    column: $table.movedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DayMovesTableOrderingComposer
    extends Composer<_$AppDatabase, $DayMovesTable> {
  $$DayMovesTableOrderingComposer({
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

  ColumnOrderings<String> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toDay => $composableBuilder(
    column: $table.toDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get movedAt => $composableBuilder(
    column: $table.movedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DayMovesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayMovesTable> {
  $$DayMovesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fromDay =>
      $composableBuilder(column: $table.fromDay, builder: (column) => column);

  GeneratedColumn<String> get toDay =>
      $composableBuilder(column: $table.toDay, builder: (column) => column);

  GeneratedColumn<DateTime> get movedAt =>
      $composableBuilder(column: $table.movedAt, builder: (column) => column);
}

class $$DayMovesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayMovesTable,
          DayMoveRow,
          $$DayMovesTableFilterComposer,
          $$DayMovesTableOrderingComposer,
          $$DayMovesTableAnnotationComposer,
          $$DayMovesTableCreateCompanionBuilder,
          $$DayMovesTableUpdateCompanionBuilder,
          (
            DayMoveRow,
            BaseReferences<_$AppDatabase, $DayMovesTable, DayMoveRow>,
          ),
          DayMoveRow,
          PrefetchHooks Function()
        > {
  $$DayMovesTableTableManager(_$AppDatabase db, $DayMovesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayMovesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayMovesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayMovesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fromDay = const Value.absent(),
                Value<String> toDay = const Value.absent(),
                Value<DateTime> movedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayMovesCompanion(
                id: id,
                fromDay: fromDay,
                toDay: toDay,
                movedAt: movedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fromDay,
                required String toDay,
                required DateTime movedAt,
                Value<int> rowid = const Value.absent(),
              }) => DayMovesCompanion.insert(
                id: id,
                fromDay: fromDay,
                toDay: toDay,
                movedAt: movedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayMovesTable, DayMoveRow>(table),
                  BaseReferences<_$AppDatabase, $DayMovesTable, DayMoveRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DayMovesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayMovesTable,
      DayMoveRow,
      $$DayMovesTableFilterComposer,
      $$DayMovesTableOrderingComposer,
      $$DayMovesTableAnnotationComposer,
      $$DayMovesTableCreateCompanionBuilder,
      $$DayMovesTableUpdateCompanionBuilder,
      (DayMoveRow, BaseReferences<_$AppDatabase, $DayMovesTable, DayMoveRow>),
      DayMoveRow,
      PrefetchHooks Function()
    >;
typedef $$PlannedSessionsTableCreateCompanionBuilder =
    PlannedSessionsCompanion Function({
      required String id,
      required String day,
      required String kind,
      Value<int> sortOrder,
      required String document,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PlannedSessionsTableUpdateCompanionBuilder =
    PlannedSessionsCompanion Function({
      Value<String> id,
      Value<String> day,
      Value<String> kind,
      Value<int> sortOrder,
      Value<String> document,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$PlannedSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $PlannedSessionsTable> {
  $$PlannedSessionsTableFilterComposer({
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

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get document => $composableBuilder(
    column: $table.document,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlannedSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlannedSessionsTable> {
  $$PlannedSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get document => $composableBuilder(
    column: $table.document,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlannedSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlannedSessionsTable> {
  $$PlannedSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get document =>
      $composableBuilder(column: $table.document, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PlannedSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlannedSessionsTable,
          PlannedSessionRow,
          $$PlannedSessionsTableFilterComposer,
          $$PlannedSessionsTableOrderingComposer,
          $$PlannedSessionsTableAnnotationComposer,
          $$PlannedSessionsTableCreateCompanionBuilder,
          $$PlannedSessionsTableUpdateCompanionBuilder,
          (
            PlannedSessionRow,
            BaseReferences<
              _$AppDatabase,
              $PlannedSessionsTable,
              PlannedSessionRow
            >,
          ),
          PlannedSessionRow,
          PrefetchHooks Function()
        > {
  $$PlannedSessionsTableTableManager(
    _$AppDatabase db,
    $PlannedSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlannedSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlannedSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlannedSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> document = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlannedSessionsCompanion(
                id: id,
                day: day,
                kind: kind,
                sortOrder: sortOrder,
                document: document,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String day,
                required String kind,
                Value<int> sortOrder = const Value.absent(),
                required String document,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PlannedSessionsCompanion.insert(
                id: id,
                day: day,
                kind: kind,
                sortOrder: sortOrder,
                document: document,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlannedSessionsTable, PlannedSessionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PlannedSessionsTable,
                    PlannedSessionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlannedSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlannedSessionsTable,
      PlannedSessionRow,
      $$PlannedSessionsTableFilterComposer,
      $$PlannedSessionsTableOrderingComposer,
      $$PlannedSessionsTableAnnotationComposer,
      $$PlannedSessionsTableCreateCompanionBuilder,
      $$PlannedSessionsTableUpdateCompanionBuilder,
      (
        PlannedSessionRow,
        BaseReferences<_$AppDatabase, $PlannedSessionsTable, PlannedSessionRow>,
      ),
      PlannedSessionRow,
      PrefetchHooks Function()
    >;
typedef $$DayNotesTableCreateCompanionBuilder = DayNotesCompanion Function({
  required String id,
  required String day,
  Value<String?> plannedSessionId,
  required String body,
  required String authorId,
  Value<String?> authorName,
  required DateTime writtenAt,
  Value<DateTime?> readAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$DayNotesTableUpdateCompanionBuilder = DayNotesCompanion Function({
  Value<String> id,
  Value<String> day,
  Value<String?> plannedSessionId,
  Value<String> body,
  Value<String> authorId,
  Value<String?> authorName,
  Value<DateTime> writtenAt,
  Value<DateTime?> readAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$DayNotesTableFilterComposer
    extends Composer<_$AppDatabase, $DayNotesTable> {
  $$DayNotesTableFilterComposer({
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

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plannedSessionId => $composableBuilder(
    column: $table.plannedSessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DayNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $DayNotesTable> {
  $$DayNotesTableOrderingComposer({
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

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plannedSessionId => $composableBuilder(
    column: $table.plannedSessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get writtenAt => $composableBuilder(
    column: $table.writtenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DayNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayNotesTable> {
  $$DayNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get plannedSessionId => $composableBuilder(
    column: $table.plannedSessionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => column);

  GeneratedColumn<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get writtenAt =>
      $composableBuilder(column: $table.writtenAt, builder: (column) => column);

  GeneratedColumn<DateTime> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DayNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayNotesTable,
          DayNoteRow,
          $$DayNotesTableFilterComposer,
          $$DayNotesTableOrderingComposer,
          $$DayNotesTableAnnotationComposer,
          $$DayNotesTableCreateCompanionBuilder,
          $$DayNotesTableUpdateCompanionBuilder,
          (
            DayNoteRow,
            BaseReferences<_$AppDatabase, $DayNotesTable, DayNoteRow>,
          ),
          DayNoteRow,
          PrefetchHooks Function()
        > {
  $$DayNotesTableTableManager(_$AppDatabase db, $DayNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String?> plannedSessionId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> authorId = const Value.absent(),
                Value<String?> authorName = const Value.absent(),
                Value<DateTime> writtenAt = const Value.absent(),
                Value<DateTime?> readAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayNotesCompanion(
                id: id,
                day: day,
                plannedSessionId: plannedSessionId,
                body: body,
                authorId: authorId,
                authorName: authorName,
                writtenAt: writtenAt,
                readAt: readAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String day,
                Value<String?> plannedSessionId = const Value.absent(),
                required String body,
                required String authorId,
                Value<String?> authorName = const Value.absent(),
                required DateTime writtenAt,
                Value<DateTime?> readAt = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DayNotesCompanion.insert(
                id: id,
                day: day,
                plannedSessionId: plannedSessionId,
                body: body,
                authorId: authorId,
                authorName: authorName,
                writtenAt: writtenAt,
                readAt: readAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayNotesTable, DayNoteRow>(table),
                  BaseReferences<_$AppDatabase, $DayNotesTable, DayNoteRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DayNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayNotesTable,
      DayNoteRow,
      $$DayNotesTableFilterComposer,
      $$DayNotesTableOrderingComposer,
      $$DayNotesTableAnnotationComposer,
      $$DayNotesTableCreateCompanionBuilder,
      $$DayNotesTableUpdateCompanionBuilder,
      (DayNoteRow, BaseReferences<_$AppDatabase, $DayNotesTable, DayNoteRow>),
      DayNoteRow,
      PrefetchHooks Function()
    >;
typedef $$BodyWeightsTableCreateCompanionBuilder =
    BodyWeightsCompanion Function({
      required String id,
      required String day,
      required double kilograms,
      Value<int> rowid,
    });
typedef $$BodyWeightsTableUpdateCompanionBuilder =
    BodyWeightsCompanion Function({
      Value<String> id,
      Value<String> day,
      Value<double> kilograms,
      Value<int> rowid,
    });

class $$BodyWeightsTableFilterComposer
    extends Composer<_$AppDatabase, $BodyWeightsTable> {
  $$BodyWeightsTableFilterComposer({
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

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get kilograms => $composableBuilder(
    column: $table.kilograms,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BodyWeightsTableOrderingComposer
    extends Composer<_$AppDatabase, $BodyWeightsTable> {
  $$BodyWeightsTableOrderingComposer({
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

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get kilograms => $composableBuilder(
    column: $table.kilograms,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BodyWeightsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BodyWeightsTable> {
  $$BodyWeightsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<double> get kilograms =>
      $composableBuilder(column: $table.kilograms, builder: (column) => column);
}

class $$BodyWeightsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BodyWeightsTable,
          BodyWeightRow,
          $$BodyWeightsTableFilterComposer,
          $$BodyWeightsTableOrderingComposer,
          $$BodyWeightsTableAnnotationComposer,
          $$BodyWeightsTableCreateCompanionBuilder,
          $$BodyWeightsTableUpdateCompanionBuilder,
          (
            BodyWeightRow,
            BaseReferences<_$AppDatabase, $BodyWeightsTable, BodyWeightRow>,
          ),
          BodyWeightRow,
          PrefetchHooks Function()
        > {
  $$BodyWeightsTableTableManager(_$AppDatabase db, $BodyWeightsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BodyWeightsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BodyWeightsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BodyWeightsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<double> kilograms = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BodyWeightsCompanion(
                id: id,
                day: day,
                kilograms: kilograms,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String day,
                required double kilograms,
                Value<int> rowid = const Value.absent(),
              }) => BodyWeightsCompanion.insert(
                id: id,
                day: day,
                kilograms: kilograms,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BodyWeightsTable, BodyWeightRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BodyWeightsTable,
                    BodyWeightRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BodyWeightsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BodyWeightsTable,
      BodyWeightRow,
      $$BodyWeightsTableFilterComposer,
      $$BodyWeightsTableOrderingComposer,
      $$BodyWeightsTableAnnotationComposer,
      $$BodyWeightsTableCreateCompanionBuilder,
      $$BodyWeightsTableUpdateCompanionBuilder,
      (
        BodyWeightRow,
        BaseReferences<_$AppDatabase, $BodyWeightsTable, BodyWeightRow>,
      ),
      BodyWeightRow,
      PrefetchHooks Function()
    >;
typedef $$BodyMeasurementsTableCreateCompanionBuilder =
    BodyMeasurementsCompanion Function({
      required String id,
      required String day,
      required String kind,
      required double value,
      Value<int> rowid,
    });
typedef $$BodyMeasurementsTableUpdateCompanionBuilder =
    BodyMeasurementsCompanion Function({
      Value<String> id,
      Value<String> day,
      Value<String> kind,
      Value<double> value,
      Value<int> rowid,
    });

class $$BodyMeasurementsTableFilterComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableFilterComposer({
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

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BodyMeasurementsTableOrderingComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableOrderingComposer({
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

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BodyMeasurementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$BodyMeasurementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BodyMeasurementsTable,
          BodyMeasurementRow,
          $$BodyMeasurementsTableFilterComposer,
          $$BodyMeasurementsTableOrderingComposer,
          $$BodyMeasurementsTableAnnotationComposer,
          $$BodyMeasurementsTableCreateCompanionBuilder,
          $$BodyMeasurementsTableUpdateCompanionBuilder,
          (
            BodyMeasurementRow,
            BaseReferences<
              _$AppDatabase,
              $BodyMeasurementsTable,
              BodyMeasurementRow
            >,
          ),
          BodyMeasurementRow,
          PrefetchHooks Function()
        > {
  $$BodyMeasurementsTableTableManager(
    _$AppDatabase db,
    $BodyMeasurementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BodyMeasurementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BodyMeasurementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BodyMeasurementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BodyMeasurementsCompanion(
                id: id,
                day: day,
                kind: kind,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String day,
                required String kind,
                required double value,
                Value<int> rowid = const Value.absent(),
              }) => BodyMeasurementsCompanion.insert(
                id: id,
                day: day,
                kind: kind,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BodyMeasurementsTable, BodyMeasurementRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $BodyMeasurementsTable,
                    BodyMeasurementRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BodyMeasurementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BodyMeasurementsTable,
      BodyMeasurementRow,
      $$BodyMeasurementsTableFilterComposer,
      $$BodyMeasurementsTableOrderingComposer,
      $$BodyMeasurementsTableAnnotationComposer,
      $$BodyMeasurementsTableCreateCompanionBuilder,
      $$BodyMeasurementsTableUpdateCompanionBuilder,
      (
        BodyMeasurementRow,
        BaseReferences<
          _$AppDatabase,
          $BodyMeasurementsTable,
          BodyMeasurementRow
        >,
      ),
      BodyMeasurementRow,
      PrefetchHooks Function()
    >;
typedef $$ProgressPhotosTableCreateCompanionBuilder =
    ProgressPhotosCompanion Function({
      required String id,
      required String day,
      required String fileName,
      Value<String?> pose,
      required DateTime addedAt,
      Value<int> rowid,
    });
typedef $$ProgressPhotosTableUpdateCompanionBuilder =
    ProgressPhotosCompanion Function({
      Value<String> id,
      Value<String> day,
      Value<String> fileName,
      Value<String?> pose,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });

class $$ProgressPhotosTableFilterComposer
    extends Composer<_$AppDatabase, $ProgressPhotosTable> {
  $$ProgressPhotosTableFilterComposer({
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

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pose => $composableBuilder(
    column: $table.pose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProgressPhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $ProgressPhotosTable> {
  $$ProgressPhotosTableOrderingComposer({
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

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pose => $composableBuilder(
    column: $table.pose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProgressPhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProgressPhotosTable> {
  $$ProgressPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get pose =>
      $composableBuilder(column: $table.pose, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $$ProgressPhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProgressPhotosTable,
          ProgressPhotoRow,
          $$ProgressPhotosTableFilterComposer,
          $$ProgressPhotosTableOrderingComposer,
          $$ProgressPhotosTableAnnotationComposer,
          $$ProgressPhotosTableCreateCompanionBuilder,
          $$ProgressPhotosTableUpdateCompanionBuilder,
          (
            ProgressPhotoRow,
            BaseReferences<
              _$AppDatabase,
              $ProgressPhotosTable,
              ProgressPhotoRow
            >,
          ),
          ProgressPhotoRow,
          PrefetchHooks Function()
        > {
  $$ProgressPhotosTableTableManager(
    _$AppDatabase db,
    $ProgressPhotosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProgressPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProgressPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProgressPhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String?> pose = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProgressPhotosCompanion(
                id: id,
                day: day,
                fileName: fileName,
                pose: pose,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String day,
                required String fileName,
                Value<String?> pose = const Value.absent(),
                required DateTime addedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProgressPhotosCompanion.insert(
                id: id,
                day: day,
                fileName: fileName,
                pose: pose,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProgressPhotosTable, ProgressPhotoRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ProgressPhotosTable,
                    ProgressPhotoRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProgressPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProgressPhotosTable,
      ProgressPhotoRow,
      $$ProgressPhotosTableFilterComposer,
      $$ProgressPhotosTableOrderingComposer,
      $$ProgressPhotosTableAnnotationComposer,
      $$ProgressPhotosTableCreateCompanionBuilder,
      $$ProgressPhotosTableUpdateCompanionBuilder,
      (
        ProgressPhotoRow,
        BaseReferences<_$AppDatabase, $ProgressPhotosTable, ProgressPhotoRow>,
      ),
      ProgressPhotoRow,
      PrefetchHooks Function()
    >;
typedef $$ExercisePhotosTableCreateCompanionBuilder =
    ExercisePhotosCompanion Function({
      required String exerciseId,
      required String fileName,
      required DateTime addedAt,
      Value<int> rowid,
    });
typedef $$ExercisePhotosTableUpdateCompanionBuilder =
    ExercisePhotosCompanion Function({
      Value<String> exerciseId,
      Value<String> fileName,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });

class $$ExercisePhotosTableFilterComposer
    extends Composer<_$AppDatabase, $ExercisePhotosTable> {
  $$ExercisePhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExercisePhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $ExercisePhotosTable> {
  $$ExercisePhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExercisePhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExercisePhotosTable> {
  $$ExercisePhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $$ExercisePhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExercisePhotosTable,
          ExercisePhotoRow,
          $$ExercisePhotosTableFilterComposer,
          $$ExercisePhotosTableOrderingComposer,
          $$ExercisePhotosTableAnnotationComposer,
          $$ExercisePhotosTableCreateCompanionBuilder,
          $$ExercisePhotosTableUpdateCompanionBuilder,
          (
            ExercisePhotoRow,
            BaseReferences<
              _$AppDatabase,
              $ExercisePhotosTable,
              ExercisePhotoRow
            >,
          ),
          ExercisePhotoRow,
          PrefetchHooks Function()
        > {
  $$ExercisePhotosTableTableManager(
    _$AppDatabase db,
    $ExercisePhotosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExercisePhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExercisePhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExercisePhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> exerciseId = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExercisePhotosCompanion(
                exerciseId: exerciseId,
                fileName: fileName,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String exerciseId,
                required String fileName,
                required DateTime addedAt,
                Value<int> rowid = const Value.absent(),
              }) => ExercisePhotosCompanion.insert(
                exerciseId: exerciseId,
                fileName: fileName,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExercisePhotosTable, ExercisePhotoRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExercisePhotosTable,
                    ExercisePhotoRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExercisePhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExercisePhotosTable,
      ExercisePhotoRow,
      $$ExercisePhotosTableFilterComposer,
      $$ExercisePhotosTableOrderingComposer,
      $$ExercisePhotosTableAnnotationComposer,
      $$ExercisePhotosTableCreateCompanionBuilder,
      $$ExercisePhotosTableUpdateCompanionBuilder,
      (
        ExercisePhotoRow,
        BaseReferences<_$AppDatabase, $ExercisePhotosTable, ExercisePhotoRow>,
      ),
      ExercisePhotoRow,
      PrefetchHooks Function()
    >;
typedef $$HealthRecordsTableCreateCompanionBuilder =
    HealthRecordsCompanion Function({
      required String kind,
      required String ref,
      required DateTime at,
      Value<int> rowid,
    });
typedef $$HealthRecordsTableUpdateCompanionBuilder =
    HealthRecordsCompanion Function({
      Value<String> kind,
      Value<String> ref,
      Value<DateTime> at,
      Value<int> rowid,
    });

class $$HealthRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $HealthRecordsTable> {
  $$HealthRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HealthRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthRecordsTable> {
  $$HealthRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HealthRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthRecordsTable> {
  $$HealthRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get ref =>
      $composableBuilder(column: $table.ref, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$HealthRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HealthRecordsTable,
          HealthRecordRow,
          $$HealthRecordsTableFilterComposer,
          $$HealthRecordsTableOrderingComposer,
          $$HealthRecordsTableAnnotationComposer,
          $$HealthRecordsTableCreateCompanionBuilder,
          $$HealthRecordsTableUpdateCompanionBuilder,
          (
            HealthRecordRow,
            BaseReferences<_$AppDatabase, $HealthRecordsTable, HealthRecordRow>,
          ),
          HealthRecordRow,
          PrefetchHooks Function()
        > {
  $$HealthRecordsTableTableManager(_$AppDatabase db, $HealthRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<String> ref = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthRecordsCompanion(
                kind: kind,
                ref: ref,
                at: at,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required String ref,
                required DateTime at,
                Value<int> rowid = const Value.absent(),
              }) => HealthRecordsCompanion.insert(
                kind: kind,
                ref: ref,
                at: at,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HealthRecordsTable, HealthRecordRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HealthRecordsTable,
                    HealthRecordRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HealthRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HealthRecordsTable,
      HealthRecordRow,
      $$HealthRecordsTableFilterComposer,
      $$HealthRecordsTableOrderingComposer,
      $$HealthRecordsTableAnnotationComposer,
      $$HealthRecordsTableCreateCompanionBuilder,
      $$HealthRecordsTableUpdateCompanionBuilder,
      (
        HealthRecordRow,
        BaseReferences<_$AppDatabase, $HealthRecordsTable, HealthRecordRow>,
      ),
      HealthRecordRow,
      PrefetchHooks Function()
    >;
typedef $$HealthBodySamplesTableCreateCompanionBuilder =
    HealthBodySamplesCompanion Function({
      required String sampleId,
      required String metric,
      required DateTime at,
      required double value,
      Value<String?> source,
      Value<int> rowid,
    });
typedef $$HealthBodySamplesTableUpdateCompanionBuilder =
    HealthBodySamplesCompanion Function({
      Value<String> sampleId,
      Value<String> metric,
      Value<DateTime> at,
      Value<double> value,
      Value<String?> source,
      Value<int> rowid,
    });

class $$HealthBodySamplesTableFilterComposer
    extends Composer<_$AppDatabase, $HealthBodySamplesTable> {
  $$HealthBodySamplesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sampleId => $composableBuilder(
    column: $table.sampleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metric => $composableBuilder(
    column: $table.metric,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HealthBodySamplesTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthBodySamplesTable> {
  $$HealthBodySamplesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sampleId => $composableBuilder(
    column: $table.sampleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metric => $composableBuilder(
    column: $table.metric,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HealthBodySamplesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthBodySamplesTable> {
  $$HealthBodySamplesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sampleId =>
      $composableBuilder(column: $table.sampleId, builder: (column) => column);

  GeneratedColumn<String> get metric =>
      $composableBuilder(column: $table.metric, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$HealthBodySamplesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HealthBodySamplesTable,
          HealthBodySampleRow,
          $$HealthBodySamplesTableFilterComposer,
          $$HealthBodySamplesTableOrderingComposer,
          $$HealthBodySamplesTableAnnotationComposer,
          $$HealthBodySamplesTableCreateCompanionBuilder,
          $$HealthBodySamplesTableUpdateCompanionBuilder,
          (
            HealthBodySampleRow,
            BaseReferences<
              _$AppDatabase,
              $HealthBodySamplesTable,
              HealthBodySampleRow
            >,
          ),
          HealthBodySampleRow,
          PrefetchHooks Function()
        > {
  $$HealthBodySamplesTableTableManager(
    _$AppDatabase db,
    $HealthBodySamplesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthBodySamplesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthBodySamplesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthBodySamplesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> sampleId = const Value.absent(),
                Value<String> metric = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthBodySamplesCompanion(
                sampleId: sampleId,
                metric: metric,
                at: at,
                value: value,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sampleId,
                required String metric,
                required DateTime at,
                required double value,
                Value<String?> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthBodySamplesCompanion.insert(
                sampleId: sampleId,
                metric: metric,
                at: at,
                value: value,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HealthBodySamplesTable, HealthBodySampleRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $HealthBodySamplesTable,
                    HealthBodySampleRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HealthBodySamplesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HealthBodySamplesTable,
      HealthBodySampleRow,
      $$HealthBodySamplesTableFilterComposer,
      $$HealthBodySamplesTableOrderingComposer,
      $$HealthBodySamplesTableAnnotationComposer,
      $$HealthBodySamplesTableCreateCompanionBuilder,
      $$HealthBodySamplesTableUpdateCompanionBuilder,
      (
        HealthBodySampleRow,
        BaseReferences<
          _$AppDatabase,
          $HealthBodySamplesTable,
          HealthBodySampleRow
        >,
      ),
      HealthBodySampleRow,
      PrefetchHooks Function()
    >;
typedef $$CardioRoutesTableCreateCompanionBuilder =
    CardioRoutesCompanion Function({
      required String workoutId,
      required String exerciseId,
      required DateTime recordedAt,
      required Uint8List points,
      Value<int> rowid,
    });
typedef $$CardioRoutesTableUpdateCompanionBuilder =
    CardioRoutesCompanion Function({
      Value<String> workoutId,
      Value<String> exerciseId,
      Value<DateTime> recordedAt,
      Value<Uint8List> points,
      Value<int> rowid,
    });

final class $$CardioRoutesTableReferences
    extends BaseReferences<_$AppDatabase, $CardioRoutesTable, CardioRouteRow> {
  $$CardioRoutesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WorkoutsTable _workoutIdTable(_$AppDatabase db) =>
      db.workouts.createAlias('cardio_routes__workout_id__workouts__id');

  $$WorkoutsTableProcessedTableManager get workoutId {
    final $_column = $_itemColumn<String>('workout_id')!;

    final manager = $$WorkoutsTableTableManager(
      $_db,
      $_db.workouts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CardioRoutesTableFilterComposer
    extends Composer<_$AppDatabase, $CardioRoutesTable> {
  $$CardioRoutesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutsTableFilterComposer get workoutId {
    final $$WorkoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableFilterComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardioRoutesTableOrderingComposer
    extends Composer<_$AppDatabase, $CardioRoutesTable> {
  $$CardioRoutesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutsTableOrderingComposer get workoutId {
    final $$WorkoutsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableOrderingComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardioRoutesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardioRoutesTable> {
  $$CardioRoutesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  $$WorkoutsTableAnnotationComposer get workoutId {
    final $$WorkoutsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableAnnotationComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardioRoutesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardioRoutesTable,
          CardioRouteRow,
          $$CardioRoutesTableFilterComposer,
          $$CardioRoutesTableOrderingComposer,
          $$CardioRoutesTableAnnotationComposer,
          $$CardioRoutesTableCreateCompanionBuilder,
          $$CardioRoutesTableUpdateCompanionBuilder,
          (CardioRouteRow, $$CardioRoutesTableReferences),
          CardioRouteRow,
          PrefetchHooks Function({bool workoutId})
        > {
  $$CardioRoutesTableTableManager(_$AppDatabase db, $CardioRoutesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardioRoutesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardioRoutesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardioRoutesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workoutId = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<Uint8List> points = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardioRoutesCompanion(
                workoutId: workoutId,
                exerciseId: exerciseId,
                recordedAt: recordedAt,
                points: points,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workoutId,
                required String exerciseId,
                required DateTime recordedAt,
                required Uint8List points,
                Value<int> rowid = const Value.absent(),
              }) => CardioRoutesCompanion.insert(
                workoutId: workoutId,
                exerciseId: exerciseId,
                recordedAt: recordedAt,
                points: points,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardioRoutesTable, CardioRouteRow>(table),
                  $$CardioRoutesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workoutId = false}) {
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
                    if (workoutId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workoutId,
                        referencedTable: $$CardioRoutesTableReferences
                            ._workoutIdTable(db),
                        referencedColumn: $$CardioRoutesTableReferences
                            ._workoutIdTable(db)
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

typedef $$CardioRoutesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardioRoutesTable,
      CardioRouteRow,
      $$CardioRoutesTableFilterComposer,
      $$CardioRoutesTableOrderingComposer,
      $$CardioRoutesTableAnnotationComposer,
      $$CardioRoutesTableCreateCompanionBuilder,
      $$CardioRoutesTableUpdateCompanionBuilder,
      (CardioRouteRow, $$CardioRoutesTableReferences),
      CardioRouteRow,
      PrefetchHooks Function({bool workoutId})
    >;
typedef $$SyncOutboxTableCreateCompanionBuilder = SyncOutboxCompanion Function({
  required String collection,
  required String rowId,
  Value<String?> parentId,
  required String changedAt,
  Value<int> rowid,
});
typedef $$SyncOutboxTableUpdateCompanionBuilder = SyncOutboxCompanion Function({
  Value<String> collection,
  Value<String> rowId,
  Value<String?> parentId,
  Value<String> changedAt,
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
  ColumnFilters<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changedAt => $composableBuilder(
    column: $table.changedAt,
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
  ColumnOrderings<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changedAt => $composableBuilder(
    column: $table.changedAt,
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
  GeneratedColumn<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rowId =>
      $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<String> get changedAt =>
      $composableBuilder(column: $table.changedAt, builder: (column) => column);
}

class $$SyncOutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOutboxTable,
          SyncOutboxRow,
          $$SyncOutboxTableFilterComposer,
          $$SyncOutboxTableOrderingComposer,
          $$SyncOutboxTableAnnotationComposer,
          $$SyncOutboxTableCreateCompanionBuilder,
          $$SyncOutboxTableUpdateCompanionBuilder,
          (
            SyncOutboxRow,
            BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxRow>,
          ),
          SyncOutboxRow,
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
                Value<String> collection = const Value.absent(),
                Value<String> rowId = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<String> changedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion(
                collection: collection,
                rowId: rowId,
                parentId: parentId,
                changedAt: changedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String collection,
                required String rowId,
                Value<String?> parentId = const Value.absent(),
                required String changedAt,
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion.insert(
                collection: collection,
                rowId: rowId,
                parentId: parentId,
                changedAt: changedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncOutboxTable, SyncOutboxRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncOutboxTable,
                    SyncOutboxRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOutboxTable,
      SyncOutboxRow,
      $$SyncOutboxTableFilterComposer,
      $$SyncOutboxTableOrderingComposer,
      $$SyncOutboxTableAnnotationComposer,
      $$SyncOutboxTableCreateCompanionBuilder,
      $$SyncOutboxTableUpdateCompanionBuilder,
      (
        SyncOutboxRow,
        BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxRow>,
      ),
      SyncOutboxRow,
      PrefetchHooks Function()
    >;
typedef $$SyncAccountsTableCreateCompanionBuilder =
    SyncAccountsCompanion Function({
      required String userId,
      Value<int> cursor,
      Value<DateTime?> lastSyncedAt,
      Value<bool?> sendsHealth,
      Value<int> rowid,
    });
typedef $$SyncAccountsTableUpdateCompanionBuilder =
    SyncAccountsCompanion Function({
      Value<String> userId,
      Value<int> cursor,
      Value<DateTime?> lastSyncedAt,
      Value<bool?> sendsHealth,
      Value<int> rowid,
    });

class $$SyncAccountsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncAccountsTable> {
  $$SyncAccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sendsHealth => $composableBuilder(
    column: $table.sendsHealth,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncAccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncAccountsTable> {
  $$SyncAccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sendsHealth => $composableBuilder(
    column: $table.sendsHealth,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncAccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncAccountsTable> {
  $$SyncAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get cursor =>
      $composableBuilder(column: $table.cursor, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get sendsHealth => $composableBuilder(
    column: $table.sendsHealth,
    builder: (column) => column,
  );
}

class $$SyncAccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncAccountsTable,
          SyncAccountRow,
          $$SyncAccountsTableFilterComposer,
          $$SyncAccountsTableOrderingComposer,
          $$SyncAccountsTableAnnotationComposer,
          $$SyncAccountsTableCreateCompanionBuilder,
          $$SyncAccountsTableUpdateCompanionBuilder,
          (
            SyncAccountRow,
            BaseReferences<_$AppDatabase, $SyncAccountsTable, SyncAccountRow>,
          ),
          SyncAccountRow,
          PrefetchHooks Function()
        > {
  $$SyncAccountsTableTableManager(_$AppDatabase db, $SyncAccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncAccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<int> cursor = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<bool?> sendsHealth = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncAccountsCompanion(
                userId: userId,
                cursor: cursor,
                lastSyncedAt: lastSyncedAt,
                sendsHealth: sendsHealth,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                Value<int> cursor = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<bool?> sendsHealth = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncAccountsCompanion.insert(
                userId: userId,
                cursor: cursor,
                lastSyncedAt: lastSyncedAt,
                sendsHealth: sendsHealth,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncAccountsTable, SyncAccountRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncAccountsTable,
                    SyncAccountRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncAccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncAccountsTable,
      SyncAccountRow,
      $$SyncAccountsTableFilterComposer,
      $$SyncAccountsTableOrderingComposer,
      $$SyncAccountsTableAnnotationComposer,
      $$SyncAccountsTableCreateCompanionBuilder,
      $$SyncAccountsTableUpdateCompanionBuilder,
      (
        SyncAccountRow,
        BaseReferences<_$AppDatabase, $SyncAccountsTable, SyncAccountRow>,
      ),
      SyncAccountRow,
      PrefetchHooks Function()
    >;
typedef $$SyncParkedTableCreateCompanionBuilder = SyncParkedCompanion Function({
  required String collection,
  required String rowId,
  required String updatedAt,
  required String data,
  Value<int> rowid,
});
typedef $$SyncParkedTableUpdateCompanionBuilder = SyncParkedCompanion Function({
  Value<String> collection,
  Value<String> rowId,
  Value<String> updatedAt,
  Value<String> data,
  Value<int> rowid,
});

class $$SyncParkedTableFilterComposer
    extends Composer<_$AppDatabase, $SyncParkedTable> {
  $$SyncParkedTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncParkedTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncParkedTable> {
  $$SyncParkedTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncParkedTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncParkedTable> {
  $$SyncParkedTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rowId =>
      $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);
}

class $$SyncParkedTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncParkedTable,
          SyncParkedRow,
          $$SyncParkedTableFilterComposer,
          $$SyncParkedTableOrderingComposer,
          $$SyncParkedTableAnnotationComposer,
          $$SyncParkedTableCreateCompanionBuilder,
          $$SyncParkedTableUpdateCompanionBuilder,
          (
            SyncParkedRow,
            BaseReferences<_$AppDatabase, $SyncParkedTable, SyncParkedRow>,
          ),
          SyncParkedRow,
          PrefetchHooks Function()
        > {
  $$SyncParkedTableTableManager(_$AppDatabase db, $SyncParkedTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncParkedTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncParkedTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncParkedTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> collection = const Value.absent(),
                Value<String> rowId = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String> data = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncParkedCompanion(
                collection: collection,
                rowId: rowId,
                updatedAt: updatedAt,
                data: data,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String collection,
                required String rowId,
                required String updatedAt,
                required String data,
                Value<int> rowid = const Value.absent(),
              }) => SyncParkedCompanion.insert(
                collection: collection,
                rowId: rowId,
                updatedAt: updatedAt,
                data: data,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncParkedTable, SyncParkedRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncParkedTable,
                    SyncParkedRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncParkedTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncParkedTable,
      SyncParkedRow,
      $$SyncParkedTableFilterComposer,
      $$SyncParkedTableOrderingComposer,
      $$SyncParkedTableAnnotationComposer,
      $$SyncParkedTableCreateCompanionBuilder,
      $$SyncParkedTableUpdateCompanionBuilder,
      (
        SyncParkedRow,
        BaseReferences<_$AppDatabase, $SyncParkedTable, SyncParkedRow>,
      ),
      SyncParkedRow,
      PrefetchHooks Function()
    >;
typedef $$SyncPausesTableCreateCompanionBuilder = SyncPausesCompanion Function({
  Value<int> id,
});
typedef $$SyncPausesTableUpdateCompanionBuilder = SyncPausesCompanion Function({
  Value<int> id,
});

class $$SyncPausesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncPausesTable> {
  $$SyncPausesTableFilterComposer({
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
}

class $$SyncPausesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncPausesTable> {
  $$SyncPausesTableOrderingComposer({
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
}

class $$SyncPausesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncPausesTable> {
  $$SyncPausesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);
}

class $$SyncPausesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncPausesTable,
          SyncPauseRow,
          $$SyncPausesTableFilterComposer,
          $$SyncPausesTableOrderingComposer,
          $$SyncPausesTableAnnotationComposer,
          $$SyncPausesTableCreateCompanionBuilder,
          $$SyncPausesTableUpdateCompanionBuilder,
          (
            SyncPauseRow,
            BaseReferences<_$AppDatabase, $SyncPausesTable, SyncPauseRow>,
          ),
          SyncPauseRow,
          PrefetchHooks Function()
        > {
  $$SyncPausesTableTableManager(_$AppDatabase db, $SyncPausesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncPausesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncPausesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncPausesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({Value<int> id = const Value.absent()}) =>
              SyncPausesCompanion(id: id),
          createCompanionCallback: ({Value<int> id = const Value.absent()}) =>
              SyncPausesCompanion.insert(id: id),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncPausesTable, SyncPauseRow>(table),
                  BaseReferences<_$AppDatabase, $SyncPausesTable, SyncPauseRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncPausesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncPausesTable,
      SyncPauseRow,
      $$SyncPausesTableFilterComposer,
      $$SyncPausesTableOrderingComposer,
      $$SyncPausesTableAnnotationComposer,
      $$SyncPausesTableCreateCompanionBuilder,
      $$SyncPausesTableUpdateCompanionBuilder,
      (
        SyncPauseRow,
        BaseReferences<_$AppDatabase, $SyncPausesTable, SyncPauseRow>,
      ),
      SyncPauseRow,
      PrefetchHooks Function()
    >;
typedef $$WellnessDaysTableCreateCompanionBuilder =
    WellnessDaysCompanion Function({
      required String id,
      required String document,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$WellnessDaysTableUpdateCompanionBuilder =
    WellnessDaysCompanion Function({
      Value<String> id,
      Value<String> document,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$WellnessDaysTableFilterComposer
    extends Composer<_$AppDatabase, $WellnessDaysTable> {
  $$WellnessDaysTableFilterComposer({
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

  ColumnFilters<String> get document => $composableBuilder(
    column: $table.document,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WellnessDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $WellnessDaysTable> {
  $$WellnessDaysTableOrderingComposer({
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

  ColumnOrderings<String> get document => $composableBuilder(
    column: $table.document,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WellnessDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $WellnessDaysTable> {
  $$WellnessDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get document =>
      $composableBuilder(column: $table.document, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WellnessDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WellnessDaysTable,
          WellnessDayRow,
          $$WellnessDaysTableFilterComposer,
          $$WellnessDaysTableOrderingComposer,
          $$WellnessDaysTableAnnotationComposer,
          $$WellnessDaysTableCreateCompanionBuilder,
          $$WellnessDaysTableUpdateCompanionBuilder,
          (
            WellnessDayRow,
            BaseReferences<_$AppDatabase, $WellnessDaysTable, WellnessDayRow>,
          ),
          WellnessDayRow,
          PrefetchHooks Function()
        > {
  $$WellnessDaysTableTableManager(_$AppDatabase db, $WellnessDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WellnessDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WellnessDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WellnessDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> document = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WellnessDaysCompanion(
                id: id,
                document: document,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String document,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WellnessDaysCompanion.insert(
                id: id,
                document: document,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WellnessDaysTable, WellnessDayRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WellnessDaysTable,
                    WellnessDayRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WellnessDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WellnessDaysTable,
      WellnessDayRow,
      $$WellnessDaysTableFilterComposer,
      $$WellnessDaysTableOrderingComposer,
      $$WellnessDaysTableAnnotationComposer,
      $$WellnessDaysTableCreateCompanionBuilder,
      $$WellnessDaysTableUpdateCompanionBuilder,
      (
        WellnessDayRow,
        BaseReferences<_$AppDatabase, $WellnessDaysTable, WellnessDayRow>,
      ),
      WellnessDayRow,
      PrefetchHooks Function()
    >;
typedef $$WellnessCheckInsTableCreateCompanionBuilder =
    WellnessCheckInsCompanion Function({
      required String id,
      required String document,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$WellnessCheckInsTableUpdateCompanionBuilder =
    WellnessCheckInsCompanion Function({
      Value<String> id,
      Value<String> document,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$WellnessCheckInsTableFilterComposer
    extends Composer<_$AppDatabase, $WellnessCheckInsTable> {
  $$WellnessCheckInsTableFilterComposer({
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

  ColumnFilters<String> get document => $composableBuilder(
    column: $table.document,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WellnessCheckInsTableOrderingComposer
    extends Composer<_$AppDatabase, $WellnessCheckInsTable> {
  $$WellnessCheckInsTableOrderingComposer({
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

  ColumnOrderings<String> get document => $composableBuilder(
    column: $table.document,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WellnessCheckInsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WellnessCheckInsTable> {
  $$WellnessCheckInsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get document =>
      $composableBuilder(column: $table.document, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WellnessCheckInsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WellnessCheckInsTable,
          WellnessCheckInRow,
          $$WellnessCheckInsTableFilterComposer,
          $$WellnessCheckInsTableOrderingComposer,
          $$WellnessCheckInsTableAnnotationComposer,
          $$WellnessCheckInsTableCreateCompanionBuilder,
          $$WellnessCheckInsTableUpdateCompanionBuilder,
          (
            WellnessCheckInRow,
            BaseReferences<
              _$AppDatabase,
              $WellnessCheckInsTable,
              WellnessCheckInRow
            >,
          ),
          WellnessCheckInRow,
          PrefetchHooks Function()
        > {
  $$WellnessCheckInsTableTableManager(
    _$AppDatabase db,
    $WellnessCheckInsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WellnessCheckInsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WellnessCheckInsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WellnessCheckInsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> document = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WellnessCheckInsCompanion(
                id: id,
                document: document,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String document,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WellnessCheckInsCompanion.insert(
                id: id,
                document: document,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WellnessCheckInsTable, WellnessCheckInRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $WellnessCheckInsTable,
                    WellnessCheckInRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WellnessCheckInsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WellnessCheckInsTable,
      WellnessCheckInRow,
      $$WellnessCheckInsTableFilterComposer,
      $$WellnessCheckInsTableOrderingComposer,
      $$WellnessCheckInsTableAnnotationComposer,
      $$WellnessCheckInsTableCreateCompanionBuilder,
      $$WellnessCheckInsTableUpdateCompanionBuilder,
      (
        WellnessCheckInRow,
        BaseReferences<
          _$AppDatabase,
          $WellnessCheckInsTable,
          WellnessCheckInRow
        >,
      ),
      WellnessCheckInRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ExercisesTableTableManager get exercises =>
      $$ExercisesTableTableManager(_db, _db.exercises);
  $$ProgramsTableTableManager get programs =>
      $$ProgramsTableTableManager(_db, _db.programs);
  $$ProgramRunsTableTableManager get programRuns =>
      $$ProgramRunsTableTableManager(_db, _db.programRuns);
  $$SlotChangesTableTableManager get slotChanges =>
      $$SlotChangesTableTableManager(_db, _db.slotChanges);
  $$RoutinesTableTableManager get routines =>
      $$RoutinesTableTableManager(_db, _db.routines);
  $$RoutineFoldersTableTableManager get routineFolders =>
      $$RoutineFoldersTableTableManager(_db, _db.routineFolders);
  $$WorkoutsTableTableManager get workouts =>
      $$WorkoutsTableTableManager(_db, _db.workouts);
  $$WorkoutExercisesTableTableManager get workoutExercises =>
      $$WorkoutExercisesTableTableManager(_db, _db.workoutExercises);
  $$LoggedSetsTableTableManager get loggedSets =>
      $$LoggedSetsTableTableManager(_db, _db.loggedSets);
  $$ExerciseNotesTableTableManager get exerciseNotes =>
      $$ExerciseNotesTableTableManager(_db, _db.exerciseNotes);
  $$ProgressResetsTableTableManager get progressResets =>
      $$ProgressResetsTableTableManager(_db, _db.progressResets);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$GymsTableTableManager get gyms => $$GymsTableTableManager(_db, _db.gyms);
  $$WeekPlanDaysTableTableManager get weekPlanDays =>
      $$WeekPlanDaysTableTableManager(_db, _db.weekPlanDays);
  $$DayMovesTableTableManager get dayMoves =>
      $$DayMovesTableTableManager(_db, _db.dayMoves);
  $$PlannedSessionsTableTableManager get plannedSessions =>
      $$PlannedSessionsTableTableManager(_db, _db.plannedSessions);
  $$DayNotesTableTableManager get dayNotes =>
      $$DayNotesTableTableManager(_db, _db.dayNotes);
  $$BodyWeightsTableTableManager get bodyWeights =>
      $$BodyWeightsTableTableManager(_db, _db.bodyWeights);
  $$BodyMeasurementsTableTableManager get bodyMeasurements =>
      $$BodyMeasurementsTableTableManager(_db, _db.bodyMeasurements);
  $$ProgressPhotosTableTableManager get progressPhotos =>
      $$ProgressPhotosTableTableManager(_db, _db.progressPhotos);
  $$ExercisePhotosTableTableManager get exercisePhotos =>
      $$ExercisePhotosTableTableManager(_db, _db.exercisePhotos);
  $$HealthRecordsTableTableManager get healthRecords =>
      $$HealthRecordsTableTableManager(_db, _db.healthRecords);
  $$HealthBodySamplesTableTableManager get healthBodySamples =>
      $$HealthBodySamplesTableTableManager(_db, _db.healthBodySamples);
  $$CardioRoutesTableTableManager get cardioRoutes =>
      $$CardioRoutesTableTableManager(_db, _db.cardioRoutes);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
  $$SyncAccountsTableTableManager get syncAccounts =>
      $$SyncAccountsTableTableManager(_db, _db.syncAccounts);
  $$SyncParkedTableTableManager get syncParked =>
      $$SyncParkedTableTableManager(_db, _db.syncParked);
  $$SyncPausesTableTableManager get syncPauses =>
      $$SyncPausesTableTableManager(_db, _db.syncPauses);
  $$WellnessDaysTableTableManager get wellnessDays =>
      $$WellnessDaysTableTableManager(_db, _db.wellnessDays);
  $$WellnessCheckInsTableTableManager get wellnessCheckIns =>
      $$WellnessCheckInsTableTableManager(_db, _db.wellnessCheckIns);
}
