part of 'todo_database.dart';

// ignore_for_file: type=lint
class $SavedListsTable extends SavedLists
    with TableInfo<$SavedListsTable, SavedList> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedListsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _normalizedNameMeta = const VerificationMeta(
    'normalizedName',
  );
  @override
  late final GeneratedColumn<String> normalizedName = GeneratedColumn<String>(
    'normalized_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _frequencyMeta = const VerificationMeta(
    'frequency',
  );
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
    'frequency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdOnMeta = const VerificationMeta(
    'createdOn',
  );
  @override
  late final GeneratedColumn<String> createdOn = GeneratedColumn<String>(
    'created_on',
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    normalizedName,
    frequency,
    createdOn,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_lists';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedList> instance, {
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
    if (data.containsKey('normalized_name')) {
      context.handle(
        _normalizedNameMeta,
        normalizedName.isAcceptableOrUnknown(
          data['normalized_name']!,
          _normalizedNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedNameMeta);
    }
    if (data.containsKey('frequency')) {
      context.handle(
        _frequencyMeta,
        frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta),
      );
    } else if (isInserting) {
      context.missing(_frequencyMeta);
    }
    if (data.containsKey('created_on')) {
      context.handle(
        _createdOnMeta,
        createdOn.isAcceptableOrUnknown(data['created_on']!, _createdOnMeta),
      );
    } else if (isInserting) {
      context.missing(_createdOnMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedList map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedList(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      normalizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_name'],
      )!,
      frequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frequency'],
      )!,
      createdOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_on'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $SavedListsTable createAlias(String alias) {
    return $SavedListsTable(attachedDatabase, alias);
  }
}

