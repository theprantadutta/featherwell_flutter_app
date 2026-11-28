// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SettingsEntriesTable extends SettingsEntries
    with TableInfo<$SettingsEntriesTable, SettingsEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsEntriesTable(this.attachedDatabase, [this._alias]);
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
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsEntry> instance, {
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
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingsEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsEntry(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SettingsEntriesTable createAlias(String alias) {
    return $SettingsEntriesTable(attachedDatabase, alias);
  }
}

class SettingsEntry extends DataClass implements Insertable<SettingsEntry> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const SettingsEntry({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SettingsEntriesCompanion toCompanion(bool nullToAbsent) {
    return SettingsEntriesCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory SettingsEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsEntry(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SettingsEntry copyWith({String? key, String? value, DateTime? updatedAt}) =>
      SettingsEntry(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SettingsEntry copyWithCompanion(SettingsEntriesCompanion data) {
    return SettingsEntry(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsEntry(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsEntry &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class SettingsEntriesCompanion extends UpdateCompanion<SettingsEntry> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SettingsEntriesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsEntriesCompanion.insert({
    required String key,
    required String value,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<SettingsEntry> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsEntriesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SettingsEntriesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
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
    return (StringBuffer('SettingsEntriesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MetaTable extends Meta with TableInfo<$MetaTable, MetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetaTable(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<MetaData> instance, {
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
  MetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetaData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $MetaTable createAlias(String alias) {
    return $MetaTable(attachedDatabase, alias);
  }
}

class MetaData extends DataClass implements Insertable<MetaData> {
  final String key;
  final int value;
  const MetaData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<int>(value);
    return map;
  }

  MetaCompanion toCompanion(bool nullToAbsent) {
    return MetaCompanion(key: Value(key), value: Value(value));
  }

  factory MetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetaData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<int>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<int>(value),
    };
  }

  MetaData copyWith({String? key, int? value}) =>
      MetaData(key: key ?? this.key, value: value ?? this.value);
  MetaData copyWithCompanion(MetaCompanion data) {
    return MetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetaData(')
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
      (other is MetaData && other.key == this.key && other.value == this.value);
}

class MetaCompanion extends UpdateCompanion<MetaData> {
  final Value<String> key;
  final Value<int> value;
  final Value<int> rowid;
  const MetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MetaCompanion.insert({
    required String key,
    required int value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<MetaData> custom({
    Expression<String>? key,
    Expression<int>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MetaCompanion copyWith({
    Value<String>? key,
    Value<int>? value,
    Value<int>? rowid,
  }) {
    return MetaCompanion(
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
      map['value'] = Variable<int>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LevelProgressTable extends LevelProgress
    with TableInfo<$LevelProgressTable, LevelProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LevelProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _levelIdMeta = const VerificationMeta(
    'levelId',
  );
  @override
  late final GeneratedColumn<int> levelId = GeneratedColumn<int>(
    'level_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _starsMeta = const VerificationMeta('stars');
  @override
  late final GeneratedColumn<int> stars = GeneratedColumn<int>(
    'stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bestMovesMeta = const VerificationMeta(
    'bestMoves',
  );
  @override
  late final GeneratedColumn<int> bestMoves = GeneratedColumn<int>(
    'best_moves',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelSetVersionMeta = const VerificationMeta(
    'levelSetVersion',
  );
  @override
  late final GeneratedColumn<int> levelSetVersion = GeneratedColumn<int>(
    'level_set_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    levelId,
    stars,
    bestMoves,
    levelSetVersion,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'level_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<LevelProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('level_id')) {
      context.handle(
        _levelIdMeta,
        levelId.isAcceptableOrUnknown(data['level_id']!, _levelIdMeta),
      );
    }
    if (data.containsKey('stars')) {
      context.handle(
        _starsMeta,
        stars.isAcceptableOrUnknown(data['stars']!, _starsMeta),
      );
    } else if (isInserting) {
      context.missing(_starsMeta);
    }
    if (data.containsKey('best_moves')) {
      context.handle(
        _bestMovesMeta,
        bestMoves.isAcceptableOrUnknown(data['best_moves']!, _bestMovesMeta),
      );
    } else if (isInserting) {
      context.missing(_bestMovesMeta);
    }
    if (data.containsKey('level_set_version')) {
      context.handle(
        _levelSetVersionMeta,
        levelSetVersion.isAcceptableOrUnknown(
          data['level_set_version']!,
          _levelSetVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_levelSetVersionMeta);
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
  Set<GeneratedColumn> get $primaryKey => {levelId};
  @override
  LevelProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LevelProgressData(
      levelId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level_id'],
      )!,
      stars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stars'],
      )!,
      bestMoves: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_moves'],
      )!,
      levelSetVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level_set_version'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LevelProgressTable createAlias(String alias) {
    return $LevelProgressTable(attachedDatabase, alias);
  }
}

class LevelProgressData extends DataClass
    implements Insertable<LevelProgressData> {
  final int levelId;
  final int stars;
  final int bestMoves;
  final int levelSetVersion;
  final DateTime updatedAt;
  const LevelProgressData({
    required this.levelId,
    required this.stars,
    required this.bestMoves,
    required this.levelSetVersion,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['level_id'] = Variable<int>(levelId);
    map['stars'] = Variable<int>(stars);
    map['best_moves'] = Variable<int>(bestMoves);
    map['level_set_version'] = Variable<int>(levelSetVersion);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LevelProgressCompanion toCompanion(bool nullToAbsent) {
    return LevelProgressCompanion(
      levelId: Value(levelId),
      stars: Value(stars),
      bestMoves: Value(bestMoves),
      levelSetVersion: Value(levelSetVersion),
      updatedAt: Value(updatedAt),
    );
  }

  factory LevelProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LevelProgressData(
      levelId: serializer.fromJson<int>(json['levelId']),
      stars: serializer.fromJson<int>(json['stars']),
      bestMoves: serializer.fromJson<int>(json['bestMoves']),
      levelSetVersion: serializer.fromJson<int>(json['levelSetVersion']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'levelId': serializer.toJson<int>(levelId),
      'stars': serializer.toJson<int>(stars),
      'bestMoves': serializer.toJson<int>(bestMoves),
      'levelSetVersion': serializer.toJson<int>(levelSetVersion),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LevelProgressData copyWith({
    int? levelId,
    int? stars,
    int? bestMoves,
    int? levelSetVersion,
    DateTime? updatedAt,
  }) => LevelProgressData(
    levelId: levelId ?? this.levelId,
    stars: stars ?? this.stars,
    bestMoves: bestMoves ?? this.bestMoves,
    levelSetVersion: levelSetVersion ?? this.levelSetVersion,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LevelProgressData copyWithCompanion(LevelProgressCompanion data) {
    return LevelProgressData(
      levelId: data.levelId.present ? data.levelId.value : this.levelId,
      stars: data.stars.present ? data.stars.value : this.stars,
      bestMoves: data.bestMoves.present ? data.bestMoves.value : this.bestMoves,
      levelSetVersion: data.levelSetVersion.present
          ? data.levelSetVersion.value
          : this.levelSetVersion,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LevelProgressData(')
          ..write('levelId: $levelId, ')
          ..write('stars: $stars, ')
          ..write('bestMoves: $bestMoves, ')
          ..write('levelSetVersion: $levelSetVersion, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(levelId, stars, bestMoves, levelSetVersion, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LevelProgressData &&
          other.levelId == this.levelId &&
          other.stars == this.stars &&
          other.bestMoves == this.bestMoves &&
          other.levelSetVersion == this.levelSetVersion &&
          other.updatedAt == this.updatedAt);
}

class LevelProgressCompanion extends UpdateCompanion<LevelProgressData> {
  final Value<int> levelId;
  final Value<int> stars;
  final Value<int> bestMoves;
  final Value<int> levelSetVersion;
  final Value<DateTime> updatedAt;
  const LevelProgressCompanion({
    this.levelId = const Value.absent(),
    this.stars = const Value.absent(),
    this.bestMoves = const Value.absent(),
    this.levelSetVersion = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LevelProgressCompanion.insert({
    this.levelId = const Value.absent(),
    required int stars,
    required int bestMoves,
    required int levelSetVersion,
    required DateTime updatedAt,
  }) : stars = Value(stars),
       bestMoves = Value(bestMoves),
       levelSetVersion = Value(levelSetVersion),
       updatedAt = Value(updatedAt);
  static Insertable<LevelProgressData> custom({
    Expression<int>? levelId,
    Expression<int>? stars,
    Expression<int>? bestMoves,
    Expression<int>? levelSetVersion,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (levelId != null) 'level_id': levelId,
      if (stars != null) 'stars': stars,
      if (bestMoves != null) 'best_moves': bestMoves,
      if (levelSetVersion != null) 'level_set_version': levelSetVersion,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LevelProgressCompanion copyWith({
    Value<int>? levelId,
    Value<int>? stars,
    Value<int>? bestMoves,
    Value<int>? levelSetVersion,
    Value<DateTime>? updatedAt,
  }) {
    return LevelProgressCompanion(
      levelId: levelId ?? this.levelId,
      stars: stars ?? this.stars,
      bestMoves: bestMoves ?? this.bestMoves,
      levelSetVersion: levelSetVersion ?? this.levelSetVersion,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (levelId.present) {
      map['level_id'] = Variable<int>(levelId.value);
    }
    if (stars.present) {
      map['stars'] = Variable<int>(stars.value);
    }
    if (bestMoves.present) {
      map['best_moves'] = Variable<int>(bestMoves.value);
    }
    if (levelSetVersion.present) {
      map['level_set_version'] = Variable<int>(levelSetVersion.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LevelProgressCompanion(')
          ..write('levelId: $levelId, ')
          ..write('stars: $stars, ')
          ..write('bestMoves: $bestMoves, ')
          ..write('levelSetVersion: $levelSetVersion, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $FeatherLedgerTable extends FeatherLedger
    with TableInfo<$FeatherLedgerTable, FeatherLedgerData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeatherLedgerTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _deltaMeta = const VerificationMeta('delta');
  @override
  late final GeneratedColumn<int> delta = GeneratedColumn<int>(
    'delta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  List<GeneratedColumn> get $columns => [id, delta, reason, ref, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feather_ledger';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeatherLedgerData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('delta')) {
      context.handle(
        _deltaMeta,
        delta.isAcceptableOrUnknown(data['delta']!, _deltaMeta),
      );
    } else if (isInserting) {
      context.missing(_deltaMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('ref')) {
      context.handle(
        _refMeta,
        ref.isAcceptableOrUnknown(data['ref']!, _refMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FeatherLedgerData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeatherLedgerData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      delta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delta'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      ref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref'],
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $FeatherLedgerTable createAlias(String alias) {
    return $FeatherLedgerTable(attachedDatabase, alias);
  }
}

class FeatherLedgerData extends DataClass
    implements Insertable<FeatherLedgerData> {
  final int id;
  final int delta;
  final String reason;
  final String? ref;
  final DateTime at;
  const FeatherLedgerData({
    required this.id,
    required this.delta,
    required this.reason,
    this.ref,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['delta'] = Variable<int>(delta);
    map['reason'] = Variable<String>(reason);
    if (!nullToAbsent || ref != null) {
      map['ref'] = Variable<String>(ref);
    }
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  FeatherLedgerCompanion toCompanion(bool nullToAbsent) {
    return FeatherLedgerCompanion(
      id: Value(id),
      delta: Value(delta),
      reason: Value(reason),
      ref: ref == null && nullToAbsent ? const Value.absent() : Value(ref),
      at: Value(at),
    );
  }

  factory FeatherLedgerData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeatherLedgerData(
      id: serializer.fromJson<int>(json['id']),
      delta: serializer.fromJson<int>(json['delta']),
      reason: serializer.fromJson<String>(json['reason']),
      ref: serializer.fromJson<String?>(json['ref']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'delta': serializer.toJson<int>(delta),
      'reason': serializer.toJson<String>(reason),
      'ref': serializer.toJson<String?>(ref),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  FeatherLedgerData copyWith({
    int? id,
    int? delta,
    String? reason,
    Value<String?> ref = const Value.absent(),
    DateTime? at,
  }) => FeatherLedgerData(
    id: id ?? this.id,
    delta: delta ?? this.delta,
    reason: reason ?? this.reason,
    ref: ref.present ? ref.value : this.ref,
    at: at ?? this.at,
  );
  FeatherLedgerData copyWithCompanion(FeatherLedgerCompanion data) {
    return FeatherLedgerData(
      id: data.id.present ? data.id.value : this.id,
      delta: data.delta.present ? data.delta.value : this.delta,
      reason: data.reason.present ? data.reason.value : this.reason,
      ref: data.ref.present ? data.ref.value : this.ref,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeatherLedgerData(')
          ..write('id: $id, ')
          ..write('delta: $delta, ')
          ..write('reason: $reason, ')
          ..write('ref: $ref, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, delta, reason, ref, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeatherLedgerData &&
          other.id == this.id &&
          other.delta == this.delta &&
          other.reason == this.reason &&
          other.ref == this.ref &&
          other.at == this.at);
}

class FeatherLedgerCompanion extends UpdateCompanion<FeatherLedgerData> {
  final Value<int> id;
  final Value<int> delta;
  final Value<String> reason;
  final Value<String?> ref;
  final Value<DateTime> at;
  const FeatherLedgerCompanion({
    this.id = const Value.absent(),
    this.delta = const Value.absent(),
    this.reason = const Value.absent(),
    this.ref = const Value.absent(),
    this.at = const Value.absent(),
  });
  FeatherLedgerCompanion.insert({
    this.id = const Value.absent(),
    required int delta,
    required String reason,
    this.ref = const Value.absent(),
    required DateTime at,
  }) : delta = Value(delta),
       reason = Value(reason),
       at = Value(at);
  static Insertable<FeatherLedgerData> custom({
    Expression<int>? id,
    Expression<int>? delta,
    Expression<String>? reason,
    Expression<String>? ref,
    Expression<DateTime>? at,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (delta != null) 'delta': delta,
      if (reason != null) 'reason': reason,
      if (ref != null) 'ref': ref,
      if (at != null) 'at': at,
    });
  }

  FeatherLedgerCompanion copyWith({
    Value<int>? id,
    Value<int>? delta,
    Value<String>? reason,
    Value<String?>? ref,
    Value<DateTime>? at,
  }) {
    return FeatherLedgerCompanion(
      id: id ?? this.id,
      delta: delta ?? this.delta,
      reason: reason ?? this.reason,
      ref: ref ?? this.ref,
      at: at ?? this.at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (delta.present) {
      map['delta'] = Variable<int>(delta.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (ref.present) {
      map['ref'] = Variable<String>(ref.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeatherLedgerCompanion(')
          ..write('id: $id, ')
          ..write('delta: $delta, ')
          ..write('reason: $reason, ')
          ..write('ref: $ref, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }
}

class $BirdbookTable extends Birdbook
    with TableInfo<$BirdbookTable, BirdbookData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BirdbookTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _speciesMeta = const VerificationMeta(
    'species',
  );
  @override
  late final GeneratedColumn<int> species = GeneratedColumn<int>(
    'species',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _discoveredAtMeta = const VerificationMeta(
    'discoveredAt',
  );
  @override
  late final GeneratedColumn<DateTime> discoveredAt = GeneratedColumn<DateTime>(
    'discovered_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [species, discoveredAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'birdbook';
  @override
  VerificationContext validateIntegrity(
    Insertable<BirdbookData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('species')) {
      context.handle(
        _speciesMeta,
        species.isAcceptableOrUnknown(data['species']!, _speciesMeta),
      );
    }
    if (data.containsKey('discovered_at')) {
      context.handle(
        _discoveredAtMeta,
        discoveredAt.isAcceptableOrUnknown(
          data['discovered_at']!,
          _discoveredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_discoveredAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {species};
  @override
  BirdbookData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BirdbookData(
      species: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}species'],
      )!,
      discoveredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}discovered_at'],
      )!,
    );
  }

  @override
  $BirdbookTable createAlias(String alias) {
    return $BirdbookTable(attachedDatabase, alias);
  }
}

class BirdbookData extends DataClass implements Insertable<BirdbookData> {
  final int species;
  final DateTime discoveredAt;
  const BirdbookData({required this.species, required this.discoveredAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['species'] = Variable<int>(species);
    map['discovered_at'] = Variable<DateTime>(discoveredAt);
    return map;
  }

  BirdbookCompanion toCompanion(bool nullToAbsent) {
    return BirdbookCompanion(
      species: Value(species),
      discoveredAt: Value(discoveredAt),
    );
  }

  factory BirdbookData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BirdbookData(
      species: serializer.fromJson<int>(json['species']),
      discoveredAt: serializer.fromJson<DateTime>(json['discoveredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'species': serializer.toJson<int>(species),
      'discoveredAt': serializer.toJson<DateTime>(discoveredAt),
    };
  }

  BirdbookData copyWith({int? species, DateTime? discoveredAt}) => BirdbookData(
    species: species ?? this.species,
    discoveredAt: discoveredAt ?? this.discoveredAt,
  );
  BirdbookData copyWithCompanion(BirdbookCompanion data) {
    return BirdbookData(
      species: data.species.present ? data.species.value : this.species,
      discoveredAt: data.discoveredAt.present
          ? data.discoveredAt.value
          : this.discoveredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BirdbookData(')
          ..write('species: $species, ')
          ..write('discoveredAt: $discoveredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(species, discoveredAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BirdbookData &&
          other.species == this.species &&
          other.discoveredAt == this.discoveredAt);
}

class BirdbookCompanion extends UpdateCompanion<BirdbookData> {
  final Value<int> species;
  final Value<DateTime> discoveredAt;
  const BirdbookCompanion({
    this.species = const Value.absent(),
    this.discoveredAt = const Value.absent(),
  });
  BirdbookCompanion.insert({
    this.species = const Value.absent(),
    required DateTime discoveredAt,
  }) : discoveredAt = Value(discoveredAt);
  static Insertable<BirdbookData> custom({
    Expression<int>? species,
    Expression<DateTime>? discoveredAt,
  }) {
    return RawValuesInsertable({
      if (species != null) 'species': species,
      if (discoveredAt != null) 'discovered_at': discoveredAt,
    });
  }

  BirdbookCompanion copyWith({
    Value<int>? species,
    Value<DateTime>? discoveredAt,
  }) {
    return BirdbookCompanion(
      species: species ?? this.species,
      discoveredAt: discoveredAt ?? this.discoveredAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (species.present) {
      map['species'] = Variable<int>(species.value);
    }
    if (discoveredAt.present) {
      map['discovered_at'] = Variable<DateTime>(discoveredAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BirdbookCompanion(')
          ..write('species: $species, ')
          ..write('discoveredAt: $discoveredAt')
          ..write(')'))
        .toString();
  }
}

class $CosmeticsOwnedTable extends CosmeticsOwned
    with TableInfo<$CosmeticsOwnedTable, CosmeticsOwnedData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CosmeticsOwnedTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [itemId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cosmetics_owned';
  @override
  VerificationContext validateIntegrity(
    Insertable<CosmeticsOwnedData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  CosmeticsOwnedData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CosmeticsOwnedData(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
    );
  }

  @override
  $CosmeticsOwnedTable createAlias(String alias) {
    return $CosmeticsOwnedTable(attachedDatabase, alias);
  }
}

class CosmeticsOwnedData extends DataClass
    implements Insertable<CosmeticsOwnedData> {
  final String itemId;
  const CosmeticsOwnedData({required this.itemId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    return map;
  }

  CosmeticsOwnedCompanion toCompanion(bool nullToAbsent) {
    return CosmeticsOwnedCompanion(itemId: Value(itemId));
  }

  factory CosmeticsOwnedData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CosmeticsOwnedData(
      itemId: serializer.fromJson<String>(json['itemId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'itemId': serializer.toJson<String>(itemId)};
  }

  CosmeticsOwnedData copyWith({String? itemId}) =>
      CosmeticsOwnedData(itemId: itemId ?? this.itemId);
  CosmeticsOwnedData copyWithCompanion(CosmeticsOwnedCompanion data) {
    return CosmeticsOwnedData(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CosmeticsOwnedData(')
          ..write('itemId: $itemId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => itemId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CosmeticsOwnedData && other.itemId == this.itemId);
}

class CosmeticsOwnedCompanion extends UpdateCompanion<CosmeticsOwnedData> {
  final Value<String> itemId;
  final Value<int> rowid;
  const CosmeticsOwnedCompanion({
    this.itemId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CosmeticsOwnedCompanion.insert({
    required String itemId,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId);
  static Insertable<CosmeticsOwnedData> custom({
    Expression<String>? itemId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CosmeticsOwnedCompanion copyWith({Value<String>? itemId, Value<int>? rowid}) {
    return CosmeticsOwnedCompanion(
      itemId: itemId ?? this.itemId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CosmeticsOwnedCompanion(')
          ..write('itemId: $itemId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PacksOwnedTable extends PacksOwned
    with TableInfo<$PacksOwnedTable, PacksOwnedData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PacksOwnedTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packMeta = const VerificationMeta('pack');
  @override
  late final GeneratedColumn<String> pack = GeneratedColumn<String>(
    'pack',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [pack];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'packs_owned';
  @override
  VerificationContext validateIntegrity(
    Insertable<PacksOwnedData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pack')) {
      context.handle(
        _packMeta,
        pack.isAcceptableOrUnknown(data['pack']!, _packMeta),
      );
    } else if (isInserting) {
      context.missing(_packMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {pack};
  @override
  PacksOwnedData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PacksOwnedData(
      pack: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pack'],
      )!,
    );
  }

  @override
  $PacksOwnedTable createAlias(String alias) {
    return $PacksOwnedTable(attachedDatabase, alias);
  }
}

class PacksOwnedData extends DataClass implements Insertable<PacksOwnedData> {
  final String pack;
  const PacksOwnedData({required this.pack});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pack'] = Variable<String>(pack);
    return map;
  }

  PacksOwnedCompanion toCompanion(bool nullToAbsent) {
    return PacksOwnedCompanion(pack: Value(pack));
  }

  factory PacksOwnedData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PacksOwnedData(pack: serializer.fromJson<String>(json['pack']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'pack': serializer.toJson<String>(pack)};
  }

  PacksOwnedData copyWith({String? pack}) =>
      PacksOwnedData(pack: pack ?? this.pack);
  PacksOwnedData copyWithCompanion(PacksOwnedCompanion data) {
    return PacksOwnedData(
      pack: data.pack.present ? data.pack.value : this.pack,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PacksOwnedData(')
          ..write('pack: $pack')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => pack.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PacksOwnedData && other.pack == this.pack);
}

class PacksOwnedCompanion extends UpdateCompanion<PacksOwnedData> {
  final Value<String> pack;
  final Value<int> rowid;
  const PacksOwnedCompanion({
    this.pack = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PacksOwnedCompanion.insert({
    required String pack,
    this.rowid = const Value.absent(),
  }) : pack = Value(pack);
  static Insertable<PacksOwnedData> custom({
    Expression<String>? pack,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (pack != null) 'pack': pack,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PacksOwnedCompanion copyWith({Value<String>? pack, Value<int>? rowid}) {
    return PacksOwnedCompanion(
      pack: pack ?? this.pack,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pack.present) {
      map['pack'] = Variable<String>(pack.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PacksOwnedCompanion(')
          ..write('pack: $pack, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CosmeticsEquippedTable extends CosmeticsEquipped
    with TableInfo<$CosmeticsEquippedTable, CosmeticsEquippedData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CosmeticsEquippedTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _speciesMeta = const VerificationMeta(
    'species',
  );
  @override
  late final GeneratedColumn<int> species = GeneratedColumn<int>(
    'species',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<String> slot = GeneratedColumn<String>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [species, slot, itemId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cosmetics_equipped';
  @override
  VerificationContext validateIntegrity(
    Insertable<CosmeticsEquippedData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('species')) {
      context.handle(
        _speciesMeta,
        species.isAcceptableOrUnknown(data['species']!, _speciesMeta),
      );
    } else if (isInserting) {
      context.missing(_speciesMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {species, slot};
  @override
  CosmeticsEquippedData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CosmeticsEquippedData(
      species: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}species'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
    );
  }

  @override
  $CosmeticsEquippedTable createAlias(String alias) {
    return $CosmeticsEquippedTable(attachedDatabase, alias);
  }
}

class CosmeticsEquippedData extends DataClass
    implements Insertable<CosmeticsEquippedData> {
  final int species;
  final String slot;
  final String itemId;
  const CosmeticsEquippedData({
    required this.species,
    required this.slot,
    required this.itemId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['species'] = Variable<int>(species);
    map['slot'] = Variable<String>(slot);
    map['item_id'] = Variable<String>(itemId);
    return map;
  }

  CosmeticsEquippedCompanion toCompanion(bool nullToAbsent) {
    return CosmeticsEquippedCompanion(
      species: Value(species),
      slot: Value(slot),
      itemId: Value(itemId),
    );
  }

  factory CosmeticsEquippedData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CosmeticsEquippedData(
      species: serializer.fromJson<int>(json['species']),
      slot: serializer.fromJson<String>(json['slot']),
      itemId: serializer.fromJson<String>(json['itemId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'species': serializer.toJson<int>(species),
      'slot': serializer.toJson<String>(slot),
      'itemId': serializer.toJson<String>(itemId),
    };
  }

  CosmeticsEquippedData copyWith({
    int? species,
    String? slot,
    String? itemId,
  }) => CosmeticsEquippedData(
    species: species ?? this.species,
    slot: slot ?? this.slot,
    itemId: itemId ?? this.itemId,
  );
  CosmeticsEquippedData copyWithCompanion(CosmeticsEquippedCompanion data) {
    return CosmeticsEquippedData(
      species: data.species.present ? data.species.value : this.species,
      slot: data.slot.present ? data.slot.value : this.slot,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CosmeticsEquippedData(')
          ..write('species: $species, ')
          ..write('slot: $slot, ')
          ..write('itemId: $itemId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(species, slot, itemId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CosmeticsEquippedData &&
          other.species == this.species &&
          other.slot == this.slot &&
          other.itemId == this.itemId);
}

class CosmeticsEquippedCompanion
    extends UpdateCompanion<CosmeticsEquippedData> {
  final Value<int> species;
  final Value<String> slot;
  final Value<String> itemId;
  final Value<int> rowid;
  const CosmeticsEquippedCompanion({
    this.species = const Value.absent(),
    this.slot = const Value.absent(),
    this.itemId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CosmeticsEquippedCompanion.insert({
    required int species,
    required String slot,
    required String itemId,
    this.rowid = const Value.absent(),
  }) : species = Value(species),
       slot = Value(slot),
       itemId = Value(itemId);
  static Insertable<CosmeticsEquippedData> custom({
    Expression<int>? species,
    Expression<String>? slot,
    Expression<String>? itemId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (species != null) 'species': species,
      if (slot != null) 'slot': slot,
      if (itemId != null) 'item_id': itemId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CosmeticsEquippedCompanion copyWith({
    Value<int>? species,
    Value<String>? slot,
    Value<String>? itemId,
    Value<int>? rowid,
  }) {
    return CosmeticsEquippedCompanion(
      species: species ?? this.species,
      slot: slot ?? this.slot,
      itemId: itemId ?? this.itemId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (species.present) {
      map['species'] = Variable<int>(species.value);
    }
    if (slot.present) {
      map['slot'] = Variable<String>(slot.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CosmeticsEquippedCompanion(')
          ..write('species: $species, ')
          ..write('slot: $slot, ')
          ..write('itemId: $itemId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyResultsTable extends DailyResults
    with TableInfo<$DailyResultsTable, DailyResult> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyResultsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _puzzleIdMeta = const VerificationMeta(
    'puzzleId',
  );
  @override
  late final GeneratedColumn<String> puzzleId = GeneratedColumn<String>(
    'puzzle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _movesMeta = const VerificationMeta('moves');
  @override
  late final GeneratedColumn<int> moves = GeneratedColumn<int>(
    'moves',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _arrangementMeta = const VerificationMeta(
    'arrangement',
  );
  @override
  late final GeneratedColumn<String> arrangement = GeneratedColumn<String>(
    'arrangement',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    puzzleId,
    moves,
    durationMs,
    arrangement,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_results';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyResult> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('puzzle_id')) {
      context.handle(
        _puzzleIdMeta,
        puzzleId.isAcceptableOrUnknown(data['puzzle_id']!, _puzzleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_puzzleIdMeta);
    }
    if (data.containsKey('moves')) {
      context.handle(
        _movesMeta,
        moves.isAcceptableOrUnknown(data['moves']!, _movesMeta),
      );
    } else if (isInserting) {
      context.missing(_movesMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('arrangement')) {
      context.handle(
        _arrangementMeta,
        arrangement.isAcceptableOrUnknown(
          data['arrangement']!,
          _arrangementMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_arrangementMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {puzzleId};
  @override
  DailyResult map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyResult(
      puzzleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}puzzle_id'],
      )!,
      moves: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}moves'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      arrangement: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}arrangement'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
    );
  }

  @override
  $DailyResultsTable createAlias(String alias) {
    return $DailyResultsTable(attachedDatabase, alias);
  }
}

class DailyResult extends DataClass implements Insertable<DailyResult> {
  final String puzzleId;
  final int moves;
  final int durationMs;

  /// JSON `[[speciesIndex, bar], ...]` in completion order.
  final String arrangement;
  final DateTime completedAt;
  const DailyResult({
    required this.puzzleId,
    required this.moves,
    required this.durationMs,
    required this.arrangement,
    required this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['puzzle_id'] = Variable<String>(puzzleId);
    map['moves'] = Variable<int>(moves);
    map['duration_ms'] = Variable<int>(durationMs);
    map['arrangement'] = Variable<String>(arrangement);
    map['completed_at'] = Variable<DateTime>(completedAt);
    return map;
  }

  DailyResultsCompanion toCompanion(bool nullToAbsent) {
    return DailyResultsCompanion(
      puzzleId: Value(puzzleId),
      moves: Value(moves),
      durationMs: Value(durationMs),
      arrangement: Value(arrangement),
      completedAt: Value(completedAt),
    );
  }

  factory DailyResult.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyResult(
      puzzleId: serializer.fromJson<String>(json['puzzleId']),
      moves: serializer.fromJson<int>(json['moves']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      arrangement: serializer.fromJson<String>(json['arrangement']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'puzzleId': serializer.toJson<String>(puzzleId),
      'moves': serializer.toJson<int>(moves),
      'durationMs': serializer.toJson<int>(durationMs),
      'arrangement': serializer.toJson<String>(arrangement),
      'completedAt': serializer.toJson<DateTime>(completedAt),
    };
  }

  DailyResult copyWith({
    String? puzzleId,
    int? moves,
    int? durationMs,
    String? arrangement,
    DateTime? completedAt,
  }) => DailyResult(
    puzzleId: puzzleId ?? this.puzzleId,
    moves: moves ?? this.moves,
    durationMs: durationMs ?? this.durationMs,
    arrangement: arrangement ?? this.arrangement,
    completedAt: completedAt ?? this.completedAt,
  );
  DailyResult copyWithCompanion(DailyResultsCompanion data) {
    return DailyResult(
      puzzleId: data.puzzleId.present ? data.puzzleId.value : this.puzzleId,
      moves: data.moves.present ? data.moves.value : this.moves,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      arrangement: data.arrangement.present
          ? data.arrangement.value
          : this.arrangement,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyResult(')
          ..write('puzzleId: $puzzleId, ')
          ..write('moves: $moves, ')
          ..write('durationMs: $durationMs, ')
          ..write('arrangement: $arrangement, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(puzzleId, moves, durationMs, arrangement, completedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyResult &&
          other.puzzleId == this.puzzleId &&
          other.moves == this.moves &&
          other.durationMs == this.durationMs &&
          other.arrangement == this.arrangement &&
          other.completedAt == this.completedAt);
}

class DailyResultsCompanion extends UpdateCompanion<DailyResult> {
  final Value<String> puzzleId;
  final Value<int> moves;
  final Value<int> durationMs;
  final Value<String> arrangement;
  final Value<DateTime> completedAt;
  final Value<int> rowid;
  const DailyResultsCompanion({
    this.puzzleId = const Value.absent(),
    this.moves = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.arrangement = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyResultsCompanion.insert({
    required String puzzleId,
    required int moves,
    required int durationMs,
    required String arrangement,
    required DateTime completedAt,
    this.rowid = const Value.absent(),
  }) : puzzleId = Value(puzzleId),
       moves = Value(moves),
       durationMs = Value(durationMs),
       arrangement = Value(arrangement),
       completedAt = Value(completedAt);
  static Insertable<DailyResult> custom({
    Expression<String>? puzzleId,
    Expression<int>? moves,
    Expression<int>? durationMs,
    Expression<String>? arrangement,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (puzzleId != null) 'puzzle_id': puzzleId,
      if (moves != null) 'moves': moves,
      if (durationMs != null) 'duration_ms': durationMs,
      if (arrangement != null) 'arrangement': arrangement,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyResultsCompanion copyWith({
    Value<String>? puzzleId,
    Value<int>? moves,
    Value<int>? durationMs,
    Value<String>? arrangement,
    Value<DateTime>? completedAt,
    Value<int>? rowid,
  }) {
    return DailyResultsCompanion(
      puzzleId: puzzleId ?? this.puzzleId,
      moves: moves ?? this.moves,
      durationMs: durationMs ?? this.durationMs,
      arrangement: arrangement ?? this.arrangement,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (puzzleId.present) {
      map['puzzle_id'] = Variable<String>(puzzleId.value);
    }
    if (moves.present) {
      map['moves'] = Variable<int>(moves.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (arrangement.present) {
      map['arrangement'] = Variable<String>(arrangement.value);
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
    return (StringBuffer('DailyResultsCompanion(')
          ..write('puzzleId: $puzzleId, ')
          ..write('moves: $moves, ')
          ..write('durationMs: $durationMs, ')
          ..write('arrangement: $arrangement, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HintAllowanceTable extends HintAllowance
    with TableInfo<$HintAllowanceTable, HintAllowanceData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HintAllowanceTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usedMeta = const VerificationMeta('used');
  @override
  late final GeneratedColumn<int> used = GeneratedColumn<int>(
    'used',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [date, used];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hint_allowance';
  @override
  VerificationContext validateIntegrity(
    Insertable<HintAllowanceData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('used')) {
      context.handle(
        _usedMeta,
        used.isAcceptableOrUnknown(data['used']!, _usedMeta),
      );
    } else if (isInserting) {
      context.missing(_usedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  HintAllowanceData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HintAllowanceData(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      used: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}used'],
      )!,
    );
  }

  @override
  $HintAllowanceTable createAlias(String alias) {
    return $HintAllowanceTable(attachedDatabase, alias);
  }
}

class HintAllowanceData extends DataClass
    implements Insertable<HintAllowanceData> {
  final String date;
  final int used;
  const HintAllowanceData({required this.date, required this.used});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<String>(date);
    map['used'] = Variable<int>(used);
    return map;
  }

  HintAllowanceCompanion toCompanion(bool nullToAbsent) {
    return HintAllowanceCompanion(date: Value(date), used: Value(used));
  }

  factory HintAllowanceData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HintAllowanceData(
      date: serializer.fromJson<String>(json['date']),
      used: serializer.fromJson<int>(json['used']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<String>(date),
      'used': serializer.toJson<int>(used),
    };
  }

  HintAllowanceData copyWith({String? date, int? used}) =>
      HintAllowanceData(date: date ?? this.date, used: used ?? this.used);
  HintAllowanceData copyWithCompanion(HintAllowanceCompanion data) {
    return HintAllowanceData(
      date: data.date.present ? data.date.value : this.date,
      used: data.used.present ? data.used.value : this.used,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HintAllowanceData(')
          ..write('date: $date, ')
          ..write('used: $used')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(date, used);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HintAllowanceData &&
          other.date == this.date &&
          other.used == this.used);
}

class HintAllowanceCompanion extends UpdateCompanion<HintAllowanceData> {
  final Value<String> date;
  final Value<int> used;
  final Value<int> rowid;
  const HintAllowanceCompanion({
    this.date = const Value.absent(),
    this.used = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HintAllowanceCompanion.insert({
    required String date,
    required int used,
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       used = Value(used);
  static Insertable<HintAllowanceData> custom({
    Expression<String>? date,
    Expression<int>? used,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (used != null) 'used': used,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HintAllowanceCompanion copyWith({
    Value<String>? date,
    Value<int>? used,
    Value<int>? rowid,
  }) {
    return HintAllowanceCompanion(
      date: date ?? this.date,
      used: used ?? this.used,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (used.present) {
      map['used'] = Variable<int>(used.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HintAllowanceCompanion(')
          ..write('date: $date, ')
          ..write('used: $used, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GiftsTable extends Gifts with TableInfo<$GiftsTable, Gift> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GiftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gifts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Gift> instance, {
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Gift map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Gift(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
    );
  }

  @override
  $GiftsTable createAlias(String alias) {
    return $GiftsTable(attachedDatabase, alias);
  }
}

class Gift extends DataClass implements Insertable<Gift> {
  final String key;
  const Gift({required this.key});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    return map;
  }

  GiftsCompanion toCompanion(bool nullToAbsent) {
    return GiftsCompanion(key: Value(key));
  }

  factory Gift.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Gift(key: serializer.fromJson<String>(json['key']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'key': serializer.toJson<String>(key)};
  }

  Gift copyWith({String? key}) => Gift(key: key ?? this.key);
  Gift copyWithCompanion(GiftsCompanion data) {
    return Gift(key: data.key.present ? data.key.value : this.key);
  }

  @override
  String toString() {
    return (StringBuffer('Gift(')
          ..write('key: $key')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => key.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Gift && other.key == this.key);
}

class GiftsCompanion extends UpdateCompanion<Gift> {
  final Value<String> key;
  final Value<int> rowid;
  const GiftsCompanion({
    this.key = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GiftsCompanion.insert({
    required String key,
    this.rowid = const Value.absent(),
  }) : key = Value(key);
  static Insertable<Gift> custom({
    Expression<String>? key,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GiftsCompanion copyWith({Value<String>? key, Value<int>? rowid}) {
    return GiftsCompanion(key: key ?? this.key, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GiftsCompanion(')
          ..write('key: $key, ')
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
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
  @override
  List<GeneratedColumn> get $columns => [id, kind, payload, createdAt];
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
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncOutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxData extends DataClass implements Insertable<SyncOutboxData> {
  final int id;
  final String kind;
  final String payload;
  final DateTime createdAt;
  const SyncOutboxData({
    required this.id,
    required this.kind,
    required this.payload,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      id: Value(id),
      kind: Value(kind),
      payload: Value(payload),
      createdAt: Value(createdAt),
    );
  }

  factory SyncOutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxData(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SyncOutboxData copyWith({
    int? id,
    String? kind,
    String? payload,
    DateTime? createdAt,
  }) => SyncOutboxData(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
  );
  SyncOutboxData copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxData(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxData(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, payload, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxData &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxData> {
  final Value<int> id;
  final Value<String> kind;
  final Value<String> payload;
  final Value<DateTime> createdAt;
  const SyncOutboxCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required String payload,
    required DateTime createdAt,
  }) : kind = Value(kind),
       payload = Value(payload),
       createdAt = Value(createdAt);
  static Insertable<SyncOutboxData> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SyncOutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<String>? payload,
    Value<DateTime>? createdAt,
  }) {
    return SyncOutboxCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $EntitlementsTable extends Entitlements
    with TableInfo<$EntitlementsTable, Entitlement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntitlementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _grantedAtMeta = const VerificationMeta(
    'grantedAt',
  );
  @override
  late final GeneratedColumn<DateTime> grantedAt = GeneratedColumn<DateTime>(
    'granted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [productId, grantedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entitlements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Entitlement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('granted_at')) {
      context.handle(
        _grantedAtMeta,
        grantedAt.isAcceptableOrUnknown(data['granted_at']!, _grantedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_grantedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {productId};
  @override
  Entitlement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Entitlement(
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      grantedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}granted_at'],
      )!,
    );
  }

  @override
  $EntitlementsTable createAlias(String alias) {
    return $EntitlementsTable(attachedDatabase, alias);
  }
}

class Entitlement extends DataClass implements Insertable<Entitlement> {
  final String productId;
  final DateTime grantedAt;
  const Entitlement({required this.productId, required this.grantedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['product_id'] = Variable<String>(productId);
    map['granted_at'] = Variable<DateTime>(grantedAt);
    return map;
  }

  EntitlementsCompanion toCompanion(bool nullToAbsent) {
    return EntitlementsCompanion(
      productId: Value(productId),
      grantedAt: Value(grantedAt),
    );
  }

  factory Entitlement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Entitlement(
      productId: serializer.fromJson<String>(json['productId']),
      grantedAt: serializer.fromJson<DateTime>(json['grantedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'productId': serializer.toJson<String>(productId),
      'grantedAt': serializer.toJson<DateTime>(grantedAt),
    };
  }

  Entitlement copyWith({String? productId, DateTime? grantedAt}) => Entitlement(
    productId: productId ?? this.productId,
    grantedAt: grantedAt ?? this.grantedAt,
  );
  Entitlement copyWithCompanion(EntitlementsCompanion data) {
    return Entitlement(
      productId: data.productId.present ? data.productId.value : this.productId,
      grantedAt: data.grantedAt.present ? data.grantedAt.value : this.grantedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Entitlement(')
          ..write('productId: $productId, ')
          ..write('grantedAt: $grantedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(productId, grantedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Entitlement &&
          other.productId == this.productId &&
          other.grantedAt == this.grantedAt);
}

class EntitlementsCompanion extends UpdateCompanion<Entitlement> {
  final Value<String> productId;
  final Value<DateTime> grantedAt;
  final Value<int> rowid;
  const EntitlementsCompanion({
    this.productId = const Value.absent(),
    this.grantedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntitlementsCompanion.insert({
    required String productId,
    required DateTime grantedAt,
    this.rowid = const Value.absent(),
  }) : productId = Value(productId),
       grantedAt = Value(grantedAt);
  static Insertable<Entitlement> custom({
    Expression<String>? productId,
    Expression<DateTime>? grantedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (productId != null) 'product_id': productId,
      if (grantedAt != null) 'granted_at': grantedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntitlementsCompanion copyWith({
    Value<String>? productId,
    Value<DateTime>? grantedAt,
    Value<int>? rowid,
  }) {
    return EntitlementsCompanion(
      productId: productId ?? this.productId,
      grantedAt: grantedAt ?? this.grantedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (grantedAt.present) {
      map['granted_at'] = Variable<DateTime>(grantedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntitlementsCompanion(')
          ..write('productId: $productId, ')
          ..write('grantedAt: $grantedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SettingsEntriesTable settingsEntries = $SettingsEntriesTable(
    this,
  );
  late final $MetaTable meta = $MetaTable(this);
  late final $LevelProgressTable levelProgress = $LevelProgressTable(this);
  late final $FeatherLedgerTable featherLedger = $FeatherLedgerTable(this);
  late final $BirdbookTable birdbook = $BirdbookTable(this);
  late final $CosmeticsOwnedTable cosmeticsOwned = $CosmeticsOwnedTable(this);
  late final $PacksOwnedTable packsOwned = $PacksOwnedTable(this);
  late final $CosmeticsEquippedTable cosmeticsEquipped =
      $CosmeticsEquippedTable(this);
  late final $DailyResultsTable dailyResults = $DailyResultsTable(this);
  late final $HintAllowanceTable hintAllowance = $HintAllowanceTable(this);
  late final $GiftsTable gifts = $GiftsTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  late final $EntitlementsTable entitlements = $EntitlementsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    settingsEntries,
    meta,
    levelProgress,
    featherLedger,
    birdbook,
    cosmeticsOwned,
    packsOwned,
    cosmeticsEquipped,
    dailyResults,
    hintAllowance,
    gifts,
    syncOutbox,
    entitlements,
  ];
}

typedef $$SettingsEntriesTableCreateCompanionBuilder =
    SettingsEntriesCompanion Function({
      required String key,
      required String value,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$SettingsEntriesTableUpdateCompanionBuilder =
    SettingsEntriesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$SettingsEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsEntriesTable> {
  $$SettingsEntriesTableFilterComposer({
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

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsEntriesTable> {
  $$SettingsEntriesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsEntriesTable> {
  $$SettingsEntriesTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SettingsEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsEntriesTable,
          SettingsEntry,
          $$SettingsEntriesTableFilterComposer,
          $$SettingsEntriesTableOrderingComposer,
          $$SettingsEntriesTableAnnotationComposer,
          $$SettingsEntriesTableCreateCompanionBuilder,
          $$SettingsEntriesTableUpdateCompanionBuilder,
          (
            SettingsEntry,
            BaseReferences<_$AppDatabase, $SettingsEntriesTable, SettingsEntry>,
          ),
          SettingsEntry,
          PrefetchHooks Function()
        > {
  $$SettingsEntriesTableTableManager(
    _$AppDatabase db,
    $SettingsEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsEntriesCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SettingsEntriesCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsEntriesTable, SettingsEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SettingsEntriesTable,
                    SettingsEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsEntriesTable,
      SettingsEntry,
      $$SettingsEntriesTableFilterComposer,
      $$SettingsEntriesTableOrderingComposer,
      $$SettingsEntriesTableAnnotationComposer,
      $$SettingsEntriesTableCreateCompanionBuilder,
      $$SettingsEntriesTableUpdateCompanionBuilder,
      (
        SettingsEntry,
        BaseReferences<_$AppDatabase, $SettingsEntriesTable, SettingsEntry>,
      ),
      SettingsEntry,
      PrefetchHooks Function()
    >;
typedef $$MetaTableCreateCompanionBuilder = MetaCompanion Function({
  required String key,
  required int value,
  Value<int> rowid,
});
typedef $$MetaTableUpdateCompanionBuilder = MetaCompanion Function({
  Value<String> key,
  Value<int> value,
  Value<int> rowid,
});

class $$MetaTableFilterComposer extends Composer<_$AppDatabase, $MetaTable> {
  $$MetaTableFilterComposer({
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

  ColumnFilters<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MetaTableOrderingComposer extends Composer<_$AppDatabase, $MetaTable> {
  $$MetaTableOrderingComposer({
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

  ColumnOrderings<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $MetaTable> {
  $$MetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$MetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MetaTable,
          MetaData,
          $$MetaTableFilterComposer,
          $$MetaTableOrderingComposer,
          $$MetaTableAnnotationComposer,
          $$MetaTableCreateCompanionBuilder,
          $$MetaTableUpdateCompanionBuilder,
          (MetaData, BaseReferences<_$AppDatabase, $MetaTable, MetaData>),
          MetaData,
          PrefetchHooks Function()
        > {
  $$MetaTableTableManager(_$AppDatabase db, $MetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<int> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => MetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required int value,
            Value<int> rowid = const Value.absent(),
          }) => MetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MetaTable, MetaData>(table),
                  BaseReferences<_$AppDatabase, $MetaTable, MetaData>(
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

typedef $$MetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MetaTable,
      MetaData,
      $$MetaTableFilterComposer,
      $$MetaTableOrderingComposer,
      $$MetaTableAnnotationComposer,
      $$MetaTableCreateCompanionBuilder,
      $$MetaTableUpdateCompanionBuilder,
      (MetaData, BaseReferences<_$AppDatabase, $MetaTable, MetaData>),
      MetaData,
      PrefetchHooks Function()
    >;
typedef $$LevelProgressTableCreateCompanionBuilder =
    LevelProgressCompanion Function({
      Value<int> levelId,
      required int stars,
      required int bestMoves,
      required int levelSetVersion,
      required DateTime updatedAt,
    });
typedef $$LevelProgressTableUpdateCompanionBuilder =
    LevelProgressCompanion Function({
      Value<int> levelId,
      Value<int> stars,
      Value<int> bestMoves,
      Value<int> levelSetVersion,
      Value<DateTime> updatedAt,
    });

class $$LevelProgressTableFilterComposer
    extends Composer<_$AppDatabase, $LevelProgressTable> {
  $$LevelProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestMoves => $composableBuilder(
    column: $table.bestMoves,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get levelSetVersion => $composableBuilder(
    column: $table.levelSetVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LevelProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $LevelProgressTable> {
  $$LevelProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestMoves => $composableBuilder(
    column: $table.bestMoves,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get levelSetVersion => $composableBuilder(
    column: $table.levelSetVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LevelProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $LevelProgressTable> {
  $$LevelProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get levelId =>
      $composableBuilder(column: $table.levelId, builder: (column) => column);

  GeneratedColumn<int> get stars =>
      $composableBuilder(column: $table.stars, builder: (column) => column);

  GeneratedColumn<int> get bestMoves =>
      $composableBuilder(column: $table.bestMoves, builder: (column) => column);

  GeneratedColumn<int> get levelSetVersion => $composableBuilder(
    column: $table.levelSetVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LevelProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LevelProgressTable,
          LevelProgressData,
          $$LevelProgressTableFilterComposer,
          $$LevelProgressTableOrderingComposer,
          $$LevelProgressTableAnnotationComposer,
          $$LevelProgressTableCreateCompanionBuilder,
          $$LevelProgressTableUpdateCompanionBuilder,
          (
            LevelProgressData,
            BaseReferences<
              _$AppDatabase,
              $LevelProgressTable,
              LevelProgressData
            >,
          ),
          LevelProgressData,
          PrefetchHooks Function()
        > {
  $$LevelProgressTableTableManager(_$AppDatabase db, $LevelProgressTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LevelProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LevelProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LevelProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> levelId = const Value.absent(),
                Value<int> stars = const Value.absent(),
                Value<int> bestMoves = const Value.absent(),
                Value<int> levelSetVersion = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LevelProgressCompanion(
                levelId: levelId,
                stars: stars,
                bestMoves: bestMoves,
                levelSetVersion: levelSetVersion,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> levelId = const Value.absent(),
                required int stars,
                required int bestMoves,
                required int levelSetVersion,
                required DateTime updatedAt,
              }) => LevelProgressCompanion.insert(
                levelId: levelId,
                stars: stars,
                bestMoves: bestMoves,
                levelSetVersion: levelSetVersion,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LevelProgressTable, LevelProgressData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LevelProgressTable,
                    LevelProgressData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LevelProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LevelProgressTable,
      LevelProgressData,
      $$LevelProgressTableFilterComposer,
      $$LevelProgressTableOrderingComposer,
      $$LevelProgressTableAnnotationComposer,
      $$LevelProgressTableCreateCompanionBuilder,
      $$LevelProgressTableUpdateCompanionBuilder,
      (
        LevelProgressData,
        BaseReferences<_$AppDatabase, $LevelProgressTable, LevelProgressData>,
      ),
      LevelProgressData,
      PrefetchHooks Function()
    >;
typedef $$FeatherLedgerTableCreateCompanionBuilder =
    FeatherLedgerCompanion Function({
      Value<int> id,
      required int delta,
      required String reason,
      Value<String?> ref,
      required DateTime at,
    });
typedef $$FeatherLedgerTableUpdateCompanionBuilder =
    FeatherLedgerCompanion Function({
      Value<int> id,
      Value<int> delta,
      Value<String> reason,
      Value<String?> ref,
      Value<DateTime> at,
    });

class $$FeatherLedgerTableFilterComposer
    extends Composer<_$AppDatabase, $FeatherLedgerTable> {
  $$FeatherLedgerTableFilterComposer({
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

  ColumnFilters<int> get delta => $composableBuilder(
    column: $table.delta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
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

class $$FeatherLedgerTableOrderingComposer
    extends Composer<_$AppDatabase, $FeatherLedgerTable> {
  $$FeatherLedgerTableOrderingComposer({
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

  ColumnOrderings<int> get delta => $composableBuilder(
    column: $table.delta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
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

class $$FeatherLedgerTableAnnotationComposer
    extends Composer<_$AppDatabase, $FeatherLedgerTable> {
  $$FeatherLedgerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get delta =>
      $composableBuilder(column: $table.delta, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get ref =>
      $composableBuilder(column: $table.ref, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$FeatherLedgerTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FeatherLedgerTable,
          FeatherLedgerData,
          $$FeatherLedgerTableFilterComposer,
          $$FeatherLedgerTableOrderingComposer,
          $$FeatherLedgerTableAnnotationComposer,
          $$FeatherLedgerTableCreateCompanionBuilder,
          $$FeatherLedgerTableUpdateCompanionBuilder,
          (
            FeatherLedgerData,
            BaseReferences<
              _$AppDatabase,
              $FeatherLedgerTable,
              FeatherLedgerData
            >,
          ),
          FeatherLedgerData,
          PrefetchHooks Function()
        > {
  $$FeatherLedgerTableTableManager(_$AppDatabase db, $FeatherLedgerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeatherLedgerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeatherLedgerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeatherLedgerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> delta = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String?> ref = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
              }) => FeatherLedgerCompanion(
                id: id,
                delta: delta,
                reason: reason,
                ref: ref,
                at: at,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int delta,
                required String reason,
                Value<String?> ref = const Value.absent(),
                required DateTime at,
              }) => FeatherLedgerCompanion.insert(
                id: id,
                delta: delta,
                reason: reason,
                ref: ref,
                at: at,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FeatherLedgerTable, FeatherLedgerData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FeatherLedgerTable,
                    FeatherLedgerData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FeatherLedgerTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FeatherLedgerTable,
      FeatherLedgerData,
      $$FeatherLedgerTableFilterComposer,
      $$FeatherLedgerTableOrderingComposer,
      $$FeatherLedgerTableAnnotationComposer,
      $$FeatherLedgerTableCreateCompanionBuilder,
      $$FeatherLedgerTableUpdateCompanionBuilder,
      (
        FeatherLedgerData,
        BaseReferences<_$AppDatabase, $FeatherLedgerTable, FeatherLedgerData>,
      ),
      FeatherLedgerData,
      PrefetchHooks Function()
    >;
typedef $$BirdbookTableCreateCompanionBuilder = BirdbookCompanion Function({
  Value<int> species,
  required DateTime discoveredAt,
});
typedef $$BirdbookTableUpdateCompanionBuilder = BirdbookCompanion Function({
  Value<int> species,
  Value<DateTime> discoveredAt,
});

class $$BirdbookTableFilterComposer
    extends Composer<_$AppDatabase, $BirdbookTable> {
  $$BirdbookTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get discoveredAt => $composableBuilder(
    column: $table.discoveredAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BirdbookTableOrderingComposer
    extends Composer<_$AppDatabase, $BirdbookTable> {
  $$BirdbookTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get discoveredAt => $composableBuilder(
    column: $table.discoveredAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BirdbookTableAnnotationComposer
    extends Composer<_$AppDatabase, $BirdbookTable> {
  $$BirdbookTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get species =>
      $composableBuilder(column: $table.species, builder: (column) => column);

  GeneratedColumn<DateTime> get discoveredAt => $composableBuilder(
    column: $table.discoveredAt,
    builder: (column) => column,
  );
}

class $$BirdbookTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BirdbookTable,
          BirdbookData,
          $$BirdbookTableFilterComposer,
          $$BirdbookTableOrderingComposer,
          $$BirdbookTableAnnotationComposer,
          $$BirdbookTableCreateCompanionBuilder,
          $$BirdbookTableUpdateCompanionBuilder,
          (
            BirdbookData,
            BaseReferences<_$AppDatabase, $BirdbookTable, BirdbookData>,
          ),
          BirdbookData,
          PrefetchHooks Function()
        > {
  $$BirdbookTableTableManager(_$AppDatabase db, $BirdbookTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BirdbookTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BirdbookTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BirdbookTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> species = const Value.absent(),
            Value<DateTime> discoveredAt = const Value.absent(),
          }) => BirdbookCompanion(species: species, discoveredAt: discoveredAt),
          createCompanionCallback:
              ({
                Value<int> species = const Value.absent(),
                required DateTime discoveredAt,
              }) => BirdbookCompanion.insert(
                species: species,
                discoveredAt: discoveredAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BirdbookTable, BirdbookData>(table),
                  BaseReferences<_$AppDatabase, $BirdbookTable, BirdbookData>(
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

typedef $$BirdbookTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BirdbookTable,
      BirdbookData,
      $$BirdbookTableFilterComposer,
      $$BirdbookTableOrderingComposer,
      $$BirdbookTableAnnotationComposer,
      $$BirdbookTableCreateCompanionBuilder,
      $$BirdbookTableUpdateCompanionBuilder,
      (
        BirdbookData,
        BaseReferences<_$AppDatabase, $BirdbookTable, BirdbookData>,
      ),
      BirdbookData,
      PrefetchHooks Function()
    >;
typedef $$CosmeticsOwnedTableCreateCompanionBuilder =
    CosmeticsOwnedCompanion Function({
      required String itemId,
      Value<int> rowid,
    });
typedef $$CosmeticsOwnedTableUpdateCompanionBuilder =
    CosmeticsOwnedCompanion Function({Value<String> itemId, Value<int> rowid});

class $$CosmeticsOwnedTableFilterComposer
    extends Composer<_$AppDatabase, $CosmeticsOwnedTable> {
  $$CosmeticsOwnedTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CosmeticsOwnedTableOrderingComposer
    extends Composer<_$AppDatabase, $CosmeticsOwnedTable> {
  $$CosmeticsOwnedTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CosmeticsOwnedTableAnnotationComposer
    extends Composer<_$AppDatabase, $CosmeticsOwnedTable> {
  $$CosmeticsOwnedTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);
}

class $$CosmeticsOwnedTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CosmeticsOwnedTable,
          CosmeticsOwnedData,
          $$CosmeticsOwnedTableFilterComposer,
          $$CosmeticsOwnedTableOrderingComposer,
          $$CosmeticsOwnedTableAnnotationComposer,
          $$CosmeticsOwnedTableCreateCompanionBuilder,
          $$CosmeticsOwnedTableUpdateCompanionBuilder,
          (
            CosmeticsOwnedData,
            BaseReferences<
              _$AppDatabase,
              $CosmeticsOwnedTable,
              CosmeticsOwnedData
            >,
          ),
          CosmeticsOwnedData,
          PrefetchHooks Function()
        > {
  $$CosmeticsOwnedTableTableManager(
    _$AppDatabase db,
    $CosmeticsOwnedTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CosmeticsOwnedTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CosmeticsOwnedTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CosmeticsOwnedTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> itemId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => CosmeticsOwnedCompanion(itemId: itemId, rowid: rowid),
          createCompanionCallback: ({
            required String itemId,
            Value<int> rowid = const Value.absent(),
          }) => CosmeticsOwnedCompanion.insert(itemId: itemId, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CosmeticsOwnedTable, CosmeticsOwnedData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CosmeticsOwnedTable,
                    CosmeticsOwnedData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CosmeticsOwnedTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CosmeticsOwnedTable,
      CosmeticsOwnedData,
      $$CosmeticsOwnedTableFilterComposer,
      $$CosmeticsOwnedTableOrderingComposer,
      $$CosmeticsOwnedTableAnnotationComposer,
      $$CosmeticsOwnedTableCreateCompanionBuilder,
      $$CosmeticsOwnedTableUpdateCompanionBuilder,
      (
        CosmeticsOwnedData,
        BaseReferences<_$AppDatabase, $CosmeticsOwnedTable, CosmeticsOwnedData>,
      ),
      CosmeticsOwnedData,
      PrefetchHooks Function()
    >;
typedef $$PacksOwnedTableCreateCompanionBuilder = PacksOwnedCompanion Function({
  required String pack,
  Value<int> rowid,
});
typedef $$PacksOwnedTableUpdateCompanionBuilder = PacksOwnedCompanion Function({
  Value<String> pack,
  Value<int> rowid,
});

class $$PacksOwnedTableFilterComposer
    extends Composer<_$AppDatabase, $PacksOwnedTable> {
  $$PacksOwnedTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get pack => $composableBuilder(
    column: $table.pack,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PacksOwnedTableOrderingComposer
    extends Composer<_$AppDatabase, $PacksOwnedTable> {
  $$PacksOwnedTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get pack => $composableBuilder(
    column: $table.pack,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PacksOwnedTableAnnotationComposer
    extends Composer<_$AppDatabase, $PacksOwnedTable> {
  $$PacksOwnedTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get pack =>
      $composableBuilder(column: $table.pack, builder: (column) => column);
}

class $$PacksOwnedTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PacksOwnedTable,
          PacksOwnedData,
          $$PacksOwnedTableFilterComposer,
          $$PacksOwnedTableOrderingComposer,
          $$PacksOwnedTableAnnotationComposer,
          $$PacksOwnedTableCreateCompanionBuilder,
          $$PacksOwnedTableUpdateCompanionBuilder,
          (
            PacksOwnedData,
            BaseReferences<_$AppDatabase, $PacksOwnedTable, PacksOwnedData>,
          ),
          PacksOwnedData,
          PrefetchHooks Function()
        > {
  $$PacksOwnedTableTableManager(_$AppDatabase db, $PacksOwnedTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PacksOwnedTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PacksOwnedTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PacksOwnedTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> pack = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PacksOwnedCompanion(pack: pack, rowid: rowid),
          createCompanionCallback: ({
            required String pack,
            Value<int> rowid = const Value.absent(),
          }) => PacksOwnedCompanion.insert(pack: pack, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PacksOwnedTable, PacksOwnedData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PacksOwnedTable,
                    PacksOwnedData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PacksOwnedTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PacksOwnedTable,
      PacksOwnedData,
      $$PacksOwnedTableFilterComposer,
      $$PacksOwnedTableOrderingComposer,
      $$PacksOwnedTableAnnotationComposer,
      $$PacksOwnedTableCreateCompanionBuilder,
      $$PacksOwnedTableUpdateCompanionBuilder,
      (
        PacksOwnedData,
        BaseReferences<_$AppDatabase, $PacksOwnedTable, PacksOwnedData>,
      ),
      PacksOwnedData,
      PrefetchHooks Function()
    >;
typedef $$CosmeticsEquippedTableCreateCompanionBuilder =
    CosmeticsEquippedCompanion Function({
      required int species,
      required String slot,
      required String itemId,
      Value<int> rowid,
    });
typedef $$CosmeticsEquippedTableUpdateCompanionBuilder =
    CosmeticsEquippedCompanion Function({
      Value<int> species,
      Value<String> slot,
      Value<String> itemId,
      Value<int> rowid,
    });

class $$CosmeticsEquippedTableFilterComposer
    extends Composer<_$AppDatabase, $CosmeticsEquippedTable> {
  $$CosmeticsEquippedTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CosmeticsEquippedTableOrderingComposer
    extends Composer<_$AppDatabase, $CosmeticsEquippedTable> {
  $$CosmeticsEquippedTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CosmeticsEquippedTableAnnotationComposer
    extends Composer<_$AppDatabase, $CosmeticsEquippedTable> {
  $$CosmeticsEquippedTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get species =>
      $composableBuilder(column: $table.species, builder: (column) => column);

  GeneratedColumn<String> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);
}

class $$CosmeticsEquippedTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CosmeticsEquippedTable,
          CosmeticsEquippedData,
          $$CosmeticsEquippedTableFilterComposer,
          $$CosmeticsEquippedTableOrderingComposer,
          $$CosmeticsEquippedTableAnnotationComposer,
          $$CosmeticsEquippedTableCreateCompanionBuilder,
          $$CosmeticsEquippedTableUpdateCompanionBuilder,
          (
            CosmeticsEquippedData,
            BaseReferences<
              _$AppDatabase,
              $CosmeticsEquippedTable,
              CosmeticsEquippedData
            >,
          ),
          CosmeticsEquippedData,
          PrefetchHooks Function()
        > {
  $$CosmeticsEquippedTableTableManager(
    _$AppDatabase db,
    $CosmeticsEquippedTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CosmeticsEquippedTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CosmeticsEquippedTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CosmeticsEquippedTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> species = const Value.absent(),
                Value<String> slot = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CosmeticsEquippedCompanion(
                species: species,
                slot: slot,
                itemId: itemId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int species,
                required String slot,
                required String itemId,
                Value<int> rowid = const Value.absent(),
              }) => CosmeticsEquippedCompanion.insert(
                species: species,
                slot: slot,
                itemId: itemId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CosmeticsEquippedTable, CosmeticsEquippedData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CosmeticsEquippedTable,
                    CosmeticsEquippedData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CosmeticsEquippedTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CosmeticsEquippedTable,
      CosmeticsEquippedData,
      $$CosmeticsEquippedTableFilterComposer,
      $$CosmeticsEquippedTableOrderingComposer,
      $$CosmeticsEquippedTableAnnotationComposer,
      $$CosmeticsEquippedTableCreateCompanionBuilder,
      $$CosmeticsEquippedTableUpdateCompanionBuilder,
      (
        CosmeticsEquippedData,
        BaseReferences<
          _$AppDatabase,
          $CosmeticsEquippedTable,
          CosmeticsEquippedData
        >,
      ),
      CosmeticsEquippedData,
      PrefetchHooks Function()
    >;
typedef $$DailyResultsTableCreateCompanionBuilder =
    DailyResultsCompanion Function({
      required String puzzleId,
      required int moves,
      required int durationMs,
      required String arrangement,
      required DateTime completedAt,
      Value<int> rowid,
    });
typedef $$DailyResultsTableUpdateCompanionBuilder =
    DailyResultsCompanion Function({
      Value<String> puzzleId,
      Value<int> moves,
      Value<int> durationMs,
      Value<String> arrangement,
      Value<DateTime> completedAt,
      Value<int> rowid,
    });

class $$DailyResultsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyResultsTable> {
  $$DailyResultsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get puzzleId => $composableBuilder(
    column: $table.puzzleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get moves => $composableBuilder(
    column: $table.moves,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get arrangement => $composableBuilder(
    column: $table.arrangement,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyResultsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyResultsTable> {
  $$DailyResultsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get puzzleId => $composableBuilder(
    column: $table.puzzleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get moves => $composableBuilder(
    column: $table.moves,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get arrangement => $composableBuilder(
    column: $table.arrangement,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyResultsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyResultsTable> {
  $$DailyResultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get puzzleId =>
      $composableBuilder(column: $table.puzzleId, builder: (column) => column);

  GeneratedColumn<int> get moves =>
      $composableBuilder(column: $table.moves, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get arrangement => $composableBuilder(
    column: $table.arrangement,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$DailyResultsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyResultsTable,
          DailyResult,
          $$DailyResultsTableFilterComposer,
          $$DailyResultsTableOrderingComposer,
          $$DailyResultsTableAnnotationComposer,
          $$DailyResultsTableCreateCompanionBuilder,
          $$DailyResultsTableUpdateCompanionBuilder,
          (
            DailyResult,
            BaseReferences<_$AppDatabase, $DailyResultsTable, DailyResult>,
          ),
          DailyResult,
          PrefetchHooks Function()
        > {
  $$DailyResultsTableTableManager(_$AppDatabase db, $DailyResultsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyResultsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyResultsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyResultsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> puzzleId = const Value.absent(),
                Value<int> moves = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<String> arrangement = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyResultsCompanion(
                puzzleId: puzzleId,
                moves: moves,
                durationMs: durationMs,
                arrangement: arrangement,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String puzzleId,
                required int moves,
                required int durationMs,
                required String arrangement,
                required DateTime completedAt,
                Value<int> rowid = const Value.absent(),
              }) => DailyResultsCompanion.insert(
                puzzleId: puzzleId,
                moves: moves,
                durationMs: durationMs,
                arrangement: arrangement,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyResultsTable, DailyResult>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyResultsTable,
                    DailyResult
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyResultsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyResultsTable,
      DailyResult,
      $$DailyResultsTableFilterComposer,
      $$DailyResultsTableOrderingComposer,
      $$DailyResultsTableAnnotationComposer,
      $$DailyResultsTableCreateCompanionBuilder,
      $$DailyResultsTableUpdateCompanionBuilder,
      (
        DailyResult,
        BaseReferences<_$AppDatabase, $DailyResultsTable, DailyResult>,
      ),
      DailyResult,
      PrefetchHooks Function()
    >;
typedef $$HintAllowanceTableCreateCompanionBuilder =
    HintAllowanceCompanion Function({
      required String date,
      required int used,
      Value<int> rowid,
    });
typedef $$HintAllowanceTableUpdateCompanionBuilder =
    HintAllowanceCompanion Function({
      Value<String> date,
      Value<int> used,
      Value<int> rowid,
    });

class $$HintAllowanceTableFilterComposer
    extends Composer<_$AppDatabase, $HintAllowanceTable> {
  $$HintAllowanceTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get used => $composableBuilder(
    column: $table.used,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HintAllowanceTableOrderingComposer
    extends Composer<_$AppDatabase, $HintAllowanceTable> {
  $$HintAllowanceTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get used => $composableBuilder(
    column: $table.used,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HintAllowanceTableAnnotationComposer
    extends Composer<_$AppDatabase, $HintAllowanceTable> {
  $$HintAllowanceTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get used =>
      $composableBuilder(column: $table.used, builder: (column) => column);
}

class $$HintAllowanceTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HintAllowanceTable,
          HintAllowanceData,
          $$HintAllowanceTableFilterComposer,
          $$HintAllowanceTableOrderingComposer,
          $$HintAllowanceTableAnnotationComposer,
          $$HintAllowanceTableCreateCompanionBuilder,
          $$HintAllowanceTableUpdateCompanionBuilder,
          (
            HintAllowanceData,
            BaseReferences<
              _$AppDatabase,
              $HintAllowanceTable,
              HintAllowanceData
            >,
          ),
          HintAllowanceData,
          PrefetchHooks Function()
        > {
  $$HintAllowanceTableTableManager(_$AppDatabase db, $HintAllowanceTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HintAllowanceTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HintAllowanceTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HintAllowanceTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> date = const Value.absent(),
            Value<int> used = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => HintAllowanceCompanion(date: date, used: used, rowid: rowid),
          createCompanionCallback:
              ({
                required String date,
                required int used,
                Value<int> rowid = const Value.absent(),
              }) => HintAllowanceCompanion.insert(
                date: date,
                used: used,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HintAllowanceTable, HintAllowanceData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HintAllowanceTable,
                    HintAllowanceData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HintAllowanceTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HintAllowanceTable,
      HintAllowanceData,
      $$HintAllowanceTableFilterComposer,
      $$HintAllowanceTableOrderingComposer,
      $$HintAllowanceTableAnnotationComposer,
      $$HintAllowanceTableCreateCompanionBuilder,
      $$HintAllowanceTableUpdateCompanionBuilder,
      (
        HintAllowanceData,
        BaseReferences<_$AppDatabase, $HintAllowanceTable, HintAllowanceData>,
      ),
      HintAllowanceData,
      PrefetchHooks Function()
    >;
typedef $$GiftsTableCreateCompanionBuilder = GiftsCompanion Function({
  required String key,
  Value<int> rowid,
});
typedef $$GiftsTableUpdateCompanionBuilder = GiftsCompanion Function({
  Value<String> key,
  Value<int> rowid,
});

class $$GiftsTableFilterComposer extends Composer<_$AppDatabase, $GiftsTable> {
  $$GiftsTableFilterComposer({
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
}

class $$GiftsTableOrderingComposer
    extends Composer<_$AppDatabase, $GiftsTable> {
  $$GiftsTableOrderingComposer({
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
}

class $$GiftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GiftsTable> {
  $$GiftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);
}

class $$GiftsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GiftsTable,
          Gift,
          $$GiftsTableFilterComposer,
          $$GiftsTableOrderingComposer,
          $$GiftsTableAnnotationComposer,
          $$GiftsTableCreateCompanionBuilder,
          $$GiftsTableUpdateCompanionBuilder,
          (Gift, BaseReferences<_$AppDatabase, $GiftsTable, Gift>),
          Gift,
          PrefetchHooks Function()
        > {
  $$GiftsTableTableManager(_$AppDatabase db, $GiftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GiftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GiftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GiftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => GiftsCompanion(key: key, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            Value<int> rowid = const Value.absent(),
          }) => GiftsCompanion.insert(key: key, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GiftsTable, Gift>(table),
                  BaseReferences<_$AppDatabase, $GiftsTable, Gift>(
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

typedef $$GiftsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GiftsTable,
      Gift,
      $$GiftsTableFilterComposer,
      $$GiftsTableOrderingComposer,
      $$GiftsTableAnnotationComposer,
      $$GiftsTableCreateCompanionBuilder,
      $$GiftsTableUpdateCompanionBuilder,
      (Gift, BaseReferences<_$AppDatabase, $GiftsTable, Gift>),
      Gift,
      PrefetchHooks Function()
    >;
typedef $$SyncOutboxTableCreateCompanionBuilder = SyncOutboxCompanion Function({
  Value<int> id,
  required String kind,
  required String payload,
  required DateTime createdAt,
});
typedef $$SyncOutboxTableUpdateCompanionBuilder = SyncOutboxCompanion Function({
  Value<int> id,
  Value<String> kind,
  Value<String> payload,
  Value<DateTime> createdAt,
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
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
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
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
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
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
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
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SyncOutboxCompanion(
                id: id,
                kind: kind,
                payload: payload,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                required String payload,
                required DateTime createdAt,
              }) => SyncOutboxCompanion.insert(
                id: id,
                kind: kind,
                payload: payload,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncOutboxTable, SyncOutboxData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncOutboxTable,
                    SyncOutboxData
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
typedef $$EntitlementsTableCreateCompanionBuilder =
    EntitlementsCompanion Function({
      required String productId,
      required DateTime grantedAt,
      Value<int> rowid,
    });
typedef $$EntitlementsTableUpdateCompanionBuilder =
    EntitlementsCompanion Function({
      Value<String> productId,
      Value<DateTime> grantedAt,
      Value<int> rowid,
    });

class $$EntitlementsTableFilterComposer
    extends Composer<_$AppDatabase, $EntitlementsTable> {
  $$EntitlementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get grantedAt => $composableBuilder(
    column: $table.grantedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EntitlementsTableOrderingComposer
    extends Composer<_$AppDatabase, $EntitlementsTable> {
  $$EntitlementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get grantedAt => $composableBuilder(
    column: $table.grantedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EntitlementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntitlementsTable> {
  $$EntitlementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<DateTime> get grantedAt =>
      $composableBuilder(column: $table.grantedAt, builder: (column) => column);
}

class $$EntitlementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntitlementsTable,
          Entitlement,
          $$EntitlementsTableFilterComposer,
          $$EntitlementsTableOrderingComposer,
          $$EntitlementsTableAnnotationComposer,
          $$EntitlementsTableCreateCompanionBuilder,
          $$EntitlementsTableUpdateCompanionBuilder,
          (
            Entitlement,
            BaseReferences<_$AppDatabase, $EntitlementsTable, Entitlement>,
          ),
          Entitlement,
          PrefetchHooks Function()
        > {
  $$EntitlementsTableTableManager(_$AppDatabase db, $EntitlementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntitlementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntitlementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntitlementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> productId = const Value.absent(),
                Value<DateTime> grantedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntitlementsCompanion(
                productId: productId,
                grantedAt: grantedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String productId,
                required DateTime grantedAt,
                Value<int> rowid = const Value.absent(),
              }) => EntitlementsCompanion.insert(
                productId: productId,
                grantedAt: grantedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntitlementsTable, Entitlement>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $EntitlementsTable,
                    Entitlement
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EntitlementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntitlementsTable,
      Entitlement,
      $$EntitlementsTableFilterComposer,
      $$EntitlementsTableOrderingComposer,
      $$EntitlementsTableAnnotationComposer,
      $$EntitlementsTableCreateCompanionBuilder,
      $$EntitlementsTableUpdateCompanionBuilder,
      (
        Entitlement,
        BaseReferences<_$AppDatabase, $EntitlementsTable, Entitlement>,
      ),
      Entitlement,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SettingsEntriesTableTableManager get settingsEntries =>
      $$SettingsEntriesTableTableManager(_db, _db.settingsEntries);
  $$MetaTableTableManager get meta => $$MetaTableTableManager(_db, _db.meta);
  $$LevelProgressTableTableManager get levelProgress =>
      $$LevelProgressTableTableManager(_db, _db.levelProgress);
  $$FeatherLedgerTableTableManager get featherLedger =>
      $$FeatherLedgerTableTableManager(_db, _db.featherLedger);
  $$BirdbookTableTableManager get birdbook =>
      $$BirdbookTableTableManager(_db, _db.birdbook);
  $$CosmeticsOwnedTableTableManager get cosmeticsOwned =>
      $$CosmeticsOwnedTableTableManager(_db, _db.cosmeticsOwned);
  $$PacksOwnedTableTableManager get packsOwned =>
      $$PacksOwnedTableTableManager(_db, _db.packsOwned);
  $$CosmeticsEquippedTableTableManager get cosmeticsEquipped =>
      $$CosmeticsEquippedTableTableManager(_db, _db.cosmeticsEquipped);
  $$DailyResultsTableTableManager get dailyResults =>
      $$DailyResultsTableTableManager(_db, _db.dailyResults);
  $$HintAllowanceTableTableManager get hintAllowance =>
      $$HintAllowanceTableTableManager(_db, _db.hintAllowance);
  $$GiftsTableTableManager get gifts =>
      $$GiftsTableTableManager(_db, _db.gifts);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
  $$EntitlementsTableTableManager get entitlements =>
      $$EntitlementsTableTableManager(_db, _db.entitlements);
}
