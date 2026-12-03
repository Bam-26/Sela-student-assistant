// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ItemsTable extends Items with TableInfo<$ItemsTable, ItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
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
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _startAtMeta = const VerificationMeta(
    'startAt',
  );
  @override
  late final GeneratedColumn<int> startAt = GeneratedColumn<int>(
    'start_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endAtMeta = const VerificationMeta('endAt');
  @override
  late final GeneratedColumn<int> endAt = GeneratedColumn<int>(
    'end_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<int> dueAt = GeneratedColumn<int>(
    'due_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estimateMinutesMeta = const VerificationMeta(
    'estimateMinutes',
  );
  @override
  late final GeneratedColumn<int> estimateMinutes = GeneratedColumn<int>(
    'estimate_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _doneAtMeta = const VerificationMeta('doneAt');
  @override
  late final GeneratedColumn<int> doneAt = GeneratedColumn<int>(
    'done_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _courseIdMeta = const VerificationMeta(
    'courseId',
  );
  @override
  late final GeneratedColumn<String> courseId = GeneratedColumn<String>(
    'course_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _wishKindMeta = const VerificationMeta(
    'wishKind',
  );
  @override
  late final GeneratedColumn<String> wishKind = GeneratedColumn<String>(
    'wish_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceMinorMeta = const VerificationMeta(
    'priceMinor',
  );
  @override
  late final GeneratedColumn<int> priceMinor = GeneratedColumn<int>(
    'price_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceCurrencyMeta = const VerificationMeta(
    'priceCurrency',
  );
  @override
  late final GeneratedColumn<String> priceCurrency = GeneratedColumn<String>(
    'price_currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkMeta = const VerificationMeta('link');
  @override
  late final GeneratedColumn<String> link = GeneratedColumn<String>(
    'link',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _starredMeta = const VerificationMeta(
    'starred',
  );
  @override
  late final GeneratedColumn<bool> starred = GeneratedColumn<bool>(
    'starred',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("starred" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _boughtAtMeta = const VerificationMeta(
    'boughtAt',
  );
  @override
  late final GeneratedColumn<int> boughtAt = GeneratedColumn<int>(
    'bought_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repeatJsonMeta = const VerificationMeta(
    'repeatJson',
  );
  @override
  late final GeneratedColumn<String> repeatJson = GeneratedColumn<String>(
    'repeat_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _workSessionsJsonMeta = const VerificationMeta(
    'workSessionsJson',
  );
  @override
  late final GeneratedColumn<String> workSessionsJson = GeneratedColumn<String>(
    'work_sessions_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _seriesIdMeta = const VerificationMeta(
    'seriesId',
  );
  @override
  late final GeneratedColumn<String> seriesId = GeneratedColumn<String>(
    'series_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    title,
    body,
    startAt,
    endAt,
    dueAt,
    estimateMinutes,
    done,
    doneAt,
    tags,
    courseId,
    location,
    createdAt,
    updatedAt,
    source,
    wishKind,
    priceMinor,
    priceCurrency,
    link,
    starred,
    boughtAt,
    repeatJson,
    workSessionsJson,
    seriesId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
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
    }
    if (data.containsKey('start_at')) {
      context.handle(
        _startAtMeta,
        startAt.isAcceptableOrUnknown(data['start_at']!, _startAtMeta),
      );
    }
    if (data.containsKey('end_at')) {
      context.handle(
        _endAtMeta,
        endAt.isAcceptableOrUnknown(data['end_at']!, _endAtMeta),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    }
    if (data.containsKey('estimate_minutes')) {
      context.handle(
        _estimateMinutesMeta,
        estimateMinutes.isAcceptableOrUnknown(
          data['estimate_minutes']!,
          _estimateMinutesMeta,
        ),
      );
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    if (data.containsKey('done_at')) {
      context.handle(
        _doneAtMeta,
        doneAt.isAcceptableOrUnknown(data['done_at']!, _doneAtMeta),
      );
    }
    if (data.containsKey('tags')) {
      context.handle(
        _tagsMeta,
        tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta),
      );
    }
    if (data.containsKey('course_id')) {
      context.handle(
        _courseIdMeta,
        courseId.isAcceptableOrUnknown(data['course_id']!, _courseIdMeta),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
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
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('wish_kind')) {
      context.handle(
        _wishKindMeta,
        wishKind.isAcceptableOrUnknown(data['wish_kind']!, _wishKindMeta),
      );
    }
    if (data.containsKey('price_minor')) {
      context.handle(
        _priceMinorMeta,
        priceMinor.isAcceptableOrUnknown(data['price_minor']!, _priceMinorMeta),
      );
    }
    if (data.containsKey('price_currency')) {
      context.handle(
        _priceCurrencyMeta,
        priceCurrency.isAcceptableOrUnknown(
          data['price_currency']!,
          _priceCurrencyMeta,
        ),
      );
    }
    if (data.containsKey('link')) {
      context.handle(
        _linkMeta,
        link.isAcceptableOrUnknown(data['link']!, _linkMeta),
      );
    }
    if (data.containsKey('starred')) {
      context.handle(
        _starredMeta,
        starred.isAcceptableOrUnknown(data['starred']!, _starredMeta),
      );
    }
    if (data.containsKey('bought_at')) {
      context.handle(
        _boughtAtMeta,
        boughtAt.isAcceptableOrUnknown(data['bought_at']!, _boughtAtMeta),
      );
    }
    if (data.containsKey('repeat_json')) {
      context.handle(
        _repeatJsonMeta,
        repeatJson.isAcceptableOrUnknown(data['repeat_json']!, _repeatJsonMeta),
      );
    }
    if (data.containsKey('work_sessions_json')) {
      context.handle(
        _workSessionsJsonMeta,
        workSessionsJson.isAcceptableOrUnknown(
          data['work_sessions_json']!,
          _workSessionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('series_id')) {
      context.handle(
        _seriesIdMeta,
        seriesId.isAcceptableOrUnknown(data['series_id']!, _seriesIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      startAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_at'],
      ),
      endAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_at'],
      ),
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_at'],
      ),
      estimateMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimate_minutes'],
      ),
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
      doneAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}done_at'],
      ),
      tags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags'],
      )!,
      courseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_id'],
      ),
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      wishKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wish_kind'],
      ),
      priceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_minor'],
      ),
      priceCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price_currency'],
      ),
      link: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link'],
      ),
      starred: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}starred'],
      )!,
      boughtAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bought_at'],
      ),
      repeatJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_json'],
      ),
      workSessionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}work_sessions_json'],
      )!,
      seriesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}series_id'],
      ),
    );
  }

  @override
  $ItemsTable createAlias(String alias) {
    return $ItemsTable(attachedDatabase, alias);
  }
}

class ItemRow extends DataClass implements Insertable<ItemRow> {
  final String id;
  final String type;
  final String title;
  final String body;
  final int? startAt;
  final int? endAt;
  final int? dueAt;
  final int? estimateMinutes;
  final bool done;
  final int? doneAt;