class SavedList extends DataClass implements Insertable<SavedList> {
  final String id;
  final String name;
  final String normalizedName;
  final String frequency;
  final String createdOn;
  final int position;
  const SavedList({
    required this.id,
    required this.name,
    required this.normalizedName,
    required this.frequency,
    required this.createdOn,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['normalized_name'] = Variable<String>(normalizedName);
    map['frequency'] = Variable<String>(frequency);
    map['created_on'] = Variable<String>(createdOn);
    map['position'] = Variable<int>(position);
    return map;
  }

  SavedListsCompanion toCompanion(bool nullToAbsent) {
    return SavedListsCompanion(
      id: Value(id),
      name: Value(name),
      normalizedName: Value(normalizedName),
      frequency: Value(frequency),
      createdOn: Value(createdOn),
      position: Value(position),
    );
  }

  factory SavedList.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedList(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      normalizedName: serializer.fromJson<String>(json['normalizedName']),
      frequency: serializer.fromJson<String>(json['frequency']),
      createdOn: serializer.fromJson<String>(json['createdOn']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'normalizedName': serializer.toJson<String>(normalizedName),
      'frequency': serializer.toJson<String>(frequency),
      'createdOn': serializer.toJson<String>(createdOn),
      'position': serializer.toJson<int>(position),
    };
  }

  SavedList copyWith({
    String? id,
    String? name,
    String? normalizedName,
    String? frequency,
    String? createdOn,
    int? position,
  }) => SavedList(
    id: id ?? this.id,
    name: name ?? this.name,
    normalizedName: normalizedName ?? this.normalizedName,
    frequency: frequency ?? this.frequency,
    createdOn: createdOn ?? this.createdOn,
    position: position ?? this.position,
  );
  SavedList copyWithCompanion(SavedListsCompanion data) {
    return SavedList(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      normalizedName: data.normalizedName.present
          ? data.normalizedName.value
          : this.normalizedName,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      createdOn: data.createdOn.present ? data.createdOn.value : this.createdOn,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedList(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('frequency: $frequency, ')
          ..write('createdOn: $createdOn, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, normalizedName, frequency, createdOn, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedList &&
          other.id == this.id &&
          other.name == this.name &&
          other.normalizedName == this.normalizedName &&
          other.frequency == this.frequency &&
          other.createdOn == this.createdOn &&
          other.position == this.position);
}

class SavedListsCompanion extends UpdateCompanion<SavedList> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> normalizedName;
  final Value<String> frequency;
  final Value<String> createdOn;
  final Value<int> position;
  final Value<int> rowid;
  const SavedListsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.normalizedName = const Value.absent(),
    this.frequency = const Value.absent(),
    this.createdOn = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedListsCompanion.insert({
    required String id,
    required String name,
    required String normalizedName,
    required String frequency,
    required String createdOn,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       normalizedName = Value(normalizedName),
       frequency = Value(frequency),
       createdOn = Value(createdOn),
       position = Value(position);
  static Insertable<SavedList> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? normalizedName,
    Expression<String>? frequency,
    Expression<String>? createdOn,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (normalizedName != null) 'normalized_name': normalizedName,
      if (frequency != null) 'frequency': frequency,
      if (createdOn != null) 'created_on': createdOn,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedListsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? normalizedName,
    Value<String>? frequency,
    Value<String>? createdOn,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return SavedListsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      frequency: frequency ?? this.frequency,
      createdOn: createdOn ?? this.createdOn,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (normalizedName.present) {
      map['normalized_name'] = Variable<String>(normalizedName.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (createdOn.present) {
      map['created_on'] = Variable<String>(createdOn.value);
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
    return (StringBuffer('SavedListsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('frequency: $frequency, ')
          ..write('createdOn: $createdOn, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedTasksTable extends SavedTasks
    with TableInfo<$SavedTasksTable, SavedTask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _listIdMeta = const VerificationMeta('listId');
  @override
  late final GeneratedColumn<String> listId = GeneratedColumn<String>(
    'list_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES saved_lists (id) ON DELETE CASCADE',
    ),
  );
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _availableOnMeta = const VerificationMeta(
    'availableOn',
  );
  @override
  late final GeneratedColumn<String> availableOn = GeneratedColumn<String>(
    'available_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurrenceNumberMeta = const VerificationMeta(
    'occurrenceNumber',
  );
  @override
  late final GeneratedColumn<int> occurrenceNumber = GeneratedColumn<int>(
    'occurrence_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _successorScheduledMeta =
      const VerificationMeta('successorScheduled');
  @override
  late final GeneratedColumn<bool> successorScheduled = GeneratedColumn<bool>(
    'successor_scheduled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("successor_scheduled" IN (0, 1))',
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
  @override
  List<GeneratedColumn> get $columns => [
    listId,
    id,
    title,
    description,
    priority,
    dueDate,
    availableOn,
    occurrenceNumber,
    isCompleted,
    successorScheduled,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedTask> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listIdMeta);
    }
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
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('available_on')) {
      context.handle(
        _availableOnMeta,
        availableOn.isAcceptableOrUnknown(
          data['available_on']!,
          _availableOnMeta,
        ),
      );
    }
    if (data.containsKey('occurrence_number')) {
      context.handle(
        _occurrenceNumberMeta,
        occurrenceNumber.isAcceptableOrUnknown(
          data['occurrence_number']!,
          _occurrenceNumberMeta,
        ),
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
    } else if (isInserting) {
      context.missing(_isCompletedMeta);
    }
    if (data.containsKey('successor_scheduled')) {
      context.handle(
        _successorScheduledMeta,
        successorScheduled.isAcceptableOrUnknown(
          data['successor_scheduled']!,
          _successorScheduledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_successorScheduledMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {listId, id};
  @override
  SavedTask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedTask(
      listId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}list_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_date'],
      ),
      availableOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}available_on'],
      ),
      occurrenceNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurrence_number'],
      ),
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      successorScheduled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}successor_scheduled'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $SavedTasksTable createAlias(String alias) {
    return $SavedTasksTable(attachedDatabase, alias);
  }
}

class SavedTask extends DataClass implements Insertable<SavedTask> {
  final String listId;
  final String id;
  final String title;
  final String? description;
  final String priority;
  final String? dueDate;
  final String? availableOn;
  final int? occurrenceNumber;
  final bool isCompleted;
  final bool successorScheduled;
  final int position;
  const SavedTask({
    required this.listId,
    required this.id,
    required this.title,
    this.description,
    required this.priority,
    this.dueDate,
    this.availableOn,
    this.occurrenceNumber,
    required this.isCompleted,
    required this.successorScheduled,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['list_id'] = Variable<String>(listId);
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['priority'] = Variable<String>(priority);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(dueDate);
    }
    if (!nullToAbsent || availableOn != null) {
      map['available_on'] = Variable<String>(availableOn);
    }
    if (!nullToAbsent || occurrenceNumber != null) {
      map['occurrence_number'] = Variable<int>(occurrenceNumber);
    }
    map['is_completed'] = Variable<bool>(isCompleted);
    map['successor_scheduled'] = Variable<bool>(successorScheduled);
    map['position'] = Variable<int>(position);
    return map;
  }

  SavedTasksCompanion toCompanion(bool nullToAbsent) {
    return SavedTasksCompanion(
      listId: Value(listId),
      id: Value(id),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      priority: Value(priority),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      availableOn: availableOn == null && nullToAbsent
          ? const Value.absent()
          : Value(availableOn),
      occurrenceNumber: occurrenceNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(occurrenceNumber),
      isCompleted: Value(isCompleted),
      successorScheduled: Value(successorScheduled),
      position: Value(position),
    );
  }

  factory SavedTask.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedTask(
      listId: serializer.fromJson<String>(json['listId']),
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      priority: serializer.fromJson<String>(json['priority']),
      dueDate: serializer.fromJson<String?>(json['dueDate']),
      availableOn: serializer.fromJson<String?>(json['availableOn']),
      occurrenceNumber: serializer.fromJson<int?>(json['occurrenceNumber']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      successorScheduled: serializer.fromJson<bool>(json['successorScheduled']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'listId': serializer.toJson<String>(listId),
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'priority': serializer.toJson<String>(priority),
      'dueDate': serializer.toJson<String?>(dueDate),
      'availableOn': serializer.toJson<String?>(availableOn),
      'occurrenceNumber': serializer.toJson<int?>(occurrenceNumber),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'successorScheduled': serializer.toJson<bool>(successorScheduled),
      'position': serializer.toJson<int>(position),
    };
  }

  SavedTask copyWith({
    String? listId,
    String? id,
    String? title,
    Value<String?> description = const Value.absent(),
    String? priority,
    Value<String?> dueDate = const Value.absent(),
    Value<String?> availableOn = const Value.absent(),
    Value<int?> occurrenceNumber = const Value.absent(),
    bool? isCompleted,
    bool? successorScheduled,
    int? position,
  }) => SavedTask(
    listId: listId ?? this.listId,
    id: id ?? this.id,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    priority: priority ?? this.priority,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    availableOn: availableOn.present ? availableOn.value : this.availableOn,
    occurrenceNumber: occurrenceNumber.present
        ? occurrenceNumber.value
        : this.occurrenceNumber,
    isCompleted: isCompleted ?? this.isCompleted,
    successorScheduled: successorScheduled ?? this.successorScheduled,
    position: position ?? this.position,
  );
  SavedTask copyWithCompanion(SavedTasksCompanion data) {
    return SavedTask(
      listId: data.listId.present ? data.listId.value : this.listId,
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      priority: data.priority.present ? data.priority.value : this.priority,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      availableOn: data.availableOn.present
          ? data.availableOn.value
          : this.availableOn,
      occurrenceNumber: data.occurrenceNumber.present
          ? data.occurrenceNumber.value
          : this.occurrenceNumber,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      successorScheduled: data.successorScheduled.present
          ? data.successorScheduled.value
          : this.successorScheduled,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedTask(')
          ..write('listId: $listId, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('priority: $priority, ')
          ..write('dueDate: $dueDate, ')
          ..write('availableOn: $availableOn, ')
          ..write('occurrenceNumber: $occurrenceNumber, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('successorScheduled: $successorScheduled, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    listId,
    id,
    title,
    description,
    priority,
    dueDate,
    availableOn,
    occurrenceNumber,
    isCompleted,
    successorScheduled,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedTask &&
          other.listId == this.listId &&
          other.id == this.id &&
          other.title == this.title &&
          other.description == this.description &&
          other.priority == this.priority &&
          other.dueDate == this.dueDate &&
          other.availableOn == this.availableOn &&
          other.occurrenceNumber == this.occurrenceNumber &&
          other.isCompleted == this.isCompleted &&
          other.successorScheduled == this.successorScheduled &&
          other.position == this.position);
}

class SavedTasksCompanion extends UpdateCompanion<SavedTask> {
  final Value<String> listId;
  final Value<String> id;
  final Value<String> title;
  final Value<String?> description;
  final Value<String> priority;
  final Value<String?> dueDate;
  final Value<String?> availableOn;
  final Value<int?> occurrenceNumber;
  final Value<bool> isCompleted;
  final Value<bool> successorScheduled;
  final Value<int> position;
  final Value<int> rowid;
  const SavedTasksCompanion({
    this.listId = const Value.absent(),
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.priority = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.availableOn = const Value.absent(),
    this.occurrenceNumber = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.successorScheduled = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedTasksCompanion.insert({
    required String listId,
    required String id,
    required String title,
    this.description = const Value.absent(),
    required String priority,
    this.dueDate = const Value.absent(),
    this.availableOn = const Value.absent(),
    this.occurrenceNumber = const Value.absent(),
    required bool isCompleted,
    required bool successorScheduled,
    required int position,
    this.rowid = const Value.absent(),
  }) : listId = Value(listId),
       id = Value(id),
       title = Value(title),
       priority = Value(priority),
       isCompleted = Value(isCompleted),
       successorScheduled = Value(successorScheduled),
       position = Value(position);
  static Insertable<SavedTask> custom({
    Expression<String>? listId,
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? priority,
    Expression<String>? dueDate,
    Expression<String>? availableOn,
    Expression<int>? occurrenceNumber,
    Expression<bool>? isCompleted,
    Expression<bool>? successorScheduled,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (listId != null) 'list_id': listId,
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (priority != null) 'priority': priority,
      if (dueDate != null) 'due_date': dueDate,
      if (availableOn != null) 'available_on': availableOn,
      if (occurrenceNumber != null) 'occurrence_number': occurrenceNumber,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (successorScheduled != null) 'successor_scheduled': successorScheduled,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedTasksCompanion copyWith({
    Value<String>? listId,
    Value<String>? id,
    Value<String>? title,
    Value<String?>? description,
    Value<String>? priority,
    Value<String?>? dueDate,
    Value<String?>? availableOn,
    Value<int?>? occurrenceNumber,
    Value<bool>? isCompleted,
    Value<bool>? successorScheduled,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return SavedTasksCompanion(
      listId: listId ?? this.listId,
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      availableOn: availableOn ?? this.availableOn,
      occurrenceNumber: occurrenceNumber ?? this.occurrenceNumber,
      isCompleted: isCompleted ?? this.isCompleted,
      successorScheduled: successorScheduled ?? this.successorScheduled,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (listId.present) {
      map['list_id'] = Variable<String>(listId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (availableOn.present) {
      map['available_on'] = Variable<String>(availableOn.value);
    }
    if (occurrenceNumber.present) {
      map['occurrence_number'] = Variable<int>(occurrenceNumber.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (successorScheduled.present) {
      map['successor_scheduled'] = Variable<bool>(successorScheduled.value);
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
    return (StringBuffer('SavedTasksCompanion(')
          ..write('listId: $listId, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('priority: $priority, ')
          ..write('dueDate: $dueDate, ')
          ..write('availableOn: $availableOn, ')
          ..write('occurrenceNumber: $occurrenceNumber, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('successorScheduled: $successorScheduled, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedOutcomesTable extends SavedOutcomes
    with TableInfo<$SavedOutcomesTable, SavedOutcome> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedOutcomesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _listIdMeta = const VerificationMeta('listId');
  @override
  late final GeneratedColumn<String> listId = GeneratedColumn<String>(
    'list_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES saved_lists (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskTitleMeta = const VerificationMeta(
    'taskTitle',
  );
  @override
  late final GeneratedColumn<String> taskTitle = GeneratedColumn<String>(
    'task_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<String> recordedAt = GeneratedColumn<String>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _frequencyAtRecordingMeta =
      const VerificationMeta('frequencyAtRecording');
  @override
  late final GeneratedColumn<String> frequencyAtRecording =
      GeneratedColumn<String>(
        'frequency_at_recording',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _occurrenceNumberMeta = const VerificationMeta(
    'occurrenceNumber',
  );
  @override
  late final GeneratedColumn<int> occurrenceNumber = GeneratedColumn<int>(
    'occurrence_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    listId,
    taskId,
    taskTitle,
    recordedAt,
    frequencyAtRecording,
    occurrenceNumber,
    outcome,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_outcomes';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedOutcome> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listIdMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('task_title')) {
      context.handle(
        _taskTitleMeta,
        taskTitle.isAcceptableOrUnknown(data['task_title']!, _taskTitleMeta),
      );
    } else if (isInserting) {
      context.missing(_taskTitleMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('frequency_at_recording')) {
      context.handle(
        _frequencyAtRecordingMeta,
        frequencyAtRecording.isAcceptableOrUnknown(
          data['frequency_at_recording']!,
          _frequencyAtRecordingMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_frequencyAtRecordingMeta);
    }
    if (data.containsKey('occurrence_number')) {
      context.handle(
        _occurrenceNumberMeta,
        occurrenceNumber.isAcceptableOrUnknown(
          data['occurrence_number']!,
          _occurrenceNumberMeta,
        ),
      );
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {listId, taskId};
  @override
  SavedOutcome map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedOutcome(
      listId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}list_id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      taskTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_title'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorded_at'],
      )!,
      frequencyAtRecording: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frequency_at_recording'],
      )!,
      occurrenceNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurrence_number'],
      ),
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $SavedOutcomesTable createAlias(String alias) {
    return $SavedOutcomesTable(attachedDatabase, alias);
  }
}

class SavedOutcome extends DataClass implements Insertable<SavedOutcome> {
  final String listId;
  final String taskId;
  final String taskTitle;
  final String recordedAt;
  final String frequencyAtRecording;
  final int? occurrenceNumber;
  final String? outcome;
  final int position;
  const SavedOutcome({
    required this.listId,
    required this.taskId,
    required this.taskTitle,
    required this.recordedAt,
    required this.frequencyAtRecording,
    this.occurrenceNumber,
    this.outcome,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['list_id'] = Variable<String>(listId);
    map['task_id'] = Variable<String>(taskId);
    map['task_title'] = Variable<String>(taskTitle);
    map['recorded_at'] = Variable<String>(recordedAt);
    map['frequency_at_recording'] = Variable<String>(frequencyAtRecording);
    if (!nullToAbsent || occurrenceNumber != null) {
      map['occurrence_number'] = Variable<int>(occurrenceNumber);
    }
    if (!nullToAbsent || outcome != null) {
      map['outcome'] = Variable<String>(outcome);
    }
    map['position'] = Variable<int>(position);
    return map;
  }

  SavedOutcomesCompanion toCompanion(bool nullToAbsent) {
    return SavedOutcomesCompanion(
      listId: Value(listId),
      taskId: Value(taskId),
      taskTitle: Value(taskTitle),
      recordedAt: Value(recordedAt),
      frequencyAtRecording: Value(frequencyAtRecording),
      occurrenceNumber: occurrenceNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(occurrenceNumber),
      outcome: outcome == null && nullToAbsent
          ? const Value.absent()
          : Value(outcome),
      position: Value(position),
    );
  }

  factory SavedOutcome.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedOutcome(
      listId: serializer.fromJson<String>(json['listId']),
      taskId: serializer.fromJson<String>(json['taskId']),
      taskTitle: serializer.fromJson<String>(json['taskTitle']),
      recordedAt: serializer.fromJson<String>(json['recordedAt']),
      frequencyAtRecording: serializer.fromJson<String>(
        json['frequencyAtRecording'],
      ),
      occurrenceNumber: serializer.fromJson<int?>(json['occurrenceNumber']),
      outcome: serializer.fromJson<String?>(json['outcome']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'listId': serializer.toJson<String>(listId),
      'taskId': serializer.toJson<String>(taskId),
      'taskTitle': serializer.toJson<String>(taskTitle),
      'recordedAt': serializer.toJson<String>(recordedAt),
      'frequencyAtRecording': serializer.toJson<String>(frequencyAtRecording),
      'occurrenceNumber': serializer.toJson<int?>(occurrenceNumber),
      'outcome': serializer.toJson<String?>(outcome),
      'position': serializer.toJson<int>(position),
    };
  }

  SavedOutcome copyWith({
    String? listId,
    String? taskId,
    String? taskTitle,
    String? recordedAt,
    String? frequencyAtRecording,
    Value<int?> occurrenceNumber = const Value.absent(),
    Value<String?> outcome = const Value.absent(),
    int? position,
  }) => SavedOutcome(
    listId: listId ?? this.listId,
    taskId: taskId ?? this.taskId,
    taskTitle: taskTitle ?? this.taskTitle,
    recordedAt: recordedAt ?? this.recordedAt,
    frequencyAtRecording: frequencyAtRecording ?? this.frequencyAtRecording,
    occurrenceNumber: occurrenceNumber.present
        ? occurrenceNumber.value
        : this.occurrenceNumber,
    outcome: outcome.present ? outcome.value : this.outcome,
    position: position ?? this.position,
  );
  SavedOutcome copyWithCompanion(SavedOutcomesCompanion data) {
    return SavedOutcome(
      listId: data.listId.present ? data.listId.value : this.listId,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      taskTitle: data.taskTitle.present ? data.taskTitle.value : this.taskTitle,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      frequencyAtRecording: data.frequencyAtRecording.present
          ? data.frequencyAtRecording.value
          : this.frequencyAtRecording,
      occurrenceNumber: data.occurrenceNumber.present
          ? data.occurrenceNumber.value
          : this.occurrenceNumber,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedOutcome(')
          ..write('listId: $listId, ')
          ..write('taskId: $taskId, ')
          ..write('taskTitle: $taskTitle, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('frequencyAtRecording: $frequencyAtRecording, ')
          ..write('occurrenceNumber: $occurrenceNumber, ')
          ..write('outcome: $outcome, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    listId,
    taskId,
    taskTitle,
    recordedAt,
    frequencyAtRecording,
    occurrenceNumber,
    outcome,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedOutcome &&
          other.listId == this.listId &&
          other.taskId == this.taskId &&
          other.taskTitle == this.taskTitle &&
          other.recordedAt == this.recordedAt &&
          other.frequencyAtRecording == this.frequencyAtRecording &&
          other.occurrenceNumber == this.occurrenceNumber &&
          other.outcome == this.outcome &&
          other.position == this.position);
}

class SavedOutcomesCompanion extends UpdateCompanion<SavedOutcome> {
  final Value<String> listId;
  final Value<String> taskId;
  final Value<String> taskTitle;
  final Value<String> recordedAt;
  final Value<String> frequencyAtRecording;
  final Value<int?> occurrenceNumber;
  final Value<String?> outcome;
  final Value<int> position;
  final Value<int> rowid;
  const SavedOutcomesCompanion({
    this.listId = const Value.absent(),
    this.taskId = const Value.absent(),
    this.taskTitle = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.frequencyAtRecording = const Value.absent(),
    this.occurrenceNumber = const Value.absent(),
    this.outcome = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedOutcomesCompanion.insert({
    required String listId,
    required String taskId,
    required String taskTitle,
    required String recordedAt,
    required String frequencyAtRecording,
    this.occurrenceNumber = const Value.absent(),
    this.outcome = const Value.absent(),
    required int position,
    this.rowid = const Value.absent(),
  }) : listId = Value(listId),
       taskId = Value(taskId),
       taskTitle = Value(taskTitle),
       recordedAt = Value(recordedAt),
       frequencyAtRecording = Value(frequencyAtRecording),
       position = Value(position);
  static Insertable<SavedOutcome> custom({
    Expression<String>? listId,
    Expression<String>? taskId,
    Expression<String>? taskTitle,
    Expression<String>? recordedAt,
    Expression<String>? frequencyAtRecording,
    Expression<int>? occurrenceNumber,
    Expression<String>? outcome,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (listId != null) 'list_id': listId,
      if (taskId != null) 'task_id': taskId,
      if (taskTitle != null) 'task_title': taskTitle,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (frequencyAtRecording != null)
        'frequency_at_recording': frequencyAtRecording,
      if (occurrenceNumber != null) 'occurrence_number': occurrenceNumber,
      if (outcome != null) 'outcome': outcome,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedOutcomesCompanion copyWith({
    Value<String>? listId,
    Value<String>? taskId,
    Value<String>? taskTitle,
    Value<String>? recordedAt,
    Value<String>? frequencyAtRecording,
    Value<int?>? occurrenceNumber,
    Value<String?>? outcome,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return SavedOutcomesCompanion(
      listId: listId ?? this.listId,
      taskId: taskId ?? this.taskId,
      taskTitle: taskTitle ?? this.taskTitle,
      recordedAt: recordedAt ?? this.recordedAt,
      frequencyAtRecording: frequencyAtRecording ?? this.frequencyAtRecording,
      occurrenceNumber: occurrenceNumber ?? this.occurrenceNumber,
      outcome: outcome ?? this.outcome,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (listId.present) {
      map['list_id'] = Variable<String>(listId.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (taskTitle.present) {
      map['task_title'] = Variable<String>(taskTitle.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<String>(recordedAt.value);
    }
    if (frequencyAtRecording.present) {
      map['frequency_at_recording'] = Variable<String>(
        frequencyAtRecording.value,
      );
    }
    if (occurrenceNumber.present) {
      map['occurrence_number'] = Variable<int>(occurrenceNumber.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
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
    return (StringBuffer('SavedOutcomesCompanion(')
          ..write('listId: $listId, ')
          ..write('taskId: $taskId, ')
          ..write('taskTitle: $taskTitle, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('frequencyAtRecording: $frequencyAtRecording, ')
          ..write('occurrenceNumber: $occurrenceNumber, ')
          ..write('outcome: $outcome, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$TodoDatabase extends GeneratedDatabase {
  _$TodoDatabase(QueryExecutor e) : super(e);
  $TodoDatabaseManager get managers => $TodoDatabaseManager(this);
  late final $SavedListsTable savedLists = $SavedListsTable(this);
  late final $SavedTasksTable savedTasks = $SavedTasksTable(this);
  late final $SavedOutcomesTable savedOutcomes = $SavedOutcomesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    savedLists,
    savedTasks,
    savedOutcomes,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'saved_lists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('saved_tasks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'saved_lists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('saved_outcomes', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SavedListsTableCreateCompanionBuilder = SavedListsCompanion Function({
  required String id,
  required String name,
  required String normalizedName,
  required String frequency,
  required String createdOn,
  required int position,
  Value<int> rowid,
});
typedef $$SavedListsTableUpdateCompanionBuilder = SavedListsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> normalizedName,
  Value<String> frequency,
  Value<String> createdOn,
  Value<int> position,
  Value<int> rowid,
});

final class $$SavedListsTableReferences
    extends BaseReferences<_$TodoDatabase, $SavedListsTable, SavedList> {
  $$SavedListsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SavedTasksTable, List<SavedTask>>
  _savedTasksRefsTable(_$TodoDatabase db) => MultiTypedResultKey.fromTable(
    db.savedTasks,
    aliasName: 'saved_lists__id__saved_tasks__list_id',
  );

  $$SavedTasksTableProcessedTableManager get savedTasksRefs {
    final manager = $$SavedTasksTableTableManager(
      $_db,
      $_db.savedTasks,
    ).filter((f) => f.listId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_savedTasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SavedOutcomesTable, List<SavedOutcome>>
  _savedOutcomesRefsTable(_$TodoDatabase db) => MultiTypedResultKey.fromTable(
    db.savedOutcomes,
    aliasName: 'saved_lists__id__saved_outcomes__list_id',
  );

  $$SavedOutcomesTableProcessedTableManager get savedOutcomesRefs {
    final manager = $$SavedOutcomesTableTableManager(
      $_db,
      $_db.savedOutcomes,
    ).filter((f) => f.listId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_savedOutcomesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SavedListsTableFilterComposer
    extends Composer<_$TodoDatabase, $SavedListsTable> {
  $$SavedListsTableFilterComposer({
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

  ColumnFilters<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdOn => $composableBuilder(
    column: $table.createdOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> savedTasksRefs(
    Expression<bool> Function($$SavedTasksTableFilterComposer f) f,
  ) {
    final $$SavedTasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedTasks,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedTasksTableFilterComposer(
            $db: $db,
            $table: $db.savedTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> savedOutcomesRefs(
    Expression<bool> Function($$SavedOutcomesTableFilterComposer f) f,
  ) {
    final $$SavedOutcomesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedOutcomes,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedOutcomesTableFilterComposer(
            $db: $db,
            $table: $db.savedOutcomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SavedListsTableOrderingComposer
    extends Composer<_$TodoDatabase, $SavedListsTable> {
  $$SavedListsTableOrderingComposer({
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

  ColumnOrderings<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdOn => $composableBuilder(
    column: $table.createdOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedListsTableAnnotationComposer
    extends Composer<_$TodoDatabase, $SavedListsTable> {
  $$SavedListsTableAnnotationComposer({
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

  GeneratedColumn<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<String> get createdOn =>
      $composableBuilder(column: $table.createdOn, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  Expression<T> savedTasksRefs<T extends Object>(
    Expression<T> Function($$SavedTasksTableAnnotationComposer a) f,
  ) {
    final $$SavedTasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedTasks,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedTasksTableAnnotationComposer(
            $db: $db,
            $table: $db.savedTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> savedOutcomesRefs<T extends Object>(
    Expression<T> Function($$SavedOutcomesTableAnnotationComposer a) f,
  ) {
    final $$SavedOutcomesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedOutcomes,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedOutcomesTableAnnotationComposer(
            $db: $db,
            $table: $db.savedOutcomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SavedListsTableTableManager
    extends
        RootTableManager<
          _$TodoDatabase,
          $SavedListsTable,
          SavedList,
          $$SavedListsTableFilterComposer,
          $$SavedListsTableOrderingComposer,
          $$SavedListsTableAnnotationComposer,
          $$SavedListsTableCreateCompanionBuilder,
          $$SavedListsTableUpdateCompanionBuilder,
          (SavedList, $$SavedListsTableReferences),
          SavedList,
          PrefetchHooks Function({bool savedTasksRefs, bool savedOutcomesRefs})
        > {
  $$SavedListsTableTableManager(_$TodoDatabase db, $SavedListsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedListsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedListsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedListsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> normalizedName = const Value.absent(),
                Value<String> frequency = const Value.absent(),
                Value<String> createdOn = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedListsCompanion(
                id: id,
                name: name,
                normalizedName: normalizedName,
                frequency: frequency,
                createdOn: createdOn,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String normalizedName,
                required String frequency,
                required String createdOn,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => SavedListsCompanion.insert(
                id: id,
                name: name,
                normalizedName: normalizedName,
                frequency: frequency,
                createdOn: createdOn,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedListsTable, SavedList>(table),
                  $$SavedListsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({savedTasksRefs = false, savedOutcomesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (savedTasksRefs) db.savedTasks,
                    if (savedOutcomesRefs) db.savedOutcomes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (savedTasksRefs)
                        await $_getPrefetchedDataByColumns<
                          SavedList,
                          $SavedListsTable,
                          SavedTask,
                          $SavedTasksTable
                        >(
                          currentTable: table,
                          referencedTable: $$SavedListsTableReferences
                              ._savedTasksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SavedListsTableReferences(
                                db,
                                table,
                                p0,
                              ).savedTasksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'list_id',
                          typedResults: items,
                        ),
                      if (savedOutcomesRefs)
                        await $_getPrefetchedDataByColumns<
                          SavedList,
                          $SavedListsTable,
                          SavedOutcome,
                          $SavedOutcomesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SavedListsTableReferences
                              ._savedOutcomesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SavedListsTableReferences(
                                db,
                                table,
                                p0,
                              ).savedOutcomesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'list_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SavedListsTableProcessedTableManager =
    ProcessedTableManager<
      _$TodoDatabase,
      $SavedListsTable,
      SavedList,
      $$SavedListsTableFilterComposer,
      $$SavedListsTableOrderingComposer,
      $$SavedListsTableAnnotationComposer,
      $$SavedListsTableCreateCompanionBuilder,
      $$SavedListsTableUpdateCompanionBuilder,
      (SavedList, $$SavedListsTableReferences),
      SavedList,
      PrefetchHooks Function({bool savedTasksRefs, bool savedOutcomesRefs})
    >;
typedef $$SavedTasksTableCreateCompanionBuilder = SavedTasksCompanion Function({
  required String listId,
  required String id,
  required String title,
  Value<String?> description,
  required String priority,
  Value<String?> dueDate,
  Value<String?> availableOn,
  Value<int?> occurrenceNumber,
  required bool isCompleted,
  required bool successorScheduled,
  required int position,
  Value<int> rowid,
});
typedef $$SavedTasksTableUpdateCompanionBuilder = SavedTasksCompanion Function({
  Value<String> listId,
  Value<String> id,
  Value<String> title,
  Value<String?> description,
  Value<String> priority,
  Value<String?> dueDate,
  Value<String?> availableOn,
  Value<int?> occurrenceNumber,
  Value<bool> isCompleted,
  Value<bool> successorScheduled,
  Value<int> position,
  Value<int> rowid,
});

final class $$SavedTasksTableReferences
    extends BaseReferences<_$TodoDatabase, $SavedTasksTable, SavedTask> {
  $$SavedTasksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SavedListsTable _listIdTable(_$TodoDatabase db) =>
      db.savedLists.createAlias('saved_tasks__list_id__saved_lists__id');

  $$SavedListsTableProcessedTableManager get listId {
    final $_column = $_itemColumn<String>('list_id')!;

    final manager = $$SavedListsTableTableManager(
      $_db,
      $_db.savedLists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_listIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SavedTasksTableFilterComposer
    extends Composer<_$TodoDatabase, $SavedTasksTable> {
  $$SavedTasksTableFilterComposer({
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

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get availableOn => $composableBuilder(
    column: $table.availableOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurrenceNumber => $composableBuilder(
    column: $table.occurrenceNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get successorScheduled => $composableBuilder(
    column: $table.successorScheduled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$SavedListsTableFilterComposer get listId {
    final $$SavedListsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.savedLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedListsTableFilterComposer(
            $db: $db,
            $table: $db.savedLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedTasksTableOrderingComposer
    extends Composer<_$TodoDatabase, $SavedTasksTable> {
  $$SavedTasksTableOrderingComposer({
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

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get availableOn => $composableBuilder(
    column: $table.availableOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurrenceNumber => $composableBuilder(
    column: $table.occurrenceNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get successorScheduled => $composableBuilder(
    column: $table.successorScheduled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$SavedListsTableOrderingComposer get listId {
    final $$SavedListsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.savedLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedListsTableOrderingComposer(
            $db: $db,
            $table: $db.savedLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedTasksTableAnnotationComposer
    extends Composer<_$TodoDatabase, $SavedTasksTable> {
  $$SavedTasksTableAnnotationComposer({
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

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get availableOn => $composableBuilder(
    column: $table.availableOn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get occurrenceNumber => $composableBuilder(
    column: $table.occurrenceNumber,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get successorScheduled => $composableBuilder(
    column: $table.successorScheduled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$SavedListsTableAnnotationComposer get listId {
    final $$SavedListsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.savedLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedListsTableAnnotationComposer(
            $db: $db,
            $table: $db.savedLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedTasksTableTableManager
    extends
        RootTableManager<
          _$TodoDatabase,
          $SavedTasksTable,
          SavedTask,
          $$SavedTasksTableFilterComposer,
          $$SavedTasksTableOrderingComposer,
          $$SavedTasksTableAnnotationComposer,
          $$SavedTasksTableCreateCompanionBuilder,
          $$SavedTasksTableUpdateCompanionBuilder,
          (SavedTask, $$SavedTasksTableReferences),
          SavedTask,
          PrefetchHooks Function({bool listId})
        > {
  $$SavedTasksTableTableManager(_$TodoDatabase db, $SavedTasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> listId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String?> dueDate = const Value.absent(),
                Value<String?> availableOn = const Value.absent(),
                Value<int?> occurrenceNumber = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<bool> successorScheduled = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedTasksCompanion(
                listId: listId,
                id: id,
                title: title,
                description: description,
                priority: priority,
                dueDate: dueDate,
                availableOn: availableOn,
                occurrenceNumber: occurrenceNumber,
                isCompleted: isCompleted,
                successorScheduled: successorScheduled,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String listId,
                required String id,
                required String title,
                Value<String?> description = const Value.absent(),
                required String priority,
                Value<String?> dueDate = const Value.absent(),
                Value<String?> availableOn = const Value.absent(),
                Value<int?> occurrenceNumber = const Value.absent(),
                required bool isCompleted,
                required bool successorScheduled,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => SavedTasksCompanion.insert(
                listId: listId,
                id: id,
                title: title,
                description: description,
                priority: priority,
                dueDate: dueDate,
                availableOn: availableOn,
                occurrenceNumber: occurrenceNumber,
                isCompleted: isCompleted,
                successorScheduled: successorScheduled,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedTasksTable, SavedTask>(table),
                  $$SavedTasksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({listId = false}) {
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
                    if (listId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.listId,
                        referencedTable: $$SavedTasksTableReferences
                            ._listIdTable(db),
                        referencedColumn: $$SavedTasksTableReferences
                            ._listIdTable(db)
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

typedef $$SavedTasksTableProcessedTableManager =
    ProcessedTableManager<
      _$TodoDatabase,
      $SavedTasksTable,
      SavedTask,
      $$SavedTasksTableFilterComposer,
      $$SavedTasksTableOrderingComposer,
      $$SavedTasksTableAnnotationComposer,
      $$SavedTasksTableCreateCompanionBuilder,
      $$SavedTasksTableUpdateCompanionBuilder,
      (SavedTask, $$SavedTasksTableReferences),
      SavedTask,
      PrefetchHooks Function({bool listId})
    >;
typedef $$SavedOutcomesTableCreateCompanionBuilder =
    SavedOutcomesCompanion Function({
      required String listId,
      required String taskId,
      required String taskTitle,
      required String recordedAt,
      required String frequencyAtRecording,
      Value<int?> occurrenceNumber,
      Value<String?> outcome,
      required int position,
      Value<int> rowid,
    });
typedef $$SavedOutcomesTableUpdateCompanionBuilder =
    SavedOutcomesCompanion Function({
      Value<String> listId,
      Value<String> taskId,
      Value<String> taskTitle,
      Value<String> recordedAt,
      Value<String> frequencyAtRecording,
      Value<int?> occurrenceNumber,
      Value<String?> outcome,
      Value<int> position,
      Value<int> rowid,
    });

final class $$SavedOutcomesTableReferences
    extends BaseReferences<_$TodoDatabase, $SavedOutcomesTable, SavedOutcome> {
  $$SavedOutcomesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SavedListsTable _listIdTable(_$TodoDatabase db) =>
      db.savedLists.createAlias('saved_outcomes__list_id__saved_lists__id');

  $$SavedListsTableProcessedTableManager get listId {
    final $_column = $_itemColumn<String>('list_id')!;

    final manager = $$SavedListsTableTableManager(
      $_db,
      $_db.savedLists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_listIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SavedOutcomesTableFilterComposer
    extends Composer<_$TodoDatabase, $SavedOutcomesTable> {
  $$SavedOutcomesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskTitle => $composableBuilder(
    column: $table.taskTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frequencyAtRecording => $composableBuilder(
    column: $table.frequencyAtRecording,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurrenceNumber => $composableBuilder(
    column: $table.occurrenceNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$SavedListsTableFilterComposer get listId {
    final $$SavedListsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.savedLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedListsTableFilterComposer(
            $db: $db,
            $table: $db.savedLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedOutcomesTableOrderingComposer
    extends Composer<_$TodoDatabase, $SavedOutcomesTable> {
  $$SavedOutcomesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskTitle => $composableBuilder(
    column: $table.taskTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequencyAtRecording => $composableBuilder(
    column: $table.frequencyAtRecording,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurrenceNumber => $composableBuilder(
    column: $table.occurrenceNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$SavedListsTableOrderingComposer get listId {
    final $$SavedListsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.savedLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedListsTableOrderingComposer(
            $db: $db,
            $table: $db.savedLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedOutcomesTableAnnotationComposer
    extends Composer<_$TodoDatabase, $SavedOutcomesTable> {
  $$SavedOutcomesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<String> get taskTitle =>
      $composableBuilder(column: $table.taskTitle, builder: (column) => column);

  GeneratedColumn<String> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get frequencyAtRecording => $composableBuilder(
    column: $table.frequencyAtRecording,
    builder: (column) => column,
  );

  GeneratedColumn<int> get occurrenceNumber => $composableBuilder(
    column: $table.occurrenceNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$SavedListsTableAnnotationComposer get listId {
    final $$SavedListsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.savedLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedListsTableAnnotationComposer(
            $db: $db,
            $table: $db.savedLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedOutcomesTableTableManager
    extends
        RootTableManager<
          _$TodoDatabase,
          $SavedOutcomesTable,
          SavedOutcome,
          $$SavedOutcomesTableFilterComposer,
          $$SavedOutcomesTableOrderingComposer,
          $$SavedOutcomesTableAnnotationComposer,
          $$SavedOutcomesTableCreateCompanionBuilder,
          $$SavedOutcomesTableUpdateCompanionBuilder,
          (SavedOutcome, $$SavedOutcomesTableReferences),
          SavedOutcome,
          PrefetchHooks Function({bool listId})
        > {
  $$SavedOutcomesTableTableManager(_$TodoDatabase db, $SavedOutcomesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedOutcomesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedOutcomesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedOutcomesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> listId = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> taskTitle = const Value.absent(),
                Value<String> recordedAt = const Value.absent(),
                Value<String> frequencyAtRecording = const Value.absent(),
                Value<int?> occurrenceNumber = const Value.absent(),
                Value<String?> outcome = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedOutcomesCompanion(
                listId: listId,
                taskId: taskId,
                taskTitle: taskTitle,
                recordedAt: recordedAt,
                frequencyAtRecording: frequencyAtRecording,
                occurrenceNumber: occurrenceNumber,
                outcome: outcome,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String listId,
                required String taskId,
                required String taskTitle,
                required String recordedAt,
                required String frequencyAtRecording,
                Value<int?> occurrenceNumber = const Value.absent(),
                Value<String?> outcome = const Value.absent(),
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => SavedOutcomesCompanion.insert(
                listId: listId,
                taskId: taskId,
                taskTitle: taskTitle,
                recordedAt: recordedAt,
                frequencyAtRecording: frequencyAtRecording,
                occurrenceNumber: occurrenceNumber,
                outcome: outcome,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedOutcomesTable, SavedOutcome>(table),
                  $$SavedOutcomesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({listId = false}) {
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
                    if (listId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.listId,
                        referencedTable: $$SavedOutcomesTableReferences
                            ._listIdTable(db),
                        referencedColumn: $$SavedOutcomesTableReferences
                            ._listIdTable(db)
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

typedef $$SavedOutcomesTableProcessedTableManager =
    ProcessedTableManager<
      _$TodoDatabase,
      $SavedOutcomesTable,
      SavedOutcome,
      $$SavedOutcomesTableFilterComposer,
      $$SavedOutcomesTableOrderingComposer,
      $$SavedOutcomesTableAnnotationComposer,
      $$SavedOutcomesTableCreateCompanionBuilder,
      $$SavedOutcomesTableUpdateCompanionBuilder,
      (SavedOutcome, $$SavedOutcomesTableReferences),
      SavedOutcome,
      PrefetchHooks Function({bool listId})
    >;

class $TodoDatabaseManager {
  final _$TodoDatabase _db;
  $TodoDatabaseManager(this._db);
  $$SavedListsTableTableManager get savedLists =>
      $$SavedListsTableTableManager(_db, _db.savedLists);
  $$SavedTasksTableTableManager get savedTasks =>
      $$SavedTasksTableTableManager(_db, _db.savedTasks);
  $$SavedOutcomesTableTableManager get savedOutcomes =>
      $$SavedOutcomesTableTableManager(_db, _db.savedOutcomes);
}
