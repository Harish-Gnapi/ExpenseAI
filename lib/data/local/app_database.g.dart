// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalTransactionsTable extends LocalTransactions
    with TableInfo<$LocalTransactionsTable, LocalTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _localGenerationMeta = const VerificationMeta(
    'localGeneration',
  );
  @override
  late final GeneratedColumn<int> localGeneration = GeneratedColumn<int>(
    'local_generation',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _serverRevisionMeta = const VerificationMeta(
    'serverRevision',
  );
  @override
  late final GeneratedColumn<int> serverRevision = GeneratedColumn<int>(
    'server_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amountPaise,
    payload,
    localGeneration,
    serverRevision,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalTransaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('local_generation')) {
      context.handle(
        _localGenerationMeta,
        localGeneration.isAcceptableOrUnknown(
          data['local_generation']!,
          _localGenerationMeta,
        ),
      );
    }
    if (data.containsKey('server_revision')) {
      context.handle(
        _serverRevisionMeta,
        serverRevision.isAcceptableOrUnknown(
          data['server_revision']!,
          _serverRevisionMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalTransaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      localGeneration: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_generation'],
      )!,
      serverRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_revision'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $LocalTransactionsTable createAlias(String alias) {
    return $LocalTransactionsTable(attachedDatabase, alias);
  }
}

class LocalTransaction extends DataClass
    implements Insertable<LocalTransaction> {
  final String id;
  final int amountPaise;
  final String payload;
  final int localGeneration;
  final int serverRevision;
  final DateTime? deletedAt;
  const LocalTransaction({
    required this.id,
    required this.amountPaise,
    required this.payload,
    required this.localGeneration,
    required this.serverRevision,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['payload'] = Variable<String>(payload);
    map['local_generation'] = Variable<int>(localGeneration);
    map['server_revision'] = Variable<int>(serverRevision);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LocalTransactionsCompanion toCompanion(bool nullToAbsent) {
    return LocalTransactionsCompanion(
      id: Value(id),
      amountPaise: Value(amountPaise),
      payload: Value(payload),
      localGeneration: Value(localGeneration),
      serverRevision: Value(serverRevision),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalTransaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalTransaction(
      id: serializer.fromJson<String>(json['id']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      payload: serializer.fromJson<String>(json['payload']),
      localGeneration: serializer.fromJson<int>(json['localGeneration']),
      serverRevision: serializer.fromJson<int>(json['serverRevision']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'payload': serializer.toJson<String>(payload),
      'localGeneration': serializer.toJson<int>(localGeneration),
      'serverRevision': serializer.toJson<int>(serverRevision),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalTransaction copyWith({
    String? id,
    int? amountPaise,
    String? payload,
    int? localGeneration,
    int? serverRevision,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => LocalTransaction(
    id: id ?? this.id,
    amountPaise: amountPaise ?? this.amountPaise,
    payload: payload ?? this.payload,
    localGeneration: localGeneration ?? this.localGeneration,
    serverRevision: serverRevision ?? this.serverRevision,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  LocalTransaction copyWithCompanion(LocalTransactionsCompanion data) {
    return LocalTransaction(
      id: data.id.present ? data.id.value : this.id,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      payload: data.payload.present ? data.payload.value : this.payload,
      localGeneration: data.localGeneration.present
          ? data.localGeneration.value
          : this.localGeneration,
      serverRevision: data.serverRevision.present
          ? data.serverRevision.value
          : this.serverRevision,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalTransaction(')
          ..write('id: $id, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('payload: $payload, ')
          ..write('localGeneration: $localGeneration, ')
          ..write('serverRevision: $serverRevision, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    amountPaise,
    payload,
    localGeneration,
    serverRevision,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalTransaction &&
          other.id == this.id &&
          other.amountPaise == this.amountPaise &&
          other.payload == this.payload &&
          other.localGeneration == this.localGeneration &&
          other.serverRevision == this.serverRevision &&
          other.deletedAt == this.deletedAt);
}

class LocalTransactionsCompanion extends UpdateCompanion<LocalTransaction> {
  final Value<String> id;
  final Value<int> amountPaise;
  final Value<String> payload;
  final Value<int> localGeneration;
  final Value<int> serverRevision;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const LocalTransactionsCompanion({
    this.id = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.payload = const Value.absent(),
    this.localGeneration = const Value.absent(),
    this.serverRevision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalTransactionsCompanion.insert({
    required String id,
    required int amountPaise,
    required String payload,
    this.localGeneration = const Value.absent(),
    this.serverRevision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       amountPaise = Value(amountPaise),
       payload = Value(payload);
  static Insertable<LocalTransaction> custom({
    Expression<String>? id,
    Expression<int>? amountPaise,
    Expression<String>? payload,
    Expression<int>? localGeneration,
    Expression<int>? serverRevision,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (payload != null) 'payload': payload,
      if (localGeneration != null) 'local_generation': localGeneration,
      if (serverRevision != null) 'server_revision': serverRevision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalTransactionsCompanion copyWith({
    Value<String>? id,
    Value<int>? amountPaise,
    Value<String>? payload,
    Value<int>? localGeneration,
    Value<int>? serverRevision,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return LocalTransactionsCompanion(
      id: id ?? this.id,
      amountPaise: amountPaise ?? this.amountPaise,
      payload: payload ?? this.payload,
      localGeneration: localGeneration ?? this.localGeneration,
      serverRevision: serverRevision ?? this.serverRevision,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (localGeneration.present) {
      map['local_generation'] = Variable<int>(localGeneration.value);
    }
    if (serverRevision.present) {
      map['server_revision'] = Variable<int>(serverRevision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('payload: $payload, ')
          ..write('localGeneration: $localGeneration, ')
          ..write('serverRevision: $serverRevision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalOutboxTable extends LocalOutbox
    with TableInfo<$LocalOutboxTable, LocalOutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expenseIdMeta = const VerificationMeta(
    'expenseId',
  );
  @override
  late final GeneratedColumn<String> expenseId = GeneratedColumn<String>(
    'expense_id',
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
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptCountMeta = const VerificationMeta(
    'attemptCount',
  );
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
    'attempt_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt =
      GeneratedColumn<DateTime>(
        'next_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    expenseId,
    payload,
    sequence,
    attemptCount,
    status,
    nextAttemptAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalOutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('expense_id')) {
      context.handle(
        _expenseIdMeta,
        expenseId.isAcceptableOrUnknown(data['expense_id']!, _expenseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_expenseIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
        _attemptCountMeta,
        attemptCount.isAcceptableOrUnknown(
          data['attempt_count']!,
          _attemptCountMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalOutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalOutboxData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      expenseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expense_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      attemptCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_count'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at'],
      ),
    );
  }

  @override
  $LocalOutboxTable createAlias(String alias) {
    return $LocalOutboxTable(attachedDatabase, alias);
  }
}

class LocalOutboxData extends DataClass implements Insertable<LocalOutboxData> {
  final String id;
  final String expenseId;
  final String payload;
  final int sequence;
  final int attemptCount;
  final String status;
  final DateTime? nextAttemptAt;
  const LocalOutboxData({
    required this.id,
    required this.expenseId,
    required this.payload,
    required this.sequence,
    required this.attemptCount,
    required this.status,
    this.nextAttemptAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['expense_id'] = Variable<String>(expenseId);
    map['payload'] = Variable<String>(payload);
    map['sequence'] = Variable<int>(sequence);
    map['attempt_count'] = Variable<int>(attemptCount);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    }
    return map;
  }

  LocalOutboxCompanion toCompanion(bool nullToAbsent) {
    return LocalOutboxCompanion(
      id: Value(id),
      expenseId: Value(expenseId),
      payload: Value(payload),
      sequence: Value(sequence),
      attemptCount: Value(attemptCount),
      status: Value(status),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
    );
  }

  factory LocalOutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalOutboxData(
      id: serializer.fromJson<String>(json['id']),
      expenseId: serializer.fromJson<String>(json['expenseId']),
      payload: serializer.fromJson<String>(json['payload']),
      sequence: serializer.fromJson<int>(json['sequence']),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      status: serializer.fromJson<String>(json['status']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'expenseId': serializer.toJson<String>(expenseId),
      'payload': serializer.toJson<String>(payload),
      'sequence': serializer.toJson<int>(sequence),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'status': serializer.toJson<String>(status),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
    };
  }

  LocalOutboxData copyWith({
    String? id,
    String? expenseId,
    String? payload,
    int? sequence,
    int? attemptCount,
    String? status,
    Value<DateTime?> nextAttemptAt = const Value.absent(),
  }) => LocalOutboxData(
    id: id ?? this.id,
    expenseId: expenseId ?? this.expenseId,
    payload: payload ?? this.payload,
    sequence: sequence ?? this.sequence,
    attemptCount: attemptCount ?? this.attemptCount,
    status: status ?? this.status,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
  );
  LocalOutboxData copyWithCompanion(LocalOutboxCompanion data) {
    return LocalOutboxData(
      id: data.id.present ? data.id.value : this.id,
      expenseId: data.expenseId.present ? data.expenseId.value : this.expenseId,
      payload: data.payload.present ? data.payload.value : this.payload,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      status: data.status.present ? data.status.value : this.status,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalOutboxData(')
          ..write('id: $id, ')
          ..write('expenseId: $expenseId, ')
          ..write('payload: $payload, ')
          ..write('sequence: $sequence, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('status: $status, ')
          ..write('nextAttemptAt: $nextAttemptAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    expenseId,
    payload,
    sequence,
    attemptCount,
    status,
    nextAttemptAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalOutboxData &&
          other.id == this.id &&
          other.expenseId == this.expenseId &&
          other.payload == this.payload &&
          other.sequence == this.sequence &&
          other.attemptCount == this.attemptCount &&
          other.status == this.status &&
          other.nextAttemptAt == this.nextAttemptAt);
}

class LocalOutboxCompanion extends UpdateCompanion<LocalOutboxData> {
  final Value<String> id;
  final Value<String> expenseId;
  final Value<String> payload;
  final Value<int> sequence;
  final Value<int> attemptCount;
  final Value<String> status;
  final Value<DateTime?> nextAttemptAt;
  final Value<int> rowid;
  const LocalOutboxCompanion({
    this.id = const Value.absent(),
    this.expenseId = const Value.absent(),
    this.payload = const Value.absent(),
    this.sequence = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.status = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalOutboxCompanion.insert({
    required String id,
    required String expenseId,
    required String payload,
    required int sequence,
    this.attemptCount = const Value.absent(),
    this.status = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       expenseId = Value(expenseId),
       payload = Value(payload),
       sequence = Value(sequence);
  static Insertable<LocalOutboxData> custom({
    Expression<String>? id,
    Expression<String>? expenseId,
    Expression<String>? payload,
    Expression<int>? sequence,
    Expression<int>? attemptCount,
    Expression<String>? status,
    Expression<DateTime>? nextAttemptAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (expenseId != null) 'expense_id': expenseId,
      if (payload != null) 'payload': payload,
      if (sequence != null) 'sequence': sequence,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (status != null) 'status': status,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalOutboxCompanion copyWith({
    Value<String>? id,
    Value<String>? expenseId,
    Value<String>? payload,
    Value<int>? sequence,
    Value<int>? attemptCount,
    Value<String>? status,
    Value<DateTime?>? nextAttemptAt,
    Value<int>? rowid,
  }) {
    return LocalOutboxCompanion(
      id: id ?? this.id,
      expenseId: expenseId ?? this.expenseId,
      payload: payload ?? this.payload,
      sequence: sequence ?? this.sequence,
      attemptCount: attemptCount ?? this.attemptCount,
      status: status ?? this.status,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (expenseId.present) {
      map['expense_id'] = Variable<String>(expenseId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalOutboxCompanion(')
          ..write('id: $id, ')
          ..write('expenseId: $expenseId, ')
          ..write('payload: $payload, ')
          ..write('sequence: $sequence, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('status: $status, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MigrationRunsTable extends MigrationRuns
    with TableInfo<$MigrationRunsTable, MigrationRun> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MigrationRunsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceDigestMeta = const VerificationMeta(
    'sourceDigest',
  );
  @override
  late final GeneratedColumn<String> sourceDigest = GeneratedColumn<String>(
    'source_digest',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionCountMeta = const VerificationMeta(
    'transactionCount',
  );
  @override
  late final GeneratedColumn<int> transactionCount = GeneratedColumn<int>(
    'transaction_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationCountMeta = const VerificationMeta(
    'operationCount',
  );
  @override
  late final GeneratedColumn<int> operationCount = GeneratedColumn<int>(
    'operation_count',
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
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    version,
    sourceDigest,
    transactionCount,
    operationCount,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'migration_runs';
  @override
  VerificationContext validateIntegrity(
    Insertable<MigrationRun> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('source_digest')) {
      context.handle(
        _sourceDigestMeta,
        sourceDigest.isAcceptableOrUnknown(
          data['source_digest']!,
          _sourceDigestMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceDigestMeta);
    }
    if (data.containsKey('transaction_count')) {
      context.handle(
        _transactionCountMeta,
        transactionCount.isAcceptableOrUnknown(
          data['transaction_count']!,
          _transactionCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionCountMeta);
    }
    if (data.containsKey('operation_count')) {
      context.handle(
        _operationCountMeta,
        operationCount.isAcceptableOrUnknown(
          data['operation_count']!,
          _operationCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationCountMeta);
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
  Set<GeneratedColumn> get $primaryKey => {version};
  @override
  MigrationRun map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MigrationRun(
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      sourceDigest: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_digest'],
      )!,
      transactionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_count'],
      )!,
      operationCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}operation_count'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
    );
  }

  @override
  $MigrationRunsTable createAlias(String alias) {
    return $MigrationRunsTable(attachedDatabase, alias);
  }
}

class MigrationRun extends DataClass implements Insertable<MigrationRun> {
  final String version;
  final String sourceDigest;
  final int transactionCount;
  final int operationCount;
  final DateTime completedAt;
  const MigrationRun({
    required this.version,
    required this.sourceDigest,
    required this.transactionCount,
    required this.operationCount,
    required this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['version'] = Variable<String>(version);
    map['source_digest'] = Variable<String>(sourceDigest);
    map['transaction_count'] = Variable<int>(transactionCount);
    map['operation_count'] = Variable<int>(operationCount);
    map['completed_at'] = Variable<DateTime>(completedAt);
    return map;
  }

  MigrationRunsCompanion toCompanion(bool nullToAbsent) {
    return MigrationRunsCompanion(
      version: Value(version),
      sourceDigest: Value(sourceDigest),
      transactionCount: Value(transactionCount),
      operationCount: Value(operationCount),
      completedAt: Value(completedAt),
    );
  }

  factory MigrationRun.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MigrationRun(
      version: serializer.fromJson<String>(json['version']),
      sourceDigest: serializer.fromJson<String>(json['sourceDigest']),
      transactionCount: serializer.fromJson<int>(json['transactionCount']),
      operationCount: serializer.fromJson<int>(json['operationCount']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'version': serializer.toJson<String>(version),
      'sourceDigest': serializer.toJson<String>(sourceDigest),
      'transactionCount': serializer.toJson<int>(transactionCount),
      'operationCount': serializer.toJson<int>(operationCount),
      'completedAt': serializer.toJson<DateTime>(completedAt),
    };
  }

  MigrationRun copyWith({
    String? version,
    String? sourceDigest,
    int? transactionCount,
    int? operationCount,
    DateTime? completedAt,
  }) => MigrationRun(
    version: version ?? this.version,
    sourceDigest: sourceDigest ?? this.sourceDigest,
    transactionCount: transactionCount ?? this.transactionCount,
    operationCount: operationCount ?? this.operationCount,
    completedAt: completedAt ?? this.completedAt,
  );
  MigrationRun copyWithCompanion(MigrationRunsCompanion data) {
    return MigrationRun(
      version: data.version.present ? data.version.value : this.version,
      sourceDigest: data.sourceDigest.present
          ? data.sourceDigest.value
          : this.sourceDigest,
      transactionCount: data.transactionCount.present
          ? data.transactionCount.value
          : this.transactionCount,
      operationCount: data.operationCount.present
          ? data.operationCount.value
          : this.operationCount,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MigrationRun(')
          ..write('version: $version, ')
          ..write('sourceDigest: $sourceDigest, ')
          ..write('transactionCount: $transactionCount, ')
          ..write('operationCount: $operationCount, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    version,
    sourceDigest,
    transactionCount,
    operationCount,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MigrationRun &&
          other.version == this.version &&
          other.sourceDigest == this.sourceDigest &&
          other.transactionCount == this.transactionCount &&
          other.operationCount == this.operationCount &&
          other.completedAt == this.completedAt);
}

class MigrationRunsCompanion extends UpdateCompanion<MigrationRun> {
  final Value<String> version;
  final Value<String> sourceDigest;
  final Value<int> transactionCount;
  final Value<int> operationCount;
  final Value<DateTime> completedAt;
  final Value<int> rowid;
  const MigrationRunsCompanion({
    this.version = const Value.absent(),
    this.sourceDigest = const Value.absent(),
    this.transactionCount = const Value.absent(),
    this.operationCount = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MigrationRunsCompanion.insert({
    required String version,
    required String sourceDigest,
    required int transactionCount,
    required int operationCount,
    required DateTime completedAt,
    this.rowid = const Value.absent(),
  }) : version = Value(version),
       sourceDigest = Value(sourceDigest),
       transactionCount = Value(transactionCount),
       operationCount = Value(operationCount),
       completedAt = Value(completedAt);
  static Insertable<MigrationRun> custom({
    Expression<String>? version,
    Expression<String>? sourceDigest,
    Expression<int>? transactionCount,
    Expression<int>? operationCount,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (version != null) 'version': version,
      if (sourceDigest != null) 'source_digest': sourceDigest,
      if (transactionCount != null) 'transaction_count': transactionCount,
      if (operationCount != null) 'operation_count': operationCount,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MigrationRunsCompanion copyWith({
    Value<String>? version,
    Value<String>? sourceDigest,
    Value<int>? transactionCount,
    Value<int>? operationCount,
    Value<DateTime>? completedAt,
    Value<int>? rowid,
  }) {
    return MigrationRunsCompanion(
      version: version ?? this.version,
      sourceDigest: sourceDigest ?? this.sourceDigest,
      transactionCount: transactionCount ?? this.transactionCount,
      operationCount: operationCount ?? this.operationCount,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (sourceDigest.present) {
      map['source_digest'] = Variable<String>(sourceDigest.value);
    }
    if (transactionCount.present) {
      map['transaction_count'] = Variable<int>(transactionCount.value);
    }
    if (operationCount.present) {
      map['operation_count'] = Variable<int>(operationCount.value);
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
    return (StringBuffer('MigrationRunsCompanion(')
          ..write('version: $version, ')
          ..write('sourceDigest: $sourceDigest, ')
          ..write('transactionCount: $transactionCount, ')
          ..write('operationCount: $operationCount, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CaptureReceiptsTable extends CaptureReceipts
    with TableInfo<$CaptureReceiptsTable, CaptureReceipt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CaptureReceiptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [eventId, outcome];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'capture_receipts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CaptureReceipt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    } else if (isInserting) {
      context.missing(_outcomeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId};
  @override
  CaptureReceipt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CaptureReceipt(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      )!,
    );
  }

  @override
  $CaptureReceiptsTable createAlias(String alias) {
    return $CaptureReceiptsTable(attachedDatabase, alias);
  }
}

class CaptureReceipt extends DataClass implements Insertable<CaptureReceipt> {
  final String eventId;
  final String outcome;
  const CaptureReceipt({required this.eventId, required this.outcome});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['outcome'] = Variable<String>(outcome);
    return map;
  }

  CaptureReceiptsCompanion toCompanion(bool nullToAbsent) {
    return CaptureReceiptsCompanion(
      eventId: Value(eventId),
      outcome: Value(outcome),
    );
  }

  factory CaptureReceipt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CaptureReceipt(
      eventId: serializer.fromJson<String>(json['eventId']),
      outcome: serializer.fromJson<String>(json['outcome']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<String>(eventId),
      'outcome': serializer.toJson<String>(outcome),
    };
  }

  CaptureReceipt copyWith({String? eventId, String? outcome}) => CaptureReceipt(
    eventId: eventId ?? this.eventId,
    outcome: outcome ?? this.outcome,
  );
  CaptureReceipt copyWithCompanion(CaptureReceiptsCompanion data) {
    return CaptureReceipt(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CaptureReceipt(')
          ..write('eventId: $eventId, ')
          ..write('outcome: $outcome')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(eventId, outcome);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CaptureReceipt &&
          other.eventId == this.eventId &&
          other.outcome == this.outcome);
}

class CaptureReceiptsCompanion extends UpdateCompanion<CaptureReceipt> {
  final Value<String> eventId;
  final Value<String> outcome;
  final Value<int> rowid;
  const CaptureReceiptsCompanion({
    this.eventId = const Value.absent(),
    this.outcome = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CaptureReceiptsCompanion.insert({
    required String eventId,
    required String outcome,
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       outcome = Value(outcome);
  static Insertable<CaptureReceipt> custom({
    Expression<String>? eventId,
    Expression<String>? outcome,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (outcome != null) 'outcome': outcome,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CaptureReceiptsCompanion copyWith({
    Value<String>? eventId,
    Value<String>? outcome,
    Value<int>? rowid,
  }) {
    return CaptureReceiptsCompanion(
      eventId: eventId ?? this.eventId,
      outcome: outcome ?? this.outcome,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CaptureReceiptsCompanion(')
          ..write('eventId: $eventId, ')
          ..write('outcome: $outcome, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalTransactionsTable localTransactions =
      $LocalTransactionsTable(this);
  late final $LocalOutboxTable localOutbox = $LocalOutboxTable(this);
  late final $MigrationRunsTable migrationRuns = $MigrationRunsTable(this);
  late final $CaptureReceiptsTable captureReceipts = $CaptureReceiptsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localTransactions,
    localOutbox,
    migrationRuns,
    captureReceipts,
  ];
}

typedef $$LocalTransactionsTableCreateCompanionBuilder =
    LocalTransactionsCompanion Function({
      required String id,
      required int amountPaise,
      required String payload,
      Value<int> localGeneration,
      Value<int> serverRevision,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$LocalTransactionsTableUpdateCompanionBuilder =
    LocalTransactionsCompanion Function({
      Value<String> id,
      Value<int> amountPaise,
      Value<String> payload,
      Value<int> localGeneration,
      Value<int> serverRevision,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$LocalTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalTransactionsTable> {
  $$LocalTransactionsTableFilterComposer({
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

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localGeneration => $composableBuilder(
    column: $table.localGeneration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverRevision => $composableBuilder(
    column: $table.serverRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalTransactionsTable> {
  $$LocalTransactionsTableOrderingComposer({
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

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localGeneration => $composableBuilder(
    column: $table.localGeneration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverRevision => $composableBuilder(
    column: $table.serverRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalTransactionsTable> {
  $$LocalTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get localGeneration => $composableBuilder(
    column: $table.localGeneration,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverRevision => $composableBuilder(
    column: $table.serverRevision,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$LocalTransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalTransactionsTable,
          LocalTransaction,
          $$LocalTransactionsTableFilterComposer,
          $$LocalTransactionsTableOrderingComposer,
          $$LocalTransactionsTableAnnotationComposer,
          $$LocalTransactionsTableCreateCompanionBuilder,
          $$LocalTransactionsTableUpdateCompanionBuilder,
          (
            LocalTransaction,
            BaseReferences<
              _$AppDatabase,
              $LocalTransactionsTable,
              LocalTransaction
            >,
          ),
          LocalTransaction,
          PrefetchHooks Function()
        > {
  $$LocalTransactionsTableTableManager(
    _$AppDatabase db,
    $LocalTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalTransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalTransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalTransactionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> localGeneration = const Value.absent(),
                Value<int> serverRevision = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalTransactionsCompanion(
                id: id,
                amountPaise: amountPaise,
                payload: payload,
                localGeneration: localGeneration,
                serverRevision: serverRevision,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int amountPaise,
                required String payload,
                Value<int> localGeneration = const Value.absent(),
                Value<int> serverRevision = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalTransactionsCompanion.insert(
                id: id,
                amountPaise: amountPaise,
                payload: payload,
                localGeneration: localGeneration,
                serverRevision: serverRevision,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalTransactionsTable,
      LocalTransaction,
      $$LocalTransactionsTableFilterComposer,
      $$LocalTransactionsTableOrderingComposer,
      $$LocalTransactionsTableAnnotationComposer,
      $$LocalTransactionsTableCreateCompanionBuilder,
      $$LocalTransactionsTableUpdateCompanionBuilder,
      (
        LocalTransaction,
        BaseReferences<
          _$AppDatabase,
          $LocalTransactionsTable,
          LocalTransaction
        >,
      ),
      LocalTransaction,
      PrefetchHooks Function()
    >;
typedef $$LocalOutboxTableCreateCompanionBuilder =
    LocalOutboxCompanion Function({
      required String id,
      required String expenseId,
      required String payload,
      required int sequence,
      Value<int> attemptCount,
      Value<String> status,
      Value<DateTime?> nextAttemptAt,
      Value<int> rowid,
    });
typedef $$LocalOutboxTableUpdateCompanionBuilder =
    LocalOutboxCompanion Function({
      Value<String> id,
      Value<String> expenseId,
      Value<String> payload,
      Value<int> sequence,
      Value<int> attemptCount,
      Value<String> status,
      Value<DateTime?> nextAttemptAt,
      Value<int> rowid,
    });

class $$LocalOutboxTableFilterComposer
    extends Composer<_$AppDatabase, $LocalOutboxTable> {
  $$LocalOutboxTableFilterComposer({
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

  ColumnFilters<String> get expenseId => $composableBuilder(
    column: $table.expenseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalOutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalOutboxTable> {
  $$LocalOutboxTableOrderingComposer({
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

  ColumnOrderings<String> get expenseId => $composableBuilder(
    column: $table.expenseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalOutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalOutboxTable> {
  $$LocalOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get expenseId =>
      $composableBuilder(column: $table.expenseId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );
}

class $$LocalOutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalOutboxTable,
          LocalOutboxData,
          $$LocalOutboxTableFilterComposer,
          $$LocalOutboxTableOrderingComposer,
          $$LocalOutboxTableAnnotationComposer,
          $$LocalOutboxTableCreateCompanionBuilder,
          $$LocalOutboxTableUpdateCompanionBuilder,
          (
            LocalOutboxData,
            BaseReferences<_$AppDatabase, $LocalOutboxTable, LocalOutboxData>,
          ),
          LocalOutboxData,
          PrefetchHooks Function()
        > {
  $$LocalOutboxTableTableManager(_$AppDatabase db, $LocalOutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> expenseId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalOutboxCompanion(
                id: id,
                expenseId: expenseId,
                payload: payload,
                sequence: sequence,
                attemptCount: attemptCount,
                status: status,
                nextAttemptAt: nextAttemptAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String expenseId,
                required String payload,
                required int sequence,
                Value<int> attemptCount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalOutboxCompanion.insert(
                id: id,
                expenseId: expenseId,
                payload: payload,
                sequence: sequence,
                attemptCount: attemptCount,
                status: status,
                nextAttemptAt: nextAttemptAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalOutboxTable,
      LocalOutboxData,
      $$LocalOutboxTableFilterComposer,
      $$LocalOutboxTableOrderingComposer,
      $$LocalOutboxTableAnnotationComposer,
      $$LocalOutboxTableCreateCompanionBuilder,
      $$LocalOutboxTableUpdateCompanionBuilder,
      (
        LocalOutboxData,
        BaseReferences<_$AppDatabase, $LocalOutboxTable, LocalOutboxData>,
      ),
      LocalOutboxData,
      PrefetchHooks Function()
    >;
typedef $$MigrationRunsTableCreateCompanionBuilder =
    MigrationRunsCompanion Function({
      required String version,
      required String sourceDigest,
      required int transactionCount,
      required int operationCount,
      required DateTime completedAt,
      Value<int> rowid,
    });
typedef $$MigrationRunsTableUpdateCompanionBuilder =
    MigrationRunsCompanion Function({
      Value<String> version,
      Value<String> sourceDigest,
      Value<int> transactionCount,
      Value<int> operationCount,
      Value<DateTime> completedAt,
      Value<int> rowid,
    });

class $$MigrationRunsTableFilterComposer
    extends Composer<_$AppDatabase, $MigrationRunsTable> {
  $$MigrationRunsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceDigest => $composableBuilder(
    column: $table.sourceDigest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get transactionCount => $composableBuilder(
    column: $table.transactionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get operationCount => $composableBuilder(
    column: $table.operationCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MigrationRunsTableOrderingComposer
    extends Composer<_$AppDatabase, $MigrationRunsTable> {
  $$MigrationRunsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceDigest => $composableBuilder(
    column: $table.sourceDigest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get transactionCount => $composableBuilder(
    column: $table.transactionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get operationCount => $composableBuilder(
    column: $table.operationCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MigrationRunsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MigrationRunsTable> {
  $$MigrationRunsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get sourceDigest => $composableBuilder(
    column: $table.sourceDigest,
    builder: (column) => column,
  );

  GeneratedColumn<int> get transactionCount => $composableBuilder(
    column: $table.transactionCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get operationCount => $composableBuilder(
    column: $table.operationCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$MigrationRunsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MigrationRunsTable,
          MigrationRun,
          $$MigrationRunsTableFilterComposer,
          $$MigrationRunsTableOrderingComposer,
          $$MigrationRunsTableAnnotationComposer,
          $$MigrationRunsTableCreateCompanionBuilder,
          $$MigrationRunsTableUpdateCompanionBuilder,
          (
            MigrationRun,
            BaseReferences<_$AppDatabase, $MigrationRunsTable, MigrationRun>,
          ),
          MigrationRun,
          PrefetchHooks Function()
        > {
  $$MigrationRunsTableTableManager(_$AppDatabase db, $MigrationRunsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MigrationRunsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MigrationRunsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MigrationRunsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> version = const Value.absent(),
                Value<String> sourceDigest = const Value.absent(),
                Value<int> transactionCount = const Value.absent(),
                Value<int> operationCount = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MigrationRunsCompanion(
                version: version,
                sourceDigest: sourceDigest,
                transactionCount: transactionCount,
                operationCount: operationCount,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String version,
                required String sourceDigest,
                required int transactionCount,
                required int operationCount,
                required DateTime completedAt,
                Value<int> rowid = const Value.absent(),
              }) => MigrationRunsCompanion.insert(
                version: version,
                sourceDigest: sourceDigest,
                transactionCount: transactionCount,
                operationCount: operationCount,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MigrationRunsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MigrationRunsTable,
      MigrationRun,
      $$MigrationRunsTableFilterComposer,
      $$MigrationRunsTableOrderingComposer,
      $$MigrationRunsTableAnnotationComposer,
      $$MigrationRunsTableCreateCompanionBuilder,
      $$MigrationRunsTableUpdateCompanionBuilder,
      (
        MigrationRun,
        BaseReferences<_$AppDatabase, $MigrationRunsTable, MigrationRun>,
      ),
      MigrationRun,
      PrefetchHooks Function()
    >;
typedef $$CaptureReceiptsTableCreateCompanionBuilder =
    CaptureReceiptsCompanion Function({
      required String eventId,
      required String outcome,
      Value<int> rowid,
    });
typedef $$CaptureReceiptsTableUpdateCompanionBuilder =
    CaptureReceiptsCompanion Function({
      Value<String> eventId,
      Value<String> outcome,
      Value<int> rowid,
    });

class $$CaptureReceiptsTableFilterComposer
    extends Composer<_$AppDatabase, $CaptureReceiptsTable> {
  $$CaptureReceiptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CaptureReceiptsTableOrderingComposer
    extends Composer<_$AppDatabase, $CaptureReceiptsTable> {
  $$CaptureReceiptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CaptureReceiptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CaptureReceiptsTable> {
  $$CaptureReceiptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);
}

class $$CaptureReceiptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CaptureReceiptsTable,
          CaptureReceipt,
          $$CaptureReceiptsTableFilterComposer,
          $$CaptureReceiptsTableOrderingComposer,
          $$CaptureReceiptsTableAnnotationComposer,
          $$CaptureReceiptsTableCreateCompanionBuilder,
          $$CaptureReceiptsTableUpdateCompanionBuilder,
          (
            CaptureReceipt,
            BaseReferences<
              _$AppDatabase,
              $CaptureReceiptsTable,
              CaptureReceipt
            >,
          ),
          CaptureReceipt,
          PrefetchHooks Function()
        > {
  $$CaptureReceiptsTableTableManager(
    _$AppDatabase db,
    $CaptureReceiptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CaptureReceiptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CaptureReceiptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CaptureReceiptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> eventId = const Value.absent(),
                Value<String> outcome = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CaptureReceiptsCompanion(
                eventId: eventId,
                outcome: outcome,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String eventId,
                required String outcome,
                Value<int> rowid = const Value.absent(),
              }) => CaptureReceiptsCompanion.insert(
                eventId: eventId,
                outcome: outcome,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CaptureReceiptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CaptureReceiptsTable,
      CaptureReceipt,
      $$CaptureReceiptsTableFilterComposer,
      $$CaptureReceiptsTableOrderingComposer,
      $$CaptureReceiptsTableAnnotationComposer,
      $$CaptureReceiptsTableCreateCompanionBuilder,
      $$CaptureReceiptsTableUpdateCompanionBuilder,
      (
        CaptureReceipt,
        BaseReferences<_$AppDatabase, $CaptureReceiptsTable, CaptureReceipt>,
      ),
      CaptureReceipt,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalTransactionsTableTableManager get localTransactions =>
      $$LocalTransactionsTableTableManager(_db, _db.localTransactions);
  $$LocalOutboxTableTableManager get localOutbox =>
      $$LocalOutboxTableTableManager(_db, _db.localOutbox);
  $$MigrationRunsTableTableManager get migrationRuns =>
      $$MigrationRunsTableTableManager(_db, _db.migrationRuns);
  $$CaptureReceiptsTableTableManager get captureReceipts =>
      $$CaptureReceiptsTableTableManager(_db, _db.captureReceipts);
}
