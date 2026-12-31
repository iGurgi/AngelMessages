// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $MessagesTable extends Messages
    with TableInfo<$MessagesTable, MessageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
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
  static const VerificationMeta _shownCountMeta = const VerificationMeta(
    'shownCount',
  );
  @override
  late final GeneratedColumn<int> shownCount = GeneratedColumn<int>(
    'shown_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastShownAtMeta = const VerificationMeta(
    'lastShownAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastShownAt = GeneratedColumn<DateTime>(
    'last_shown_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MessageTheme?, String> theme =
      GeneratedColumn<String>(
        'theme',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<MessageTheme?>($MessagesTable.$converterthemen);
  static const VerificationMeta _favoritedAtMeta = const VerificationMeta(
    'favoritedAt',
  );
  @override
  late final GeneratedColumn<DateTime> favoritedAt = GeneratedColumn<DateTime>(
    'favorited_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    body,
    updatedAt,
    shownCount,
    lastShownAt,
    theme,
    favoritedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<MessageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('shown_count')) {
      context.handle(
        _shownCountMeta,
        shownCount.isAcceptableOrUnknown(data['shown_count']!, _shownCountMeta),
      );
    }
    if (data.containsKey('last_shown_at')) {
      context.handle(
        _lastShownAtMeta,
        lastShownAt.isAcceptableOrUnknown(
          data['last_shown_at']!,
          _lastShownAtMeta,
        ),
      );
    }
    if (data.containsKey('favorited_at')) {
      context.handle(
        _favoritedAtMeta,
        favoritedAt.isAcceptableOrUnknown(
          data['favorited_at']!,
          _favoritedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MessageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MessageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      shownCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shown_count'],
      )!,
      lastShownAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_shown_at'],
      ),
      theme: $MessagesTable.$converterthemen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}theme'],
        ),
      ),
      favoritedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}favorited_at'],
      ),
    );
  }

  @override
  $MessagesTable createAlias(String alias) {
    return $MessagesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MessageTheme, String, String> $convertertheme =
      const EnumNameConverter<MessageTheme>(MessageTheme.values);
  static JsonTypeConverter2<MessageTheme?, String?, String?> $converterthemen =
      JsonTypeConverter2.asNullable($convertertheme);
}

class MessageRow extends DataClass implements Insertable<MessageRow> {
  final String id;
  final String title;
  final String body;
  final DateTime updatedAt;

  /// How many times the message has been shown. The messages with the lowest
  /// count are the ones still waiting to be shown in the current cycle.
  final int shownCount;
  final DateTime? lastShownAt;

  /// Added in schema version 3.
  final MessageTheme? theme;

  /// When the user saved the message as a favorite, or null if it isn't one.
  /// Added in schema version 4.
  final DateTime? favoritedAt;
  const MessageRow({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
    required this.shownCount,
    this.lastShownAt,
    this.theme,
    this.favoritedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['shown_count'] = Variable<int>(shownCount);
    if (!nullToAbsent || lastShownAt != null) {
      map['last_shown_at'] = Variable<DateTime>(lastShownAt);
    }
    if (!nullToAbsent || theme != null) {
      map['theme'] = Variable<String>(
        $MessagesTable.$converterthemen.toSql(theme),
      );
    }
    if (!nullToAbsent || favoritedAt != null) {
      map['favorited_at'] = Variable<DateTime>(favoritedAt);
    }
    return map;
  }

  MessagesCompanion toCompanion(bool nullToAbsent) {
    return MessagesCompanion(
      id: Value(id),
      title: Value(title),
      body: Value(body),
      updatedAt: Value(updatedAt),
      shownCount: Value(shownCount),
      lastShownAt: lastShownAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastShownAt),
      theme: theme == null && nullToAbsent
          ? const Value.absent()
          : Value(theme),
      favoritedAt: favoritedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(favoritedAt),
    );
  }

  factory MessageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MessageRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      shownCount: serializer.fromJson<int>(json['shownCount']),
      lastShownAt: serializer.fromJson<DateTime?>(json['lastShownAt']),
      theme: $MessagesTable.$converterthemen.fromJson(
        serializer.fromJson<String?>(json['theme']),
      ),
      favoritedAt: serializer.fromJson<DateTime?>(json['favoritedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'shownCount': serializer.toJson<int>(shownCount),
      'lastShownAt': serializer.toJson<DateTime?>(lastShownAt),
      'theme': serializer.toJson<String?>(
        $MessagesTable.$converterthemen.toJson(theme),
      ),
      'favoritedAt': serializer.toJson<DateTime?>(favoritedAt),
    };
  }