  /// Comma-separated list.
  final String tags;
  final String? courseId;
  final String? location;
  final int createdAt;
  final int updatedAt;
  final String source;
  final String? wishKind;
  final int? priceMinor;
  final String? priceCurrency;
  final String? link;
  final bool starred;
  final int? boughtAt;
  final String? repeatJson;
  final String workSessionsJson;
  final String? seriesId;
  const ItemRow({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.startAt,
    this.endAt,
    this.dueAt,
    this.estimateMinutes,
    required this.done,
    this.doneAt,
    required this.tags,
    this.courseId,
    this.location,
    required this.createdAt,
    required this.updatedAt,
    required this.source,
    this.wishKind,
    this.priceMinor,
    this.priceCurrency,
    this.link,
    required this.starred,
    this.boughtAt,
    this.repeatJson,
    required this.workSessionsJson,
    this.seriesId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || startAt != null) {
      map['start_at'] = Variable<int>(startAt);
    }
    if (!nullToAbsent || endAt != null) {
      map['end_at'] = Variable<int>(endAt);
    }
    if (!nullToAbsent || dueAt != null) {
      map['due_at'] = Variable<int>(dueAt);
    }
    if (!nullToAbsent || estimateMinutes != null) {
      map['estimate_minutes'] = Variable<int>(estimateMinutes);
    }
    map['done'] = Variable<bool>(done);
    if (!nullToAbsent || doneAt != null) {
      map['done_at'] = Variable<int>(doneAt);
    }
    map['tags'] = Variable<String>(tags);
    if (!nullToAbsent || courseId != null) {
      map['course_id'] = Variable<String>(courseId);
    }
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || wishKind != null) {
      map['wish_kind'] = Variable<String>(wishKind);
    }
    if (!nullToAbsent || priceMinor != null) {
      map['price_minor'] = Variable<int>(priceMinor);
    }
    if (!nullToAbsent || priceCurrency != null) {
      map['price_currency'] = Variable<String>(priceCurrency);
    }
    if (!nullToAbsent || link != null) {
      map['link'] = Variable<String>(link);
    }
    map['starred'] = Variable<bool>(starred);
    if (!nullToAbsent || boughtAt != null) {
      map['bought_at'] = Variable<int>(boughtAt);
    }
    if (!nullToAbsent || repeatJson != null) {
      map['repeat_json'] = Variable<String>(repeatJson);
    }
    map['work_sessions_json'] = Variable<String>(workSessionsJson);
    if (!nullToAbsent || seriesId != null) {
      map['series_id'] = Variable<String>(seriesId);
    }
    return map;
  }

  ItemsCompanion toCompanion(bool nullToAbsent) {
    return ItemsCompanion(
      id: Value(id),
      type: Value(type),
      title: Value(title),
      body: Value(body),
      startAt: startAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startAt),
      endAt: endAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endAt),
      dueAt: dueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dueAt),
      estimateMinutes: estimateMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(estimateMinutes),
      done: Value(done),
      doneAt: doneAt == null && nullToAbsent
          ? const Value.absent()
          : Value(doneAt),
      tags: Value(tags),
      courseId: courseId == null && nullToAbsent
          ? const Value.absent()
          : Value(courseId),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      source: Value(source),
      wishKind: wishKind == null && nullToAbsent
          ? const Value.absent()
          : Value(wishKind),
      priceMinor: priceMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(priceMinor),
      priceCurrency: priceCurrency == null && nullToAbsent
          ? const Value.absent()
          : Value(priceCurrency),
      link: link == null && nullToAbsent ? const Value.absent() : Value(link),
      starred: Value(starred),
      boughtAt: boughtAt == null && nullToAbsent
          ? const Value.absent()
          : Value(boughtAt),
      repeatJson: repeatJson == null && nullToAbsent
          ? const Value.absent()
          : Value(repeatJson),
      workSessionsJson: Value(workSessionsJson),
      seriesId: seriesId == null && nullToAbsent
          ? const Value.absent()
          : Value(seriesId),
    );
  }

  factory ItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemRow(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      startAt: serializer.fromJson<int?>(json['startAt']),
      endAt: serializer.fromJson<int?>(json['endAt']),
      dueAt: serializer.fromJson<int?>(json['dueAt']),
      estimateMinutes: serializer.fromJson<int?>(json['estimateMinutes']),
      done: serializer.fromJson<bool>(json['done']),
      doneAt: serializer.fromJson<int?>(json['doneAt']),
      tags: serializer.fromJson<String>(json['tags']),
      courseId: serializer.fromJson<String?>(json['courseId']),
      location: serializer.fromJson<String?>(json['location']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      source: serializer.fromJson<String>(json['source']),
      wishKind: serializer.fromJson<String?>(json['wishKind']),
      priceMinor: serializer.fromJson<int?>(json['priceMinor']),
      priceCurrency: serializer.fromJson<String?>(json['priceCurrency']),
      link: serializer.fromJson<String?>(json['link']),
      starred: serializer.fromJson<bool>(json['starred']),
      boughtAt: serializer.fromJson<int?>(json['boughtAt']),
      repeatJson: serializer.fromJson<String?>(json['repeatJson']),
      workSessionsJson: serializer.fromJson<String>(json['workSessionsJson']),
      seriesId: serializer.fromJson<String?>(json['seriesId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'startAt': serializer.toJson<int?>(startAt),
      'endAt': serializer.toJson<int?>(endAt),
      'dueAt': serializer.toJson<int?>(dueAt),
      'estimateMinutes': serializer.toJson<int?>(estimateMinutes),
      'done': serializer.toJson<bool>(done),
      'doneAt': serializer.toJson<int?>(doneAt),
      'tags': serializer.toJson<String>(tags),
      'courseId': serializer.toJson<String?>(courseId),
      'location': serializer.toJson<String?>(location),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'source': serializer.toJson<String>(source),
      'wishKind': serializer.toJson<String?>(wishKind),
      'priceMinor': serializer.toJson<int?>(priceMinor),
      'priceCurrency': serializer.toJson<String?>(priceCurrency),
      'link': serializer.toJson<String?>(link),
      'starred': serializer.toJson<bool>(starred),
      'boughtAt': serializer.toJson<int?>(boughtAt),
      'repeatJson': serializer.toJson<String?>(repeatJson),
      'workSessionsJson': serializer.toJson<String>(workSessionsJson),
      'seriesId': serializer.toJson<String?>(seriesId),
    };
  }

  ItemRow copyWith({
    String? id,
    String? type,
    String? title,
    String? body,
    Value<int?> startAt = const Value.absent(),
    Value<int?> endAt = const Value.absent(),
    Value<int?> dueAt = const Value.absent(),
    Value<int?> estimateMinutes = const Value.absent(),
    bool? done,
    Value<int?> doneAt = const Value.absent(),
    String? tags,
    Value<String?> courseId = const Value.absent(),
    Value<String?> location = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    String? source,
    Value<String?> wishKind = const Value.absent(),
    Value<int?> priceMinor = const Value.absent(),
    Value<String?> priceCurrency = const Value.absent(),
    Value<String?> link = const Value.absent(),
    bool? starred,
    Value<int?> boughtAt = const Value.absent(),
    Value<String?> repeatJson = const Value.absent(),
    String? workSessionsJson,
    Value<String?> seriesId = const Value.absent(),
  }) => ItemRow(
    id: id ?? this.id,
    type: type ?? this.type,
    title: title ?? this.title,
    body: body ?? this.body,
    startAt: startAt.present ? startAt.value : this.startAt,
    endAt: endAt.present ? endAt.value : this.endAt,
    dueAt: dueAt.present ? dueAt.value : this.dueAt,
    estimateMinutes: estimateMinutes.present
        ? estimateMinutes.value
        : this.estimateMinutes,
    done: done ?? this.done,
    doneAt: doneAt.present ? doneAt.value : this.doneAt,
    tags: tags ?? this.tags,
    courseId: courseId.present ? courseId.value : this.courseId,
    location: location.present ? location.value : this.location,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    source: source ?? this.source,
    wishKind: wishKind.present ? wishKind.value : this.wishKind,
    priceMinor: priceMinor.present ? priceMinor.value : this.priceMinor,
    priceCurrency: priceCurrency.present
        ? priceCurrency.value
        : this.priceCurrency,
    link: link.present ? link.value : this.link,
    starred: starred ?? this.starred,
    boughtAt: boughtAt.present ? boughtAt.value : this.boughtAt,
    repeatJson: repeatJson.present ? repeatJson.value : this.repeatJson,
    workSessionsJson: workSessionsJson ?? this.workSessionsJson,
    seriesId: seriesId.present ? seriesId.value : this.seriesId,
  );
  ItemRow copyWithCompanion(ItemsCompanion data) {
    return ItemRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      startAt: data.startAt.present ? data.startAt.value : this.startAt,
      endAt: data.endAt.present ? data.endAt.value : this.endAt,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      estimateMinutes: data.estimateMinutes.present
          ? data.estimateMinutes.value
          : this.estimateMinutes,
      done: data.done.present ? data.done.value : this.done,
      doneAt: data.doneAt.present ? data.doneAt.value : this.doneAt,
      tags: data.tags.present ? data.tags.value : this.tags,
      courseId: data.courseId.present ? data.courseId.value : this.courseId,
      location: data.location.present ? data.location.value : this.location,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      source: data.source.present ? data.source.value : this.source,
      wishKind: data.wishKind.present ? data.wishKind.value : this.wishKind,
      priceMinor: data.priceMinor.present
          ? data.priceMinor.value
          : this.priceMinor,
      priceCurrency: data.priceCurrency.present
          ? data.priceCurrency.value
          : this.priceCurrency,
      link: data.link.present ? data.link.value : this.link,
      starred: data.starred.present ? data.starred.value : this.starred,
      boughtAt: data.boughtAt.present ? data.boughtAt.value : this.boughtAt,
      repeatJson: data.repeatJson.present
          ? data.repeatJson.value
          : this.repeatJson,
      workSessionsJson: data.workSessionsJson.present
          ? data.workSessionsJson.value
          : this.workSessionsJson,
      seriesId: data.seriesId.present ? data.seriesId.value : this.seriesId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('dueAt: $dueAt, ')
          ..write('estimateMinutes: $estimateMinutes, ')
          ..write('done: $done, ')
          ..write('doneAt: $doneAt, ')
          ..write('tags: $tags, ')
          ..write('courseId: $courseId, ')
          ..write('location: $location, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('source: $source, ')
          ..write('wishKind: $wishKind, ')
          ..write('priceMinor: $priceMinor, ')
          ..write('priceCurrency: $priceCurrency, ')
          ..write('link: $link, ')
          ..write('starred: $starred, ')
          ..write('boughtAt: $boughtAt, ')
          ..write('repeatJson: $repeatJson, ')
          ..write('workSessionsJson: $workSessionsJson, ')
          ..write('seriesId: $seriesId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    type,
    title,
    body,
    startAt,
    endAt,
    dueAt,
    estimateMinutes,
    done,
    doneAt,
    tags,
    courseId,
    location,
    createdAt,
    updatedAt,
    source,
    wishKind,
    priceMinor,
    priceCurrency,
    link,
    starred,
    boughtAt,
    repeatJson,
    workSessionsJson,
    seriesId,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.title == this.title &&
          other.body == this.body &&
          other.startAt == this.startAt &&
          other.endAt == this.endAt &&
          other.dueAt == this.dueAt &&
          other.estimateMinutes == this.estimateMinutes &&
          other.done == this.done &&
          other.doneAt == this.doneAt &&
          other.tags == this.tags &&
          other.courseId == this.courseId &&
          other.location == this.location &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.source == this.source &&
          other.wishKind == this.wishKind &&
          other.priceMinor == this.priceMinor &&
          other.priceCurrency == this.priceCurrency &&
          other.link == this.link &&
          other.starred == this.starred &&
          other.boughtAt == this.boughtAt &&
          other.repeatJson == this.repeatJson &&
          other.workSessionsJson == this.workSessionsJson &&
          other.seriesId == this.seriesId);
}

class ItemsCompanion extends UpdateCompanion<ItemRow> {
  final Value<String> id;
  final Value<String> type;
  final Value<String> title;
  final Value<String> body;
  final Value<int?> startAt;
  final Value<int?> endAt;
  final Value<int?> dueAt;
  final Value<int?> estimateMinutes;
  final Value<bool> done;
  final Value<int?> doneAt;
  final Value<String> tags;
  final Value<String?> courseId;
  final Value<String?> location;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> source;
  final Value<String?> wishKind;
  final Value<int?> priceMinor;
  final Value<String?> priceCurrency;
  final Value<String?> link;
  final Value<bool> starred;
  final Value<int?> boughtAt;
  final Value<String?> repeatJson;
  final Value<String> workSessionsJson;
  final Value<String?> seriesId;
  final Value<int> rowid;
  const ItemsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.startAt = const Value.absent(),
    this.endAt = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.estimateMinutes = const Value.absent(),
    this.done = const Value.absent(),
    this.doneAt = const Value.absent(),
    this.tags = const Value.absent(),
    this.courseId = const Value.absent(),
    this.location = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.source = const Value.absent(),
    this.wishKind = const Value.absent(),
    this.priceMinor = const Value.absent(),
    this.priceCurrency = const Value.absent(),
    this.link = const Value.absent(),
    this.starred = const Value.absent(),
    this.boughtAt = const Value.absent(),
    this.repeatJson = const Value.absent(),
    this.workSessionsJson = const Value.absent(),
    this.seriesId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemsCompanion.insert({
    required String id,
    required String type,
    required String title,
    this.body = const Value.absent(),
    this.startAt = const Value.absent(),
    this.endAt = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.estimateMinutes = const Value.absent(),
    this.done = const Value.absent(),
    this.doneAt = const Value.absent(),
    this.tags = const Value.absent(),
    this.courseId = const Value.absent(),
    this.location = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    required String source,
    this.wishKind = const Value.absent(),
    this.priceMinor = const Value.absent(),
    this.priceCurrency = const Value.absent(),
    this.link = const Value.absent(),
    this.starred = const Value.absent(),
    this.boughtAt = const Value.absent(),
    this.repeatJson = const Value.absent(),
    this.workSessionsJson = const Value.absent(),
    this.seriesId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       source = Value(source);
  static Insertable<ItemRow> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? body,
    Expression<int>? startAt,
    Expression<int>? endAt,
    Expression<int>? dueAt,
    Expression<int>? estimateMinutes,
    Expression<bool>? done,
    Expression<int>? doneAt,
    Expression<String>? tags,
    Expression<String>? courseId,
    Expression<String>? location,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? source,
    Expression<String>? wishKind,
    Expression<int>? priceMinor,
    Expression<String>? priceCurrency,
    Expression<String>? link,
    Expression<bool>? starred,
    Expression<int>? boughtAt,
    Expression<String>? repeatJson,
    Expression<String>? workSessionsJson,
    Expression<String>? seriesId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (startAt != null) 'start_at': startAt,
      if (endAt != null) 'end_at': endAt,
      if (dueAt != null) 'due_at': dueAt,
      if (estimateMinutes != null) 'estimate_minutes': estimateMinutes,
      if (done != null) 'done': done,
      if (doneAt != null) 'done_at': doneAt,
      if (tags != null) 'tags': tags,
      if (courseId != null) 'course_id': courseId,
      if (location != null) 'location': location,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (source != null) 'source': source,
      if (wishKind != null) 'wish_kind': wishKind,
      if (priceMinor != null) 'price_minor': priceMinor,
      if (priceCurrency != null) 'price_currency': priceCurrency,
      if (link != null) 'link': link,
      if (starred != null) 'starred': starred,
      if (boughtAt != null) 'bought_at': boughtAt,
      if (repeatJson != null) 'repeat_json': repeatJson,
      if (workSessionsJson != null) 'work_sessions_json': workSessionsJson,
      if (seriesId != null) 'series_id': seriesId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<String>? title,
    Value<String>? body,
    Value<int?>? startAt,
    Value<int?>? endAt,
    Value<int?>? dueAt,
    Value<int?>? estimateMinutes,
    Value<bool>? done,
    Value<int?>? doneAt,
    Value<String>? tags,
    Value<String?>? courseId,
    Value<String?>? location,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? source,
    Value<String?>? wishKind,
    Value<int?>? priceMinor,
    Value<String?>? priceCurrency,
    Value<String?>? link,
    Value<bool>? starred,
    Value<int?>? boughtAt,
    Value<String?>? repeatJson,
    Value<String>? workSessionsJson,
    Value<String?>? seriesId,
    Value<int>? rowid,
  }) {
    return ItemsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      dueAt: dueAt ?? this.dueAt,
      estimateMinutes: estimateMinutes ?? this.estimateMinutes,
      done: done ?? this.done,
      doneAt: doneAt ?? this.doneAt,
      tags: tags ?? this.tags,
      courseId: courseId ?? this.courseId,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      source: source ?? this.source,
      wishKind: wishKind ?? this.wishKind,
      priceMinor: priceMinor ?? this.priceMinor,
      priceCurrency: priceCurrency ?? this.priceCurrency,
      link: link ?? this.link,
      starred: starred ?? this.starred,
      boughtAt: boughtAt ?? this.boughtAt,
      repeatJson: repeatJson ?? this.repeatJson,
      workSessionsJson: workSessionsJson ?? this.workSessionsJson,
      seriesId: seriesId ?? this.seriesId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (startAt.present) {
      map['start_at'] = Variable<int>(startAt.value);
    }
    if (endAt.present) {
      map['end_at'] = Variable<int>(endAt.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<int>(dueAt.value);
    }
    if (estimateMinutes.present) {
      map['estimate_minutes'] = Variable<int>(estimateMinutes.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (doneAt.present) {
      map['done_at'] = Variable<int>(doneAt.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (courseId.present) {
      map['course_id'] = Variable<String>(courseId.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (wishKind.present) {
      map['wish_kind'] = Variable<String>(wishKind.value);
    }
    if (priceMinor.present) {
      map['price_minor'] = Variable<int>(priceMinor.value);
    }
    if (priceCurrency.present) {
      map['price_currency'] = Variable<String>(priceCurrency.value);
    }
    if (link.present) {
      map['link'] = Variable<String>(link.value);
    }
    if (starred.present) {
      map['starred'] = Variable<bool>(starred.value);
    }
    if (boughtAt.present) {
      map['bought_at'] = Variable<int>(boughtAt.value);
    }
    if (repeatJson.present) {
      map['repeat_json'] = Variable<String>(repeatJson.value);
    }
    if (workSessionsJson.present) {
      map['work_sessions_json'] = Variable<String>(workSessionsJson.value);
    }
    if (seriesId.present) {
      map['series_id'] = Variable<String>(seriesId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('dueAt: $dueAt, ')
          ..write('estimateMinutes: $estimateMinutes, ')
          ..write('done: $done, ')
          ..write('doneAt: $doneAt, ')
          ..write('tags: $tags, ')
          ..write('courseId: $courseId, ')
          ..write('location: $location, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('source: $source, ')
          ..write('wishKind: $wishKind, ')
          ..write('priceMinor: $priceMinor, ')
          ..write('priceCurrency: $priceCurrency, ')
          ..write('link: $link, ')
          ..write('starred: $starred, ')
          ..write('boughtAt: $boughtAt, ')
          ..write('repeatJson: $repeatJson, ')
          ..write('workSessionsJson: $workSessionsJson, ')
          ..write('seriesId: $seriesId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpensesTable extends Expenses
    with TableInfo<$ExpensesTable, ExpenseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _spentAtMeta = const VerificationMeta(
    'spentAt',
  );
  @override
  late final GeneratedColumn<int> spentAt = GeneratedColumn<int>(
    'spent_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('expense'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amountMinor,
    currency,
    category,
    note,
    spentAt,
    createdAt,
    kind,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('spent_at')) {
      context.handle(
        _spentAtMeta,
        spentAt.isAcceptableOrUnknown(data['spent_at']!, _spentAtMeta),
      );
    } else if (isInserting) {
      context.missing(_spentAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      spentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}spent_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
    );
  }

  @override
  $ExpensesTable createAlias(String alias) {
    return $ExpensesTable(attachedDatabase, alias);
  }
}

class ExpenseRow extends DataClass implements Insertable<ExpenseRow> {
  final String id;
  final int amountMinor;
  final String currency;
  final String category;
  final String? note;
  final int spentAt;
  final int createdAt;

  /// `expense` or `income`, added in schema version 3.
  final String kind;
  const ExpenseRow({
    required this.id,
    required this.amountMinor,
    required this.currency,
    required this.category,
    this.note,
    required this.spentAt,
    required this.createdAt,
    required this.kind,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['currency'] = Variable<String>(currency);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['spent_at'] = Variable<int>(spentAt);
    map['created_at'] = Variable<int>(createdAt);
    map['kind'] = Variable<String>(kind);
    return map;
  }

  ExpensesCompanion toCompanion(bool nullToAbsent) {
    return ExpensesCompanion(
      id: Value(id),
      amountMinor: Value(amountMinor),
      currency: Value(currency),
      category: Value(category),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      spentAt: Value(spentAt),
      createdAt: Value(createdAt),
      kind: Value(kind),
    );
  }

  factory ExpenseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseRow(
      id: serializer.fromJson<String>(json['id']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      currency: serializer.fromJson<String>(json['currency']),
      category: serializer.fromJson<String>(json['category']),
      note: serializer.fromJson<String?>(json['note']),
      spentAt: serializer.fromJson<int>(json['spentAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      kind: serializer.fromJson<String>(json['kind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'currency': serializer.toJson<String>(currency),
      'category': serializer.toJson<String>(category),
      'note': serializer.toJson<String?>(note),
      'spentAt': serializer.toJson<int>(spentAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'kind': serializer.toJson<String>(kind),
    };
  }

  ExpenseRow copyWith({
    String? id,
    int? amountMinor,
    String? currency,
    String? category,
    Value<String?> note = const Value.absent(),
    int? spentAt,
    int? createdAt,
    String? kind,
  }) => ExpenseRow(
    id: id ?? this.id,
    amountMinor: amountMinor ?? this.amountMinor,
    currency: currency ?? this.currency,
    category: category ?? this.category,
    note: note.present ? note.value : this.note,
    spentAt: spentAt ?? this.spentAt,
    createdAt: createdAt ?? this.createdAt,
    kind: kind ?? this.kind,
  );
  ExpenseRow copyWithCompanion(ExpensesCompanion data) {
    return ExpenseRow(
      id: data.id.present ? data.id.value : this.id,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      currency: data.currency.present ? data.currency.value : this.currency,
      category: data.category.present ? data.category.value : this.category,
      note: data.note.present ? data.note.value : this.note,
      spentAt: data.spentAt.present ? data.spentAt.value : this.spentAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseRow(')
          ..write('id: $id, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('category: $category, ')
          ..write('note: $note, ')
          ..write('spentAt: $spentAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    amountMinor,
    currency,
    category,
    note,
    spentAt,
    createdAt,
    kind,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseRow &&
          other.id == this.id &&
          other.amountMinor == this.amountMinor &&
          other.currency == this.currency &&
          other.category == this.category &&
          other.note == this.note &&
          other.spentAt == this.spentAt &&
          other.createdAt == this.createdAt &&
          other.kind == this.kind);
}

class ExpensesCompanion extends UpdateCompanion<ExpenseRow> {
  final Value<String> id;
  final Value<int> amountMinor;
  final Value<String> currency;
  final Value<String> category;
  final Value<String?> note;
  final Value<int> spentAt;
  final Value<int> createdAt;
  final Value<String> kind;
  final Value<int> rowid;
  const ExpensesCompanion({
    this.id = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.category = const Value.absent(),
    this.note = const Value.absent(),
    this.spentAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpensesCompanion.insert({
    required String id,
    required int amountMinor,
    required String currency,
    required String category,
    this.note = const Value.absent(),
    required int spentAt,
    required int createdAt,
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       amountMinor = Value(amountMinor),
       currency = Value(currency),
       category = Value(category),
       spentAt = Value(spentAt),
       createdAt = Value(createdAt);
  static Insertable<ExpenseRow> custom({
    Expression<String>? id,
    Expression<int>? amountMinor,
    Expression<String>? currency,
    Expression<String>? category,
    Expression<String>? note,
    Expression<int>? spentAt,
    Expression<int>? createdAt,
    Expression<String>? kind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (currency != null) 'currency': currency,
      if (category != null) 'category': category,
      if (note != null) 'note': note,
      if (spentAt != null) 'spent_at': spentAt,
      if (createdAt != null) 'created_at': createdAt,
      if (kind != null) 'kind': kind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpensesCompanion copyWith({
    Value<String>? id,
    Value<int>? amountMinor,
    Value<String>? currency,
    Value<String>? category,
    Value<String?>? note,
    Value<int>? spentAt,
    Value<int>? createdAt,
    Value<String>? kind,
    Value<int>? rowid,
  }) {
    return ExpensesCompanion(
      id: id ?? this.id,
      amountMinor: amountMinor ?? this.amountMinor,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      note: note ?? this.note,
      spentAt: spentAt ?? this.spentAt,
      createdAt: createdAt ?? this.createdAt,
      kind: kind ?? this.kind,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (spentAt.present) {
      map['spent_at'] = Variable<int>(spentAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesCompanion(')
          ..write('id: $id, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('category: $category, ')
          ..write('note: $note, ')
          ..write('spentAt: $spentAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('kind: $kind, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SemestersTable extends Semesters
    with TableInfo<$SemestersTable, SemesterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SemestersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _week1MondayMeta = const VerificationMeta(
    'week1Monday',
  );
  @override
  late final GeneratedColumn<String> week1Monday = GeneratedColumn<String>(
    'week1_monday',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekCountMeta = const VerificationMeta(
    'weekCount',
  );
  @override
  late final GeneratedColumn<int> weekCount = GeneratedColumn<int>(
    'week_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _breakWeeksMeta = const VerificationMeta(
    'breakWeeks',
  );
  @override
  late final GeneratedColumn<String> breakWeeks = GeneratedColumn<String>(
    'break_weeks',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    week1Monday,
    weekCount,
    breakWeeks,
    isActive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'semesters';
  @override
  VerificationContext validateIntegrity(
    Insertable<SemesterRow> instance, {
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
    if (data.containsKey('week1_monday')) {
      context.handle(
        _week1MondayMeta,
        week1Monday.isAcceptableOrUnknown(
          data['week1_monday']!,
          _week1MondayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_week1MondayMeta);
    }
    if (data.containsKey('week_count')) {
      context.handle(
        _weekCountMeta,
        weekCount.isAcceptableOrUnknown(data['week_count']!, _weekCountMeta),
      );
    } else if (isInserting) {
      context.missing(_weekCountMeta);
    }
    if (data.containsKey('break_weeks')) {
      context.handle(
        _breakWeeksMeta,
        breakWeeks.isAcceptableOrUnknown(data['break_weeks']!, _breakWeeksMeta),
      );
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
  SemesterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SemesterRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      week1Monday: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week1_monday'],
      )!,
      weekCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_count'],
      )!,
      breakWeeks: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}break_weeks'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $SemestersTable createAlias(String alias) {
    return $SemestersTable(attachedDatabase, alias);
  }
}

class SemesterRow extends DataClass implements Insertable<SemesterRow> {
  final String id;
  final String name;
  final String week1Monday;
  final int weekCount;

  /// Comma-separated academic-calendar week indexes.
  final String breakWeeks;
  final bool isActive;
  const SemesterRow({
    required this.id,
    required this.name,
    required this.week1Monday,
    required this.weekCount,
    required this.breakWeeks,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['week1_monday'] = Variable<String>(week1Monday);
    map['week_count'] = Variable<int>(weekCount);
    map['break_weeks'] = Variable<String>(breakWeeks);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  SemestersCompanion toCompanion(bool nullToAbsent) {
    return SemestersCompanion(
      id: Value(id),
      name: Value(name),
      week1Monday: Value(week1Monday),
      weekCount: Value(weekCount),
      breakWeeks: Value(breakWeeks),
      isActive: Value(isActive),
    );
  }

  factory SemesterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SemesterRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      week1Monday: serializer.fromJson<String>(json['week1Monday']),
      weekCount: serializer.fromJson<int>(json['weekCount']),
      breakWeeks: serializer.fromJson<String>(json['breakWeeks']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'week1Monday': serializer.toJson<String>(week1Monday),
      'weekCount': serializer.toJson<int>(weekCount),
      'breakWeeks': serializer.toJson<String>(breakWeeks),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  SemesterRow copyWith({
    String? id,
    String? name,
    String? week1Monday,
    int? weekCount,
    String? breakWeeks,
    bool? isActive,
  }) => SemesterRow(
    id: id ?? this.id,
    name: name ?? this.name,
    week1Monday: week1Monday ?? this.week1Monday,
    weekCount: weekCount ?? this.weekCount,
    breakWeeks: breakWeeks ?? this.breakWeeks,
    isActive: isActive ?? this.isActive,
  );
  SemesterRow copyWithCompanion(SemestersCompanion data) {
    return SemesterRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      week1Monday: data.week1Monday.present
          ? data.week1Monday.value
          : this.week1Monday,
      weekCount: data.weekCount.present ? data.weekCount.value : this.weekCount,
      breakWeeks: data.breakWeeks.present
          ? data.breakWeeks.value
          : this.breakWeeks,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SemesterRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('week1Monday: $week1Monday, ')
          ..write('weekCount: $weekCount, ')
          ..write('breakWeeks: $breakWeeks, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, week1Monday, weekCount, breakWeeks, isActive);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SemesterRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.week1Monday == this.week1Monday &&
          other.weekCount == this.weekCount &&
          other.breakWeeks == this.breakWeeks &&
          other.isActive == this.isActive);
}

class SemestersCompanion extends UpdateCompanion<SemesterRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> week1Monday;
  final Value<int> weekCount;
  final Value<String> breakWeeks;
  final Value<bool> isActive;
  final Value<int> rowid;
  const SemestersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.week1Monday = const Value.absent(),
    this.weekCount = const Value.absent(),
    this.breakWeeks = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SemestersCompanion.insert({
    required String id,
    required String name,
    required String week1Monday,
    required int weekCount,
    this.breakWeeks = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       week1Monday = Value(week1Monday),
       weekCount = Value(weekCount);
  static Insertable<SemesterRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? week1Monday,
    Expression<int>? weekCount,
    Expression<String>? breakWeeks,
    Expression<bool>? isActive,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (week1Monday != null) 'week1_monday': week1Monday,
      if (weekCount != null) 'week_count': weekCount,
      if (breakWeeks != null) 'break_weeks': breakWeeks,
      if (isActive != null) 'is_active': isActive,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SemestersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? week1Monday,
    Value<int>? weekCount,
    Value<String>? breakWeeks,
    Value<bool>? isActive,
    Value<int>? rowid,
  }) {
    return SemestersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      week1Monday: week1Monday ?? this.week1Monday,
      weekCount: weekCount ?? this.weekCount,
      breakWeeks: breakWeeks ?? this.breakWeeks,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (week1Monday.present) {
      map['week1_monday'] = Variable<String>(week1Monday.value);
    }
    if (weekCount.present) {
      map['week_count'] = Variable<int>(weekCount.value);
    }
    if (breakWeeks.present) {
      map['break_weeks'] = Variable<String>(breakWeeks.value);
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
    return (StringBuffer('SemestersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('week1Monday: $week1Monday, ')
          ..write('weekCount: $weekCount, ')
          ..write('breakWeeks: $breakWeeks, ')
          ..write('isActive: $isActive, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CoursesTable extends Courses with TableInfo<$CoursesTable, CourseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CoursesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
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
  static const VerificationMeta _lecturerMeta = const VerificationMeta(
    'lecturer',
  );
  @override
  late final GeneratedColumn<String> lecturer = GeneratedColumn<String>(
    'lecturer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorIndexMeta = const VerificationMeta(
    'colorIndex',
  );
  @override
  late final GeneratedColumn<int> colorIndex = GeneratedColumn<int>(
    'color_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isElectiveMeta = const VerificationMeta(
    'isElective',
  );
  @override
  late final GeneratedColumn<bool> isElective = GeneratedColumn<bool>(
    'is_elective',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_elective" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    title,
    lecturer,
    colorIndex,
    isElective,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'courses';
  @override
  VerificationContext validateIntegrity(
    Insertable<CourseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('lecturer')) {
      context.handle(
        _lecturerMeta,
        lecturer.isAcceptableOrUnknown(data['lecturer']!, _lecturerMeta),
      );
    }
    if (data.containsKey('color_index')) {
      context.handle(
        _colorIndexMeta,
        colorIndex.isAcceptableOrUnknown(data['color_index']!, _colorIndexMeta),
      );
    }
    if (data.containsKey('is_elective')) {
      context.handle(
        _isElectiveMeta,
        isElective.isAcceptableOrUnknown(data['is_elective']!, _isElectiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CourseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CourseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      lecturer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lecturer'],
      ),
      colorIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_index'],
      )!,
      isElective: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_elective'],
      )!,
    );
  }

  @override
  $CoursesTable createAlias(String alias) {
    return $CoursesTable(attachedDatabase, alias);
  }
}

class CourseRow extends DataClass implements Insertable<CourseRow> {
  final String id;
  final String code;
  final String title;
  final String? lecturer;
  final int colorIndex;
  final bool isElective;
  const CourseRow({
    required this.id,
    required this.code,
    required this.title,
    this.lecturer,
    required this.colorIndex,
    required this.isElective,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || lecturer != null) {
      map['lecturer'] = Variable<String>(lecturer);
    }
    map['color_index'] = Variable<int>(colorIndex);
    map['is_elective'] = Variable<bool>(isElective);
    return map;
  }

  CoursesCompanion toCompanion(bool nullToAbsent) {
    return CoursesCompanion(
      id: Value(id),
      code: Value(code),
      title: Value(title),
      lecturer: lecturer == null && nullToAbsent
          ? const Value.absent()
          : Value(lecturer),
      colorIndex: Value(colorIndex),
      isElective: Value(isElective),
    );
  }

  factory CourseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CourseRow(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      title: serializer.fromJson<String>(json['title']),
      lecturer: serializer.fromJson<String?>(json['lecturer']),
      colorIndex: serializer.fromJson<int>(json['colorIndex']),
      isElective: serializer.fromJson<bool>(json['isElective']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'title': serializer.toJson<String>(title),
      'lecturer': serializer.toJson<String?>(lecturer),
      'colorIndex': serializer.toJson<int>(colorIndex),
      'isElective': serializer.toJson<bool>(isElective),
    };
  }

  CourseRow copyWith({
    String? id,
    String? code,
    String? title,
    Value<String?> lecturer = const Value.absent(),
    int? colorIndex,
    bool? isElective,
  }) => CourseRow(
    id: id ?? this.id,
    code: code ?? this.code,
    title: title ?? this.title,
    lecturer: lecturer.present ? lecturer.value : this.lecturer,
    colorIndex: colorIndex ?? this.colorIndex,
    isElective: isElective ?? this.isElective,
  );
  CourseRow copyWithCompanion(CoursesCompanion data) {
    return CourseRow(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      title: data.title.present ? data.title.value : this.title,
      lecturer: data.lecturer.present ? data.lecturer.value : this.lecturer,
      colorIndex: data.colorIndex.present
          ? data.colorIndex.value
          : this.colorIndex,
      isElective: data.isElective.present
          ? data.isElective.value
          : this.isElective,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CourseRow(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('title: $title, ')
          ..write('lecturer: $lecturer, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('isElective: $isElective')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, code, title, lecturer, colorIndex, isElective);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CourseRow &&
          other.id == this.id &&
          other.code == this.code &&
          other.title == this.title &&
          other.lecturer == this.lecturer &&
          other.colorIndex == this.colorIndex &&
          other.isElective == this.isElective);
}

class CoursesCompanion extends UpdateCompanion<CourseRow> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> title;
  final Value<String?> lecturer;
  final Value<int> colorIndex;
  final Value<bool> isElective;
  final Value<int> rowid;
  const CoursesCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.title = const Value.absent(),
    this.lecturer = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.isElective = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CoursesCompanion.insert({
    required String id,
    required String code,
    required String title,
    this.lecturer = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.isElective = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       code = Value(code),
       title = Value(title);
  static Insertable<CourseRow> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? title,
    Expression<String>? lecturer,
    Expression<int>? colorIndex,
    Expression<bool>? isElective,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (title != null) 'title': title,
      if (lecturer != null) 'lecturer': lecturer,
      if (colorIndex != null) 'color_index': colorIndex,
      if (isElective != null) 'is_elective': isElective,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CoursesCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? title,
    Value<String?>? lecturer,
    Value<int>? colorIndex,
    Value<bool>? isElective,
    Value<int>? rowid,
  }) {
    return CoursesCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      lecturer: lecturer ?? this.lecturer,
      colorIndex: colorIndex ?? this.colorIndex,
      isElective: isElective ?? this.isElective,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (lecturer.present) {
      map['lecturer'] = Variable<String>(lecturer.value);
    }
    if (colorIndex.present) {
      map['color_index'] = Variable<int>(colorIndex.value);
    }
    if (isElective.present) {
      map['is_elective'] = Variable<bool>(isElective.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CoursesCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('title: $title, ')
          ..write('lecturer: $lecturer, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('isElective: $isElective, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClassSessionsTable extends ClassSessions
    with TableInfo<$ClassSessionsTable, ClassSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClassSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courseIdMeta = const VerificationMeta(
    'courseId',
  );
  @override
  late final GeneratedColumn<String> courseId = GeneratedColumn<String>(
    'course_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _semesterIdMeta = const VerificationMeta(
    'semesterId',
  );
  @override
  late final GeneratedColumn<String> semesterId = GeneratedColumn<String>(
    'semester_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMinutesMeta = const VerificationMeta(
    'startMinutes',
  );
  @override
  late final GeneratedColumn<int> startMinutes = GeneratedColumn<int>(
    'start_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMinutesMeta = const VerificationMeta(
    'endMinutes',
  );
  @override
  late final GeneratedColumn<int> endMinutes = GeneratedColumn<int>(
    'end_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _venueMeta = const VerificationMeta('venue');
  @override
  late final GeneratedColumn<String> venue = GeneratedColumn<String>(
    'venue',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weekStartMeta = const VerificationMeta(
    'weekStart',
  );
  @override
  late final GeneratedColumn<int> weekStart = GeneratedColumn<int>(
    'week_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekEndMeta = const VerificationMeta(
    'weekEnd',
  );
  @override
  late final GeneratedColumn<int> weekEnd = GeneratedColumn<int>(
    'week_end',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    courseId,
    semesterId,
    weekday,
    startMinutes,
    endMinutes,
    venue,
    weekStart,
    weekEnd,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'class_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClassSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('course_id')) {
      context.handle(
        _courseIdMeta,
        courseId.isAcceptableOrUnknown(data['course_id']!, _courseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_courseIdMeta);
    }
    if (data.containsKey('semester_id')) {
      context.handle(
        _semesterIdMeta,
        semesterId.isAcceptableOrUnknown(data['semester_id']!, _semesterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_semesterIdMeta);
    }
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    } else if (isInserting) {
      context.missing(_weekdayMeta);
    }
    if (data.containsKey('start_minutes')) {
      context.handle(
        _startMinutesMeta,
        startMinutes.isAcceptableOrUnknown(
          data['start_minutes']!,
          _startMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startMinutesMeta);
    }
    if (data.containsKey('end_minutes')) {
      context.handle(
        _endMinutesMeta,
        endMinutes.isAcceptableOrUnknown(data['end_minutes']!, _endMinutesMeta),
      );
    } else if (isInserting) {
      context.missing(_endMinutesMeta);
    }
    if (data.containsKey('venue')) {
      context.handle(
        _venueMeta,
        venue.isAcceptableOrUnknown(data['venue']!, _venueMeta),
      );
    }
    if (data.containsKey('week_start')) {
      context.handle(
        _weekStartMeta,
        weekStart.isAcceptableOrUnknown(data['week_start']!, _weekStartMeta),
      );
    } else if (isInserting) {
      context.missing(_weekStartMeta);
    }
    if (data.containsKey('week_end')) {
      context.handle(
        _weekEndMeta,
        weekEnd.isAcceptableOrUnknown(data['week_end']!, _weekEndMeta),
      );
    } else if (isInserting) {
      context.missing(_weekEndMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClassSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClassSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      courseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_id'],
      )!,
      semesterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}semester_id'],
      )!,
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      )!,
      startMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_minutes'],
      )!,
      endMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_minutes'],
      )!,
      venue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}venue'],
      ),
      weekStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_start'],
      )!,
      weekEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_end'],
      )!,
    );
  }

  @override
  $ClassSessionsTable createAlias(String alias) {
    return $ClassSessionsTable(attachedDatabase, alias);
  }
}

class ClassSessionRow extends DataClass implements Insertable<ClassSessionRow> {
  final String id;
  final String courseId;
  final String semesterId;
  final int weekday;
  final int startMinutes;
  final int endMinutes;
  final String? venue;
  final int weekStart;
  final int weekEnd;
  const ClassSessionRow({
    required this.id,
    required this.courseId,
    required this.semesterId,
    required this.weekday,
    required this.startMinutes,
    required this.endMinutes,
    this.venue,
    required this.weekStart,
    required this.weekEnd,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['course_id'] = Variable<String>(courseId);
    map['semester_id'] = Variable<String>(semesterId);
    map['weekday'] = Variable<int>(weekday);
    map['start_minutes'] = Variable<int>(startMinutes);
    map['end_minutes'] = Variable<int>(endMinutes);
    if (!nullToAbsent || venue != null) {
      map['venue'] = Variable<String>(venue);
    }
    map['week_start'] = Variable<int>(weekStart);
    map['week_end'] = Variable<int>(weekEnd);
    return map;
  }

  ClassSessionsCompanion toCompanion(bool nullToAbsent) {
    return ClassSessionsCompanion(
      id: Value(id),
      courseId: Value(courseId),
      semesterId: Value(semesterId),
      weekday: Value(weekday),
      startMinutes: Value(startMinutes),
      endMinutes: Value(endMinutes),
      venue: venue == null && nullToAbsent
          ? const Value.absent()
          : Value(venue),
      weekStart: Value(weekStart),
      weekEnd: Value(weekEnd),
    );
  }

  factory ClassSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClassSessionRow(
      id: serializer.fromJson<String>(json['id']),
      courseId: serializer.fromJson<String>(json['courseId']),
      semesterId: serializer.fromJson<String>(json['semesterId']),
      weekday: serializer.fromJson<int>(json['weekday']),
      startMinutes: serializer.fromJson<int>(json['startMinutes']),
      endMinutes: serializer.fromJson<int>(json['endMinutes']),
      venue: serializer.fromJson<String?>(json['venue']),
      weekStart: serializer.fromJson<int>(json['weekStart']),
      weekEnd: serializer.fromJson<int>(json['weekEnd']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'courseId': serializer.toJson<String>(courseId),
      'semesterId': serializer.toJson<String>(semesterId),
      'weekday': serializer.toJson<int>(weekday),
      'startMinutes': serializer.toJson<int>(startMinutes),
      'endMinutes': serializer.toJson<int>(endMinutes),
      'venue': serializer.toJson<String?>(venue),
      'weekStart': serializer.toJson<int>(weekStart),
      'weekEnd': serializer.toJson<int>(weekEnd),
    };
  }

  ClassSessionRow copyWith({
    String? id,
    String? courseId,
    String? semesterId,
    int? weekday,
    int? startMinutes,
    int? endMinutes,
    Value<String?> venue = const Value.absent(),
    int? weekStart,
    int? weekEnd,
  }) => ClassSessionRow(
    id: id ?? this.id,
    courseId: courseId ?? this.courseId,
    semesterId: semesterId ?? this.semesterId,
    weekday: weekday ?? this.weekday,
    startMinutes: startMinutes ?? this.startMinutes,
    endMinutes: endMinutes ?? this.endMinutes,
    venue: venue.present ? venue.value : this.venue,
    weekStart: weekStart ?? this.weekStart,
    weekEnd: weekEnd ?? this.weekEnd,
  );
  ClassSessionRow copyWithCompanion(ClassSessionsCompanion data) {
    return ClassSessionRow(
      id: data.id.present ? data.id.value : this.id,
      courseId: data.courseId.present ? data.courseId.value : this.courseId,
      semesterId: data.semesterId.present
          ? data.semesterId.value
          : this.semesterId,
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
      startMinutes: data.startMinutes.present
          ? data.startMinutes.value
          : this.startMinutes,
      endMinutes: data.endMinutes.present
          ? data.endMinutes.value
          : this.endMinutes,
      venue: data.venue.present ? data.venue.value : this.venue,
      weekStart: data.weekStart.present ? data.weekStart.value : this.weekStart,
      weekEnd: data.weekEnd.present ? data.weekEnd.value : this.weekEnd,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClassSessionRow(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('semesterId: $semesterId, ')
          ..write('weekday: $weekday, ')
          ..write('startMinutes: $startMinutes, ')
          ..write('endMinutes: $endMinutes, ')
          ..write('venue: $venue, ')
          ..write('weekStart: $weekStart, ')
          ..write('weekEnd: $weekEnd')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    courseId,
    semesterId,
    weekday,
    startMinutes,
    endMinutes,
    venue,
    weekStart,
    weekEnd,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClassSessionRow &&
          other.id == this.id &&
          other.courseId == this.courseId &&
          other.semesterId == this.semesterId &&
          other.weekday == this.weekday &&
          other.startMinutes == this.startMinutes &&
          other.endMinutes == this.endMinutes &&
          other.venue == this.venue &&
          other.weekStart == this.weekStart &&
          other.weekEnd == this.weekEnd);
}

class ClassSessionsCompanion extends UpdateCompanion<ClassSessionRow> {
  final Value<String> id;
  final Value<String> courseId;
  final Value<String> semesterId;
  final Value<int> weekday;
  final Value<int> startMinutes;
  final Value<int> endMinutes;
  final Value<String?> venue;
  final Value<int> weekStart;
  final Value<int> weekEnd;
  final Value<int> rowid;
  const ClassSessionsCompanion({
    this.id = const Value.absent(),
    this.courseId = const Value.absent(),
    this.semesterId = const Value.absent(),
    this.weekday = const Value.absent(),
    this.startMinutes = const Value.absent(),
    this.endMinutes = const Value.absent(),
    this.venue = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.weekEnd = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClassSessionsCompanion.insert({
    required String id,
    required String courseId,
    required String semesterId,
    required int weekday,
    required int startMinutes,
    required int endMinutes,
    this.venue = const Value.absent(),
    required int weekStart,
    required int weekEnd,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       courseId = Value(courseId),
       semesterId = Value(semesterId),
       weekday = Value(weekday),
       startMinutes = Value(startMinutes),
       endMinutes = Value(endMinutes),
       weekStart = Value(weekStart),
       weekEnd = Value(weekEnd);
  static Insertable<ClassSessionRow> custom({
    Expression<String>? id,
    Expression<String>? courseId,
    Expression<String>? semesterId,
    Expression<int>? weekday,
    Expression<int>? startMinutes,
    Expression<int>? endMinutes,
    Expression<String>? venue,
    Expression<int>? weekStart,
    Expression<int>? weekEnd,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (courseId != null) 'course_id': courseId,
      if (semesterId != null) 'semester_id': semesterId,
      if (weekday != null) 'weekday': weekday,
      if (startMinutes != null) 'start_minutes': startMinutes,
      if (endMinutes != null) 'end_minutes': endMinutes,
      if (venue != null) 'venue': venue,
      if (weekStart != null) 'week_start': weekStart,
      if (weekEnd != null) 'week_end': weekEnd,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClassSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? courseId,
    Value<String>? semesterId,
    Value<int>? weekday,
    Value<int>? startMinutes,
    Value<int>? endMinutes,
    Value<String?>? venue,
    Value<int>? weekStart,
    Value<int>? weekEnd,
    Value<int>? rowid,
  }) {
    return ClassSessionsCompanion(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      semesterId: semesterId ?? this.semesterId,
      weekday: weekday ?? this.weekday,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      venue: venue ?? this.venue,
      weekStart: weekStart ?? this.weekStart,
      weekEnd: weekEnd ?? this.weekEnd,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (courseId.present) {
      map['course_id'] = Variable<String>(courseId.value);
    }
    if (semesterId.present) {
      map['semester_id'] = Variable<String>(semesterId.value);
    }
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    if (startMinutes.present) {
      map['start_minutes'] = Variable<int>(startMinutes.value);
    }
    if (endMinutes.present) {
      map['end_minutes'] = Variable<int>(endMinutes.value);
    }
    if (venue.present) {
      map['venue'] = Variable<String>(venue.value);
    }
    if (weekStart.present) {
      map['week_start'] = Variable<int>(weekStart.value);
    }
    if (weekEnd.present) {
      map['week_end'] = Variable<int>(weekEnd.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClassSessionsCompanion(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('semesterId: $semesterId, ')
          ..write('weekday: $weekday, ')
          ..write('startMinutes: $startMinutes, ')
          ..write('endMinutes: $endMinutes, ')
          ..write('venue: $venue, ')
          ..write('weekStart: $weekStart, ')
          ..write('weekEnd: $weekEnd, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClassExceptionsTable extends ClassExceptions
    with TableInfo<$ClassExceptionsTable, ClassExceptionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClassExceptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _courseIdMeta = const VerificationMeta(
    'courseId',
  );
  @override
  late final GeneratedColumn<String> courseId = GeneratedColumn<String>(
    'course_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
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
  static const VerificationMeta _newDateMeta = const VerificationMeta(
    'newDate',
  );
  @override
  late final GeneratedColumn<String> newDate = GeneratedColumn<String>(
    'new_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _newStartMinutesMeta = const VerificationMeta(
    'newStartMinutes',
  );
  @override
  late final GeneratedColumn<int> newStartMinutes = GeneratedColumn<int>(
    'new_start_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _newEndMinutesMeta = const VerificationMeta(
    'newEndMinutes',
  );
  @override
  late final GeneratedColumn<int> newEndMinutes = GeneratedColumn<int>(
    'new_end_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _newVenueMeta = const VerificationMeta(
    'newVenue',
  );
  @override
  late final GeneratedColumn<String> newVenue = GeneratedColumn<String>(
    'new_venue',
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
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    courseId,
    date,
    kind,
    newDate,
    newStartMinutes,
    newEndMinutes,
    newVenue,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'class_exceptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClassExceptionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('course_id')) {
      context.handle(
        _courseIdMeta,
        courseId.isAcceptableOrUnknown(data['course_id']!, _courseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_courseIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('new_date')) {
      context.handle(
        _newDateMeta,
        newDate.isAcceptableOrUnknown(data['new_date']!, _newDateMeta),
      );
    }
    if (data.containsKey('new_start_minutes')) {
      context.handle(
        _newStartMinutesMeta,
        newStartMinutes.isAcceptableOrUnknown(
          data['new_start_minutes']!,
          _newStartMinutesMeta,
        ),
      );
    }
    if (data.containsKey('new_end_minutes')) {
      context.handle(
        _newEndMinutesMeta,
        newEndMinutes.isAcceptableOrUnknown(
          data['new_end_minutes']!,
          _newEndMinutesMeta,
        ),
      );
    }
    if (data.containsKey('new_venue')) {
      context.handle(
        _newVenueMeta,
        newVenue.isAcceptableOrUnknown(data['new_venue']!, _newVenueMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClassExceptionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClassExceptionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      ),
      courseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      newDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}new_date'],
      ),
      newStartMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_start_minutes'],
      ),
      newEndMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_end_minutes'],
      ),
      newVenue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}new_venue'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $ClassExceptionsTable createAlias(String alias) {
    return $ClassExceptionsTable(attachedDatabase, alias);
  }
}

class ClassExceptionRow extends DataClass
    implements Insertable<ClassExceptionRow> {
  final String id;
  final String? sessionId;
  final String courseId;
  final String date;
  final String kind;
  final String? newDate;
  final int? newStartMinutes;
  final int? newEndMinutes;
  final String? newVenue;
  final String? note;
  const ClassExceptionRow({
    required this.id,
    this.sessionId,
    required this.courseId,
    required this.date,
    required this.kind,
    this.newDate,
    this.newStartMinutes,
    this.newEndMinutes,
    this.newVenue,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<String>(sessionId);
    }
    map['course_id'] = Variable<String>(courseId);
    map['date'] = Variable<String>(date);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || newDate != null) {
      map['new_date'] = Variable<String>(newDate);
    }
    if (!nullToAbsent || newStartMinutes != null) {
      map['new_start_minutes'] = Variable<int>(newStartMinutes);
    }
    if (!nullToAbsent || newEndMinutes != null) {
      map['new_end_minutes'] = Variable<int>(newEndMinutes);
    }
    if (!nullToAbsent || newVenue != null) {
      map['new_venue'] = Variable<String>(newVenue);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  ClassExceptionsCompanion toCompanion(bool nullToAbsent) {
    return ClassExceptionsCompanion(
      id: Value(id),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      courseId: Value(courseId),
      date: Value(date),
      kind: Value(kind),
      newDate: newDate == null && nullToAbsent
          ? const Value.absent()
          : Value(newDate),
      newStartMinutes: newStartMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(newStartMinutes),
      newEndMinutes: newEndMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(newEndMinutes),
      newVenue: newVenue == null && nullToAbsent
          ? const Value.absent()
          : Value(newVenue),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory ClassExceptionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClassExceptionRow(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
      courseId: serializer.fromJson<String>(json['courseId']),
      date: serializer.fromJson<String>(json['date']),
      kind: serializer.fromJson<String>(json['kind']),
      newDate: serializer.fromJson<String?>(json['newDate']),
      newStartMinutes: serializer.fromJson<int?>(json['newStartMinutes']),
      newEndMinutes: serializer.fromJson<int?>(json['newEndMinutes']),
      newVenue: serializer.fromJson<String?>(json['newVenue']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String?>(sessionId),
      'courseId': serializer.toJson<String>(courseId),
      'date': serializer.toJson<String>(date),
      'kind': serializer.toJson<String>(kind),
      'newDate': serializer.toJson<String?>(newDate),
      'newStartMinutes': serializer.toJson<int?>(newStartMinutes),
      'newEndMinutes': serializer.toJson<int?>(newEndMinutes),
      'newVenue': serializer.toJson<String?>(newVenue),
      'note': serializer.toJson<String?>(note),
    };
  }

  ClassExceptionRow copyWith({
    String? id,
    Value<String?> sessionId = const Value.absent(),
    String? courseId,
    String? date,
    String? kind,
    Value<String?> newDate = const Value.absent(),
    Value<int?> newStartMinutes = const Value.absent(),
    Value<int?> newEndMinutes = const Value.absent(),
    Value<String?> newVenue = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => ClassExceptionRow(
    id: id ?? this.id,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    courseId: courseId ?? this.courseId,
    date: date ?? this.date,
    kind: kind ?? this.kind,
    newDate: newDate.present ? newDate.value : this.newDate,
    newStartMinutes: newStartMinutes.present
        ? newStartMinutes.value
        : this.newStartMinutes,
    newEndMinutes: newEndMinutes.present
        ? newEndMinutes.value
        : this.newEndMinutes,
    newVenue: newVenue.present ? newVenue.value : this.newVenue,
    note: note.present ? note.value : this.note,
  );
  ClassExceptionRow copyWithCompanion(ClassExceptionsCompanion data) {
    return ClassExceptionRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      courseId: data.courseId.present ? data.courseId.value : this.courseId,
      date: data.date.present ? data.date.value : this.date,
      kind: data.kind.present ? data.kind.value : this.kind,
      newDate: data.newDate.present ? data.newDate.value : this.newDate,
      newStartMinutes: data.newStartMinutes.present
          ? data.newStartMinutes.value
          : this.newStartMinutes,
      newEndMinutes: data.newEndMinutes.present
          ? data.newEndMinutes.value
          : this.newEndMinutes,
      newVenue: data.newVenue.present ? data.newVenue.value : this.newVenue,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClassExceptionRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('courseId: $courseId, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('newDate: $newDate, ')
          ..write('newStartMinutes: $newStartMinutes, ')
          ..write('newEndMinutes: $newEndMinutes, ')
          ..write('newVenue: $newVenue, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    courseId,
    date,
    kind,
    newDate,
    newStartMinutes,
    newEndMinutes,
    newVenue,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClassExceptionRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.courseId == this.courseId &&
          other.date == this.date &&
          other.kind == this.kind &&
          other.newDate == this.newDate &&
          other.newStartMinutes == this.newStartMinutes &&
          other.newEndMinutes == this.newEndMinutes &&
          other.newVenue == this.newVenue &&
          other.note == this.note);
}

class ClassExceptionsCompanion extends UpdateCompanion<ClassExceptionRow> {
  final Value<String> id;
  final Value<String?> sessionId;
  final Value<String> courseId;
  final Value<String> date;
  final Value<String> kind;
  final Value<String?> newDate;
  final Value<int?> newStartMinutes;
  final Value<int?> newEndMinutes;
  final Value<String?> newVenue;
  final Value<String?> note;
  final Value<int> rowid;
  const ClassExceptionsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.courseId = const Value.absent(),
    this.date = const Value.absent(),
    this.kind = const Value.absent(),
    this.newDate = const Value.absent(),
    this.newStartMinutes = const Value.absent(),
    this.newEndMinutes = const Value.absent(),
    this.newVenue = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClassExceptionsCompanion.insert({
    required String id,
    this.sessionId = const Value.absent(),
    required String courseId,
    required String date,
    required String kind,
    this.newDate = const Value.absent(),
    this.newStartMinutes = const Value.absent(),
    this.newEndMinutes = const Value.absent(),
    this.newVenue = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       courseId = Value(courseId),
       date = Value(date),
       kind = Value(kind);
  static Insertable<ClassExceptionRow> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? courseId,
    Expression<String>? date,
    Expression<String>? kind,
    Expression<String>? newDate,
    Expression<int>? newStartMinutes,
    Expression<int>? newEndMinutes,
    Expression<String>? newVenue,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (courseId != null) 'course_id': courseId,
      if (date != null) 'date': date,
      if (kind != null) 'kind': kind,
      if (newDate != null) 'new_date': newDate,
      if (newStartMinutes != null) 'new_start_minutes': newStartMinutes,
      if (newEndMinutes != null) 'new_end_minutes': newEndMinutes,
      if (newVenue != null) 'new_venue': newVenue,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClassExceptionsCompanion copyWith({
    Value<String>? id,
    Value<String?>? sessionId,
    Value<String>? courseId,
    Value<String>? date,
    Value<String>? kind,
    Value<String?>? newDate,
    Value<int?>? newStartMinutes,
    Value<int?>? newEndMinutes,
    Value<String?>? newVenue,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return ClassExceptionsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      courseId: courseId ?? this.courseId,
      date: date ?? this.date,
      kind: kind ?? this.kind,
      newDate: newDate ?? this.newDate,
      newStartMinutes: newStartMinutes ?? this.newStartMinutes,
      newEndMinutes: newEndMinutes ?? this.newEndMinutes,
      newVenue: newVenue ?? this.newVenue,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (courseId.present) {
      map['course_id'] = Variable<String>(courseId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (newDate.present) {
      map['new_date'] = Variable<String>(newDate.value);
    }
    if (newStartMinutes.present) {
      map['new_start_minutes'] = Variable<int>(newStartMinutes.value);
    }
    if (newEndMinutes.present) {
      map['new_end_minutes'] = Variable<int>(newEndMinutes.value);
    }
    if (newVenue.present) {
      map['new_venue'] = Variable<String>(newVenue.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClassExceptionsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('courseId: $courseId, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('newDate: $newDate, ')
          ..write('newStartMinutes: $newStartMinutes, ')
          ..write('newEndMinutes: $newEndMinutes, ')
          ..write('newVenue: $newVenue, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RulesDocTableTable extends RulesDocTable
    with TableInfo<$RulesDocTableTable, RulesDocRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RulesDocTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _markdownMeta = const VerificationMeta(
    'markdown',
  );
  @override
  late final GeneratedColumn<String> markdown = GeneratedColumn<String>(
    'markdown',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, markdown, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rules_doc';
  @override
  VerificationContext validateIntegrity(
    Insertable<RulesDocRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('markdown')) {
      context.handle(
        _markdownMeta,
        markdown.isAcceptableOrUnknown(data['markdown']!, _markdownMeta),
      );
    } else if (isInserting) {
      context.missing(_markdownMeta);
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
  RulesDocRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RulesDocRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      markdown: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}markdown'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RulesDocTableTable createAlias(String alias) {
    return $RulesDocTableTable(attachedDatabase, alias);
  }
}

class RulesDocRow extends DataClass implements Insertable<RulesDocRow> {
  final int id;
  final String markdown;
  final int updatedAt;
  const RulesDocRow({
    required this.id,
    required this.markdown,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['markdown'] = Variable<String>(markdown);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  RulesDocTableCompanion toCompanion(bool nullToAbsent) {
    return RulesDocTableCompanion(
      id: Value(id),
      markdown: Value(markdown),
      updatedAt: Value(updatedAt),
    );
  }

  factory RulesDocRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RulesDocRow(
      id: serializer.fromJson<int>(json['id']),
      markdown: serializer.fromJson<String>(json['markdown']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'markdown': serializer.toJson<String>(markdown),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  RulesDocRow copyWith({int? id, String? markdown, int? updatedAt}) =>
      RulesDocRow(
        id: id ?? this.id,
        markdown: markdown ?? this.markdown,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  RulesDocRow copyWithCompanion(RulesDocTableCompanion data) {
    return RulesDocRow(
      id: data.id.present ? data.id.value : this.id,
      markdown: data.markdown.present ? data.markdown.value : this.markdown,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RulesDocRow(')
          ..write('id: $id, ')
          ..write('markdown: $markdown, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, markdown, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RulesDocRow &&
          other.id == this.id &&
          other.markdown == this.markdown &&
          other.updatedAt == this.updatedAt);
}

class RulesDocTableCompanion extends UpdateCompanion<RulesDocRow> {
  final Value<int> id;
  final Value<String> markdown;
  final Value<int> updatedAt;
  const RulesDocTableCompanion({
    this.id = const Value.absent(),
    this.markdown = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  RulesDocTableCompanion.insert({
    this.id = const Value.absent(),
    required String markdown,
    required int updatedAt,
  }) : markdown = Value(markdown),
       updatedAt = Value(updatedAt);
  static Insertable<RulesDocRow> custom({
    Expression<int>? id,
    Expression<String>? markdown,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (markdown != null) 'markdown': markdown,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  RulesDocTableCompanion copyWith({
    Value<int>? id,
    Value<String>? markdown,
    Value<int>? updatedAt,
  }) {
    return RulesDocTableCompanion(
      id: id ?? this.id,
      markdown: markdown ?? this.markdown,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (markdown.present) {
      map['markdown'] = Variable<String>(markdown.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RulesDocTableCompanion(')
          ..write('id: $id, ')
          ..write('markdown: $markdown, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SettingsTableTable extends SettingsTable
    with TableInfo<$SettingsTableTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTableTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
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
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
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
  $SettingsTableTable createAlias(String alias) {
    return $SettingsTableTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsTableCompanion toCompanion(bool nullToAbsent) {
    return SettingsTableCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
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

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsTableCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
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
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsTableCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsTableCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsTableCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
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

  SettingsTableCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsTableCompanion(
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
    return (StringBuffer('SettingsTableCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SuggestionFeedbackTableTable extends SuggestionFeedbackTable
    with TableInfo<$SuggestionFeedbackTableTable, SuggestionFeedbackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SuggestionFeedbackTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotStartMeta = const VerificationMeta(
    'slotStart',
  );
  @override
  late final GeneratedColumn<int> slotStart = GeneratedColumn<int>(
    'slot_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, slotStart, itemId, action];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'suggestion_feedback';
  @override
  VerificationContext validateIntegrity(
    Insertable<SuggestionFeedbackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('slot_start')) {
      context.handle(
        _slotStartMeta,
        slotStart.isAcceptableOrUnknown(data['slot_start']!, _slotStartMeta),
      );
    } else if (isInserting) {
      context.missing(_slotStartMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SuggestionFeedbackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SuggestionFeedbackRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      slotStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot_start'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      ),
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
    );
  }

  @override
  $SuggestionFeedbackTableTable createAlias(String alias) {
    return $SuggestionFeedbackTableTable(attachedDatabase, alias);
  }
}

class SuggestionFeedbackRow extends DataClass
    implements Insertable<SuggestionFeedbackRow> {
  final String id;
  final String date;
  final int slotStart;
  final String? itemId;
  final String action;
  const SuggestionFeedbackRow({
    required this.id,
    required this.date,
    required this.slotStart,
    this.itemId,
    required this.action,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    map['slot_start'] = Variable<int>(slotStart);
    if (!nullToAbsent || itemId != null) {
      map['item_id'] = Variable<String>(itemId);
    }
    map['action'] = Variable<String>(action);
    return map;
  }

  SuggestionFeedbackTableCompanion toCompanion(bool nullToAbsent) {
    return SuggestionFeedbackTableCompanion(
      id: Value(id),
      date: Value(date),
      slotStart: Value(slotStart),
      itemId: itemId == null && nullToAbsent
          ? const Value.absent()
          : Value(itemId),
      action: Value(action),
    );
  }

  factory SuggestionFeedbackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SuggestionFeedbackRow(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      slotStart: serializer.fromJson<int>(json['slotStart']),
      itemId: serializer.fromJson<String?>(json['itemId']),
      action: serializer.fromJson<String>(json['action']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'slotStart': serializer.toJson<int>(slotStart),
      'itemId': serializer.toJson<String?>(itemId),
      'action': serializer.toJson<String>(action),
    };
  }

  SuggestionFeedbackRow copyWith({
    String? id,
    String? date,
    int? slotStart,
    Value<String?> itemId = const Value.absent(),
    String? action,
  }) => SuggestionFeedbackRow(
    id: id ?? this.id,
    date: date ?? this.date,
    slotStart: slotStart ?? this.slotStart,
    itemId: itemId.present ? itemId.value : this.itemId,
    action: action ?? this.action,
  );
  SuggestionFeedbackRow copyWithCompanion(
    SuggestionFeedbackTableCompanion data,
  ) {
    return SuggestionFeedbackRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      slotStart: data.slotStart.present ? data.slotStart.value : this.slotStart,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      action: data.action.present ? data.action.value : this.action,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SuggestionFeedbackRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('slotStart: $slotStart, ')
          ..write('itemId: $itemId, ')
          ..write('action: $action')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, slotStart, itemId, action);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SuggestionFeedbackRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.slotStart == this.slotStart &&
          other.itemId == this.itemId &&
          other.action == this.action);
}

class SuggestionFeedbackTableCompanion
    extends UpdateCompanion<SuggestionFeedbackRow> {
  final Value<String> id;
  final Value<String> date;
  final Value<int> slotStart;
  final Value<String?> itemId;
  final Value<String> action;
  final Value<int> rowid;
  const SuggestionFeedbackTableCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.slotStart = const Value.absent(),
    this.itemId = const Value.absent(),
    this.action = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SuggestionFeedbackTableCompanion.insert({
    required String id,
    required String date,
    required int slotStart,
    this.itemId = const Value.absent(),
    required String action,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date),
       slotStart = Value(slotStart),
       action = Value(action);
  static Insertable<SuggestionFeedbackRow> custom({
    Expression<String>? id,
    Expression<String>? date,
    Expression<int>? slotStart,
    Expression<String>? itemId,
    Expression<String>? action,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (slotStart != null) 'slot_start': slotStart,
      if (itemId != null) 'item_id': itemId,
      if (action != null) 'action': action,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SuggestionFeedbackTableCompanion copyWith({
    Value<String>? id,
    Value<String>? date,
    Value<int>? slotStart,
    Value<String?>? itemId,
    Value<String>? action,
    Value<int>? rowid,
  }) {
    return SuggestionFeedbackTableCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      slotStart: slotStart ?? this.slotStart,
      itemId: itemId ?? this.itemId,
      action: action ?? this.action,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (slotStart.present) {
      map['slot_start'] = Variable<int>(slotStart.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SuggestionFeedbackTableCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('slotStart: $slotStart, ')
          ..write('itemId: $itemId, ')
          ..write('action: $action, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ItemsTable items = $ItemsTable(this);
  late final $ExpensesTable expenses = $ExpensesTable(this);
  late final $SemestersTable semesters = $SemestersTable(this);
  late final $CoursesTable courses = $CoursesTable(this);
  late final $ClassSessionsTable classSessions = $ClassSessionsTable(this);
  late final $ClassExceptionsTable classExceptions = $ClassExceptionsTable(
    this,
  );
  late final $RulesDocTableTable rulesDocTable = $RulesDocTableTable(this);
  late final $SettingsTableTable settingsTable = $SettingsTableTable(this);
  late final $SuggestionFeedbackTableTable suggestionFeedbackTable =
      $SuggestionFeedbackTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    items,
    expenses,
    semesters,
    courses,
    classSessions,
    classExceptions,
    rulesDocTable,
    settingsTable,
    suggestionFeedbackTable,
  ];
}

typedef $$ItemsTableCreateCompanionBuilder = ItemsCompanion Function({
  required String id,
  required String type,
  required String title,
  Value<String> body,
  Value<int?> startAt,
  Value<int?> endAt,
  Value<int?> dueAt,
  Value<int?> estimateMinutes,
  Value<bool> done,
  Value<int?> doneAt,
  Value<String> tags,
  Value<String?> courseId,
  Value<String?> location,
  required int createdAt,
  required int updatedAt,
  required String source,
  Value<String?> wishKind,
  Value<int?> priceMinor,
  Value<String?> priceCurrency,
  Value<String?> link,
  Value<bool> starred,
  Value<int?> boughtAt,
  Value<String?> repeatJson,
  Value<String> workSessionsJson,
  Value<String?> seriesId,
  Value<int> rowid,
});
typedef $$ItemsTableUpdateCompanionBuilder = ItemsCompanion Function({
  Value<String> id,
  Value<String> type,
  Value<String> title,
  Value<String> body,
  Value<int?> startAt,
  Value<int?> endAt,
  Value<int?> dueAt,
  Value<int?> estimateMinutes,
  Value<bool> done,
  Value<int?> doneAt,
  Value<String> tags,
  Value<String?> courseId,
  Value<String?> location,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<String> source,
  Value<String?> wishKind,
  Value<int?> priceMinor,
  Value<String?> priceCurrency,
  Value<String?> link,
  Value<bool> starred,
  Value<int?> boughtAt,
  Value<String?> repeatJson,
  Value<String> workSessionsJson,
  Value<String?> seriesId,
  Value<int> rowid,
});

class $$ItemsTableFilterComposer extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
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

  ColumnFilters<int> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estimateMinutes => $composableBuilder(
    column: $table.estimateMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get doneAt => $composableBuilder(
    column: $table.doneAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wishKind => $composableBuilder(
    column: $table.wishKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priceCurrency => $composableBuilder(
    column: $table.priceCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get starred => $composableBuilder(
    column: $table.starred,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get boughtAt => $composableBuilder(
    column: $table.boughtAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeatJson => $composableBuilder(
    column: $table.repeatJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workSessionsJson => $composableBuilder(
    column: $table.workSessionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estimateMinutes => $composableBuilder(
    column: $table.estimateMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get doneAt => $composableBuilder(
    column: $table.doneAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wishKind => $composableBuilder(
    column: $table.wishKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priceCurrency => $composableBuilder(
    column: $table.priceCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get starred => $composableBuilder(
    column: $table.starred,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get boughtAt => $composableBuilder(
    column: $table.boughtAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeatJson => $composableBuilder(
    column: $table.repeatJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workSessionsJson => $composableBuilder(
    column: $table.workSessionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get startAt =>
      $composableBuilder(column: $table.startAt, builder: (column) => column);

  GeneratedColumn<int> get endAt =>
      $composableBuilder(column: $table.endAt, builder: (column) => column);

  GeneratedColumn<int> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<int> get estimateMinutes => $composableBuilder(
    column: $table.estimateMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  GeneratedColumn<int> get doneAt =>
      $composableBuilder(column: $table.doneAt, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get courseId =>
      $composableBuilder(column: $table.courseId, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get wishKind =>
      $composableBuilder(column: $table.wishKind, builder: (column) => column);

  GeneratedColumn<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priceCurrency => $composableBuilder(
    column: $table.priceCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<String> get link =>
      $composableBuilder(column: $table.link, builder: (column) => column);

  GeneratedColumn<bool> get starred =>
      $composableBuilder(column: $table.starred, builder: (column) => column);

  GeneratedColumn<int> get boughtAt =>
      $composableBuilder(column: $table.boughtAt, builder: (column) => column);

  GeneratedColumn<String> get repeatJson => $composableBuilder(
    column: $table.repeatJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get workSessionsJson => $composableBuilder(
    column: $table.workSessionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get seriesId =>
      $composableBuilder(column: $table.seriesId, builder: (column) => column);
}

class $$ItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemsTable,
          ItemRow,
          $$ItemsTableFilterComposer,
          $$ItemsTableOrderingComposer,
          $$ItemsTableAnnotationComposer,
          $$ItemsTableCreateCompanionBuilder,
          $$ItemsTableUpdateCompanionBuilder,
          (ItemRow, BaseReferences<_$AppDatabase, $ItemsTable, ItemRow>),
          ItemRow,
          PrefetchHooks Function()
        > {
  $$ItemsTableTableManager(_$AppDatabase db, $ItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int?> startAt = const Value.absent(),
                Value<int?> endAt = const Value.absent(),
                Value<int?> dueAt = const Value.absent(),
                Value<int?> estimateMinutes = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<int?> doneAt = const Value.absent(),
                Value<String> tags = const Value.absent(),
                Value<String?> courseId = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> wishKind = const Value.absent(),
                Value<int?> priceMinor = const Value.absent(),
                Value<String?> priceCurrency = const Value.absent(),
                Value<String?> link = const Value.absent(),
                Value<bool> starred = const Value.absent(),
                Value<int?> boughtAt = const Value.absent(),
                Value<String?> repeatJson = const Value.absent(),
                Value<String> workSessionsJson = const Value.absent(),
                Value<String?> seriesId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemsCompanion(
                id: id,
                type: type,
                title: title,
                body: body,
                startAt: startAt,
                endAt: endAt,
                dueAt: dueAt,
                estimateMinutes: estimateMinutes,
                done: done,
                doneAt: doneAt,
                tags: tags,
                courseId: courseId,
                location: location,
                createdAt: createdAt,
                updatedAt: updatedAt,
                source: source,
                wishKind: wishKind,
                priceMinor: priceMinor,
                priceCurrency: priceCurrency,
                link: link,
                starred: starred,
                boughtAt: boughtAt,
                repeatJson: repeatJson,
                workSessionsJson: workSessionsJson,
                seriesId: seriesId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String type,
                required String title,
                Value<String> body = const Value.absent(),
                Value<int?> startAt = const Value.absent(),
                Value<int?> endAt = const Value.absent(),
                Value<int?> dueAt = const Value.absent(),
                Value<int?> estimateMinutes = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<int?> doneAt = const Value.absent(),
                Value<String> tags = const Value.absent(),
                Value<String?> courseId = const Value.absent(),
                Value<String?> location = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                required String source,
                Value<String?> wishKind = const Value.absent(),
                Value<int?> priceMinor = const Value.absent(),
                Value<String?> priceCurrency = const Value.absent(),
                Value<String?> link = const Value.absent(),
                Value<bool> starred = const Value.absent(),
                Value<int?> boughtAt = const Value.absent(),
                Value<String?> repeatJson = const Value.absent(),
                Value<String> workSessionsJson = const Value.absent(),
                Value<String?> seriesId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemsCompanion.insert(
                id: id,
                type: type,
                title: title,
                body: body,
                startAt: startAt,
                endAt: endAt,
                dueAt: dueAt,
                estimateMinutes: estimateMinutes,
                done: done,
                doneAt: doneAt,
                tags: tags,
                courseId: courseId,
                location: location,
                createdAt: createdAt,
                updatedAt: updatedAt,
                source: source,
                wishKind: wishKind,
                priceMinor: priceMinor,
                priceCurrency: priceCurrency,
                link: link,
                starred: starred,
                boughtAt: boughtAt,
                repeatJson: repeatJson,
                workSessionsJson: workSessionsJson,
                seriesId: seriesId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemsTable, ItemRow>(table),
                  BaseReferences<_$AppDatabase, $ItemsTable, ItemRow>(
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

typedef $$ItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemsTable,
      ItemRow,
      $$ItemsTableFilterComposer,
      $$ItemsTableOrderingComposer,
      $$ItemsTableAnnotationComposer,
      $$ItemsTableCreateCompanionBuilder,
      $$ItemsTableUpdateCompanionBuilder,
      (ItemRow, BaseReferences<_$AppDatabase, $ItemsTable, ItemRow>),
      ItemRow,
      PrefetchHooks Function()
    >;
typedef $$ExpensesTableCreateCompanionBuilder = ExpensesCompanion Function({
  required String id,
  required int amountMinor,
  required String currency,
  required String category,
  Value<String?> note,
  required int spentAt,
  required int createdAt,
  Value<String> kind,
  Value<int> rowid,
});
typedef $$ExpensesTableUpdateCompanionBuilder = ExpensesCompanion Function({
  Value<String> id,
  Value<int> amountMinor,
  Value<String> currency,
  Value<String> category,
  Value<String?> note,
  Value<int> spentAt,
  Value<int> createdAt,
  Value<String> kind,
  Value<int> rowid,
});

class $$ExpensesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableFilterComposer({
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

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get spentAt => $composableBuilder(
    column: $table.spentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExpensesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableOrderingComposer({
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

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get spentAt => $composableBuilder(
    column: $table.spentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get spentAt =>
      $composableBuilder(column: $table.spentAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);
}

class $$ExpensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpensesTable,
          ExpenseRow,
          $$ExpensesTableFilterComposer,
          $$ExpensesTableOrderingComposer,
          $$ExpensesTableAnnotationComposer,
          $$ExpensesTableCreateCompanionBuilder,
          $$ExpensesTableUpdateCompanionBuilder,
          (
            ExpenseRow,
            BaseReferences<_$AppDatabase, $ExpensesTable, ExpenseRow>,
          ),
          ExpenseRow,
          PrefetchHooks Function()
        > {
  $$ExpensesTableTableManager(_$AppDatabase db, $ExpensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> spentAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensesCompanion(
                id: id,
                amountMinor: amountMinor,
                currency: currency,
                category: category,
                note: note,
                spentAt: spentAt,
                createdAt: createdAt,
                kind: kind,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int amountMinor,
                required String currency,
                required String category,
                Value<String?> note = const Value.absent(),
                required int spentAt,
                required int createdAt,
                Value<String> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensesCompanion.insert(
                id: id,
                amountMinor: amountMinor,
                currency: currency,
                category: category,
                note: note,
                spentAt: spentAt,
                createdAt: createdAt,
                kind: kind,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpensesTable, ExpenseRow>(table),
                  BaseReferences<_$AppDatabase, $ExpensesTable, ExpenseRow>(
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

typedef $$ExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpensesTable,
      ExpenseRow,
      $$ExpensesTableFilterComposer,
      $$ExpensesTableOrderingComposer,
      $$ExpensesTableAnnotationComposer,
      $$ExpensesTableCreateCompanionBuilder,
      $$ExpensesTableUpdateCompanionBuilder,
      (ExpenseRow, BaseReferences<_$AppDatabase, $ExpensesTable, ExpenseRow>),
      ExpenseRow,
      PrefetchHooks Function()
    >;
typedef $$SemestersTableCreateCompanionBuilder = SemestersCompanion Function({
  required String id,
  required String name,
  required String week1Monday,
  required int weekCount,
  Value<String> breakWeeks,
  Value<bool> isActive,
  Value<int> rowid,
});
typedef $$SemestersTableUpdateCompanionBuilder = SemestersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> week1Monday,
  Value<int> weekCount,
  Value<String> breakWeeks,
  Value<bool> isActive,
  Value<int> rowid,
});

class $$SemestersTableFilterComposer
    extends Composer<_$AppDatabase, $SemestersTable> {
  $$SemestersTableFilterComposer({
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

  ColumnFilters<String> get week1Monday => $composableBuilder(
    column: $table.week1Monday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekCount => $composableBuilder(
    column: $table.weekCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get breakWeeks => $composableBuilder(
    column: $table.breakWeeks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SemestersTableOrderingComposer
    extends Composer<_$AppDatabase, $SemestersTable> {
  $$SemestersTableOrderingComposer({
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

  ColumnOrderings<String> get week1Monday => $composableBuilder(
    column: $table.week1Monday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekCount => $composableBuilder(
    column: $table.weekCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get breakWeeks => $composableBuilder(
    column: $table.breakWeeks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SemestersTableAnnotationComposer
    extends Composer<_$AppDatabase, $SemestersTable> {
  $$SemestersTableAnnotationComposer({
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

  GeneratedColumn<String> get week1Monday => $composableBuilder(
    column: $table.week1Monday,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weekCount =>
      $composableBuilder(column: $table.weekCount, builder: (column) => column);

  GeneratedColumn<String> get breakWeeks => $composableBuilder(
    column: $table.breakWeeks,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);
}

class $$SemestersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SemestersTable,
          SemesterRow,
          $$SemestersTableFilterComposer,
          $$SemestersTableOrderingComposer,
          $$SemestersTableAnnotationComposer,
          $$SemestersTableCreateCompanionBuilder,
          $$SemestersTableUpdateCompanionBuilder,
          (
            SemesterRow,
            BaseReferences<_$AppDatabase, $SemestersTable, SemesterRow>,
          ),
          SemesterRow,
          PrefetchHooks Function()
        > {
  $$SemestersTableTableManager(_$AppDatabase db, $SemestersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SemestersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SemestersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SemestersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> week1Monday = const Value.absent(),
                Value<int> weekCount = const Value.absent(),
                Value<String> breakWeeks = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SemestersCompanion(
                id: id,
                name: name,
                week1Monday: week1Monday,
                weekCount: weekCount,
                breakWeeks: breakWeeks,
                isActive: isActive,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String week1Monday,
                required int weekCount,
                Value<String> breakWeeks = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SemestersCompanion.insert(
                id: id,
                name: name,
                week1Monday: week1Monday,
                weekCount: weekCount,
                breakWeeks: breakWeeks,
                isActive: isActive,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SemestersTable, SemesterRow>(table),
                  BaseReferences<_$AppDatabase, $SemestersTable, SemesterRow>(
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

typedef $$SemestersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SemestersTable,
      SemesterRow,
      $$SemestersTableFilterComposer,
      $$SemestersTableOrderingComposer,
      $$SemestersTableAnnotationComposer,
      $$SemestersTableCreateCompanionBuilder,
      $$SemestersTableUpdateCompanionBuilder,
      (
        SemesterRow,
        BaseReferences<_$AppDatabase, $SemestersTable, SemesterRow>,
      ),
      SemesterRow,
      PrefetchHooks Function()
    >;
typedef $$CoursesTableCreateCompanionBuilder = CoursesCompanion Function({
  required String id,
  required String code,
  required String title,
  Value<String?> lecturer,
  Value<int> colorIndex,
  Value<bool> isElective,
  Value<int> rowid,
});
typedef $$CoursesTableUpdateCompanionBuilder = CoursesCompanion Function({
  Value<String> id,
  Value<String> code,
  Value<String> title,
  Value<String?> lecturer,
  Value<int> colorIndex,
  Value<bool> isElective,
  Value<int> rowid,
});

class $$CoursesTableFilterComposer
    extends Composer<_$AppDatabase, $CoursesTable> {
  $$CoursesTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lecturer => $composableBuilder(
    column: $table.lecturer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isElective => $composableBuilder(
    column: $table.isElective,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CoursesTableOrderingComposer
    extends Composer<_$AppDatabase, $CoursesTable> {
  $$CoursesTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lecturer => $composableBuilder(
    column: $table.lecturer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isElective => $composableBuilder(
    column: $table.isElective,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CoursesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CoursesTable> {
  $$CoursesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get lecturer =>
      $composableBuilder(column: $table.lecturer, builder: (column) => column);

  GeneratedColumn<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isElective => $composableBuilder(
    column: $table.isElective,
    builder: (column) => column,
  );
}

class $$CoursesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CoursesTable,
          CourseRow,
          $$CoursesTableFilterComposer,
          $$CoursesTableOrderingComposer,
          $$CoursesTableAnnotationComposer,
          $$CoursesTableCreateCompanionBuilder,
          $$CoursesTableUpdateCompanionBuilder,
          (CourseRow, BaseReferences<_$AppDatabase, $CoursesTable, CourseRow>),
          CourseRow,
          PrefetchHooks Function()
        > {
  $$CoursesTableTableManager(_$AppDatabase db, $CoursesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CoursesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CoursesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CoursesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> lecturer = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<bool> isElective = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CoursesCompanion(
                id: id,
                code: code,
                title: title,
                lecturer: lecturer,
                colorIndex: colorIndex,
                isElective: isElective,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String code,
                required String title,
                Value<String?> lecturer = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<bool> isElective = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CoursesCompanion.insert(
                id: id,
                code: code,
                title: title,
                lecturer: lecturer,
                colorIndex: colorIndex,
                isElective: isElective,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CoursesTable, CourseRow>(table),
                  BaseReferences<_$AppDatabase, $CoursesTable, CourseRow>(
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

typedef $$CoursesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CoursesTable,
      CourseRow,
      $$CoursesTableFilterComposer,
      $$CoursesTableOrderingComposer,
      $$CoursesTableAnnotationComposer,
      $$CoursesTableCreateCompanionBuilder,
      $$CoursesTableUpdateCompanionBuilder,
      (CourseRow, BaseReferences<_$AppDatabase, $CoursesTable, CourseRow>),
      CourseRow,
      PrefetchHooks Function()
    >;
typedef $$ClassSessionsTableCreateCompanionBuilder =
    ClassSessionsCompanion Function({
      required String id,
      required String courseId,
      required String semesterId,
      required int weekday,
      required int startMinutes,
      required int endMinutes,
      Value<String?> venue,
      required int weekStart,
      required int weekEnd,
      Value<int> rowid,
    });
typedef $$ClassSessionsTableUpdateCompanionBuilder =
    ClassSessionsCompanion Function({
      Value<String> id,
      Value<String> courseId,
      Value<String> semesterId,
      Value<int> weekday,
      Value<int> startMinutes,
      Value<int> endMinutes,
      Value<String?> venue,
      Value<int> weekStart,
      Value<int> weekEnd,
      Value<int> rowid,
    });

class $$ClassSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $ClassSessionsTable> {
  $$ClassSessionsTableFilterComposer({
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

  ColumnFilters<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get semesterId => $composableBuilder(
    column: $table.semesterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMinutes => $composableBuilder(
    column: $table.startMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMinutes => $composableBuilder(
    column: $table.endMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get venue => $composableBuilder(
    column: $table.venue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekEnd => $composableBuilder(
    column: $table.weekEnd,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ClassSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClassSessionsTable> {
  $$ClassSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get semesterId => $composableBuilder(
    column: $table.semesterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMinutes => $composableBuilder(
    column: $table.startMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMinutes => $composableBuilder(
    column: $table.endMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get venue => $composableBuilder(
    column: $table.venue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekEnd => $composableBuilder(
    column: $table.weekEnd,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClassSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClassSessionsTable> {
  $$ClassSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get courseId =>
      $composableBuilder(column: $table.courseId, builder: (column) => column);

  GeneratedColumn<String> get semesterId => $composableBuilder(
    column: $table.semesterId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);

  GeneratedColumn<int> get startMinutes => $composableBuilder(
    column: $table.startMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endMinutes => $composableBuilder(
    column: $table.endMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get venue =>
      $composableBuilder(column: $table.venue, builder: (column) => column);

  GeneratedColumn<int> get weekStart =>
      $composableBuilder(column: $table.weekStart, builder: (column) => column);

  GeneratedColumn<int> get weekEnd =>
      $composableBuilder(column: $table.weekEnd, builder: (column) => column);
}

class $$ClassSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClassSessionsTable,
          ClassSessionRow,
          $$ClassSessionsTableFilterComposer,
          $$ClassSessionsTableOrderingComposer,
          $$ClassSessionsTableAnnotationComposer,
          $$ClassSessionsTableCreateCompanionBuilder,
          $$ClassSessionsTableUpdateCompanionBuilder,
          (
            ClassSessionRow,
            BaseReferences<_$AppDatabase, $ClassSessionsTable, ClassSessionRow>,
          ),
          ClassSessionRow,
          PrefetchHooks Function()
        > {
  $$ClassSessionsTableTableManager(_$AppDatabase db, $ClassSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClassSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClassSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClassSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> courseId = const Value.absent(),
                Value<String> semesterId = const Value.absent(),
                Value<int> weekday = const Value.absent(),
                Value<int> startMinutes = const Value.absent(),
                Value<int> endMinutes = const Value.absent(),
                Value<String?> venue = const Value.absent(),
                Value<int> weekStart = const Value.absent(),
                Value<int> weekEnd = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClassSessionsCompanion(
                id: id,
                courseId: courseId,
                semesterId: semesterId,
                weekday: weekday,
                startMinutes: startMinutes,
                endMinutes: endMinutes,
                venue: venue,
                weekStart: weekStart,
                weekEnd: weekEnd,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String courseId,
                required String semesterId,
                required int weekday,
                required int startMinutes,
                required int endMinutes,
                Value<String?> venue = const Value.absent(),
                required int weekStart,
                required int weekEnd,
                Value<int> rowid = const Value.absent(),
              }) => ClassSessionsCompanion.insert(
                id: id,
                courseId: courseId,
                semesterId: semesterId,
                weekday: weekday,
                startMinutes: startMinutes,
                endMinutes: endMinutes,
                venue: venue,
                weekStart: weekStart,
                weekEnd: weekEnd,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClassSessionsTable, ClassSessionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ClassSessionsTable,
                    ClassSessionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ClassSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClassSessionsTable,
      ClassSessionRow,
      $$ClassSessionsTableFilterComposer,
      $$ClassSessionsTableOrderingComposer,
      $$ClassSessionsTableAnnotationComposer,
      $$ClassSessionsTableCreateCompanionBuilder,
      $$ClassSessionsTableUpdateCompanionBuilder,
      (
        ClassSessionRow,
        BaseReferences<_$AppDatabase, $ClassSessionsTable, ClassSessionRow>,
      ),
      ClassSessionRow,
      PrefetchHooks Function()
    >;
typedef $$ClassExceptionsTableCreateCompanionBuilder =
    ClassExceptionsCompanion Function({
      required String id,
      Value<String?> sessionId,
      required String courseId,
      required String date,
      required String kind,
      Value<String?> newDate,
      Value<int?> newStartMinutes,
      Value<int?> newEndMinutes,
      Value<String?> newVenue,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$ClassExceptionsTableUpdateCompanionBuilder =
    ClassExceptionsCompanion Function({
      Value<String> id,
      Value<String?> sessionId,
      Value<String> courseId,
      Value<String> date,
      Value<String> kind,
      Value<String?> newDate,
      Value<int?> newStartMinutes,
      Value<int?> newEndMinutes,
      Value<String?> newVenue,
      Value<String?> note,
      Value<int> rowid,
    });

class $$ClassExceptionsTableFilterComposer
    extends Composer<_$AppDatabase, $ClassExceptionsTable> {
  $$ClassExceptionsTableFilterComposer({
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

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get newDate => $composableBuilder(
    column: $table.newDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newStartMinutes => $composableBuilder(
    column: $table.newStartMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newEndMinutes => $composableBuilder(
    column: $table.newEndMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get newVenue => $composableBuilder(
    column: $table.newVenue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ClassExceptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClassExceptionsTable> {
  $$ClassExceptionsTableOrderingComposer({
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

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get newDate => $composableBuilder(
    column: $table.newDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newStartMinutes => $composableBuilder(
    column: $table.newStartMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newEndMinutes => $composableBuilder(
    column: $table.newEndMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get newVenue => $composableBuilder(
    column: $table.newVenue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClassExceptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClassExceptionsTable> {
  $$ClassExceptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get courseId =>
      $composableBuilder(column: $table.courseId, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get newDate =>
      $composableBuilder(column: $table.newDate, builder: (column) => column);

  GeneratedColumn<int> get newStartMinutes => $composableBuilder(
    column: $table.newStartMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get newEndMinutes => $composableBuilder(
    column: $table.newEndMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get newVenue =>
      $composableBuilder(column: $table.newVenue, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$ClassExceptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClassExceptionsTable,
          ClassExceptionRow,
          $$ClassExceptionsTableFilterComposer,
          $$ClassExceptionsTableOrderingComposer,
          $$ClassExceptionsTableAnnotationComposer,
          $$ClassExceptionsTableCreateCompanionBuilder,
          $$ClassExceptionsTableUpdateCompanionBuilder,
          (
            ClassExceptionRow,
            BaseReferences<
              _$AppDatabase,
              $ClassExceptionsTable,
              ClassExceptionRow
            >,
          ),
          ClassExceptionRow,
          PrefetchHooks Function()
        > {
  $$ClassExceptionsTableTableManager(
    _$AppDatabase db,
    $ClassExceptionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClassExceptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClassExceptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClassExceptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<String> courseId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> newDate = const Value.absent(),
                Value<int?> newStartMinutes = const Value.absent(),
                Value<int?> newEndMinutes = const Value.absent(),
                Value<String?> newVenue = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClassExceptionsCompanion(
                id: id,
                sessionId: sessionId,
                courseId: courseId,
                date: date,
                kind: kind,
                newDate: newDate,
                newStartMinutes: newStartMinutes,
                newEndMinutes: newEndMinutes,
                newVenue: newVenue,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> sessionId = const Value.absent(),
                required String courseId,
                required String date,
                required String kind,
                Value<String?> newDate = const Value.absent(),
                Value<int?> newStartMinutes = const Value.absent(),
                Value<int?> newEndMinutes = const Value.absent(),
                Value<String?> newVenue = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClassExceptionsCompanion.insert(
                id: id,
                sessionId: sessionId,
                courseId: courseId,
                date: date,
                kind: kind,
                newDate: newDate,
                newStartMinutes: newStartMinutes,
                newEndMinutes: newEndMinutes,
                newVenue: newVenue,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClassExceptionsTable, ClassExceptionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ClassExceptionsTable,
                    ClassExceptionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ClassExceptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClassExceptionsTable,
      ClassExceptionRow,
      $$ClassExceptionsTableFilterComposer,
      $$ClassExceptionsTableOrderingComposer,
      $$ClassExceptionsTableAnnotationComposer,
      $$ClassExceptionsTableCreateCompanionBuilder,
      $$ClassExceptionsTableUpdateCompanionBuilder,
      (
        ClassExceptionRow,
        BaseReferences<_$AppDatabase, $ClassExceptionsTable, ClassExceptionRow>,
      ),
      ClassExceptionRow,
      PrefetchHooks Function()
    >;
typedef $$RulesDocTableTableCreateCompanionBuilder =
    RulesDocTableCompanion Function({
      Value<int> id,
      required String markdown,
      required int updatedAt,
    });
typedef $$RulesDocTableTableUpdateCompanionBuilder =
    RulesDocTableCompanion Function({
      Value<int> id,
      Value<String> markdown,
      Value<int> updatedAt,
    });

class $$RulesDocTableTableFilterComposer
    extends Composer<_$AppDatabase, $RulesDocTableTable> {
  $$RulesDocTableTableFilterComposer({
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

  ColumnFilters<String> get markdown => $composableBuilder(
    column: $table.markdown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RulesDocTableTableOrderingComposer
    extends Composer<_$AppDatabase, $RulesDocTableTable> {
  $$RulesDocTableTableOrderingComposer({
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

  ColumnOrderings<String> get markdown => $composableBuilder(
    column: $table.markdown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RulesDocTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $RulesDocTableTable> {
  $$RulesDocTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get markdown =>
      $composableBuilder(column: $table.markdown, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RulesDocTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RulesDocTableTable,
          RulesDocRow,
          $$RulesDocTableTableFilterComposer,
          $$RulesDocTableTableOrderingComposer,
          $$RulesDocTableTableAnnotationComposer,
          $$RulesDocTableTableCreateCompanionBuilder,
          $$RulesDocTableTableUpdateCompanionBuilder,
          (
            RulesDocRow,
            BaseReferences<_$AppDatabase, $RulesDocTableTable, RulesDocRow>,
          ),
          RulesDocRow,
          PrefetchHooks Function()
        > {
  $$RulesDocTableTableTableManager(_$AppDatabase db, $RulesDocTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RulesDocTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RulesDocTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RulesDocTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> markdown = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => RulesDocTableCompanion(
                id: id,
                markdown: markdown,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String markdown,
                required int updatedAt,
              }) => RulesDocTableCompanion.insert(
                id: id,
                markdown: markdown,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RulesDocTableTable, RulesDocRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RulesDocTableTable,
                    RulesDocRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RulesDocTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RulesDocTableTable,
      RulesDocRow,
      $$RulesDocTableTableFilterComposer,
      $$RulesDocTableTableOrderingComposer,
      $$RulesDocTableTableAnnotationComposer,
      $$RulesDocTableTableCreateCompanionBuilder,
      $$RulesDocTableTableUpdateCompanionBuilder,
      (
        RulesDocRow,
        BaseReferences<_$AppDatabase, $RulesDocTableTable, RulesDocRow>,
      ),
      RulesDocRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableTableCreateCompanionBuilder =
    SettingsTableCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsTableTableUpdateCompanionBuilder =
    SettingsTableCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableFilterComposer({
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

class $$SettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableOrderingComposer({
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

class $$SettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableAnnotationComposer({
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

class $$SettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTableTable,
          SettingRow,
          $$SettingsTableTableFilterComposer,
          $$SettingsTableTableOrderingComposer,
          $$SettingsTableTableAnnotationComposer,
          $$SettingsTableTableCreateCompanionBuilder,
          $$SettingsTableTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingsTableTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableTableManager(_$AppDatabase db, $SettingsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsTableCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsTableCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTableTable, SettingRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SettingsTableTable,
                    SettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTableTable,
      SettingRow,
      $$SettingsTableTableFilterComposer,
      $$SettingsTableTableOrderingComposer,
      $$SettingsTableTableAnnotationComposer,
      $$SettingsTableTableCreateCompanionBuilder,
      $$SettingsTableTableUpdateCompanionBuilder,
      (
        SettingRow,
        BaseReferences<_$AppDatabase, $SettingsTableTable, SettingRow>,
      ),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$SuggestionFeedbackTableTableCreateCompanionBuilder =
    SuggestionFeedbackTableCompanion Function({
      required String id,
      required String date,
      required int slotStart,
      Value<String?> itemId,
      required String action,
      Value<int> rowid,
    });
typedef $$SuggestionFeedbackTableTableUpdateCompanionBuilder =
    SuggestionFeedbackTableCompanion Function({
      Value<String> id,
      Value<String> date,
      Value<int> slotStart,
      Value<String?> itemId,
      Value<String> action,
      Value<int> rowid,
    });

class $$SuggestionFeedbackTableTableFilterComposer
    extends Composer<_$AppDatabase, $SuggestionFeedbackTableTable> {
  $$SuggestionFeedbackTableTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get slotStart => $composableBuilder(
    column: $table.slotStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SuggestionFeedbackTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SuggestionFeedbackTableTable> {
  $$SuggestionFeedbackTableTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get slotStart => $composableBuilder(
    column: $table.slotStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SuggestionFeedbackTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SuggestionFeedbackTableTable> {
  $$SuggestionFeedbackTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get slotStart =>
      $composableBuilder(column: $table.slotStart, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);
}

class $$SuggestionFeedbackTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SuggestionFeedbackTableTable,
          SuggestionFeedbackRow,
          $$SuggestionFeedbackTableTableFilterComposer,
          $$SuggestionFeedbackTableTableOrderingComposer,
          $$SuggestionFeedbackTableTableAnnotationComposer,
          $$SuggestionFeedbackTableTableCreateCompanionBuilder,
          $$SuggestionFeedbackTableTableUpdateCompanionBuilder,
          (
            SuggestionFeedbackRow,
            BaseReferences<
              _$AppDatabase,
              $SuggestionFeedbackTableTable,
              SuggestionFeedbackRow
            >,
          ),
          SuggestionFeedbackRow,
          PrefetchHooks Function()
        > {
  $$SuggestionFeedbackTableTableTableManager(
    _$AppDatabase db,
    $SuggestionFeedbackTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SuggestionFeedbackTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$SuggestionFeedbackTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SuggestionFeedbackTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int> slotStart = const Value.absent(),
                Value<String?> itemId = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SuggestionFeedbackTableCompanion(
                id: id,
                date: date,
                slotStart: slotStart,
                itemId: itemId,
                action: action,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String date,
                required int slotStart,
                Value<String?> itemId = const Value.absent(),
                required String action,
                Value<int> rowid = const Value.absent(),
              }) => SuggestionFeedbackTableCompanion.insert(
                id: id,
                date: date,
                slotStart: slotStart,
                itemId: itemId,
                action: action,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $SuggestionFeedbackTableTable,
                    SuggestionFeedbackRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SuggestionFeedbackTableTable,
                    SuggestionFeedbackRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SuggestionFeedbackTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SuggestionFeedbackTableTable,
      SuggestionFeedbackRow,
      $$SuggestionFeedbackTableTableFilterComposer,
      $$SuggestionFeedbackTableTableOrderingComposer,
      $$SuggestionFeedbackTableTableAnnotationComposer,
      $$SuggestionFeedbackTableTableCreateCompanionBuilder,
      $$SuggestionFeedbackTableTableUpdateCompanionBuilder,
      (
        SuggestionFeedbackRow,
        BaseReferences<
          _$AppDatabase,
          $SuggestionFeedbackTableTable,
          SuggestionFeedbackRow
        >,
      ),
      SuggestionFeedbackRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db, _db.items);
  $$ExpensesTableTableManager get expenses =>
      $$ExpensesTableTableManager(_db, _db.expenses);
  $$SemestersTableTableManager get semesters =>
      $$SemestersTableTableManager(_db, _db.semesters);
  $$CoursesTableTableManager get courses =>
      $$CoursesTableTableManager(_db, _db.courses);
  $$ClassSessionsTableTableManager get classSessions =>
      $$ClassSessionsTableTableManager(_db, _db.classSessions);
  $$ClassExceptionsTableTableManager get classExceptions =>
      $$ClassExceptionsTableTableManager(_db, _db.classExceptions);
  $$RulesDocTableTableTableManager get rulesDocTable =>
      $$RulesDocTableTableTableManager(_db, _db.rulesDocTable);
  $$SettingsTableTableTableManager get settingsTable =>
      $$SettingsTableTableTableManager(_db, _db.settingsTable);
  $$SuggestionFeedbackTableTableTableManager get suggestionFeedbackTable =>
      $$SuggestionFeedbackTableTableTableManager(
        _db,
        _db.suggestionFeedbackTable,
      );
}