  MessageRow copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? updatedAt,
    int? shownCount,
    Value<DateTime?> lastShownAt = const Value.absent(),
    Value<MessageTheme?> theme = const Value.absent(),
    Value<DateTime?> favoritedAt = const Value.absent(),
  }) => MessageRow(
    id: id ?? this.id,
    title: title ?? this.title,
    body: body ?? this.body,
    updatedAt: updatedAt ?? this.updatedAt,
    shownCount: shownCount ?? this.shownCount,
    lastShownAt: lastShownAt.present ? lastShownAt.value : this.lastShownAt,
    theme: theme.present ? theme.value : this.theme,
    favoritedAt: favoritedAt.present ? favoritedAt.value : this.favoritedAt,
  );
  MessageRow copyWithCompanion(MessagesCompanion data) {
    return MessageRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      shownCount: data.shownCount.present
          ? data.shownCount.value
          : this.shownCount,
      lastShownAt: data.lastShownAt.present
          ? data.lastShownAt.value
          : this.lastShownAt,
      theme: data.theme.present ? data.theme.value : this.theme,
      favoritedAt: data.favoritedAt.present
          ? data.favoritedAt.value
          : this.favoritedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MessageRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('shownCount: $shownCount, ')
          ..write('lastShownAt: $lastShownAt, ')
          ..write('theme: $theme, ')
          ..write('favoritedAt: $favoritedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    body,
    updatedAt,
    shownCount,
    lastShownAt,
    theme,
    favoritedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MessageRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.body == this.body &&
          other.updatedAt == this.updatedAt &&
          other.shownCount == this.shownCount &&
          other.lastShownAt == this.lastShownAt &&
          other.theme == this.theme &&
          other.favoritedAt == this.favoritedAt);
}

class MessagesCompanion extends UpdateCompanion<MessageRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> body;
  final Value<DateTime> updatedAt;
  final Value<int> shownCount;
  final Value<DateTime?> lastShownAt;
  final Value<MessageTheme?> theme;
  final Value<DateTime?> favoritedAt;
  final Value<int> rowid;
  const MessagesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.shownCount = const Value.absent(),
    this.lastShownAt = const Value.absent(),
    this.theme = const Value.absent(),
    this.favoritedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessagesCompanion.insert({
    required String id,
    required String title,
    required String body,
    required DateTime updatedAt,
    this.shownCount = const Value.absent(),
    this.lastShownAt = const Value.absent(),
    this.theme = const Value.absent(),
    this.favoritedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       body = Value(body),
       updatedAt = Value(updatedAt);
  static Insertable<MessageRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? body,
    Expression<DateTime>? updatedAt,
    Expression<int>? shownCount,
    Expression<DateTime>? lastShownAt,
    Expression<String>? theme,
    Expression<DateTime>? favoritedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (shownCount != null) 'shown_count': shownCount,
      if (lastShownAt != null) 'last_shown_at': lastShownAt,
      if (theme != null) 'theme': theme,
      if (favoritedAt != null) 'favorited_at': favoritedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? body,
    Value<DateTime>? updatedAt,
    Value<int>? shownCount,
    Value<DateTime?>? lastShownAt,
    Value<MessageTheme?>? theme,
    Value<DateTime?>? favoritedAt,
    Value<int>? rowid,
  }) {
    return MessagesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      updatedAt: updatedAt ?? this.updatedAt,
      shownCount: shownCount ?? this.shownCount,
      lastShownAt: lastShownAt ?? this.lastShownAt,
      theme: theme ?? this.theme,
      favoritedAt: favoritedAt ?? this.favoritedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (shownCount.present) {
      map['shown_count'] = Variable<int>(shownCount.value);
    }
    if (lastShownAt.present) {
      map['last_shown_at'] = Variable<DateTime>(lastShownAt.value);
    }
    if (theme.present) {
      map['theme'] = Variable<String>(
        $MessagesTable.$converterthemen.toSql(theme.value),
      );
    }
    if (favoritedAt.present) {
      map['favorited_at'] = Variable<DateTime>(favoritedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessagesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('shownCount: $shownCount, ')
          ..write('lastShownAt: $lastShownAt, ')
          ..write('theme: $theme, ')
          ..write('favoritedAt: $favoritedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlannedSlotsTable extends PlannedSlots
    with TableInfo<$PlannedSlotsTable, PlannedSlotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlannedSlotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _notifyAtMeta = const VerificationMeta(
    'notifyAt',
  );
  @override
  late final GeneratedColumn<DateTime> notifyAt = GeneratedColumn<DateTime>(
    'notify_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES messages (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [notifyAt, messageId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'planned_slots';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlannedSlotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('notify_at')) {
      context.handle(
        _notifyAtMeta,
        notifyAt.isAcceptableOrUnknown(data['notify_at']!, _notifyAtMeta),
      );
    } else if (isInserting) {
      context.missing(_notifyAtMeta);
    }
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {notifyAt};
  @override
  PlannedSlotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlannedSlotRow(
      notifyAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}notify_at'],
      )!,
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      ),
    );
  }

  @override
  $PlannedSlotsTable createAlias(String alias) {
    return $PlannedSlotsTable(attachedDatabase, alias);
  }
}

class PlannedSlotRow extends DataClass implements Insertable<PlannedSlotRow> {
  final DateTime notifyAt;

  /// Null for the final notification, which invites the user back to the app.
  final String? messageId;
  const PlannedSlotRow({required this.notifyAt, this.messageId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['notify_at'] = Variable<DateTime>(notifyAt);
    if (!nullToAbsent || messageId != null) {
      map['message_id'] = Variable<String>(messageId);
    }
    return map;
  }

  PlannedSlotsCompanion toCompanion(bool nullToAbsent) {
    return PlannedSlotsCompanion(
      notifyAt: Value(notifyAt),
      messageId: messageId == null && nullToAbsent
          ? const Value.absent()
          : Value(messageId),
    );
  }

  factory PlannedSlotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlannedSlotRow(
      notifyAt: serializer.fromJson<DateTime>(json['notifyAt']),
      messageId: serializer.fromJson<String?>(json['messageId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'notifyAt': serializer.toJson<DateTime>(notifyAt),
      'messageId': serializer.toJson<String?>(messageId),
    };
  }

  PlannedSlotRow copyWith({
    DateTime? notifyAt,
    Value<String?> messageId = const Value.absent(),
  }) => PlannedSlotRow(
    notifyAt: notifyAt ?? this.notifyAt,
    messageId: messageId.present ? messageId.value : this.messageId,
  );
  PlannedSlotRow copyWithCompanion(PlannedSlotsCompanion data) {
    return PlannedSlotRow(
      notifyAt: data.notifyAt.present ? data.notifyAt.value : this.notifyAt,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlannedSlotRow(')
          ..write('notifyAt: $notifyAt, ')
          ..write('messageId: $messageId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(notifyAt, messageId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlannedSlotRow &&
          other.notifyAt == this.notifyAt &&
          other.messageId == this.messageId);
}

class PlannedSlotsCompanion extends UpdateCompanion<PlannedSlotRow> {
  final Value<DateTime> notifyAt;
  final Value<String?> messageId;
  final Value<int> rowid;
  const PlannedSlotsCompanion({
    this.notifyAt = const Value.absent(),
    this.messageId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlannedSlotsCompanion.insert({
    required DateTime notifyAt,
    this.messageId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : notifyAt = Value(notifyAt);
  static Insertable<PlannedSlotRow> custom({
    Expression<DateTime>? notifyAt,
    Expression<String>? messageId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (notifyAt != null) 'notify_at': notifyAt,
      if (messageId != null) 'message_id': messageId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlannedSlotsCompanion copyWith({
    Value<DateTime>? notifyAt,
    Value<String?>? messageId,
    Value<int>? rowid,
  }) {
    return PlannedSlotsCompanion(
      notifyAt: notifyAt ?? this.notifyAt,
      messageId: messageId ?? this.messageId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (notifyAt.present) {
      map['notify_at'] = Variable<DateTime>(notifyAt.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlannedSlotsCompanion(')
          ..write('notifyAt: $notifyAt, ')
          ..write('messageId: $messageId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<NotificationSchedule, String>
  schedule = GeneratedColumn<String>(
    'schedule',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(NotificationSchedule.angelTimes.name),
  ).withConverter<NotificationSchedule>($AppSettingsTable.$converterschedule);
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
  static const VerificationMeta _permissionRequestedMeta =
      const VerificationMeta('permissionRequested');
  @override
  late final GeneratedColumn<bool> permissionRequested = GeneratedColumn<bool>(
    'permission_requested',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("permission_requested" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _promptDismissedMeta = const VerificationMeta(
    'promptDismissed',
  );
  @override
  late final GeneratedColumn<bool> promptDismissed = GeneratedColumn<bool>(
    'prompt_dismissed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("prompt_dismissed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ThemeChoice, String> theme =
      GeneratedColumn<String>(
        'theme',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(ThemeChoice.system.name),
      ).withConverter<ThemeChoice>($AppSettingsTable.$convertertheme);
  static const VerificationMeta _plusOwnedMeta = const VerificationMeta(
    'plusOwned',
  );
  @override
  late final GeneratedColumn<bool> plusOwned = GeneratedColumn<bool>(
    'plus_owned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("plus_owned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<
    List<({int hour, int minute})>,
    String
  >
  customTimes =
      GeneratedColumn<String>(
        'custom_times',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      ).withConverter<List<({int hour, int minute})>>(
        $AppSettingsTable.$convertercustomTimes,
      );
  @override
  late final GeneratedColumnWithTypeConverter<QuietHours?, String> quietHours =
      GeneratedColumn<String>(
        'quiet_hours',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<QuietHours?>($AppSettingsTable.$converterquietHoursn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    schedule,
    lastSyncedAt,
    permissionRequested,
    promptDismissed,
    theme,
    plusOwned,
    customTimes,
    quietHours,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('permission_requested')) {
      context.handle(
        _permissionRequestedMeta,
        permissionRequested.isAcceptableOrUnknown(
          data['permission_requested']!,
          _permissionRequestedMeta,
        ),
      );
    }
    if (data.containsKey('prompt_dismissed')) {
      context.handle(
        _promptDismissedMeta,
        promptDismissed.isAcceptableOrUnknown(
          data['prompt_dismissed']!,
          _promptDismissedMeta,
        ),
      );
    }
    if (data.containsKey('plus_owned')) {
      context.handle(
        _plusOwnedMeta,
        plusOwned.isAcceptableOrUnknown(data['plus_owned']!, _plusOwnedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      schedule: $AppSettingsTable.$converterschedule.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}schedule'],
        )!,
      ),
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      ),
      permissionRequested: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}permission_requested'],
      )!,
      promptDismissed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}prompt_dismissed'],
      )!,
      theme: $AppSettingsTable.$convertertheme.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}theme'],
        )!,
      ),
      plusOwned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}plus_owned'],
      )!,
      customTimes: $AppSettingsTable.$convertercustomTimes.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}custom_times'],
        )!,
      ),
      quietHours: $AppSettingsTable.$converterquietHoursn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}quiet_hours'],
        ),
      ),
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<NotificationSchedule, String, String>
  $converterschedule = const EnumNameConverter<NotificationSchedule>(
    NotificationSchedule.values,
  );
  static JsonTypeConverter2<ThemeChoice, String, String> $convertertheme =
      const EnumNameConverter<ThemeChoice>(ThemeChoice.values);
  static TypeConverter<List<({int hour, int minute})>, String>
  $convertercustomTimes = const _TimesConverter();
  static TypeConverter<QuietHours, String> $converterquietHours =
      const _QuietHoursConverter();
  static TypeConverter<QuietHours?, String?> $converterquietHoursn =
      NullAwareTypeConverter.wrap($converterquietHours);
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  final int id;
  final NotificationSchedule schedule;
  final DateTime? lastSyncedAt;
  final bool permissionRequested;
  final bool promptDismissed;

  /// Added in schema version 2.
  final ThemeChoice theme;

  /// Whether Angel Messages Plus was bought. Added in schema version 5.
  final bool plusOwned;

  /// The user's own message times, such as `03:33,16:44`. Added in schema
  /// version 6.
  final List<({int hour, int minute})> customTimes;

  /// Such as `22:00,07:00`, or null if they are off. Added in schema version 6.
  final QuietHours? quietHours;
  const AppSettingsRow({
    required this.id,
    required this.schedule,
    this.lastSyncedAt,
    required this.permissionRequested,
    required this.promptDismissed,
    required this.theme,
    required this.plusOwned,
    required this.customTimes,
    this.quietHours,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['schedule'] = Variable<String>(
        $AppSettingsTable.$converterschedule.toSql(schedule),
      );
    }
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    map['permission_requested'] = Variable<bool>(permissionRequested);
    map['prompt_dismissed'] = Variable<bool>(promptDismissed);
    {
      map['theme'] = Variable<String>(
        $AppSettingsTable.$convertertheme.toSql(theme),
      );
    }
    map['plus_owned'] = Variable<bool>(plusOwned);
    {
      map['custom_times'] = Variable<String>(
        $AppSettingsTable.$convertercustomTimes.toSql(customTimes),
      );
    }
    if (!nullToAbsent || quietHours != null) {
      map['quiet_hours'] = Variable<String>(
        $AppSettingsTable.$converterquietHoursn.toSql(quietHours),
      );
    }
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      schedule: Value(schedule),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      permissionRequested: Value(permissionRequested),
      promptDismissed: Value(promptDismissed),
      theme: Value(theme),
      plusOwned: Value(plusOwned),
      customTimes: Value(customTimes),
      quietHours: quietHours == null && nullToAbsent
          ? const Value.absent()
          : Value(quietHours),
    );
  }

  factory AppSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      schedule: $AppSettingsTable.$converterschedule.fromJson(
        serializer.fromJson<String>(json['schedule']),
      ),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
      permissionRequested: serializer.fromJson<bool>(
        json['permissionRequested'],
      ),
      promptDismissed: serializer.fromJson<bool>(json['promptDismissed']),
      theme: $AppSettingsTable.$convertertheme.fromJson(
        serializer.fromJson<String>(json['theme']),
      ),
      plusOwned: serializer.fromJson<bool>(json['plusOwned']),
      customTimes: serializer.fromJson<List<({int hour, int minute})>>(
        json['customTimes'],
      ),
      quietHours: serializer.fromJson<QuietHours?>(json['quietHours']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'schedule': serializer.toJson<String>(
        $AppSettingsTable.$converterschedule.toJson(schedule),
      ),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
      'permissionRequested': serializer.toJson<bool>(permissionRequested),
      'promptDismissed': serializer.toJson<bool>(promptDismissed),
      'theme': serializer.toJson<String>(
        $AppSettingsTable.$convertertheme.toJson(theme),
      ),
      'plusOwned': serializer.toJson<bool>(plusOwned),
      'customTimes': serializer.toJson<List<({int hour, int minute})>>(
        customTimes,
      ),
      'quietHours': serializer.toJson<QuietHours?>(quietHours),
    };
  }

  AppSettingsRow copyWith({
    int? id,
    NotificationSchedule? schedule,
    Value<DateTime?> lastSyncedAt = const Value.absent(),
    bool? permissionRequested,
    bool? promptDismissed,
    ThemeChoice? theme,
    bool? plusOwned,
    List<({int hour, int minute})>? customTimes,
    Value<QuietHours?> quietHours = const Value.absent(),
  }) => AppSettingsRow(
    id: id ?? this.id,
    schedule: schedule ?? this.schedule,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
    permissionRequested: permissionRequested ?? this.permissionRequested,
    promptDismissed: promptDismissed ?? this.promptDismissed,
    theme: theme ?? this.theme,
    plusOwned: plusOwned ?? this.plusOwned,
    customTimes: customTimes ?? this.customTimes,
    quietHours: quietHours.present ? quietHours.value : this.quietHours,
  );
  AppSettingsRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      schedule: data.schedule.present ? data.schedule.value : this.schedule,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      permissionRequested: data.permissionRequested.present
          ? data.permissionRequested.value
          : this.permissionRequested,
      promptDismissed: data.promptDismissed.present
          ? data.promptDismissed.value
          : this.promptDismissed,
      theme: data.theme.present ? data.theme.value : this.theme,
      plusOwned: data.plusOwned.present ? data.plusOwned.value : this.plusOwned,
      customTimes: data.customTimes.present
          ? data.customTimes.value
          : this.customTimes,
      quietHours: data.quietHours.present
          ? data.quietHours.value
          : this.quietHours,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('id: $id, ')
          ..write('schedule: $schedule, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('permissionRequested: $permissionRequested, ')
          ..write('promptDismissed: $promptDismissed, ')
          ..write('theme: $theme, ')
          ..write('plusOwned: $plusOwned, ')
          ..write('customTimes: $customTimes, ')
          ..write('quietHours: $quietHours')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    schedule,
    lastSyncedAt,
    permissionRequested,
    promptDismissed,
    theme,
    plusOwned,
    customTimes,
    quietHours,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.id == this.id &&
          other.schedule == this.schedule &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.permissionRequested == this.permissionRequested &&
          other.promptDismissed == this.promptDismissed &&
          other.theme == this.theme &&
          other.plusOwned == this.plusOwned &&
          other.customTimes == this.customTimes &&
          other.quietHours == this.quietHours);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<NotificationSchedule> schedule;
  final Value<DateTime?> lastSyncedAt;
  final Value<bool> permissionRequested;
  final Value<bool> promptDismissed;
  final Value<ThemeChoice> theme;
  final Value<bool> plusOwned;
  final Value<List<({int hour, int minute})>> customTimes;
  final Value<QuietHours?> quietHours;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.schedule = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.permissionRequested = const Value.absent(),
    this.promptDismissed = const Value.absent(),
    this.theme = const Value.absent(),
    this.plusOwned = const Value.absent(),
    this.customTimes = const Value.absent(),
    this.quietHours = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.schedule = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.permissionRequested = const Value.absent(),
    this.promptDismissed = const Value.absent(),
    this.theme = const Value.absent(),
    this.plusOwned = const Value.absent(),
    this.customTimes = const Value.absent(),
    this.quietHours = const Value.absent(),
  });
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<String>? schedule,
    Expression<DateTime>? lastSyncedAt,
    Expression<bool>? permissionRequested,
    Expression<bool>? promptDismissed,
    Expression<String>? theme,
    Expression<bool>? plusOwned,
    Expression<String>? customTimes,
    Expression<String>? quietHours,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (schedule != null) 'schedule': schedule,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (permissionRequested != null)
        'permission_requested': permissionRequested,
      if (promptDismissed != null) 'prompt_dismissed': promptDismissed,
      if (theme != null) 'theme': theme,
      if (plusOwned != null) 'plus_owned': plusOwned,
      if (customTimes != null) 'custom_times': customTimes,
      if (quietHours != null) 'quiet_hours': quietHours,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<NotificationSchedule>? schedule,
    Value<DateTime?>? lastSyncedAt,
    Value<bool>? permissionRequested,
    Value<bool>? promptDismissed,
    Value<ThemeChoice>? theme,
    Value<bool>? plusOwned,
    Value<List<({int hour, int minute})>>? customTimes,
    Value<QuietHours?>? quietHours,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      schedule: schedule ?? this.schedule,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      permissionRequested: permissionRequested ?? this.permissionRequested,
      promptDismissed: promptDismissed ?? this.promptDismissed,
      theme: theme ?? this.theme,
      plusOwned: plusOwned ?? this.plusOwned,
      customTimes: customTimes ?? this.customTimes,
      quietHours: quietHours ?? this.quietHours,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (schedule.present) {
      map['schedule'] = Variable<String>(
        $AppSettingsTable.$converterschedule.toSql(schedule.value),
      );
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (permissionRequested.present) {
      map['permission_requested'] = Variable<bool>(permissionRequested.value);
    }
    if (promptDismissed.present) {
      map['prompt_dismissed'] = Variable<bool>(promptDismissed.value);
    }
    if (theme.present) {
      map['theme'] = Variable<String>(
        $AppSettingsTable.$convertertheme.toSql(theme.value),
      );
    }
    if (plusOwned.present) {
      map['plus_owned'] = Variable<bool>(plusOwned.value);
    }
    if (customTimes.present) {
      map['custom_times'] = Variable<String>(
        $AppSettingsTable.$convertercustomTimes.toSql(customTimes.value),
      );
    }
    if (quietHours.present) {
      map['quiet_hours'] = Variable<String>(
        $AppSettingsTable.$converterquietHoursn.toSql(quietHours.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('schedule: $schedule, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('permissionRequested: $permissionRequested, ')
          ..write('promptDismissed: $promptDismissed, ')
          ..write('theme: $theme, ')
          ..write('plusOwned: $plusOwned, ')
          ..write('customTimes: $customTimes, ')
          ..write('quietHours: $quietHours')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MessagesTable messages = $MessagesTable(this);
  late final $PlannedSlotsTable plannedSlots = $PlannedSlotsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    messages,
    plannedSlots,
    appSettings,
  ];
}

typedef $$MessagesTableCreateCompanionBuilder = MessagesCompanion Function({
  required String id,
  required String title,
  required String body,
  required DateTime updatedAt,
  Value<int> shownCount,
  Value<DateTime?> lastShownAt,
  Value<MessageTheme?> theme,
  Value<DateTime?> favoritedAt,
  Value<int> rowid,
});
typedef $$MessagesTableUpdateCompanionBuilder = MessagesCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> body,
  Value<DateTime> updatedAt,
  Value<int> shownCount,
  Value<DateTime?> lastShownAt,
  Value<MessageTheme?> theme,
  Value<DateTime?> favoritedAt,
  Value<int> rowid,
});

final class $$MessagesTableReferences
    extends BaseReferences<_$AppDatabase, $MessagesTable, MessageRow> {
  $$MessagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PlannedSlotsTable, List<PlannedSlotRow>>
  _plannedSlotsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.plannedSlots,
    aliasName: 'messages__id__planned_slots__message_id',
  );

  $$PlannedSlotsTableProcessedTableManager get plannedSlotsRefs {
    final manager = $$PlannedSlotsTableTableManager(
      $_db,
      $_db.plannedSlots,
    ).filter((f) => f.messageId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_plannedSlotsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MessagesTableFilterComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shownCount => $composableBuilder(
    column: $table.shownCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastShownAt => $composableBuilder(
    column: $table.lastShownAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MessageTheme?, MessageTheme, String>
  get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get favoritedAt => $composableBuilder(
    column: $table.favoritedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> plannedSlotsRefs(
    Expression<bool> Function($$PlannedSlotsTableFilterComposer f) f,
  ) {
    final $$PlannedSlotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.plannedSlots,
      getReferencedColumn: (t) => t.messageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlannedSlotsTableFilterComposer(
            $db: $db,
            $table: $db.plannedSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shownCount => $composableBuilder(
    column: $table.shownCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastShownAt => $composableBuilder(
    column: $table.lastShownAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get favoritedAt => $composableBuilder(
    column: $table.favoritedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get shownCount => $composableBuilder(
    column: $table.shownCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastShownAt => $composableBuilder(
    column: $table.lastShownAt,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<MessageTheme?, String> get theme =>
      $composableBuilder(column: $table.theme, builder: (column) => column);

  GeneratedColumn<DateTime> get favoritedAt => $composableBuilder(
    column: $table.favoritedAt,
    builder: (column) => column,
  );

  Expression<T> plannedSlotsRefs<T extends Object>(
    Expression<T> Function($$PlannedSlotsTableAnnotationComposer a) f,
  ) {
    final $$PlannedSlotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.plannedSlots,
      getReferencedColumn: (t) => t.messageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlannedSlotsTableAnnotationComposer(
            $db: $db,
            $table: $db.plannedSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessagesTable,
          MessageRow,
          $$MessagesTableFilterComposer,
          $$MessagesTableOrderingComposer,
          $$MessagesTableAnnotationComposer,
          $$MessagesTableCreateCompanionBuilder,
          $$MessagesTableUpdateCompanionBuilder,
          (MessageRow, $$MessagesTableReferences),
          MessageRow,
          PrefetchHooks Function({bool plannedSlotsRefs})
        > {
  $$MessagesTableTableManager(_$AppDatabase db, $MessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> shownCount = const Value.absent(),
                Value<DateTime?> lastShownAt = const Value.absent(),
                Value<MessageTheme?> theme = const Value.absent(),
                Value<DateTime?> favoritedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion(
                id: id,
                title: title,
                body: body,
                updatedAt: updatedAt,
                shownCount: shownCount,
                lastShownAt: lastShownAt,
                theme: theme,
                favoritedAt: favoritedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String body,
                required DateTime updatedAt,
                Value<int> shownCount = const Value.absent(),
                Value<DateTime?> lastShownAt = const Value.absent(),
                Value<MessageTheme?> theme = const Value.absent(),
                Value<DateTime?> favoritedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion.insert(
                id: id,
                title: title,
                body: body,
                updatedAt: updatedAt,
                shownCount: shownCount,
                lastShownAt: lastShownAt,
                theme: theme,
                favoritedAt: favoritedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MessagesTable, MessageRow>(table),
                  $$MessagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({plannedSlotsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (plannedSlotsRefs) db.plannedSlots],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (plannedSlotsRefs)
                    await $_getPrefetchedDataByColumns<
                      MessageRow,
                      $MessagesTable,
                      PlannedSlotRow,
                      $PlannedSlotsTable
                    >(
                      currentTable: table,
                      referencedTable: $$MessagesTableReferences
                          ._plannedSlotsRefsTable(db),
                      managerFromTypedResult: (p0) => $$MessagesTableReferences(
                        db,
                        table,
                        p0,
                      ).plannedSlotsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'message_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessagesTable,
      MessageRow,
      $$MessagesTableFilterComposer,
      $$MessagesTableOrderingComposer,
      $$MessagesTableAnnotationComposer,
      $$MessagesTableCreateCompanionBuilder,
      $$MessagesTableUpdateCompanionBuilder,
      (MessageRow, $$MessagesTableReferences),
      MessageRow,
      PrefetchHooks Function({bool plannedSlotsRefs})
    >;
typedef $$PlannedSlotsTableCreateCompanionBuilder =
    PlannedSlotsCompanion Function({
      required DateTime notifyAt,
      Value<String?> messageId,
      Value<int> rowid,
    });
typedef $$PlannedSlotsTableUpdateCompanionBuilder =
    PlannedSlotsCompanion Function({
      Value<DateTime> notifyAt,
      Value<String?> messageId,
      Value<int> rowid,
    });

final class $$PlannedSlotsTableReferences
    extends BaseReferences<_$AppDatabase, $PlannedSlotsTable, PlannedSlotRow> {
  $$PlannedSlotsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MessagesTable _messageIdTable(_$AppDatabase db) =>
      db.messages.createAlias('planned_slots__message_id__messages__id');

  $$MessagesTableProcessedTableManager? get messageId {
    final $_column = $_itemColumn<String>('message_id');
    if ($_column == null) return null;
    final manager = $$MessagesTableTableManager(
      $_db,
      $_db.messages,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_messageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlannedSlotsTableFilterComposer
    extends Composer<_$AppDatabase, $PlannedSlotsTable> {
  $$PlannedSlotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get notifyAt => $composableBuilder(
    column: $table.notifyAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MessagesTableFilterComposer get messageId {
    final $$MessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableFilterComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlannedSlotsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlannedSlotsTable> {
  $$PlannedSlotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get notifyAt => $composableBuilder(
    column: $table.notifyAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MessagesTableOrderingComposer get messageId {
    final $$MessagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableOrderingComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlannedSlotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlannedSlotsTable> {
  $$PlannedSlotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get notifyAt =>
      $composableBuilder(column: $table.notifyAt, builder: (column) => column);

  $$MessagesTableAnnotationComposer get messageId {
    final $$MessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlannedSlotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlannedSlotsTable,
          PlannedSlotRow,
          $$PlannedSlotsTableFilterComposer,
          $$PlannedSlotsTableOrderingComposer,
          $$PlannedSlotsTableAnnotationComposer,
          $$PlannedSlotsTableCreateCompanionBuilder,
          $$PlannedSlotsTableUpdateCompanionBuilder,
          (PlannedSlotRow, $$PlannedSlotsTableReferences),
          PlannedSlotRow,
          PrefetchHooks Function({bool messageId})
        > {
  $$PlannedSlotsTableTableManager(_$AppDatabase db, $PlannedSlotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlannedSlotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlannedSlotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlannedSlotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> notifyAt = const Value.absent(),
                Value<String?> messageId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlannedSlotsCompanion(
                notifyAt: notifyAt,
                messageId: messageId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime notifyAt,
                Value<String?> messageId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlannedSlotsCompanion.insert(
                notifyAt: notifyAt,
                messageId: messageId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlannedSlotsTable, PlannedSlotRow>(table),
                  $$PlannedSlotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({messageId = false}) {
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
                    if (messageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.messageId,
                        referencedTable: $$PlannedSlotsTableReferences
                            ._messageIdTable(db),
                        referencedColumn: $$PlannedSlotsTableReferences
                            ._messageIdTable(db)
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

typedef $$PlannedSlotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlannedSlotsTable,
      PlannedSlotRow,
      $$PlannedSlotsTableFilterComposer,
      $$PlannedSlotsTableOrderingComposer,
      $$PlannedSlotsTableAnnotationComposer,
      $$PlannedSlotsTableCreateCompanionBuilder,
      $$PlannedSlotsTableUpdateCompanionBuilder,
      (PlannedSlotRow, $$PlannedSlotsTableReferences),
      PlannedSlotRow,
      PrefetchHooks Function({bool messageId})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<NotificationSchedule> schedule,
      Value<DateTime?> lastSyncedAt,
      Value<bool> permissionRequested,
      Value<bool> promptDismissed,
      Value<ThemeChoice> theme,
      Value<bool> plusOwned,
      Value<List<({int hour, int minute})>> customTimes,
      Value<QuietHours?> quietHours,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<NotificationSchedule> schedule,
      Value<DateTime?> lastSyncedAt,
      Value<bool> permissionRequested,
      Value<bool> promptDismissed,
      Value<ThemeChoice> theme,
      Value<bool> plusOwned,
      Value<List<({int hour, int minute})>> customTimes,
      Value<QuietHours?> quietHours,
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
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    NotificationSchedule,
    NotificationSchedule,
    String
  >
  get schedule => $composableBuilder(
    column: $table.schedule,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get permissionRequested => $composableBuilder(
    column: $table.permissionRequested,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get promptDismissed => $composableBuilder(
    column: $table.promptDismissed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ThemeChoice, ThemeChoice, String> get theme =>
      $composableBuilder(
        column: $table.theme,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get plusOwned => $composableBuilder(
    column: $table.plusOwned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    List<({int hour, int minute})>,
    List<({int hour, int minute})>,
    String
  >
  get customTimes => $composableBuilder(
    column: $table.customTimes,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<QuietHours?, QuietHours, String>
  get quietHours => $composableBuilder(
    column: $table.quietHours,
    builder: (column) => ColumnWithTypeConverterFilters(column),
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
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schedule => $composableBuilder(
    column: $table.schedule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get permissionRequested => $composableBuilder(
    column: $table.permissionRequested,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get promptDismissed => $composableBuilder(
    column: $table.promptDismissed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get plusOwned => $composableBuilder(
    column: $table.plusOwned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customTimes => $composableBuilder(
    column: $table.customTimes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quietHours => $composableBuilder(
    column: $table.quietHours,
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
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<NotificationSchedule, String> get schedule =>
      $composableBuilder(column: $table.schedule, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get permissionRequested => $composableBuilder(
    column: $table.permissionRequested,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get promptDismissed => $composableBuilder(
    column: $table.promptDismissed,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ThemeChoice, String> get theme =>
      $composableBuilder(column: $table.theme, builder: (column) => column);

  GeneratedColumn<bool> get plusOwned =>
      $composableBuilder(column: $table.plusOwned, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<({int hour, int minute})>, String>
  get customTimes => $composableBuilder(
    column: $table.customTimes,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<QuietHours?, String> get quietHours =>
      $composableBuilder(
        column: $table.quietHours,
        builder: (column) => column,
      );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingsRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingsRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingsRow>,
          ),
          AppSettingsRow,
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
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<NotificationSchedule> schedule = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<bool> permissionRequested = const Value.absent(),
                Value<bool> promptDismissed = const Value.absent(),
                Value<ThemeChoice> theme = const Value.absent(),
                Value<bool> plusOwned = const Value.absent(),
                Value<List<({int hour, int minute})>> customTimes =
                    const Value.absent(),
                Value<QuietHours?> quietHours = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                schedule: schedule,
                lastSyncedAt: lastSyncedAt,
                permissionRequested: permissionRequested,
                promptDismissed: promptDismissed,
                theme: theme,
                plusOwned: plusOwned,
                customTimes: customTimes,
                quietHours: quietHours,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<NotificationSchedule> schedule = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<bool> permissionRequested = const Value.absent(),
                Value<bool> promptDismissed = const Value.absent(),
                Value<ThemeChoice> theme = const Value.absent(),
                Value<bool> plusOwned = const Value.absent(),
                Value<List<({int hour, int minute})>> customTimes =
                    const Value.absent(),
                Value<QuietHours?> quietHours = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                schedule: schedule,
                lastSyncedAt: lastSyncedAt,
                permissionRequested: permissionRequested,
                promptDismissed: promptDismissed,
                theme: theme,
                plusOwned: plusOwned,
                customTimes: customTimes,
                quietHours: quietHours,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTable,
                    AppSettingsRow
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
      AppSettingsRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingsRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingsRow>,
      ),
      AppSettingsRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MessagesTableTableManager get messages =>
      $$MessagesTableTableManager(_db, _db.messages);
  $$PlannedSlotsTableTableManager get plannedSlots =>
      $$PlannedSlotsTableTableManager(_db, _db.plannedSlots);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
