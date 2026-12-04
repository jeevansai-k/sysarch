// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class SearchIndex extends Table
    with
        TableInfo<SearchIndex, SearchIndexData>,
        VirtualTableInfo<SearchIndex, SearchIndexData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SearchIndex(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _contentTypeMeta = const VerificationMeta(
    'contentType',
  );
  late final GeneratedColumn<String> contentType = GeneratedColumn<String>(
    'content_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _refIdMeta = const VerificationMeta('refId');
  late final GeneratedColumn<String> refId = GeneratedColumn<String>(
    'ref_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    title,
    body,
    contentType,
    refId,
    topicId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'search_index';
  @override
  VerificationContext validateIntegrity(
    Insertable<SearchIndexData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('content_type')) {
      context.handle(
        _contentTypeMeta,
        contentType.isAcceptableOrUnknown(
          data['content_type']!,
          _contentTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentTypeMeta);
    }
    if (data.containsKey('ref_id')) {
      context.handle(
        _refIdMeta,
        refId.isAcceptableOrUnknown(data['ref_id']!, _refIdMeta),
      );
    } else if (isInserting) {
      context.missing(_refIdMeta);
    }
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_topicIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  SearchIndexData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SearchIndexData(
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      contentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_type'],
      )!,
      refId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_id'],
      )!,
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      )!,
    );
  }

  @override
  SearchIndex createAlias(String alias) {
    return SearchIndex(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
  @override
  String get moduleAndArgs =>
      'fts5(title, body, content_type UNINDEXED, ref_id UNINDEXED, topic_id UNINDEXED, tokenize = \'porter unicode61 remove_diacritics 2\')';
}

class SearchIndexData extends DataClass implements Insertable<SearchIndexData> {
  final String title;
  final String body;
  final String contentType;
  final String refId;
  final String topicId;
  const SearchIndexData({
    required this.title,
    required this.body,
    required this.contentType,
    required this.refId,
    required this.topicId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['content_type'] = Variable<String>(contentType);
    map['ref_id'] = Variable<String>(refId);
    map['topic_id'] = Variable<String>(topicId);
    return map;
  }

  SearchIndexCompanion toCompanion(bool nullToAbsent) {
    return SearchIndexCompanion(
      title: Value(title),
      body: Value(body),
      contentType: Value(contentType),
      refId: Value(refId),
      topicId: Value(topicId),
    );
  }

  factory SearchIndexData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SearchIndexData(
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      contentType: serializer.fromJson<String>(json['content_type']),
      refId: serializer.fromJson<String>(json['ref_id']),
      topicId: serializer.fromJson<String>(json['topic_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'content_type': serializer.toJson<String>(contentType),
      'ref_id': serializer.toJson<String>(refId),
      'topic_id': serializer.toJson<String>(topicId),
    };
  }

  SearchIndexData copyWith({
    String? title,
    String? body,
    String? contentType,
    String? refId,
    String? topicId,
  }) => SearchIndexData(
    title: title ?? this.title,
    body: body ?? this.body,
    contentType: contentType ?? this.contentType,
    refId: refId ?? this.refId,
    topicId: topicId ?? this.topicId,
  );
  SearchIndexData copyWithCompanion(SearchIndexCompanion data) {
    return SearchIndexData(
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      contentType: data.contentType.present
          ? data.contentType.value
          : this.contentType,
      refId: data.refId.present ? data.refId.value : this.refId,
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SearchIndexData(')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('contentType: $contentType, ')
          ..write('refId: $refId, ')
          ..write('topicId: $topicId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(title, body, contentType, refId, topicId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SearchIndexData &&
          other.title == this.title &&
          other.body == this.body &&
          other.contentType == this.contentType &&
          other.refId == this.refId &&
          other.topicId == this.topicId);
}

class SearchIndexCompanion extends UpdateCompanion<SearchIndexData> {
  final Value<String> title;
  final Value<String> body;
  final Value<String> contentType;
  final Value<String> refId;
  final Value<String> topicId;
  final Value<int> rowid;
  const SearchIndexCompanion({
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.contentType = const Value.absent(),
    this.refId = const Value.absent(),
    this.topicId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SearchIndexCompanion.insert({
    required String title,
    required String body,
    required String contentType,
    required String refId,
    required String topicId,
    this.rowid = const Value.absent(),
  }) : title = Value(title),
       body = Value(body),
       contentType = Value(contentType),
       refId = Value(refId),
       topicId = Value(topicId);
  static Insertable<SearchIndexData> custom({
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? contentType,
    Expression<String>? refId,
    Expression<String>? topicId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (contentType != null) 'content_type': contentType,
      if (refId != null) 'ref_id': refId,
      if (topicId != null) 'topic_id': topicId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SearchIndexCompanion copyWith({
    Value<String>? title,
    Value<String>? body,
    Value<String>? contentType,
    Value<String>? refId,
    Value<String>? topicId,
    Value<int>? rowid,
  }) {
    return SearchIndexCompanion(
      title: title ?? this.title,
      body: body ?? this.body,
      contentType: contentType ?? this.contentType,
      refId: refId ?? this.refId,
      topicId: topicId ?? this.topicId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (contentType.present) {
      map['content_type'] = Variable<String>(contentType.value);
    }
    if (refId.present) {
      map['ref_id'] = Variable<String>(refId.value);
    }
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SearchIndexCompanion(')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('contentType: $contentType, ')
          ..write('refId: $refId, ')
          ..write('topicId: $topicId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotesTable extends Notes with TableInfo<$NotesTable, NoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetTypeMeta = const VerificationMeta(
    'targetType',
  );
  @override
  late final GeneratedColumn<String> targetType = GeneratedColumn<String>(
    'target_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quoteTextMeta = const VerificationMeta(
    'quoteText',
  );
  @override
  late final GeneratedColumn<String> quoteText = GeneratedColumn<String>(
    'quote_text',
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('note'),
  );
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  @override
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  @override
  late final GeneratedColumn<String> sectionId = GeneratedColumn<String>(
    'section_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anchorsMeta = const VerificationMeta(
    'anchors',
  );
  @override
  late final GeneratedColumn<String> anchors = GeneratedColumn<String>(
    'anchors',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageCaptionMeta = const VerificationMeta(
    'imageCaption',
  );
  @override
  late final GeneratedColumn<String> imageCaption = GeneratedColumn<String>(
    'image_caption',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageAspectMeta = const VerificationMeta(
    'imageAspect',
  );
  @override
  late final GeneratedColumn<double> imageAspect = GeneratedColumn<double>(
    'image_aspect',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    targetType,
    targetId,
    quoteText,
    body,
    createdAt,
    updatedAt,
    kind,
    topicId,
    sectionId,
    anchors,
    color,
    imagePath,
    imageCaption,
    imageAspect,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('target_type')) {
      context.handle(
        _targetTypeMeta,
        targetType.isAcceptableOrUnknown(data['target_type']!, _targetTypeMeta),
      );
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    }
    if (data.containsKey('quote_text')) {
      context.handle(
        _quoteTextMeta,
        quoteText.isAcceptableOrUnknown(data['quote_text']!, _quoteTextMeta),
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
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    }
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    }
    if (data.containsKey('anchors')) {
      context.handle(
        _anchorsMeta,
        anchors.isAcceptableOrUnknown(data['anchors']!, _anchorsMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('image_caption')) {
      context.handle(
        _imageCaptionMeta,
        imageCaption.isAcceptableOrUnknown(
          data['image_caption']!,
          _imageCaptionMeta,
        ),
      );
    }
    if (data.containsKey('image_aspect')) {
      context.handle(
        _imageAspectMeta,
        imageAspect.isAcceptableOrUnknown(
          data['image_aspect']!,
          _imageAspectMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      targetType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_type'],
      ),
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      ),
      quoteText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quote_text'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      ),
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_id'],
      ),
      anchors: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anchors'],
      ),
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      imageCaption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_caption'],
      ),
      imageAspect: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}image_aspect'],
      ),
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }
}

class NoteRow extends DataClass implements Insertable<NoteRow> {
  final String id;
  final String? targetType;
  final String? targetId;
  final String? quoteText;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// highlight | note | figure
  final String kind;
  final String? topicId;
  final String? sectionId;

  /// JSON list of text anchors: [{"b": blockId, "s": start, "e": end, "t": text}].
  final String? anchors;

  /// Highlight color name (yellow, green, blue, pink, purple).
  final String? color;

  /// File name of an image copied into the app's note-media folder.
  final String? imagePath;
  final String? imageCaption;
  final double? imageAspect;
  const NoteRow({
    required this.id,
    this.targetType,
    this.targetId,
    this.quoteText,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    required this.kind,
    this.topicId,
    this.sectionId,
    this.anchors,
    this.color,
    this.imagePath,
    this.imageCaption,
    this.imageAspect,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || targetType != null) {
      map['target_type'] = Variable<String>(targetType);
    }
    if (!nullToAbsent || targetId != null) {
      map['target_id'] = Variable<String>(targetId);
    }
    if (!nullToAbsent || quoteText != null) {
      map['quote_text'] = Variable<String>(quoteText);
    }
    map['body'] = Variable<String>(body);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || topicId != null) {
      map['topic_id'] = Variable<String>(topicId);
    }
    if (!nullToAbsent || sectionId != null) {
      map['section_id'] = Variable<String>(sectionId);
    }
    if (!nullToAbsent || anchors != null) {
      map['anchors'] = Variable<String>(anchors);
    }
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    if (!nullToAbsent || imageCaption != null) {
      map['image_caption'] = Variable<String>(imageCaption);
    }
    if (!nullToAbsent || imageAspect != null) {
      map['image_aspect'] = Variable<double>(imageAspect);
    }
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      id: Value(id),
      targetType: targetType == null && nullToAbsent
          ? const Value.absent()
          : Value(targetType),
      targetId: targetId == null && nullToAbsent
          ? const Value.absent()
          : Value(targetId),
      quoteText: quoteText == null && nullToAbsent
          ? const Value.absent()
          : Value(quoteText),
      body: Value(body),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      kind: Value(kind),
      topicId: topicId == null && nullToAbsent
          ? const Value.absent()
          : Value(topicId),
      sectionId: sectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sectionId),
      anchors: anchors == null && nullToAbsent
          ? const Value.absent()
          : Value(anchors),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      imageCaption: imageCaption == null && nullToAbsent
          ? const Value.absent()
          : Value(imageCaption),
      imageAspect: imageAspect == null && nullToAbsent
          ? const Value.absent()
          : Value(imageAspect),
    );
  }

  factory NoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteRow(
      id: serializer.fromJson<String>(json['id']),
      targetType: serializer.fromJson<String?>(json['targetType']),
      targetId: serializer.fromJson<String?>(json['targetId']),
      quoteText: serializer.fromJson<String?>(json['quoteText']),
      body: serializer.fromJson<String>(json['body']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      kind: serializer.fromJson<String>(json['kind']),
      topicId: serializer.fromJson<String?>(json['topicId']),
      sectionId: serializer.fromJson<String?>(json['sectionId']),
      anchors: serializer.fromJson<String?>(json['anchors']),
      color: serializer.fromJson<String?>(json['color']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      imageCaption: serializer.fromJson<String?>(json['imageCaption']),
      imageAspect: serializer.fromJson<double?>(json['imageAspect']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'targetType': serializer.toJson<String?>(targetType),
      'targetId': serializer.toJson<String?>(targetId),
      'quoteText': serializer.toJson<String?>(quoteText),
      'body': serializer.toJson<String>(body),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'kind': serializer.toJson<String>(kind),
      'topicId': serializer.toJson<String?>(topicId),
      'sectionId': serializer.toJson<String?>(sectionId),
      'anchors': serializer.toJson<String?>(anchors),
      'color': serializer.toJson<String?>(color),
      'imagePath': serializer.toJson<String?>(imagePath),
      'imageCaption': serializer.toJson<String?>(imageCaption),
      'imageAspect': serializer.toJson<double?>(imageAspect),
    };
  }

  NoteRow copyWith({
    String? id,
    Value<String?> targetType = const Value.absent(),
    Value<String?> targetId = const Value.absent(),
    Value<String?> quoteText = const Value.absent(),
    String? body,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? kind,
    Value<String?> topicId = const Value.absent(),
    Value<String?> sectionId = const Value.absent(),
    Value<String?> anchors = const Value.absent(),
    Value<String?> color = const Value.absent(),
    Value<String?> imagePath = const Value.absent(),
    Value<String?> imageCaption = const Value.absent(),
    Value<double?> imageAspect = const Value.absent(),
  }) => NoteRow(
    id: id ?? this.id,
    targetType: targetType.present ? targetType.value : this.targetType,
    targetId: targetId.present ? targetId.value : this.targetId,
    quoteText: quoteText.present ? quoteText.value : this.quoteText,
    body: body ?? this.body,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    kind: kind ?? this.kind,
    topicId: topicId.present ? topicId.value : this.topicId,
    sectionId: sectionId.present ? sectionId.value : this.sectionId,
    anchors: anchors.present ? anchors.value : this.anchors,
    color: color.present ? color.value : this.color,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    imageCaption: imageCaption.present ? imageCaption.value : this.imageCaption,
    imageAspect: imageAspect.present ? imageAspect.value : this.imageAspect,
  );
  NoteRow copyWithCompanion(NotesCompanion data) {
    return NoteRow(
      id: data.id.present ? data.id.value : this.id,
      targetType: data.targetType.present
          ? data.targetType.value
          : this.targetType,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      quoteText: data.quoteText.present ? data.quoteText.value : this.quoteText,
      body: data.body.present ? data.body.value : this.body,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      kind: data.kind.present ? data.kind.value : this.kind,
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
      anchors: data.anchors.present ? data.anchors.value : this.anchors,
      color: data.color.present ? data.color.value : this.color,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      imageCaption: data.imageCaption.present
          ? data.imageCaption.value
          : this.imageCaption,
      imageAspect: data.imageAspect.present
          ? data.imageAspect.value
          : this.imageAspect,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteRow(')
          ..write('id: $id, ')
          ..write('targetType: $targetType, ')
          ..write('targetId: $targetId, ')
          ..write('quoteText: $quoteText, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('kind: $kind, ')
          ..write('topicId: $topicId, ')
          ..write('sectionId: $sectionId, ')
          ..write('anchors: $anchors, ')
          ..write('color: $color, ')
          ..write('imagePath: $imagePath, ')
          ..write('imageCaption: $imageCaption, ')
          ..write('imageAspect: $imageAspect')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    targetType,
    targetId,
    quoteText,
    body,
    createdAt,
    updatedAt,
    kind,
    topicId,
    sectionId,
    anchors,
    color,
    imagePath,
    imageCaption,
    imageAspect,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteRow &&
          other.id == this.id &&
          other.targetType == this.targetType &&
          other.targetId == this.targetId &&
          other.quoteText == this.quoteText &&
          other.body == this.body &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.kind == this.kind &&
          other.topicId == this.topicId &&
          other.sectionId == this.sectionId &&
          other.anchors == this.anchors &&
          other.color == this.color &&
          other.imagePath == this.imagePath &&
          other.imageCaption == this.imageCaption &&
          other.imageAspect == this.imageAspect);
}

class NotesCompanion extends UpdateCompanion<NoteRow> {
  final Value<String> id;
  final Value<String?> targetType;
  final Value<String?> targetId;
  final Value<String?> quoteText;
  final Value<String> body;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> kind;
  final Value<String?> topicId;
  final Value<String?> sectionId;
  final Value<String?> anchors;
  final Value<String?> color;
  final Value<String?> imagePath;
  final Value<String?> imageCaption;
  final Value<double?> imageAspect;
  final Value<int> rowid;
  const NotesCompanion({
    this.id = const Value.absent(),
    this.targetType = const Value.absent(),
    this.targetId = const Value.absent(),
    this.quoteText = const Value.absent(),
    this.body = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.kind = const Value.absent(),
    this.topicId = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.anchors = const Value.absent(),
    this.color = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.imageCaption = const Value.absent(),
    this.imageAspect = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotesCompanion.insert({
    required String id,
    this.targetType = const Value.absent(),
    this.targetId = const Value.absent(),
    this.quoteText = const Value.absent(),
    required String body,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.kind = const Value.absent(),
    this.topicId = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.anchors = const Value.absent(),
    this.color = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.imageCaption = const Value.absent(),
    this.imageAspect = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       body = Value(body),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<NoteRow> custom({
    Expression<String>? id,
    Expression<String>? targetType,
    Expression<String>? targetId,
    Expression<String>? quoteText,
    Expression<String>? body,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? kind,
    Expression<String>? topicId,
    Expression<String>? sectionId,
    Expression<String>? anchors,
    Expression<String>? color,
    Expression<String>? imagePath,
    Expression<String>? imageCaption,
    Expression<double>? imageAspect,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (targetType != null) 'target_type': targetType,
      if (targetId != null) 'target_id': targetId,
      if (quoteText != null) 'quote_text': quoteText,
      if (body != null) 'body': body,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (kind != null) 'kind': kind,
      if (topicId != null) 'topic_id': topicId,
      if (sectionId != null) 'section_id': sectionId,
      if (anchors != null) 'anchors': anchors,
      if (color != null) 'color': color,
      if (imagePath != null) 'image_path': imagePath,
      if (imageCaption != null) 'image_caption': imageCaption,
      if (imageAspect != null) 'image_aspect': imageAspect,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotesCompanion copyWith({
    Value<String>? id,
    Value<String?>? targetType,
    Value<String?>? targetId,
    Value<String?>? quoteText,
    Value<String>? body,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? kind,
    Value<String?>? topicId,
    Value<String?>? sectionId,
    Value<String?>? anchors,
    Value<String?>? color,
    Value<String?>? imagePath,
    Value<String?>? imageCaption,
    Value<double?>? imageAspect,
    Value<int>? rowid,
  }) {
    return NotesCompanion(
      id: id ?? this.id,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      quoteText: quoteText ?? this.quoteText,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      kind: kind ?? this.kind,
      topicId: topicId ?? this.topicId,
      sectionId: sectionId ?? this.sectionId,
      anchors: anchors ?? this.anchors,
      color: color ?? this.color,
      imagePath: imagePath ?? this.imagePath,
      imageCaption: imageCaption ?? this.imageCaption,
      imageAspect: imageAspect ?? this.imageAspect,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (targetType.present) {
      map['target_type'] = Variable<String>(targetType.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (quoteText.present) {
      map['quote_text'] = Variable<String>(quoteText.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (sectionId.present) {
      map['section_id'] = Variable<String>(sectionId.value);
    }
    if (anchors.present) {
      map['anchors'] = Variable<String>(anchors.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (imageCaption.present) {
      map['image_caption'] = Variable<String>(imageCaption.value);
    }
    if (imageAspect.present) {
      map['image_aspect'] = Variable<double>(imageAspect.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('id: $id, ')
          ..write('targetType: $targetType, ')
          ..write('targetId: $targetId, ')
          ..write('quoteText: $quoteText, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('kind: $kind, ')
          ..write('topicId: $topicId, ')
          ..write('sectionId: $sectionId, ')
          ..write('anchors: $anchors, ')
          ..write('color: $color, ')
          ..write('imagePath: $imagePath, ')
          ..write('imageCaption: $imageCaption, ')
          ..write('imageAspect: $imageAspect, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContentMetaTable extends ContentMeta
    with TableInfo<$ContentMetaTable, ContentMetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContentMetaTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'content_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContentMetaRow> instance, {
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
  ContentMetaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContentMetaRow(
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
  $ContentMetaTable createAlias(String alias) {
    return $ContentMetaTable(attachedDatabase, alias);
  }
}

class ContentMetaRow extends DataClass implements Insertable<ContentMetaRow> {
  final String key;
  final String value;
  const ContentMetaRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  ContentMetaCompanion toCompanion(bool nullToAbsent) {
    return ContentMetaCompanion(key: Value(key), value: Value(value));
  }

  factory ContentMetaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContentMetaRow(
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

  ContentMetaRow copyWith({String? key, String? value}) =>
      ContentMetaRow(key: key ?? this.key, value: value ?? this.value);
  ContentMetaRow copyWithCompanion(ContentMetaCompanion data) {
    return ContentMetaRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContentMetaRow(')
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
      (other is ContentMetaRow &&
          other.key == this.key &&
          other.value == this.value);
}

class ContentMetaCompanion extends UpdateCompanion<ContentMetaRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const ContentMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContentMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<ContentMetaRow> custom({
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

  ContentMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return ContentMetaCompanion(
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
    return (StringBuffer('ContentMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TracksTable extends Tracks with TableInfo<$TracksTable, TrackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TracksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tintMeta = const VerificationMeta('tint');
  @override
  late final GeneratedColumn<String> tint = GeneratedColumn<String>(
    'tint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCoreMeta = const VerificationMeta('isCore');
  @override
  late final GeneratedColumn<bool> isCore = GeneratedColumn<bool>(
    'is_core',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_core" IN (0, 1))',
    ),
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    icon,
    tint,
    isCore,
    orderIndex,
    code,
    summary,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackRow> instance, {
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
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('tint')) {
      context.handle(
        _tintMeta,
        tint.isAcceptableOrUnknown(data['tint']!, _tintMeta),
      );
    } else if (isInserting) {
      context.missing(_tintMeta);
    }
    if (data.containsKey('is_core')) {
      context.handle(
        _isCoreMeta,
        isCore.isAcceptableOrUnknown(data['is_core']!, _isCoreMeta),
      );
    } else if (isInserting) {
      context.missing(_isCoreMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      tint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tint'],
      )!,
      isCore: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_core'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
    );
  }

  @override
  $TracksTable createAlias(String alias) {
    return $TracksTable(attachedDatabase, alias);
  }
}

class TrackRow extends DataClass implements Insertable<TrackRow> {
  final String id;
  final String title;
  final String icon;
  final String tint;
  final bool isCore;
  final int orderIndex;
  final String code;
  final String summary;
  const TrackRow({
    required this.id,
    required this.title,
    required this.icon,
    required this.tint,
    required this.isCore,
    required this.orderIndex,
    required this.code,
    required this.summary,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['icon'] = Variable<String>(icon);
    map['tint'] = Variable<String>(tint);
    map['is_core'] = Variable<bool>(isCore);
    map['order_index'] = Variable<int>(orderIndex);
    map['code'] = Variable<String>(code);
    map['summary'] = Variable<String>(summary);
    return map;
  }

  TracksCompanion toCompanion(bool nullToAbsent) {
    return TracksCompanion(
      id: Value(id),
      title: Value(title),
      icon: Value(icon),
      tint: Value(tint),
      isCore: Value(isCore),
      orderIndex: Value(orderIndex),
      code: Value(code),
      summary: Value(summary),
    );
  }

  factory TrackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      icon: serializer.fromJson<String>(json['icon']),
      tint: serializer.fromJson<String>(json['tint']),
      isCore: serializer.fromJson<bool>(json['isCore']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      code: serializer.fromJson<String>(json['code']),
      summary: serializer.fromJson<String>(json['summary']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'icon': serializer.toJson<String>(icon),
      'tint': serializer.toJson<String>(tint),
      'isCore': serializer.toJson<bool>(isCore),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'code': serializer.toJson<String>(code),
      'summary': serializer.toJson<String>(summary),
    };
  }

  TrackRow copyWith({
    String? id,
    String? title,
    String? icon,
    String? tint,
    bool? isCore,
    int? orderIndex,
    String? code,
    String? summary,
  }) => TrackRow(
    id: id ?? this.id,
    title: title ?? this.title,
    icon: icon ?? this.icon,
    tint: tint ?? this.tint,
    isCore: isCore ?? this.isCore,
    orderIndex: orderIndex ?? this.orderIndex,
    code: code ?? this.code,
    summary: summary ?? this.summary,
  );
  TrackRow copyWithCompanion(TracksCompanion data) {
    return TrackRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      icon: data.icon.present ? data.icon.value : this.icon,
      tint: data.tint.present ? data.tint.value : this.tint,
      isCore: data.isCore.present ? data.isCore.value : this.isCore,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      code: data.code.present ? data.code.value : this.code,
      summary: data.summary.present ? data.summary.value : this.summary,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('icon: $icon, ')
          ..write('tint: $tint, ')
          ..write('isCore: $isCore, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('code: $code, ')
          ..write('summary: $summary')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, icon, tint, isCore, orderIndex, code, summary);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.icon == this.icon &&
          other.tint == this.tint &&
          other.isCore == this.isCore &&
          other.orderIndex == this.orderIndex &&
          other.code == this.code &&
          other.summary == this.summary);
}

class TracksCompanion extends UpdateCompanion<TrackRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> icon;
  final Value<String> tint;
  final Value<bool> isCore;
  final Value<int> orderIndex;
  final Value<String> code;
  final Value<String> summary;
  final Value<int> rowid;
  const TracksCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.icon = const Value.absent(),
    this.tint = const Value.absent(),
    this.isCore = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.code = const Value.absent(),
    this.summary = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TracksCompanion.insert({
    required String id,
    required String title,
    required String icon,
    required String tint,
    required bool isCore,
    required int orderIndex,
    this.code = const Value.absent(),
    this.summary = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       icon = Value(icon),
       tint = Value(tint),
       isCore = Value(isCore),
       orderIndex = Value(orderIndex);
  static Insertable<TrackRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? icon,
    Expression<String>? tint,
    Expression<bool>? isCore,
    Expression<int>? orderIndex,
    Expression<String>? code,
    Expression<String>? summary,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (icon != null) 'icon': icon,
      if (tint != null) 'tint': tint,
      if (isCore != null) 'is_core': isCore,
      if (orderIndex != null) 'order_index': orderIndex,
      if (code != null) 'code': code,
      if (summary != null) 'summary': summary,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TracksCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? icon,
    Value<String>? tint,
    Value<bool>? isCore,
    Value<int>? orderIndex,
    Value<String>? code,
    Value<String>? summary,
    Value<int>? rowid,
  }) {
    return TracksCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      tint: tint ?? this.tint,
      isCore: isCore ?? this.isCore,
      orderIndex: orderIndex ?? this.orderIndex,
      code: code ?? this.code,
      summary: summary ?? this.summary,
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
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (tint.present) {
      map['tint'] = Variable<String>(tint.value);
    }
    if (isCore.present) {
      map['is_core'] = Variable<bool>(isCore.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TracksCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('icon: $icon, ')
          ..write('tint: $tint, ')
          ..write('isCore: $isCore, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('code: $code, ')
          ..write('summary: $summary, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ModulesTable extends Modules with TableInfo<$ModulesTable, ModuleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ModulesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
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
  static const VerificationMeta _refsMeta = const VerificationMeta('refs');
  @override
  late final GeneratedColumn<String> refs = GeneratedColumn<String>(
    'refs',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hasExerciseMeta = const VerificationMeta(
    'hasExercise',
  );
  @override
  late final GeneratedColumn<bool> hasExercise = GeneratedColumn<bool>(
    'has_exercise',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_exercise" IN (0, 1))',
    ),
  );
  static const VerificationMeta _quizSizeMeta = const VerificationMeta(
    'quizSize',
  );
  @override
  late final GeneratedColumn<int> quizSize = GeneratedColumn<int>(
    'quiz_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryJsonMeta = const VerificationMeta(
    'summaryJson',
  );
  @override
  late final GeneratedColumn<String> summaryJson = GeneratedColumn<String>(
    'summary_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdsJsonMeta = const VerificationMeta(
    'lessonIdsJson',
  );
  @override
  late final GeneratedColumn<String> lessonIdsJson = GeneratedColumn<String>(
    'lesson_ids_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    trackId,
    title,
    refs,
    orderIndex,
    hasExercise,
    quizSize,
    summaryJson,
    lessonIdsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'modules';
  @override
  VerificationContext validateIntegrity(
    Insertable<ModuleRow> instance, {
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
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('refs')) {
      context.handle(
        _refsMeta,
        refs.isAcceptableOrUnknown(data['refs']!, _refsMeta),
      );
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('has_exercise')) {
      context.handle(
        _hasExerciseMeta,
        hasExercise.isAcceptableOrUnknown(
          data['has_exercise']!,
          _hasExerciseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_hasExerciseMeta);
    }
    if (data.containsKey('quiz_size')) {
      context.handle(
        _quizSizeMeta,
        quizSize.isAcceptableOrUnknown(data['quiz_size']!, _quizSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_quizSizeMeta);
    }
    if (data.containsKey('summary_json')) {
      context.handle(
        _summaryJsonMeta,
        summaryJson.isAcceptableOrUnknown(
          data['summary_json']!,
          _summaryJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_summaryJsonMeta);
    }
    if (data.containsKey('lesson_ids_json')) {
      context.handle(
        _lessonIdsJsonMeta,
        lessonIdsJson.isAcceptableOrUnknown(
          data['lesson_ids_json']!,
          _lessonIdsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lessonIdsJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ModuleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ModuleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      refs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}refs'],
      ),
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      hasExercise: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_exercise'],
      )!,
      quizSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quiz_size'],
      )!,
      summaryJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary_json'],
      )!,
      lessonIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_ids_json'],
      )!,
    );
  }

  @override
  $ModulesTable createAlias(String alias) {
    return $ModulesTable(attachedDatabase, alias);
  }
}

class ModuleRow extends DataClass implements Insertable<ModuleRow> {
  final String id;
  final String code;
  final String trackId;
  final String title;
  final String? refs;
  final int orderIndex;
  final bool hasExercise;
  final int quizSize;
  final String summaryJson;
  final String lessonIdsJson;
  const ModuleRow({
    required this.id,
    required this.code,
    required this.trackId,
    required this.title,
    this.refs,
    required this.orderIndex,
    required this.hasExercise,
    required this.quizSize,
    required this.summaryJson,
    required this.lessonIdsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['track_id'] = Variable<String>(trackId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || refs != null) {
      map['refs'] = Variable<String>(refs);
    }
    map['order_index'] = Variable<int>(orderIndex);
    map['has_exercise'] = Variable<bool>(hasExercise);
    map['quiz_size'] = Variable<int>(quizSize);
    map['summary_json'] = Variable<String>(summaryJson);
    map['lesson_ids_json'] = Variable<String>(lessonIdsJson);
    return map;
  }

  ModulesCompanion toCompanion(bool nullToAbsent) {
    return ModulesCompanion(
      id: Value(id),
      code: Value(code),
      trackId: Value(trackId),
      title: Value(title),
      refs: refs == null && nullToAbsent ? const Value.absent() : Value(refs),
      orderIndex: Value(orderIndex),
      hasExercise: Value(hasExercise),
      quizSize: Value(quizSize),
      summaryJson: Value(summaryJson),
      lessonIdsJson: Value(lessonIdsJson),
    );
  }

  factory ModuleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ModuleRow(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      trackId: serializer.fromJson<String>(json['trackId']),
      title: serializer.fromJson<String>(json['title']),
      refs: serializer.fromJson<String?>(json['refs']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      hasExercise: serializer.fromJson<bool>(json['hasExercise']),
      quizSize: serializer.fromJson<int>(json['quizSize']),
      summaryJson: serializer.fromJson<String>(json['summaryJson']),
      lessonIdsJson: serializer.fromJson<String>(json['lessonIdsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'trackId': serializer.toJson<String>(trackId),
      'title': serializer.toJson<String>(title),
      'refs': serializer.toJson<String?>(refs),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'hasExercise': serializer.toJson<bool>(hasExercise),
      'quizSize': serializer.toJson<int>(quizSize),
      'summaryJson': serializer.toJson<String>(summaryJson),
      'lessonIdsJson': serializer.toJson<String>(lessonIdsJson),
    };
  }

  ModuleRow copyWith({
    String? id,
    String? code,
    String? trackId,
    String? title,
    Value<String?> refs = const Value.absent(),
    int? orderIndex,
    bool? hasExercise,
    int? quizSize,
    String? summaryJson,
    String? lessonIdsJson,
  }) => ModuleRow(
    id: id ?? this.id,
    code: code ?? this.code,
    trackId: trackId ?? this.trackId,
    title: title ?? this.title,
    refs: refs.present ? refs.value : this.refs,
    orderIndex: orderIndex ?? this.orderIndex,
    hasExercise: hasExercise ?? this.hasExercise,
    quizSize: quizSize ?? this.quizSize,
    summaryJson: summaryJson ?? this.summaryJson,
    lessonIdsJson: lessonIdsJson ?? this.lessonIdsJson,
  );
  ModuleRow copyWithCompanion(ModulesCompanion data) {
    return ModuleRow(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      title: data.title.present ? data.title.value : this.title,
      refs: data.refs.present ? data.refs.value : this.refs,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      hasExercise: data.hasExercise.present
          ? data.hasExercise.value
          : this.hasExercise,
      quizSize: data.quizSize.present ? data.quizSize.value : this.quizSize,
      summaryJson: data.summaryJson.present
          ? data.summaryJson.value
          : this.summaryJson,
      lessonIdsJson: data.lessonIdsJson.present
          ? data.lessonIdsJson.value
          : this.lessonIdsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ModuleRow(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('trackId: $trackId, ')
          ..write('title: $title, ')
          ..write('refs: $refs, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('hasExercise: $hasExercise, ')
          ..write('quizSize: $quizSize, ')
          ..write('summaryJson: $summaryJson, ')
          ..write('lessonIdsJson: $lessonIdsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    trackId,
    title,
    refs,
    orderIndex,
    hasExercise,
    quizSize,
    summaryJson,
    lessonIdsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ModuleRow &&
          other.id == this.id &&
          other.code == this.code &&
          other.trackId == this.trackId &&
          other.title == this.title &&
          other.refs == this.refs &&
          other.orderIndex == this.orderIndex &&
          other.hasExercise == this.hasExercise &&
          other.quizSize == this.quizSize &&
          other.summaryJson == this.summaryJson &&
          other.lessonIdsJson == this.lessonIdsJson);
}

class ModulesCompanion extends UpdateCompanion<ModuleRow> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> trackId;
  final Value<String> title;
  final Value<String?> refs;
  final Value<int> orderIndex;
  final Value<bool> hasExercise;
  final Value<int> quizSize;
  final Value<String> summaryJson;
  final Value<String> lessonIdsJson;
  final Value<int> rowid;
  const ModulesCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.trackId = const Value.absent(),
    this.title = const Value.absent(),
    this.refs = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.hasExercise = const Value.absent(),
    this.quizSize = const Value.absent(),
    this.summaryJson = const Value.absent(),
    this.lessonIdsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ModulesCompanion.insert({
    required String id,
    required String code,
    required String trackId,
    required String title,
    this.refs = const Value.absent(),
    required int orderIndex,
    required bool hasExercise,
    required int quizSize,
    required String summaryJson,
    required String lessonIdsJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       code = Value(code),
       trackId = Value(trackId),
       title = Value(title),
       orderIndex = Value(orderIndex),
       hasExercise = Value(hasExercise),
       quizSize = Value(quizSize),
       summaryJson = Value(summaryJson),
       lessonIdsJson = Value(lessonIdsJson);
  static Insertable<ModuleRow> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? trackId,
    Expression<String>? title,
    Expression<String>? refs,
    Expression<int>? orderIndex,
    Expression<bool>? hasExercise,
    Expression<int>? quizSize,
    Expression<String>? summaryJson,
    Expression<String>? lessonIdsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (trackId != null) 'track_id': trackId,
      if (title != null) 'title': title,
      if (refs != null) 'refs': refs,
      if (orderIndex != null) 'order_index': orderIndex,
      if (hasExercise != null) 'has_exercise': hasExercise,
      if (quizSize != null) 'quiz_size': quizSize,
      if (summaryJson != null) 'summary_json': summaryJson,
      if (lessonIdsJson != null) 'lesson_ids_json': lessonIdsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ModulesCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? trackId,
    Value<String>? title,
    Value<String?>? refs,
    Value<int>? orderIndex,
    Value<bool>? hasExercise,
    Value<int>? quizSize,
    Value<String>? summaryJson,
    Value<String>? lessonIdsJson,
    Value<int>? rowid,
  }) {
    return ModulesCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      trackId: trackId ?? this.trackId,
      title: title ?? this.title,
      refs: refs ?? this.refs,
      orderIndex: orderIndex ?? this.orderIndex,
      hasExercise: hasExercise ?? this.hasExercise,
      quizSize: quizSize ?? this.quizSize,
      summaryJson: summaryJson ?? this.summaryJson,
      lessonIdsJson: lessonIdsJson ?? this.lessonIdsJson,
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
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (refs.present) {
      map['refs'] = Variable<String>(refs.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (hasExercise.present) {
      map['has_exercise'] = Variable<bool>(hasExercise.value);
    }
    if (quizSize.present) {
      map['quiz_size'] = Variable<int>(quizSize.value);
    }
    if (summaryJson.present) {
      map['summary_json'] = Variable<String>(summaryJson.value);
    }
    if (lessonIdsJson.present) {
      map['lesson_ids_json'] = Variable<String>(lessonIdsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ModulesCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('trackId: $trackId, ')
          ..write('title: $title, ')
          ..write('refs: $refs, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('hasExercise: $hasExercise, ')
          ..write('quizSize: $quizSize, ')
          ..write('summaryJson: $summaryJson, ')
          ..write('lessonIdsJson: $lessonIdsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TopicsTable extends Topics with TableInfo<$TopicsTable, TopicRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TopicsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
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
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCoreMeta = const VerificationMeta('isCore');
  @override
  late final GeneratedColumn<bool> isCore = GeneratedColumn<bool>(
    'is_core',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_core" IN (0, 1))',
    ),
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordsMeta = const VerificationMeta('words');
  @override
  late final GeneratedColumn<int> words = GeneratedColumn<int>(
    'words',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estMinutesMeta = const VerificationMeta(
    'estMinutes',
  );
  @override
  late final GeneratedColumn<int> estMinutes = GeneratedColumn<int>(
    'est_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moduleIdMeta = const VerificationMeta(
    'moduleId',
  );
  @override
  late final GeneratedColumn<String> moduleId = GeneratedColumn<String>(
    'module_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _availableMeta = const VerificationMeta(
    'available',
  );
  @override
  late final GeneratedColumn<bool> available = GeneratedColumn<bool>(
    'available',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("available" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _prereqJsonMeta = const VerificationMeta(
    'prereqJson',
  );
  @override
  late final GeneratedColumn<String> prereqJson = GeneratedColumn<String>(
    'prereq_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    trackId,
    title,
    summary,
    isCore,
    orderIndex,
    words,
    estMinutes,
    sourceUrl,
    moduleId,
    code,
    available,
    prereqJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'topics';
  @override
  VerificationContext validateIntegrity(
    Insertable<TopicRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('is_core')) {
      context.handle(
        _isCoreMeta,
        isCore.isAcceptableOrUnknown(data['is_core']!, _isCoreMeta),
      );
    } else if (isInserting) {
      context.missing(_isCoreMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('words')) {
      context.handle(
        _wordsMeta,
        words.isAcceptableOrUnknown(data['words']!, _wordsMeta),
      );
    } else if (isInserting) {
      context.missing(_wordsMeta);
    }
    if (data.containsKey('est_minutes')) {
      context.handle(
        _estMinutesMeta,
        estMinutes.isAcceptableOrUnknown(data['est_minutes']!, _estMinutesMeta),
      );
    } else if (isInserting) {
      context.missing(_estMinutesMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceUrlMeta);
    }
    if (data.containsKey('module_id')) {
      context.handle(
        _moduleIdMeta,
        moduleId.isAcceptableOrUnknown(data['module_id']!, _moduleIdMeta),
      );
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('available')) {
      context.handle(
        _availableMeta,
        available.isAcceptableOrUnknown(data['available']!, _availableMeta),
      );
    }
    if (data.containsKey('prereq_json')) {
      context.handle(
        _prereqJsonMeta,
        prereqJson.isAcceptableOrUnknown(data['prereq_json']!, _prereqJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TopicRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TopicRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      isCore: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_core'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      words: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}words'],
      )!,
      estMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}est_minutes'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      )!,
      moduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      available: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}available'],
      )!,
      prereqJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prereq_json'],
      )!,
    );
  }

  @override
  $TopicsTable createAlias(String alias) {
    return $TopicsTable(attachedDatabase, alias);
  }
}

class TopicRow extends DataClass implements Insertable<TopicRow> {
  final String id;
  final String trackId;
  final String title;
  final String summary;
  final bool isCore;
  final int orderIndex;
  final int words;
  final int estMinutes;
  final String sourceUrl;
  final String moduleId;
  final String code;
  final bool available;
  final String prereqJson;
  const TopicRow({
    required this.id,
    required this.trackId,
    required this.title,
    required this.summary,
    required this.isCore,
    required this.orderIndex,
    required this.words,
    required this.estMinutes,
    required this.sourceUrl,
    required this.moduleId,
    required this.code,
    required this.available,
    required this.prereqJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['track_id'] = Variable<String>(trackId);
    map['title'] = Variable<String>(title);
    map['summary'] = Variable<String>(summary);
    map['is_core'] = Variable<bool>(isCore);
    map['order_index'] = Variable<int>(orderIndex);
    map['words'] = Variable<int>(words);
    map['est_minutes'] = Variable<int>(estMinutes);
    map['source_url'] = Variable<String>(sourceUrl);
    map['module_id'] = Variable<String>(moduleId);
    map['code'] = Variable<String>(code);
    map['available'] = Variable<bool>(available);
    map['prereq_json'] = Variable<String>(prereqJson);
    return map;
  }

  TopicsCompanion toCompanion(bool nullToAbsent) {
    return TopicsCompanion(
      id: Value(id),
      trackId: Value(trackId),
      title: Value(title),
      summary: Value(summary),
      isCore: Value(isCore),
      orderIndex: Value(orderIndex),
      words: Value(words),
      estMinutes: Value(estMinutes),
      sourceUrl: Value(sourceUrl),
      moduleId: Value(moduleId),
      code: Value(code),
      available: Value(available),
      prereqJson: Value(prereqJson),
    );
  }

  factory TopicRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TopicRow(
      id: serializer.fromJson<String>(json['id']),
      trackId: serializer.fromJson<String>(json['trackId']),
      title: serializer.fromJson<String>(json['title']),
      summary: serializer.fromJson<String>(json['summary']),
      isCore: serializer.fromJson<bool>(json['isCore']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      words: serializer.fromJson<int>(json['words']),
      estMinutes: serializer.fromJson<int>(json['estMinutes']),
      sourceUrl: serializer.fromJson<String>(json['sourceUrl']),
      moduleId: serializer.fromJson<String>(json['moduleId']),
      code: serializer.fromJson<String>(json['code']),
      available: serializer.fromJson<bool>(json['available']),
      prereqJson: serializer.fromJson<String>(json['prereqJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'trackId': serializer.toJson<String>(trackId),
      'title': serializer.toJson<String>(title),
      'summary': serializer.toJson<String>(summary),
      'isCore': serializer.toJson<bool>(isCore),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'words': serializer.toJson<int>(words),
      'estMinutes': serializer.toJson<int>(estMinutes),
      'sourceUrl': serializer.toJson<String>(sourceUrl),
      'moduleId': serializer.toJson<String>(moduleId),
      'code': serializer.toJson<String>(code),
      'available': serializer.toJson<bool>(available),
      'prereqJson': serializer.toJson<String>(prereqJson),
    };
  }

  TopicRow copyWith({
    String? id,
    String? trackId,
    String? title,
    String? summary,
    bool? isCore,
    int? orderIndex,
    int? words,
    int? estMinutes,
    String? sourceUrl,
    String? moduleId,
    String? code,
    bool? available,
    String? prereqJson,
  }) => TopicRow(
    id: id ?? this.id,
    trackId: trackId ?? this.trackId,
    title: title ?? this.title,
    summary: summary ?? this.summary,
    isCore: isCore ?? this.isCore,
    orderIndex: orderIndex ?? this.orderIndex,
    words: words ?? this.words,
    estMinutes: estMinutes ?? this.estMinutes,
    sourceUrl: sourceUrl ?? this.sourceUrl,
    moduleId: moduleId ?? this.moduleId,
    code: code ?? this.code,
    available: available ?? this.available,
    prereqJson: prereqJson ?? this.prereqJson,
  );
  TopicRow copyWithCompanion(TopicsCompanion data) {
    return TopicRow(
      id: data.id.present ? data.id.value : this.id,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      title: data.title.present ? data.title.value : this.title,
      summary: data.summary.present ? data.summary.value : this.summary,
      isCore: data.isCore.present ? data.isCore.value : this.isCore,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      words: data.words.present ? data.words.value : this.words,
      estMinutes: data.estMinutes.present
          ? data.estMinutes.value
          : this.estMinutes,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      moduleId: data.moduleId.present ? data.moduleId.value : this.moduleId,
      code: data.code.present ? data.code.value : this.code,
      available: data.available.present ? data.available.value : this.available,
      prereqJson: data.prereqJson.present
          ? data.prereqJson.value
          : this.prereqJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TopicRow(')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('isCore: $isCore, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('words: $words, ')
          ..write('estMinutes: $estMinutes, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('moduleId: $moduleId, ')
          ..write('code: $code, ')
          ..write('available: $available, ')
          ..write('prereqJson: $prereqJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    trackId,
    title,
    summary,
    isCore,
    orderIndex,
    words,
    estMinutes,
    sourceUrl,
    moduleId,
    code,
    available,
    prereqJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TopicRow &&
          other.id == this.id &&
          other.trackId == this.trackId &&
          other.title == this.title &&
          other.summary == this.summary &&
          other.isCore == this.isCore &&
          other.orderIndex == this.orderIndex &&
          other.words == this.words &&
          other.estMinutes == this.estMinutes &&
          other.sourceUrl == this.sourceUrl &&
          other.moduleId == this.moduleId &&
          other.code == this.code &&
          other.available == this.available &&
          other.prereqJson == this.prereqJson);
}

class TopicsCompanion extends UpdateCompanion<TopicRow> {
  final Value<String> id;
  final Value<String> trackId;
  final Value<String> title;
  final Value<String> summary;
  final Value<bool> isCore;
  final Value<int> orderIndex;
  final Value<int> words;
  final Value<int> estMinutes;
  final Value<String> sourceUrl;
  final Value<String> moduleId;
  final Value<String> code;
  final Value<bool> available;
  final Value<String> prereqJson;
  final Value<int> rowid;
  const TopicsCompanion({
    this.id = const Value.absent(),
    this.trackId = const Value.absent(),
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.isCore = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.words = const Value.absent(),
    this.estMinutes = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.moduleId = const Value.absent(),
    this.code = const Value.absent(),
    this.available = const Value.absent(),
    this.prereqJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TopicsCompanion.insert({
    required String id,
    required String trackId,
    required String title,
    required String summary,
    required bool isCore,
    required int orderIndex,
    required int words,
    required int estMinutes,
    required String sourceUrl,
    this.moduleId = const Value.absent(),
    this.code = const Value.absent(),
    this.available = const Value.absent(),
    this.prereqJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       trackId = Value(trackId),
       title = Value(title),
       summary = Value(summary),
       isCore = Value(isCore),
       orderIndex = Value(orderIndex),
       words = Value(words),
       estMinutes = Value(estMinutes),
       sourceUrl = Value(sourceUrl);
  static Insertable<TopicRow> custom({
    Expression<String>? id,
    Expression<String>? trackId,
    Expression<String>? title,
    Expression<String>? summary,
    Expression<bool>? isCore,
    Expression<int>? orderIndex,
    Expression<int>? words,
    Expression<int>? estMinutes,
    Expression<String>? sourceUrl,
    Expression<String>? moduleId,
    Expression<String>? code,
    Expression<bool>? available,
    Expression<String>? prereqJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (trackId != null) 'track_id': trackId,
      if (title != null) 'title': title,
      if (summary != null) 'summary': summary,
      if (isCore != null) 'is_core': isCore,
      if (orderIndex != null) 'order_index': orderIndex,
      if (words != null) 'words': words,
      if (estMinutes != null) 'est_minutes': estMinutes,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (moduleId != null) 'module_id': moduleId,
      if (code != null) 'code': code,
      if (available != null) 'available': available,
      if (prereqJson != null) 'prereq_json': prereqJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TopicsCompanion copyWith({
    Value<String>? id,
    Value<String>? trackId,
    Value<String>? title,
    Value<String>? summary,
    Value<bool>? isCore,
    Value<int>? orderIndex,
    Value<int>? words,
    Value<int>? estMinutes,
    Value<String>? sourceUrl,
    Value<String>? moduleId,
    Value<String>? code,
    Value<bool>? available,
    Value<String>? prereqJson,
    Value<int>? rowid,
  }) {
    return TopicsCompanion(
      id: id ?? this.id,
      trackId: trackId ?? this.trackId,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      isCore: isCore ?? this.isCore,
      orderIndex: orderIndex ?? this.orderIndex,
      words: words ?? this.words,
      estMinutes: estMinutes ?? this.estMinutes,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      moduleId: moduleId ?? this.moduleId,
      code: code ?? this.code,
      available: available ?? this.available,
      prereqJson: prereqJson ?? this.prereqJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (isCore.present) {
      map['is_core'] = Variable<bool>(isCore.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (words.present) {
      map['words'] = Variable<int>(words.value);
    }
    if (estMinutes.present) {
      map['est_minutes'] = Variable<int>(estMinutes.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (moduleId.present) {
      map['module_id'] = Variable<String>(moduleId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (available.present) {
      map['available'] = Variable<bool>(available.value);
    }
    if (prereqJson.present) {
      map['prereq_json'] = Variable<String>(prereqJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TopicsCompanion(')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('isCore: $isCore, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('words: $words, ')
          ..write('estMinutes: $estMinutes, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('moduleId: $moduleId, ')
          ..write('code: $code, ')
          ..write('available: $available, ')
          ..write('prereqJson: $prereqJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SectionsTable extends Sections
    with TableInfo<$SectionsTable, SectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  @override
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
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
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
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
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordsMeta = const VerificationMeta('words');
  @override
  late final GeneratedColumn<int> words = GeneratedColumn<int>(
    'words',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _blocksJsonMeta = const VerificationMeta(
    'blocksJson',
  );
  @override
  late final GeneratedColumn<String> blocksJson = GeneratedColumn<String>(
    'blocks_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    topicId,
    title,
    level,
    kind,
    parentId,
    orderIndex,
    words,
    blocksJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sections';
  @override
  VerificationContext validateIntegrity(
    Insertable<SectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_topicIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('words')) {
      context.handle(
        _wordsMeta,
        words.isAcceptableOrUnknown(data['words']!, _wordsMeta),
      );
    } else if (isInserting) {
      context.missing(_wordsMeta);
    }
    if (data.containsKey('blocks_json')) {
      context.handle(
        _blocksJsonMeta,
        blocksJson.isAcceptableOrUnknown(data['blocks_json']!, _blocksJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_blocksJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SectionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      words: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}words'],
      )!,
      blocksJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blocks_json'],
      )!,
    );
  }

  @override
  $SectionsTable createAlias(String alias) {
    return $SectionsTable(attachedDatabase, alias);
  }
}

class SectionRow extends DataClass implements Insertable<SectionRow> {
  final String id;
  final String topicId;
  final String title;
  final int level;
  final String kind;
  final String? parentId;
  final int orderIndex;
  final int words;
  final String blocksJson;
  const SectionRow({
    required this.id,
    required this.topicId,
    required this.title,
    required this.level,
    required this.kind,
    this.parentId,
    required this.orderIndex,
    required this.words,
    required this.blocksJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['topic_id'] = Variable<String>(topicId);
    map['title'] = Variable<String>(title);
    map['level'] = Variable<int>(level);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['order_index'] = Variable<int>(orderIndex);
    map['words'] = Variable<int>(words);
    map['blocks_json'] = Variable<String>(blocksJson);
    return map;
  }

  SectionsCompanion toCompanion(bool nullToAbsent) {
    return SectionsCompanion(
      id: Value(id),
      topicId: Value(topicId),
      title: Value(title),
      level: Value(level),
      kind: Value(kind),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      orderIndex: Value(orderIndex),
      words: Value(words),
      blocksJson: Value(blocksJson),
    );
  }

  factory SectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SectionRow(
      id: serializer.fromJson<String>(json['id']),
      topicId: serializer.fromJson<String>(json['topicId']),
      title: serializer.fromJson<String>(json['title']),
      level: serializer.fromJson<int>(json['level']),
      kind: serializer.fromJson<String>(json['kind']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      words: serializer.fromJson<int>(json['words']),
      blocksJson: serializer.fromJson<String>(json['blocksJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'topicId': serializer.toJson<String>(topicId),
      'title': serializer.toJson<String>(title),
      'level': serializer.toJson<int>(level),
      'kind': serializer.toJson<String>(kind),
      'parentId': serializer.toJson<String?>(parentId),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'words': serializer.toJson<int>(words),
      'blocksJson': serializer.toJson<String>(blocksJson),
    };
  }

  SectionRow copyWith({
    String? id,
    String? topicId,
    String? title,
    int? level,
    String? kind,
    Value<String?> parentId = const Value.absent(),
    int? orderIndex,
    int? words,
    String? blocksJson,
  }) => SectionRow(
    id: id ?? this.id,
    topicId: topicId ?? this.topicId,
    title: title ?? this.title,
    level: level ?? this.level,
    kind: kind ?? this.kind,
    parentId: parentId.present ? parentId.value : this.parentId,
    orderIndex: orderIndex ?? this.orderIndex,
    words: words ?? this.words,
    blocksJson: blocksJson ?? this.blocksJson,
  );
  SectionRow copyWithCompanion(SectionsCompanion data) {
    return SectionRow(
      id: data.id.present ? data.id.value : this.id,
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      title: data.title.present ? data.title.value : this.title,
      level: data.level.present ? data.level.value : this.level,
      kind: data.kind.present ? data.kind.value : this.kind,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      words: data.words.present ? data.words.value : this.words,
      blocksJson: data.blocksJson.present
          ? data.blocksJson.value
          : this.blocksJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SectionRow(')
          ..write('id: $id, ')
          ..write('topicId: $topicId, ')
          ..write('title: $title, ')
          ..write('level: $level, ')
          ..write('kind: $kind, ')
          ..write('parentId: $parentId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('words: $words, ')
          ..write('blocksJson: $blocksJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    topicId,
    title,
    level,
    kind,
    parentId,
    orderIndex,
    words,
    blocksJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SectionRow &&
          other.id == this.id &&
          other.topicId == this.topicId &&
          other.title == this.title &&
          other.level == this.level &&
          other.kind == this.kind &&
          other.parentId == this.parentId &&
          other.orderIndex == this.orderIndex &&
          other.words == this.words &&
          other.blocksJson == this.blocksJson);
}

class SectionsCompanion extends UpdateCompanion<SectionRow> {
  final Value<String> id;
  final Value<String> topicId;
  final Value<String> title;
  final Value<int> level;
  final Value<String> kind;
  final Value<String?> parentId;
  final Value<int> orderIndex;
  final Value<int> words;
  final Value<String> blocksJson;
  final Value<int> rowid;
  const SectionsCompanion({
    this.id = const Value.absent(),
    this.topicId = const Value.absent(),
    this.title = const Value.absent(),
    this.level = const Value.absent(),
    this.kind = const Value.absent(),
    this.parentId = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.words = const Value.absent(),
    this.blocksJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SectionsCompanion.insert({
    required String id,
    required String topicId,
    required String title,
    required int level,
    required String kind,
    this.parentId = const Value.absent(),
    required int orderIndex,
    required int words,
    required String blocksJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       topicId = Value(topicId),
       title = Value(title),
       level = Value(level),
       kind = Value(kind),
       orderIndex = Value(orderIndex),
       words = Value(words),
       blocksJson = Value(blocksJson);
  static Insertable<SectionRow> custom({
    Expression<String>? id,
    Expression<String>? topicId,
    Expression<String>? title,
    Expression<int>? level,
    Expression<String>? kind,
    Expression<String>? parentId,
    Expression<int>? orderIndex,
    Expression<int>? words,
    Expression<String>? blocksJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (topicId != null) 'topic_id': topicId,
      if (title != null) 'title': title,
      if (level != null) 'level': level,
      if (kind != null) 'kind': kind,
      if (parentId != null) 'parent_id': parentId,
      if (orderIndex != null) 'order_index': orderIndex,
      if (words != null) 'words': words,
      if (blocksJson != null) 'blocks_json': blocksJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SectionsCompanion copyWith({
    Value<String>? id,
    Value<String>? topicId,
    Value<String>? title,
    Value<int>? level,
    Value<String>? kind,
    Value<String?>? parentId,
    Value<int>? orderIndex,
    Value<int>? words,
    Value<String>? blocksJson,
    Value<int>? rowid,
  }) {
    return SectionsCompanion(
      id: id ?? this.id,
      topicId: topicId ?? this.topicId,
      title: title ?? this.title,
      level: level ?? this.level,
      kind: kind ?? this.kind,
      parentId: parentId ?? this.parentId,
      orderIndex: orderIndex ?? this.orderIndex,
      words: words ?? this.words,
      blocksJson: blocksJson ?? this.blocksJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (words.present) {
      map['words'] = Variable<int>(words.value);
    }
    if (blocksJson.present) {
      map['blocks_json'] = Variable<String>(blocksJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SectionsCompanion(')
          ..write('id: $id, ')
          ..write('topicId: $topicId, ')
          ..write('title: $title, ')
          ..write('level: $level, ')
          ..write('kind: $kind, ')
          ..write('parentId: $parentId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('words: $words, ')
          ..write('blocksJson: $blocksJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContentImagesTable extends ContentImages
    with TableInfo<$ContentImagesTable, ContentImageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContentImagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileMeta = const VerificationMeta('file');
  @override
  late final GeneratedColumn<String> file = GeneratedColumn<String>(
    'file',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avgColorMeta = const VerificationMeta(
    'avgColor',
  );
  @override
  late final GeneratedColumn<String> avgColor = GeneratedColumn<String>(
    'avg_color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, file, width, height, avgColor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'content_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContentImageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('file')) {
      context.handle(
        _fileMeta,
        file.isAcceptableOrUnknown(data['file']!, _fileMeta),
      );
    } else if (isInserting) {
      context.missing(_fileMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('avg_color')) {
      context.handle(
        _avgColorMeta,
        avgColor.isAcceptableOrUnknown(data['avg_color']!, _avgColorMeta),
      );
    } else if (isInserting) {
      context.missing(_avgColorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContentImageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContentImageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      file: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      avgColor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avg_color'],
      )!,
    );
  }

  @override
  $ContentImagesTable createAlias(String alias) {
    return $ContentImagesTable(attachedDatabase, alias);
  }
}

class ContentImageRow extends DataClass implements Insertable<ContentImageRow> {
  final String id;
  final String file;
  final int width;
  final int height;
  final String avgColor;
  const ContentImageRow({
    required this.id,
    required this.file,
    required this.width,
    required this.height,
    required this.avgColor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['file'] = Variable<String>(file);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['avg_color'] = Variable<String>(avgColor);
    return map;
  }

  ContentImagesCompanion toCompanion(bool nullToAbsent) {
    return ContentImagesCompanion(
      id: Value(id),
      file: Value(file),
      width: Value(width),
      height: Value(height),
      avgColor: Value(avgColor),
    );
  }

  factory ContentImageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContentImageRow(
      id: serializer.fromJson<String>(json['id']),
      file: serializer.fromJson<String>(json['file']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      avgColor: serializer.fromJson<String>(json['avgColor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'file': serializer.toJson<String>(file),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'avgColor': serializer.toJson<String>(avgColor),
    };
  }

  ContentImageRow copyWith({
    String? id,
    String? file,
    int? width,
    int? height,
    String? avgColor,
  }) => ContentImageRow(
    id: id ?? this.id,
    file: file ?? this.file,
    width: width ?? this.width,
    height: height ?? this.height,
    avgColor: avgColor ?? this.avgColor,
  );
  ContentImageRow copyWithCompanion(ContentImagesCompanion data) {
    return ContentImageRow(
      id: data.id.present ? data.id.value : this.id,
      file: data.file.present ? data.file.value : this.file,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      avgColor: data.avgColor.present ? data.avgColor.value : this.avgColor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContentImageRow(')
          ..write('id: $id, ')
          ..write('file: $file, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('avgColor: $avgColor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, file, width, height, avgColor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContentImageRow &&
          other.id == this.id &&
          other.file == this.file &&
          other.width == this.width &&
          other.height == this.height &&
          other.avgColor == this.avgColor);
}

class ContentImagesCompanion extends UpdateCompanion<ContentImageRow> {
  final Value<String> id;
  final Value<String> file;
  final Value<int> width;
  final Value<int> height;
  final Value<String> avgColor;
  final Value<int> rowid;
  const ContentImagesCompanion({
    this.id = const Value.absent(),
    this.file = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.avgColor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContentImagesCompanion.insert({
    required String id,
    required String file,
    required int width,
    required int height,
    required String avgColor,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       file = Value(file),
       width = Value(width),
       height = Value(height),
       avgColor = Value(avgColor);
  static Insertable<ContentImageRow> custom({
    Expression<String>? id,
    Expression<String>? file,
    Expression<int>? width,
    Expression<int>? height,
    Expression<String>? avgColor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (file != null) 'file': file,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (avgColor != null) 'avg_color': avgColor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContentImagesCompanion copyWith({
    Value<String>? id,
    Value<String>? file,
    Value<int>? width,
    Value<int>? height,
    Value<String>? avgColor,
    Value<int>? rowid,
  }) {
    return ContentImagesCompanion(
      id: id ?? this.id,
      file: file ?? this.file,
      width: width ?? this.width,
      height: height ?? this.height,
      avgColor: avgColor ?? this.avgColor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (file.present) {
      map['file'] = Variable<String>(file.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (avgColor.present) {
      map['avg_color'] = Variable<String>(avgColor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContentImagesCompanion(')
          ..write('id: $id, ')
          ..write('file: $file, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('avgColor: $avgColor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardsTable extends Cards with TableInfo<$CardsTable, CardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deckMeta = const VerificationMeta('deck');
  @override
  late final GeneratedColumn<String> deck = GeneratedColumn<String>(
    'deck',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _derivedKindMeta = const VerificationMeta(
    'derivedKind',
  );
  @override
  late final GeneratedColumn<String> derivedKind = GeneratedColumn<String>(
    'derived_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  @override
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  @override
  late final GeneratedColumn<String> sectionId = GeneratedColumn<String>(
    'section_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _frontJsonMeta = const VerificationMeta(
    'frontJson',
  );
  @override
  late final GeneratedColumn<String> frontJson = GeneratedColumn<String>(
    'front_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _backJsonMeta = const VerificationMeta(
    'backJson',
  );
  @override
  late final GeneratedColumn<String> backJson = GeneratedColumn<String>(
    'back_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _frontTextMeta = const VerificationMeta(
    'frontText',
  );
  @override
  late final GeneratedColumn<String> frontText = GeneratedColumn<String>(
    'front_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _backTextMeta = const VerificationMeta(
    'backText',
  );
  @override
  late final GeneratedColumn<String> backText = GeneratedColumn<String>(
    'back_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deck,
    origin,
    derivedKind,
    topicId,
    sectionId,
    exerciseId,
    orderIndex,
    frontJson,
    backJson,
    frontText,
    backText,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deck')) {
      context.handle(
        _deckMeta,
        deck.isAcceptableOrUnknown(data['deck']!, _deckMeta),
      );
    } else if (isInserting) {
      context.missing(_deckMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('derived_kind')) {
      context.handle(
        _derivedKindMeta,
        derivedKind.isAcceptableOrUnknown(
          data['derived_kind']!,
          _derivedKindMeta,
        ),
      );
    }
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    }
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('front_json')) {
      context.handle(
        _frontJsonMeta,
        frontJson.isAcceptableOrUnknown(data['front_json']!, _frontJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_frontJsonMeta);
    }
    if (data.containsKey('back_json')) {
      context.handle(
        _backJsonMeta,
        backJson.isAcceptableOrUnknown(data['back_json']!, _backJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_backJsonMeta);
    }
    if (data.containsKey('front_text')) {
      context.handle(
        _frontTextMeta,
        frontText.isAcceptableOrUnknown(data['front_text']!, _frontTextMeta),
      );
    } else if (isInserting) {
      context.missing(_frontTextMeta);
    }
    if (data.containsKey('back_text')) {
      context.handle(
        _backTextMeta,
        backText.isAcceptableOrUnknown(data['back_text']!, _backTextMeta),
      );
    } else if (isInserting) {
      context.missing(_backTextMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deck: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deck'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      derivedKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}derived_kind'],
      ),
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      ),
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_id'],
      ),
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      ),
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      frontJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}front_json'],
      )!,
      backJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}back_json'],
      )!,
      frontText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}front_text'],
      )!,
      backText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}back_text'],
      )!,
    );
  }

  @override
  $CardsTable createAlias(String alias) {
    return $CardsTable(attachedDatabase, alias);
  }
}

class CardRow extends DataClass implements Insertable<CardRow> {
  final String id;
  final String deck;
  final String origin;
  final String? derivedKind;
  final String? topicId;
  final String? sectionId;
  final String? exerciseId;
  final int orderIndex;
  final String frontJson;
  final String backJson;
  final String frontText;
  final String backText;
  const CardRow({
    required this.id,
    required this.deck,
    required this.origin,
    this.derivedKind,
    this.topicId,
    this.sectionId,
    this.exerciseId,
    required this.orderIndex,
    required this.frontJson,
    required this.backJson,
    required this.frontText,
    required this.backText,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deck'] = Variable<String>(deck);
    map['origin'] = Variable<String>(origin);
    if (!nullToAbsent || derivedKind != null) {
      map['derived_kind'] = Variable<String>(derivedKind);
    }
    if (!nullToAbsent || topicId != null) {
      map['topic_id'] = Variable<String>(topicId);
    }
    if (!nullToAbsent || sectionId != null) {
      map['section_id'] = Variable<String>(sectionId);
    }
    if (!nullToAbsent || exerciseId != null) {
      map['exercise_id'] = Variable<String>(exerciseId);
    }
    map['order_index'] = Variable<int>(orderIndex);
    map['front_json'] = Variable<String>(frontJson);
    map['back_json'] = Variable<String>(backJson);
    map['front_text'] = Variable<String>(frontText);
    map['back_text'] = Variable<String>(backText);
    return map;
  }

  CardsCompanion toCompanion(bool nullToAbsent) {
    return CardsCompanion(
      id: Value(id),
      deck: Value(deck),
      origin: Value(origin),
      derivedKind: derivedKind == null && nullToAbsent
          ? const Value.absent()
          : Value(derivedKind),
      topicId: topicId == null && nullToAbsent
          ? const Value.absent()
          : Value(topicId),
      sectionId: sectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sectionId),
      exerciseId: exerciseId == null && nullToAbsent
          ? const Value.absent()
          : Value(exerciseId),
      orderIndex: Value(orderIndex),
      frontJson: Value(frontJson),
      backJson: Value(backJson),
      frontText: Value(frontText),
      backText: Value(backText),
    );
  }

  factory CardRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardRow(
      id: serializer.fromJson<String>(json['id']),
      deck: serializer.fromJson<String>(json['deck']),
      origin: serializer.fromJson<String>(json['origin']),
      derivedKind: serializer.fromJson<String?>(json['derivedKind']),
      topicId: serializer.fromJson<String?>(json['topicId']),
      sectionId: serializer.fromJson<String?>(json['sectionId']),
      exerciseId: serializer.fromJson<String?>(json['exerciseId']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      frontJson: serializer.fromJson<String>(json['frontJson']),
      backJson: serializer.fromJson<String>(json['backJson']),
      frontText: serializer.fromJson<String>(json['frontText']),
      backText: serializer.fromJson<String>(json['backText']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deck': serializer.toJson<String>(deck),
      'origin': serializer.toJson<String>(origin),
      'derivedKind': serializer.toJson<String?>(derivedKind),
      'topicId': serializer.toJson<String?>(topicId),
      'sectionId': serializer.toJson<String?>(sectionId),
      'exerciseId': serializer.toJson<String?>(exerciseId),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'frontJson': serializer.toJson<String>(frontJson),
      'backJson': serializer.toJson<String>(backJson),
      'frontText': serializer.toJson<String>(frontText),
      'backText': serializer.toJson<String>(backText),
    };
  }

  CardRow copyWith({
    String? id,
    String? deck,
    String? origin,
    Value<String?> derivedKind = const Value.absent(),
    Value<String?> topicId = const Value.absent(),
    Value<String?> sectionId = const Value.absent(),
    Value<String?> exerciseId = const Value.absent(),
    int? orderIndex,
    String? frontJson,
    String? backJson,
    String? frontText,
    String? backText,
  }) => CardRow(
    id: id ?? this.id,
    deck: deck ?? this.deck,
    origin: origin ?? this.origin,
    derivedKind: derivedKind.present ? derivedKind.value : this.derivedKind,
    topicId: topicId.present ? topicId.value : this.topicId,
    sectionId: sectionId.present ? sectionId.value : this.sectionId,
    exerciseId: exerciseId.present ? exerciseId.value : this.exerciseId,
    orderIndex: orderIndex ?? this.orderIndex,
    frontJson: frontJson ?? this.frontJson,
    backJson: backJson ?? this.backJson,
    frontText: frontText ?? this.frontText,
    backText: backText ?? this.backText,
  );
  CardRow copyWithCompanion(CardsCompanion data) {
    return CardRow(
      id: data.id.present ? data.id.value : this.id,
      deck: data.deck.present ? data.deck.value : this.deck,
      origin: data.origin.present ? data.origin.value : this.origin,
      derivedKind: data.derivedKind.present
          ? data.derivedKind.value
          : this.derivedKind,
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      frontJson: data.frontJson.present ? data.frontJson.value : this.frontJson,
      backJson: data.backJson.present ? data.backJson.value : this.backJson,
      frontText: data.frontText.present ? data.frontText.value : this.frontText,
      backText: data.backText.present ? data.backText.value : this.backText,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardRow(')
          ..write('id: $id, ')
          ..write('deck: $deck, ')
          ..write('origin: $origin, ')
          ..write('derivedKind: $derivedKind, ')
          ..write('topicId: $topicId, ')
          ..write('sectionId: $sectionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('frontJson: $frontJson, ')
          ..write('backJson: $backJson, ')
          ..write('frontText: $frontText, ')
          ..write('backText: $backText')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deck,
    origin,
    derivedKind,
    topicId,
    sectionId,
    exerciseId,
    orderIndex,
    frontJson,
    backJson,
    frontText,
    backText,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardRow &&
          other.id == this.id &&
          other.deck == this.deck &&
          other.origin == this.origin &&
          other.derivedKind == this.derivedKind &&
          other.topicId == this.topicId &&
          other.sectionId == this.sectionId &&
          other.exerciseId == this.exerciseId &&
          other.orderIndex == this.orderIndex &&
          other.frontJson == this.frontJson &&
          other.backJson == this.backJson &&
          other.frontText == this.frontText &&
          other.backText == this.backText);
}

class CardsCompanion extends UpdateCompanion<CardRow> {
  final Value<String> id;
  final Value<String> deck;
  final Value<String> origin;
  final Value<String?> derivedKind;
  final Value<String?> topicId;
  final Value<String?> sectionId;
  final Value<String?> exerciseId;
  final Value<int> orderIndex;
  final Value<String> frontJson;
  final Value<String> backJson;
  final Value<String> frontText;
  final Value<String> backText;
  final Value<int> rowid;
  const CardsCompanion({
    this.id = const Value.absent(),
    this.deck = const Value.absent(),
    this.origin = const Value.absent(),
    this.derivedKind = const Value.absent(),
    this.topicId = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.frontJson = const Value.absent(),
    this.backJson = const Value.absent(),
    this.frontText = const Value.absent(),
    this.backText = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardsCompanion.insert({
    required String id,
    required String deck,
    required String origin,
    this.derivedKind = const Value.absent(),
    this.topicId = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    required int orderIndex,
    required String frontJson,
    required String backJson,
    required String frontText,
    required String backText,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       deck = Value(deck),
       origin = Value(origin),
       orderIndex = Value(orderIndex),
       frontJson = Value(frontJson),
       backJson = Value(backJson),
       frontText = Value(frontText),
       backText = Value(backText);
  static Insertable<CardRow> custom({
    Expression<String>? id,
    Expression<String>? deck,
    Expression<String>? origin,
    Expression<String>? derivedKind,
    Expression<String>? topicId,
    Expression<String>? sectionId,
    Expression<String>? exerciseId,
    Expression<int>? orderIndex,
    Expression<String>? frontJson,
    Expression<String>? backJson,
    Expression<String>? frontText,
    Expression<String>? backText,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deck != null) 'deck': deck,
      if (origin != null) 'origin': origin,
      if (derivedKind != null) 'derived_kind': derivedKind,
      if (topicId != null) 'topic_id': topicId,
      if (sectionId != null) 'section_id': sectionId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (orderIndex != null) 'order_index': orderIndex,
      if (frontJson != null) 'front_json': frontJson,
      if (backJson != null) 'back_json': backJson,
      if (frontText != null) 'front_text': frontText,
      if (backText != null) 'back_text': backText,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardsCompanion copyWith({
    Value<String>? id,
    Value<String>? deck,
    Value<String>? origin,
    Value<String?>? derivedKind,
    Value<String?>? topicId,
    Value<String?>? sectionId,
    Value<String?>? exerciseId,
    Value<int>? orderIndex,
    Value<String>? frontJson,
    Value<String>? backJson,
    Value<String>? frontText,
    Value<String>? backText,
    Value<int>? rowid,
  }) {
    return CardsCompanion(
      id: id ?? this.id,
      deck: deck ?? this.deck,
      origin: origin ?? this.origin,
      derivedKind: derivedKind ?? this.derivedKind,
      topicId: topicId ?? this.topicId,
      sectionId: sectionId ?? this.sectionId,
      exerciseId: exerciseId ?? this.exerciseId,
      orderIndex: orderIndex ?? this.orderIndex,
      frontJson: frontJson ?? this.frontJson,
      backJson: backJson ?? this.backJson,
      frontText: frontText ?? this.frontText,
      backText: backText ?? this.backText,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deck.present) {
      map['deck'] = Variable<String>(deck.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (derivedKind.present) {
      map['derived_kind'] = Variable<String>(derivedKind.value);
    }
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (sectionId.present) {
      map['section_id'] = Variable<String>(sectionId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (frontJson.present) {
      map['front_json'] = Variable<String>(frontJson.value);
    }
    if (backJson.present) {
      map['back_json'] = Variable<String>(backJson.value);
    }
    if (frontText.present) {
      map['front_text'] = Variable<String>(frontText.value);
    }
    if (backText.present) {
      map['back_text'] = Variable<String>(backText.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardsCompanion(')
          ..write('id: $id, ')
          ..write('deck: $deck, ')
          ..write('origin: $origin, ')
          ..write('derivedKind: $derivedKind, ')
          ..write('topicId: $topicId, ')
          ..write('sectionId: $sectionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('frontJson: $frontJson, ')
          ..write('backJson: $backJson, ')
          ..write('frontText: $frontText, ')
          ..write('backText: $backText, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuizQuestionsTable extends QuizQuestions
    with TableInfo<$QuizQuestionsTable, QuizQuestionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuizQuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  @override
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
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
  static const VerificationMeta _promptJsonMeta = const VerificationMeta(
    'promptJson',
  );
  @override
  late final GeneratedColumn<String> promptJson = GeneratedColumn<String>(
    'prompt_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionsJsonMeta = const VerificationMeta(
    'optionsJson',
  );
  @override
  late final GeneratedColumn<String> optionsJson = GeneratedColumn<String>(
    'options_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerMeta = const VerificationMeta('answer');
  @override
  late final GeneratedColumn<int> answer = GeneratedColumn<int>(
    'answer',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceSectionIdMeta = const VerificationMeta(
    'sourceSectionId',
  );
  @override
  late final GeneratedColumn<String> sourceSectionId = GeneratedColumn<String>(
    'source_section_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _explanationJsonMeta = const VerificationMeta(
    'explanationJson',
  );
  @override
  late final GeneratedColumn<String> explanationJson = GeneratedColumn<String>(
    'explanation_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    topicId,
    kind,
    promptJson,
    optionsJson,
    answer,
    sourceSectionId,
    orderIndex,
    explanationJson,
    lessonId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quiz_questions';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuizQuestionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_topicIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('prompt_json')) {
      context.handle(
        _promptJsonMeta,
        promptJson.isAcceptableOrUnknown(data['prompt_json']!, _promptJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_promptJsonMeta);
    }
    if (data.containsKey('options_json')) {
      context.handle(
        _optionsJsonMeta,
        optionsJson.isAcceptableOrUnknown(
          data['options_json']!,
          _optionsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_optionsJsonMeta);
    }
    if (data.containsKey('answer')) {
      context.handle(
        _answerMeta,
        answer.isAcceptableOrUnknown(data['answer']!, _answerMeta),
      );
    } else if (isInserting) {
      context.missing(_answerMeta);
    }
    if (data.containsKey('source_section_id')) {
      context.handle(
        _sourceSectionIdMeta,
        sourceSectionId.isAcceptableOrUnknown(
          data['source_section_id']!,
          _sourceSectionIdMeta,
        ),
      );
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('explanation_json')) {
      context.handle(
        _explanationJsonMeta,
        explanationJson.isAcceptableOrUnknown(
          data['explanation_json']!,
          _explanationJsonMeta,
        ),
      );
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuizQuestionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuizQuestionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      promptJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt_json'],
      )!,
      optionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}options_json'],
      )!,
      answer: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}answer'],
      )!,
      sourceSectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_section_id'],
      ),
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      explanationJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation_json'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      ),
    );
  }

  @override
  $QuizQuestionsTable createAlias(String alias) {
    return $QuizQuestionsTable(attachedDatabase, alias);
  }
}

class QuizQuestionRow extends DataClass implements Insertable<QuizQuestionRow> {
  final String id;
  final String topicId;
  final String kind;
  final String promptJson;
  final String optionsJson;
  final int answer;
  final String? sourceSectionId;
  final int orderIndex;
  final String explanationJson;
  final String? lessonId;
  const QuizQuestionRow({
    required this.id,
    required this.topicId,
    required this.kind,
    required this.promptJson,
    required this.optionsJson,
    required this.answer,
    this.sourceSectionId,
    required this.orderIndex,
    required this.explanationJson,
    this.lessonId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['topic_id'] = Variable<String>(topicId);
    map['kind'] = Variable<String>(kind);
    map['prompt_json'] = Variable<String>(promptJson);
    map['options_json'] = Variable<String>(optionsJson);
    map['answer'] = Variable<int>(answer);
    if (!nullToAbsent || sourceSectionId != null) {
      map['source_section_id'] = Variable<String>(sourceSectionId);
    }
    map['order_index'] = Variable<int>(orderIndex);
    map['explanation_json'] = Variable<String>(explanationJson);
    if (!nullToAbsent || lessonId != null) {
      map['lesson_id'] = Variable<String>(lessonId);
    }
    return map;
  }

  QuizQuestionsCompanion toCompanion(bool nullToAbsent) {
    return QuizQuestionsCompanion(
      id: Value(id),
      topicId: Value(topicId),
      kind: Value(kind),
      promptJson: Value(promptJson),
      optionsJson: Value(optionsJson),
      answer: Value(answer),
      sourceSectionId: sourceSectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceSectionId),
      orderIndex: Value(orderIndex),
      explanationJson: Value(explanationJson),
      lessonId: lessonId == null && nullToAbsent
          ? const Value.absent()
          : Value(lessonId),
    );
  }

  factory QuizQuestionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuizQuestionRow(
      id: serializer.fromJson<String>(json['id']),
      topicId: serializer.fromJson<String>(json['topicId']),
      kind: serializer.fromJson<String>(json['kind']),
      promptJson: serializer.fromJson<String>(json['promptJson']),
      optionsJson: serializer.fromJson<String>(json['optionsJson']),
      answer: serializer.fromJson<int>(json['answer']),
      sourceSectionId: serializer.fromJson<String?>(json['sourceSectionId']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      explanationJson: serializer.fromJson<String>(json['explanationJson']),
      lessonId: serializer.fromJson<String?>(json['lessonId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'topicId': serializer.toJson<String>(topicId),
      'kind': serializer.toJson<String>(kind),
      'promptJson': serializer.toJson<String>(promptJson),
      'optionsJson': serializer.toJson<String>(optionsJson),
      'answer': serializer.toJson<int>(answer),
      'sourceSectionId': serializer.toJson<String?>(sourceSectionId),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'explanationJson': serializer.toJson<String>(explanationJson),
      'lessonId': serializer.toJson<String?>(lessonId),
    };
  }

  QuizQuestionRow copyWith({
    String? id,
    String? topicId,
    String? kind,
    String? promptJson,
    String? optionsJson,
    int? answer,
    Value<String?> sourceSectionId = const Value.absent(),
    int? orderIndex,
    String? explanationJson,
    Value<String?> lessonId = const Value.absent(),
  }) => QuizQuestionRow(
    id: id ?? this.id,
    topicId: topicId ?? this.topicId,
    kind: kind ?? this.kind,
    promptJson: promptJson ?? this.promptJson,
    optionsJson: optionsJson ?? this.optionsJson,
    answer: answer ?? this.answer,
    sourceSectionId: sourceSectionId.present
        ? sourceSectionId.value
        : this.sourceSectionId,
    orderIndex: orderIndex ?? this.orderIndex,
    explanationJson: explanationJson ?? this.explanationJson,
    lessonId: lessonId.present ? lessonId.value : this.lessonId,
  );
  QuizQuestionRow copyWithCompanion(QuizQuestionsCompanion data) {
    return QuizQuestionRow(
      id: data.id.present ? data.id.value : this.id,
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      kind: data.kind.present ? data.kind.value : this.kind,
      promptJson: data.promptJson.present
          ? data.promptJson.value
          : this.promptJson,
      optionsJson: data.optionsJson.present
          ? data.optionsJson.value
          : this.optionsJson,
      answer: data.answer.present ? data.answer.value : this.answer,
      sourceSectionId: data.sourceSectionId.present
          ? data.sourceSectionId.value
          : this.sourceSectionId,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      explanationJson: data.explanationJson.present
          ? data.explanationJson.value
          : this.explanationJson,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuizQuestionRow(')
          ..write('id: $id, ')
          ..write('topicId: $topicId, ')
          ..write('kind: $kind, ')
          ..write('promptJson: $promptJson, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('answer: $answer, ')
          ..write('sourceSectionId: $sourceSectionId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('explanationJson: $explanationJson, ')
          ..write('lessonId: $lessonId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    topicId,
    kind,
    promptJson,
    optionsJson,
    answer,
    sourceSectionId,
    orderIndex,
    explanationJson,
    lessonId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuizQuestionRow &&
          other.id == this.id &&
          other.topicId == this.topicId &&
          other.kind == this.kind &&
          other.promptJson == this.promptJson &&
          other.optionsJson == this.optionsJson &&
          other.answer == this.answer &&
          other.sourceSectionId == this.sourceSectionId &&
          other.orderIndex == this.orderIndex &&
          other.explanationJson == this.explanationJson &&
          other.lessonId == this.lessonId);
}

class QuizQuestionsCompanion extends UpdateCompanion<QuizQuestionRow> {
  final Value<String> id;
  final Value<String> topicId;
  final Value<String> kind;
  final Value<String> promptJson;
  final Value<String> optionsJson;
  final Value<int> answer;
  final Value<String?> sourceSectionId;
  final Value<int> orderIndex;
  final Value<String> explanationJson;
  final Value<String?> lessonId;
  final Value<int> rowid;
  const QuizQuestionsCompanion({
    this.id = const Value.absent(),
    this.topicId = const Value.absent(),
    this.kind = const Value.absent(),
    this.promptJson = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.answer = const Value.absent(),
    this.sourceSectionId = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.explanationJson = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuizQuestionsCompanion.insert({
    required String id,
    required String topicId,
    required String kind,
    required String promptJson,
    required String optionsJson,
    required int answer,
    this.sourceSectionId = const Value.absent(),
    required int orderIndex,
    this.explanationJson = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       topicId = Value(topicId),
       kind = Value(kind),
       promptJson = Value(promptJson),
       optionsJson = Value(optionsJson),
       answer = Value(answer),
       orderIndex = Value(orderIndex);
  static Insertable<QuizQuestionRow> custom({
    Expression<String>? id,
    Expression<String>? topicId,
    Expression<String>? kind,
    Expression<String>? promptJson,
    Expression<String>? optionsJson,
    Expression<int>? answer,
    Expression<String>? sourceSectionId,
    Expression<int>? orderIndex,
    Expression<String>? explanationJson,
    Expression<String>? lessonId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (topicId != null) 'topic_id': topicId,
      if (kind != null) 'kind': kind,
      if (promptJson != null) 'prompt_json': promptJson,
      if (optionsJson != null) 'options_json': optionsJson,
      if (answer != null) 'answer': answer,
      if (sourceSectionId != null) 'source_section_id': sourceSectionId,
      if (orderIndex != null) 'order_index': orderIndex,
      if (explanationJson != null) 'explanation_json': explanationJson,
      if (lessonId != null) 'lesson_id': lessonId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuizQuestionsCompanion copyWith({
    Value<String>? id,
    Value<String>? topicId,
    Value<String>? kind,
    Value<String>? promptJson,
    Value<String>? optionsJson,
    Value<int>? answer,
    Value<String?>? sourceSectionId,
    Value<int>? orderIndex,
    Value<String>? explanationJson,
    Value<String?>? lessonId,
    Value<int>? rowid,
  }) {
    return QuizQuestionsCompanion(
      id: id ?? this.id,
      topicId: topicId ?? this.topicId,
      kind: kind ?? this.kind,
      promptJson: promptJson ?? this.promptJson,
      optionsJson: optionsJson ?? this.optionsJson,
      answer: answer ?? this.answer,
      sourceSectionId: sourceSectionId ?? this.sourceSectionId,
      orderIndex: orderIndex ?? this.orderIndex,
      explanationJson: explanationJson ?? this.explanationJson,
      lessonId: lessonId ?? this.lessonId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (promptJson.present) {
      map['prompt_json'] = Variable<String>(promptJson.value);
    }
    if (optionsJson.present) {
      map['options_json'] = Variable<String>(optionsJson.value);
    }
    if (answer.present) {
      map['answer'] = Variable<int>(answer.value);
    }
    if (sourceSectionId.present) {
      map['source_section_id'] = Variable<String>(sourceSectionId.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (explanationJson.present) {
      map['explanation_json'] = Variable<String>(explanationJson.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuizQuestionsCompanion(')
          ..write('id: $id, ')
          ..write('topicId: $topicId, ')
          ..write('kind: $kind, ')
          ..write('promptJson: $promptJson, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('answer: $answer, ')
          ..write('sourceSectionId: $sourceSectionId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('explanationJson: $explanationJson, ')
          ..write('lessonId: $lessonId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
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
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _coverImageMeta = const VerificationMeta(
    'coverImage',
  );
  @override
  late final GeneratedColumn<String> coverImage = GeneratedColumn<String>(
    'cover_image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _relatedTopicsJsonMeta = const VerificationMeta(
    'relatedTopicsJson',
  );
  @override
  late final GeneratedColumn<String> relatedTopicsJson =
      GeneratedColumn<String>(
        'related_topics_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _problemJsonMeta = const VerificationMeta(
    'problemJson',
  );
  @override
  late final GeneratedColumn<String> problemJson = GeneratedColumn<String>(
    'problem_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepsJsonMeta = const VerificationMeta(
    'stepsJson',
  );
  @override
  late final GeneratedColumn<String> stepsJson = GeneratedColumn<String>(
    'steps_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moduleIdMeta = const VerificationMeta(
    'moduleId',
  );
  @override
  late final GeneratedColumn<String> moduleId = GeneratedColumn<String>(
    'module_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rubricJsonMeta = const VerificationMeta(
    'rubricJson',
  );
  @override
  late final GeneratedColumn<String> rubricJson = GeneratedColumn<String>(
    'rubric_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    title,
    orderIndex,
    coverImage,
    relatedTopicsJson,
    sourceUrl,
    problemJson,
    stepsJson,
    moduleId,
    rubricJson,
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
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('cover_image')) {
      context.handle(
        _coverImageMeta,
        coverImage.isAcceptableOrUnknown(data['cover_image']!, _coverImageMeta),
      );
    }
    if (data.containsKey('related_topics_json')) {
      context.handle(
        _relatedTopicsJsonMeta,
        relatedTopicsJson.isAcceptableOrUnknown(
          data['related_topics_json']!,
          _relatedTopicsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relatedTopicsJsonMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceUrlMeta);
    }
    if (data.containsKey('problem_json')) {
      context.handle(
        _problemJsonMeta,
        problemJson.isAcceptableOrUnknown(
          data['problem_json']!,
          _problemJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_problemJsonMeta);
    }
    if (data.containsKey('steps_json')) {
      context.handle(
        _stepsJsonMeta,
        stepsJson.isAcceptableOrUnknown(data['steps_json']!, _stepsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_stepsJsonMeta);
    }
    if (data.containsKey('module_id')) {
      context.handle(
        _moduleIdMeta,
        moduleId.isAcceptableOrUnknown(data['module_id']!, _moduleIdMeta),
      );
    }
    if (data.containsKey('rubric_json')) {
      context.handle(
        _rubricJsonMeta,
        rubricJson.isAcceptableOrUnknown(data['rubric_json']!, _rubricJsonMeta),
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
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      coverImage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_image'],
      ),
      relatedTopicsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}related_topics_json'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      )!,
      problemJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}problem_json'],
      )!,
      stepsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}steps_json'],
      )!,
      moduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module_id'],
      ),
      rubricJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rubric_json'],
      )!,
    );
  }

  @override
  $ExercisesTable createAlias(String alias) {
    return $ExercisesTable(attachedDatabase, alias);
  }
}

class ExerciseRow extends DataClass implements Insertable<ExerciseRow> {
  final String id;
  final String kind;
  final String title;
  final int orderIndex;
  final String? coverImage;
  final String relatedTopicsJson;
  final String sourceUrl;
  final String problemJson;
  final String stepsJson;
  final String? moduleId;
  final String rubricJson;
  const ExerciseRow({
    required this.id,
    required this.kind,
    required this.title,
    required this.orderIndex,
    this.coverImage,
    required this.relatedTopicsJson,
    required this.sourceUrl,
    required this.problemJson,
    required this.stepsJson,
    this.moduleId,
    required this.rubricJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['title'] = Variable<String>(title);
    map['order_index'] = Variable<int>(orderIndex);
    if (!nullToAbsent || coverImage != null) {
      map['cover_image'] = Variable<String>(coverImage);
    }
    map['related_topics_json'] = Variable<String>(relatedTopicsJson);
    map['source_url'] = Variable<String>(sourceUrl);
    map['problem_json'] = Variable<String>(problemJson);
    map['steps_json'] = Variable<String>(stepsJson);
    if (!nullToAbsent || moduleId != null) {
      map['module_id'] = Variable<String>(moduleId);
    }
    map['rubric_json'] = Variable<String>(rubricJson);
    return map;
  }

  ExercisesCompanion toCompanion(bool nullToAbsent) {
    return ExercisesCompanion(
      id: Value(id),
      kind: Value(kind),
      title: Value(title),
      orderIndex: Value(orderIndex),
      coverImage: coverImage == null && nullToAbsent
          ? const Value.absent()
          : Value(coverImage),
      relatedTopicsJson: Value(relatedTopicsJson),
      sourceUrl: Value(sourceUrl),
      problemJson: Value(problemJson),
      stepsJson: Value(stepsJson),
      moduleId: moduleId == null && nullToAbsent
          ? const Value.absent()
          : Value(moduleId),
      rubricJson: Value(rubricJson),
    );
  }

  factory ExerciseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      title: serializer.fromJson<String>(json['title']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      coverImage: serializer.fromJson<String?>(json['coverImage']),
      relatedTopicsJson: serializer.fromJson<String>(json['relatedTopicsJson']),
      sourceUrl: serializer.fromJson<String>(json['sourceUrl']),
      problemJson: serializer.fromJson<String>(json['problemJson']),
      stepsJson: serializer.fromJson<String>(json['stepsJson']),
      moduleId: serializer.fromJson<String?>(json['moduleId']),
      rubricJson: serializer.fromJson<String>(json['rubricJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'title': serializer.toJson<String>(title),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'coverImage': serializer.toJson<String?>(coverImage),
      'relatedTopicsJson': serializer.toJson<String>(relatedTopicsJson),
      'sourceUrl': serializer.toJson<String>(sourceUrl),
      'problemJson': serializer.toJson<String>(problemJson),
      'stepsJson': serializer.toJson<String>(stepsJson),
      'moduleId': serializer.toJson<String?>(moduleId),
      'rubricJson': serializer.toJson<String>(rubricJson),
    };
  }

  ExerciseRow copyWith({
    String? id,
    String? kind,
    String? title,
    int? orderIndex,
    Value<String?> coverImage = const Value.absent(),
    String? relatedTopicsJson,
    String? sourceUrl,
    String? problemJson,
    String? stepsJson,
    Value<String?> moduleId = const Value.absent(),
    String? rubricJson,
  }) => ExerciseRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    orderIndex: orderIndex ?? this.orderIndex,
    coverImage: coverImage.present ? coverImage.value : this.coverImage,
    relatedTopicsJson: relatedTopicsJson ?? this.relatedTopicsJson,
    sourceUrl: sourceUrl ?? this.sourceUrl,
    problemJson: problemJson ?? this.problemJson,
    stepsJson: stepsJson ?? this.stepsJson,
    moduleId: moduleId.present ? moduleId.value : this.moduleId,
    rubricJson: rubricJson ?? this.rubricJson,
  );
  ExerciseRow copyWithCompanion(ExercisesCompanion data) {
    return ExerciseRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      coverImage: data.coverImage.present
          ? data.coverImage.value
          : this.coverImage,
      relatedTopicsJson: data.relatedTopicsJson.present
          ? data.relatedTopicsJson.value
          : this.relatedTopicsJson,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      problemJson: data.problemJson.present
          ? data.problemJson.value
          : this.problemJson,
      stepsJson: data.stepsJson.present ? data.stepsJson.value : this.stepsJson,
      moduleId: data.moduleId.present ? data.moduleId.value : this.moduleId,
      rubricJson: data.rubricJson.present
          ? data.rubricJson.value
          : this.rubricJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('coverImage: $coverImage, ')
          ..write('relatedTopicsJson: $relatedTopicsJson, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('problemJson: $problemJson, ')
          ..write('stepsJson: $stepsJson, ')
          ..write('moduleId: $moduleId, ')
          ..write('rubricJson: $rubricJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    title,
    orderIndex,
    coverImage,
    relatedTopicsJson,
    sourceUrl,
    problemJson,
    stepsJson,
    moduleId,
    rubricJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.orderIndex == this.orderIndex &&
          other.coverImage == this.coverImage &&
          other.relatedTopicsJson == this.relatedTopicsJson &&
          other.sourceUrl == this.sourceUrl &&
          other.problemJson == this.problemJson &&
          other.stepsJson == this.stepsJson &&
          other.moduleId == this.moduleId &&
          other.rubricJson == this.rubricJson);
}

class ExercisesCompanion extends UpdateCompanion<ExerciseRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> title;
  final Value<int> orderIndex;
  final Value<String?> coverImage;
  final Value<String> relatedTopicsJson;
  final Value<String> sourceUrl;
  final Value<String> problemJson;
  final Value<String> stepsJson;
  final Value<String?> moduleId;
  final Value<String> rubricJson;
  final Value<int> rowid;
  const ExercisesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.coverImage = const Value.absent(),
    this.relatedTopicsJson = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.problemJson = const Value.absent(),
    this.stepsJson = const Value.absent(),
    this.moduleId = const Value.absent(),
    this.rubricJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExercisesCompanion.insert({
    required String id,
    required String kind,
    required String title,
    required int orderIndex,
    this.coverImage = const Value.absent(),
    required String relatedTopicsJson,
    required String sourceUrl,
    required String problemJson,
    required String stepsJson,
    this.moduleId = const Value.absent(),
    this.rubricJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       title = Value(title),
       orderIndex = Value(orderIndex),
       relatedTopicsJson = Value(relatedTopicsJson),
       sourceUrl = Value(sourceUrl),
       problemJson = Value(problemJson),
       stepsJson = Value(stepsJson);
  static Insertable<ExerciseRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<int>? orderIndex,
    Expression<String>? coverImage,
    Expression<String>? relatedTopicsJson,
    Expression<String>? sourceUrl,
    Expression<String>? problemJson,
    Expression<String>? stepsJson,
    Expression<String>? moduleId,
    Expression<String>? rubricJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (orderIndex != null) 'order_index': orderIndex,
      if (coverImage != null) 'cover_image': coverImage,
      if (relatedTopicsJson != null) 'related_topics_json': relatedTopicsJson,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (problemJson != null) 'problem_json': problemJson,
      if (stepsJson != null) 'steps_json': stepsJson,
      if (moduleId != null) 'module_id': moduleId,
      if (rubricJson != null) 'rubric_json': rubricJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExercisesCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? title,
    Value<int>? orderIndex,
    Value<String?>? coverImage,
    Value<String>? relatedTopicsJson,
    Value<String>? sourceUrl,
    Value<String>? problemJson,
    Value<String>? stepsJson,
    Value<String?>? moduleId,
    Value<String>? rubricJson,
    Value<int>? rowid,
  }) {
    return ExercisesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      orderIndex: orderIndex ?? this.orderIndex,
      coverImage: coverImage ?? this.coverImage,
      relatedTopicsJson: relatedTopicsJson ?? this.relatedTopicsJson,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      problemJson: problemJson ?? this.problemJson,
      stepsJson: stepsJson ?? this.stepsJson,
      moduleId: moduleId ?? this.moduleId,
      rubricJson: rubricJson ?? this.rubricJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (coverImage.present) {
      map['cover_image'] = Variable<String>(coverImage.value);
    }
    if (relatedTopicsJson.present) {
      map['related_topics_json'] = Variable<String>(relatedTopicsJson.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (problemJson.present) {
      map['problem_json'] = Variable<String>(problemJson.value);
    }
    if (stepsJson.present) {
      map['steps_json'] = Variable<String>(stepsJson.value);
    }
    if (moduleId.present) {
      map['module_id'] = Variable<String>(moduleId.value);
    }
    if (rubricJson.present) {
      map['rubric_json'] = Variable<String>(rubricJson.value);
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
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('coverImage: $coverImage, ')
          ..write('relatedTopicsJson: $relatedTopicsJson, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('problemJson: $problemJson, ')
          ..write('stepsJson: $stepsJson, ')
          ..write('moduleId: $moduleId, ')
          ..write('rubricJson: $rubricJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GlossaryTable extends Glossary
    with TableInfo<$GlossaryTable, GlossaryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GlossaryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _termMeta = const VerificationMeta('term');
  @override
  late final GeneratedColumn<String> term = GeneratedColumn<String>(
    'term',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _definitionMeta = const VerificationMeta(
    'definition',
  );
  @override
  late final GeneratedColumn<String> definition = GeneratedColumn<String>(
    'definition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  @override
  late final GeneratedColumn<String> sectionId = GeneratedColumn<String>(
    'section_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, term, definition, sectionId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'glossary';
  @override
  VerificationContext validateIntegrity(
    Insertable<GlossaryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('term')) {
      context.handle(
        _termMeta,
        term.isAcceptableOrUnknown(data['term']!, _termMeta),
      );
    } else if (isInserting) {
      context.missing(_termMeta);
    }
    if (data.containsKey('definition')) {
      context.handle(
        _definitionMeta,
        definition.isAcceptableOrUnknown(data['definition']!, _definitionMeta),
      );
    } else if (isInserting) {
      context.missing(_definitionMeta);
    }
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GlossaryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GlossaryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      term: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term'],
      )!,
      definition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition'],
      )!,
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_id'],
      )!,
    );
  }

  @override
  $GlossaryTable createAlias(String alias) {
    return $GlossaryTable(attachedDatabase, alias);
  }
}

class GlossaryRow extends DataClass implements Insertable<GlossaryRow> {
  final String id;
  final String term;
  final String definition;
  final String sectionId;
  const GlossaryRow({
    required this.id,
    required this.term,
    required this.definition,
    required this.sectionId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['term'] = Variable<String>(term);
    map['definition'] = Variable<String>(definition);
    map['section_id'] = Variable<String>(sectionId);
    return map;
  }

  GlossaryCompanion toCompanion(bool nullToAbsent) {
    return GlossaryCompanion(
      id: Value(id),
      term: Value(term),
      definition: Value(definition),
      sectionId: Value(sectionId),
    );
  }

  factory GlossaryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GlossaryRow(
      id: serializer.fromJson<String>(json['id']),
      term: serializer.fromJson<String>(json['term']),
      definition: serializer.fromJson<String>(json['definition']),
      sectionId: serializer.fromJson<String>(json['sectionId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'term': serializer.toJson<String>(term),
      'definition': serializer.toJson<String>(definition),
      'sectionId': serializer.toJson<String>(sectionId),
    };
  }

  GlossaryRow copyWith({
    String? id,
    String? term,
    String? definition,
    String? sectionId,
  }) => GlossaryRow(
    id: id ?? this.id,
    term: term ?? this.term,
    definition: definition ?? this.definition,
    sectionId: sectionId ?? this.sectionId,
  );
  GlossaryRow copyWithCompanion(GlossaryCompanion data) {
    return GlossaryRow(
      id: data.id.present ? data.id.value : this.id,
      term: data.term.present ? data.term.value : this.term,
      definition: data.definition.present
          ? data.definition.value
          : this.definition,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GlossaryRow(')
          ..write('id: $id, ')
          ..write('term: $term, ')
          ..write('definition: $definition, ')
          ..write('sectionId: $sectionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, term, definition, sectionId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GlossaryRow &&
          other.id == this.id &&
          other.term == this.term &&
          other.definition == this.definition &&
          other.sectionId == this.sectionId);
}

class GlossaryCompanion extends UpdateCompanion<GlossaryRow> {
  final Value<String> id;
  final Value<String> term;
  final Value<String> definition;
  final Value<String> sectionId;
  final Value<int> rowid;
  const GlossaryCompanion({
    this.id = const Value.absent(),
    this.term = const Value.absent(),
    this.definition = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GlossaryCompanion.insert({
    required String id,
    required String term,
    required String definition,
    required String sectionId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       term = Value(term),
       definition = Value(definition),
       sectionId = Value(sectionId);
  static Insertable<GlossaryRow> custom({
    Expression<String>? id,
    Expression<String>? term,
    Expression<String>? definition,
    Expression<String>? sectionId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (term != null) 'term': term,
      if (definition != null) 'definition': definition,
      if (sectionId != null) 'section_id': sectionId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GlossaryCompanion copyWith({
    Value<String>? id,
    Value<String>? term,
    Value<String>? definition,
    Value<String>? sectionId,
    Value<int>? rowid,
  }) {
    return GlossaryCompanion(
      id: id ?? this.id,
      term: term ?? this.term,
      definition: definition ?? this.definition,
      sectionId: sectionId ?? this.sectionId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (term.present) {
      map['term'] = Variable<String>(term.value);
    }
    if (definition.present) {
      map['definition'] = Variable<String>(definition.value);
    }
    if (sectionId.present) {
      map['section_id'] = Variable<String>(sectionId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GlossaryCompanion(')
          ..write('id: $id, ')
          ..write('term: $term, ')
          ..write('definition: $definition, ')
          ..write('sectionId: $sectionId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardStatesTable extends CardStates
    with TableInfo<$CardStatesTable, CardStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<double> intervalDays = GeneratedColumn<double>(
    'interval_days',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _easeFactorMeta = const VerificationMeta(
    'easeFactor',
  );
  @override
  late final GeneratedColumn<double> easeFactor = GeneratedColumn<double>(
    'ease_factor',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(2.5),
  );
  static const VerificationMeta _repetitionsMeta = const VerificationMeta(
    'repetitions',
  );
  @override
  late final GeneratedColumn<int> repetitions = GeneratedColumn<int>(
    'repetitions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastReviewedAtMeta = const VerificationMeta(
    'lastReviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReviewedAt =
      GeneratedColumn<DateTime>(
        'last_reviewed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _suspendedMeta = const VerificationMeta(
    'suspended',
  );
  @override
  late final GeneratedColumn<bool> suspended = GeneratedColumn<bool>(
    'suspended',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("suspended" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    cardId,
    state,
    dueAt,
    intervalDays,
    easeFactor,
    repetitions,
    lapses,
    lastReviewedAt,
    suspended,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('ease_factor')) {
      context.handle(
        _easeFactorMeta,
        easeFactor.isAcceptableOrUnknown(data['ease_factor']!, _easeFactorMeta),
      );
    }
    if (data.containsKey('repetitions')) {
      context.handle(
        _repetitionsMeta,
        repetitions.isAcceptableOrUnknown(
          data['repetitions']!,
          _repetitionsMeta,
        ),
      );
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
        _lastReviewedAtMeta,
        lastReviewedAt.isAcceptableOrUnknown(
          data['last_reviewed_at']!,
          _lastReviewedAtMeta,
        ),
      );
    }
    if (data.containsKey('suspended')) {
      context.handle(
        _suspendedMeta,
        suspended.isAcceptableOrUnknown(data['suspended']!, _suspendedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cardId};
  @override
  CardStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardStateRow(
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_id'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      ),
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}interval_days'],
      )!,
      easeFactor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ease_factor'],
      )!,
      repetitions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repetitions'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
      lastReviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_reviewed_at'],
      ),
      suspended: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}suspended'],
      )!,
    );
  }

  @override
  $CardStatesTable createAlias(String alias) {
    return $CardStatesTable(attachedDatabase, alias);
  }
}

class CardStateRow extends DataClass implements Insertable<CardStateRow> {
  final String cardId;
  final String state;
  final DateTime? dueAt;
  final double intervalDays;
  final double easeFactor;
  final int repetitions;
  final int lapses;
  final DateTime? lastReviewedAt;
  final bool suspended;
  const CardStateRow({
    required this.cardId,
    required this.state,
    this.dueAt,
    required this.intervalDays,
    required this.easeFactor,
    required this.repetitions,
    required this.lapses,
    this.lastReviewedAt,
    required this.suspended,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['card_id'] = Variable<String>(cardId);
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || dueAt != null) {
      map['due_at'] = Variable<DateTime>(dueAt);
    }
    map['interval_days'] = Variable<double>(intervalDays);
    map['ease_factor'] = Variable<double>(easeFactor);
    map['repetitions'] = Variable<int>(repetitions);
    map['lapses'] = Variable<int>(lapses);
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt);
    }
    map['suspended'] = Variable<bool>(suspended);
    return map;
  }

  CardStatesCompanion toCompanion(bool nullToAbsent) {
    return CardStatesCompanion(
      cardId: Value(cardId),
      state: Value(state),
      dueAt: dueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dueAt),
      intervalDays: Value(intervalDays),
      easeFactor: Value(easeFactor),
      repetitions: Value(repetitions),
      lapses: Value(lapses),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
      suspended: Value(suspended),
    );
  }

  factory CardStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardStateRow(
      cardId: serializer.fromJson<String>(json['cardId']),
      state: serializer.fromJson<String>(json['state']),
      dueAt: serializer.fromJson<DateTime?>(json['dueAt']),
      intervalDays: serializer.fromJson<double>(json['intervalDays']),
      easeFactor: serializer.fromJson<double>(json['easeFactor']),
      repetitions: serializer.fromJson<int>(json['repetitions']),
      lapses: serializer.fromJson<int>(json['lapses']),
      lastReviewedAt: serializer.fromJson<DateTime?>(json['lastReviewedAt']),
      suspended: serializer.fromJson<bool>(json['suspended']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cardId': serializer.toJson<String>(cardId),
      'state': serializer.toJson<String>(state),
      'dueAt': serializer.toJson<DateTime?>(dueAt),
      'intervalDays': serializer.toJson<double>(intervalDays),
      'easeFactor': serializer.toJson<double>(easeFactor),
      'repetitions': serializer.toJson<int>(repetitions),
      'lapses': serializer.toJson<int>(lapses),
      'lastReviewedAt': serializer.toJson<DateTime?>(lastReviewedAt),
      'suspended': serializer.toJson<bool>(suspended),
    };
  }

  CardStateRow copyWith({
    String? cardId,
    String? state,
    Value<DateTime?> dueAt = const Value.absent(),
    double? intervalDays,
    double? easeFactor,
    int? repetitions,
    int? lapses,
    Value<DateTime?> lastReviewedAt = const Value.absent(),
    bool? suspended,
  }) => CardStateRow(
    cardId: cardId ?? this.cardId,
    state: state ?? this.state,
    dueAt: dueAt.present ? dueAt.value : this.dueAt,
    intervalDays: intervalDays ?? this.intervalDays,
    easeFactor: easeFactor ?? this.easeFactor,
    repetitions: repetitions ?? this.repetitions,
    lapses: lapses ?? this.lapses,
    lastReviewedAt: lastReviewedAt.present
        ? lastReviewedAt.value
        : this.lastReviewedAt,
    suspended: suspended ?? this.suspended,
  );
  CardStateRow copyWithCompanion(CardStatesCompanion data) {
    return CardStateRow(
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      state: data.state.present ? data.state.value : this.state,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      easeFactor: data.easeFactor.present
          ? data.easeFactor.value
          : this.easeFactor,
      repetitions: data.repetitions.present
          ? data.repetitions.value
          : this.repetitions,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      suspended: data.suspended.present ? data.suspended.value : this.suspended,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardStateRow(')
          ..write('cardId: $cardId, ')
          ..write('state: $state, ')
          ..write('dueAt: $dueAt, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('repetitions: $repetitions, ')
          ..write('lapses: $lapses, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('suspended: $suspended')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    cardId,
    state,
    dueAt,
    intervalDays,
    easeFactor,
    repetitions,
    lapses,
    lastReviewedAt,
    suspended,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardStateRow &&
          other.cardId == this.cardId &&
          other.state == this.state &&
          other.dueAt == this.dueAt &&
          other.intervalDays == this.intervalDays &&
          other.easeFactor == this.easeFactor &&
          other.repetitions == this.repetitions &&
          other.lapses == this.lapses &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.suspended == this.suspended);
}

class CardStatesCompanion extends UpdateCompanion<CardStateRow> {
  final Value<String> cardId;
  final Value<String> state;
  final Value<DateTime?> dueAt;
  final Value<double> intervalDays;
  final Value<double> easeFactor;
  final Value<int> repetitions;
  final Value<int> lapses;
  final Value<DateTime?> lastReviewedAt;
  final Value<bool> suspended;
  final Value<int> rowid;
  const CardStatesCompanion({
    this.cardId = const Value.absent(),
    this.state = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.lapses = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.suspended = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardStatesCompanion.insert({
    required String cardId,
    required String state,
    this.dueAt = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.lapses = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.suspended = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : cardId = Value(cardId),
       state = Value(state);
  static Insertable<CardStateRow> custom({
    Expression<String>? cardId,
    Expression<String>? state,
    Expression<DateTime>? dueAt,
    Expression<double>? intervalDays,
    Expression<double>? easeFactor,
    Expression<int>? repetitions,
    Expression<int>? lapses,
    Expression<DateTime>? lastReviewedAt,
    Expression<bool>? suspended,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cardId != null) 'card_id': cardId,
      if (state != null) 'state': state,
      if (dueAt != null) 'due_at': dueAt,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (easeFactor != null) 'ease_factor': easeFactor,
      if (repetitions != null) 'repetitions': repetitions,
      if (lapses != null) 'lapses': lapses,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (suspended != null) 'suspended': suspended,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardStatesCompanion copyWith({
    Value<String>? cardId,
    Value<String>? state,
    Value<DateTime?>? dueAt,
    Value<double>? intervalDays,
    Value<double>? easeFactor,
    Value<int>? repetitions,
    Value<int>? lapses,
    Value<DateTime?>? lastReviewedAt,
    Value<bool>? suspended,
    Value<int>? rowid,
  }) {
    return CardStatesCompanion(
      cardId: cardId ?? this.cardId,
      state: state ?? this.state,
      dueAt: dueAt ?? this.dueAt,
      intervalDays: intervalDays ?? this.intervalDays,
      easeFactor: easeFactor ?? this.easeFactor,
      repetitions: repetitions ?? this.repetitions,
      lapses: lapses ?? this.lapses,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      suspended: suspended ?? this.suspended,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<double>(intervalDays.value);
    }
    if (easeFactor.present) {
      map['ease_factor'] = Variable<double>(easeFactor.value);
    }
    if (repetitions.present) {
      map['repetitions'] = Variable<int>(repetitions.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt.value);
    }
    if (suspended.present) {
      map['suspended'] = Variable<bool>(suspended.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardStatesCompanion(')
          ..write('cardId: $cardId, ')
          ..write('state: $state, ')
          ..write('dueAt: $dueAt, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('repetitions: $repetitions, ')
          ..write('lapses: $lapses, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('suspended: $suspended, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewLogTable extends ReviewLog
    with TableInfo<$ReviewLogTable, ReviewLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewLogTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reviewedAt = GeneratedColumn<DateTime>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<String> rating = GeneratedColumn<String>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prevIntervalMeta = const VerificationMeta(
    'prevInterval',
  );
  @override
  late final GeneratedColumn<double> prevInterval = GeneratedColumn<double>(
    'prev_interval',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _newIntervalMeta = const VerificationMeta(
    'newInterval',
  );
  @override
  late final GeneratedColumn<double> newInterval = GeneratedColumn<double>(
    'new_interval',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prevEaseMeta = const VerificationMeta(
    'prevEase',
  );
  @override
  late final GeneratedColumn<double> prevEase = GeneratedColumn<double>(
    'prev_ease',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _newEaseMeta = const VerificationMeta(
    'newEase',
  );
  @override
  late final GeneratedColumn<double> newEase = GeneratedColumn<double>(
    'new_ease',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prevStateMeta = const VerificationMeta(
    'prevState',
  );
  @override
  late final GeneratedColumn<String> prevState = GeneratedColumn<String>(
    'prev_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prevRepetitionsMeta = const VerificationMeta(
    'prevRepetitions',
  );
  @override
  late final GeneratedColumn<int> prevRepetitions = GeneratedColumn<int>(
    'prev_repetitions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prevLapsesMeta = const VerificationMeta(
    'prevLapses',
  );
  @override
  late final GeneratedColumn<int> prevLapses = GeneratedColumn<int>(
    'prev_lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prevDueAtMeta = const VerificationMeta(
    'prevDueAt',
  );
  @override
  late final GeneratedColumn<DateTime> prevDueAt = GeneratedColumn<DateTime>(
    'prev_due_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cardId,
    reviewedAt,
    rating,
    prevInterval,
    newInterval,
    prevEase,
    newEase,
    prevState,
    prevRepetitions,
    prevLapses,
    prevDueAt,
    durationMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('prev_interval')) {
      context.handle(
        _prevIntervalMeta,
        prevInterval.isAcceptableOrUnknown(
          data['prev_interval']!,
          _prevIntervalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_prevIntervalMeta);
    }
    if (data.containsKey('new_interval')) {
      context.handle(
        _newIntervalMeta,
        newInterval.isAcceptableOrUnknown(
          data['new_interval']!,
          _newIntervalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_newIntervalMeta);
    }
    if (data.containsKey('prev_ease')) {
      context.handle(
        _prevEaseMeta,
        prevEase.isAcceptableOrUnknown(data['prev_ease']!, _prevEaseMeta),
      );
    } else if (isInserting) {
      context.missing(_prevEaseMeta);
    }
    if (data.containsKey('new_ease')) {
      context.handle(
        _newEaseMeta,
        newEase.isAcceptableOrUnknown(data['new_ease']!, _newEaseMeta),
      );
    } else if (isInserting) {
      context.missing(_newEaseMeta);
    }
    if (data.containsKey('prev_state')) {
      context.handle(
        _prevStateMeta,
        prevState.isAcceptableOrUnknown(data['prev_state']!, _prevStateMeta),
      );
    } else if (isInserting) {
      context.missing(_prevStateMeta);
    }
    if (data.containsKey('prev_repetitions')) {
      context.handle(
        _prevRepetitionsMeta,
        prevRepetitions.isAcceptableOrUnknown(
          data['prev_repetitions']!,
          _prevRepetitionsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_prevRepetitionsMeta);
    }
    if (data.containsKey('prev_lapses')) {
      context.handle(
        _prevLapsesMeta,
        prevLapses.isAcceptableOrUnknown(data['prev_lapses']!, _prevLapsesMeta),
      );
    } else if (isInserting) {
      context.missing(_prevLapsesMeta);
    }
    if (data.containsKey('prev_due_at')) {
      context.handle(
        _prevDueAtMeta,
        prevDueAt.isAcceptableOrUnknown(data['prev_due_at']!, _prevDueAtMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_id'],
      )!,
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reviewed_at'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rating'],
      )!,
      prevInterval: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}prev_interval'],
      )!,
      newInterval: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}new_interval'],
      )!,
      prevEase: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}prev_ease'],
      )!,
      newEase: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}new_ease'],
      )!,
      prevState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prev_state'],
      )!,
      prevRepetitions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prev_repetitions'],
      )!,
      prevLapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prev_lapses'],
      )!,
      prevDueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}prev_due_at'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
    );
  }

  @override
  $ReviewLogTable createAlias(String alias) {
    return $ReviewLogTable(attachedDatabase, alias);
  }
}

class ReviewLogRow extends DataClass implements Insertable<ReviewLogRow> {
  final int id;
  final String cardId;
  final DateTime reviewedAt;
  final String rating;
  final double prevInterval;
  final double newInterval;
  final double prevEase;
  final double newEase;
  final String prevState;
  final int prevRepetitions;
  final int prevLapses;
  final DateTime? prevDueAt;
  final int durationMs;
  const ReviewLogRow({
    required this.id,
    required this.cardId,
    required this.reviewedAt,
    required this.rating,
    required this.prevInterval,
    required this.newInterval,
    required this.prevEase,
    required this.newEase,
    required this.prevState,
    required this.prevRepetitions,
    required this.prevLapses,
    this.prevDueAt,
    required this.durationMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['card_id'] = Variable<String>(cardId);
    map['reviewed_at'] = Variable<DateTime>(reviewedAt);
    map['rating'] = Variable<String>(rating);
    map['prev_interval'] = Variable<double>(prevInterval);
    map['new_interval'] = Variable<double>(newInterval);
    map['prev_ease'] = Variable<double>(prevEase);
    map['new_ease'] = Variable<double>(newEase);
    map['prev_state'] = Variable<String>(prevState);
    map['prev_repetitions'] = Variable<int>(prevRepetitions);
    map['prev_lapses'] = Variable<int>(prevLapses);
    if (!nullToAbsent || prevDueAt != null) {
      map['prev_due_at'] = Variable<DateTime>(prevDueAt);
    }
    map['duration_ms'] = Variable<int>(durationMs);
    return map;
  }

  ReviewLogCompanion toCompanion(bool nullToAbsent) {
    return ReviewLogCompanion(
      id: Value(id),
      cardId: Value(cardId),
      reviewedAt: Value(reviewedAt),
      rating: Value(rating),
      prevInterval: Value(prevInterval),
      newInterval: Value(newInterval),
      prevEase: Value(prevEase),
      newEase: Value(newEase),
      prevState: Value(prevState),
      prevRepetitions: Value(prevRepetitions),
      prevLapses: Value(prevLapses),
      prevDueAt: prevDueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(prevDueAt),
      durationMs: Value(durationMs),
    );
  }

  factory ReviewLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewLogRow(
      id: serializer.fromJson<int>(json['id']),
      cardId: serializer.fromJson<String>(json['cardId']),
      reviewedAt: serializer.fromJson<DateTime>(json['reviewedAt']),
      rating: serializer.fromJson<String>(json['rating']),
      prevInterval: serializer.fromJson<double>(json['prevInterval']),
      newInterval: serializer.fromJson<double>(json['newInterval']),
      prevEase: serializer.fromJson<double>(json['prevEase']),
      newEase: serializer.fromJson<double>(json['newEase']),
      prevState: serializer.fromJson<String>(json['prevState']),
      prevRepetitions: serializer.fromJson<int>(json['prevRepetitions']),
      prevLapses: serializer.fromJson<int>(json['prevLapses']),
      prevDueAt: serializer.fromJson<DateTime?>(json['prevDueAt']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cardId': serializer.toJson<String>(cardId),
      'reviewedAt': serializer.toJson<DateTime>(reviewedAt),
      'rating': serializer.toJson<String>(rating),
      'prevInterval': serializer.toJson<double>(prevInterval),
      'newInterval': serializer.toJson<double>(newInterval),
      'prevEase': serializer.toJson<double>(prevEase),
      'newEase': serializer.toJson<double>(newEase),
      'prevState': serializer.toJson<String>(prevState),
      'prevRepetitions': serializer.toJson<int>(prevRepetitions),
      'prevLapses': serializer.toJson<int>(prevLapses),
      'prevDueAt': serializer.toJson<DateTime?>(prevDueAt),
      'durationMs': serializer.toJson<int>(durationMs),
    };
  }

  ReviewLogRow copyWith({
    int? id,
    String? cardId,
    DateTime? reviewedAt,
    String? rating,
    double? prevInterval,
    double? newInterval,
    double? prevEase,
    double? newEase,
    String? prevState,
    int? prevRepetitions,
    int? prevLapses,
    Value<DateTime?> prevDueAt = const Value.absent(),
    int? durationMs,
  }) => ReviewLogRow(
    id: id ?? this.id,
    cardId: cardId ?? this.cardId,
    reviewedAt: reviewedAt ?? this.reviewedAt,
    rating: rating ?? this.rating,
    prevInterval: prevInterval ?? this.prevInterval,
    newInterval: newInterval ?? this.newInterval,
    prevEase: prevEase ?? this.prevEase,
    newEase: newEase ?? this.newEase,
    prevState: prevState ?? this.prevState,
    prevRepetitions: prevRepetitions ?? this.prevRepetitions,
    prevLapses: prevLapses ?? this.prevLapses,
    prevDueAt: prevDueAt.present ? prevDueAt.value : this.prevDueAt,
    durationMs: durationMs ?? this.durationMs,
  );
  ReviewLogRow copyWithCompanion(ReviewLogCompanion data) {
    return ReviewLogRow(
      id: data.id.present ? data.id.value : this.id,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
      rating: data.rating.present ? data.rating.value : this.rating,
      prevInterval: data.prevInterval.present
          ? data.prevInterval.value
          : this.prevInterval,
      newInterval: data.newInterval.present
          ? data.newInterval.value
          : this.newInterval,
      prevEase: data.prevEase.present ? data.prevEase.value : this.prevEase,
      newEase: data.newEase.present ? data.newEase.value : this.newEase,
      prevState: data.prevState.present ? data.prevState.value : this.prevState,
      prevRepetitions: data.prevRepetitions.present
          ? data.prevRepetitions.value
          : this.prevRepetitions,
      prevLapses: data.prevLapses.present
          ? data.prevLapses.value
          : this.prevLapses,
      prevDueAt: data.prevDueAt.present ? data.prevDueAt.value : this.prevDueAt,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogRow(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('rating: $rating, ')
          ..write('prevInterval: $prevInterval, ')
          ..write('newInterval: $newInterval, ')
          ..write('prevEase: $prevEase, ')
          ..write('newEase: $newEase, ')
          ..write('prevState: $prevState, ')
          ..write('prevRepetitions: $prevRepetitions, ')
          ..write('prevLapses: $prevLapses, ')
          ..write('prevDueAt: $prevDueAt, ')
          ..write('durationMs: $durationMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cardId,
    reviewedAt,
    rating,
    prevInterval,
    newInterval,
    prevEase,
    newEase,
    prevState,
    prevRepetitions,
    prevLapses,
    prevDueAt,
    durationMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewLogRow &&
          other.id == this.id &&
          other.cardId == this.cardId &&
          other.reviewedAt == this.reviewedAt &&
          other.rating == this.rating &&
          other.prevInterval == this.prevInterval &&
          other.newInterval == this.newInterval &&
          other.prevEase == this.prevEase &&
          other.newEase == this.newEase &&
          other.prevState == this.prevState &&
          other.prevRepetitions == this.prevRepetitions &&
          other.prevLapses == this.prevLapses &&
          other.prevDueAt == this.prevDueAt &&
          other.durationMs == this.durationMs);
}

class ReviewLogCompanion extends UpdateCompanion<ReviewLogRow> {
  final Value<int> id;
  final Value<String> cardId;
  final Value<DateTime> reviewedAt;
  final Value<String> rating;
  final Value<double> prevInterval;
  final Value<double> newInterval;
  final Value<double> prevEase;
  final Value<double> newEase;
  final Value<String> prevState;
  final Value<int> prevRepetitions;
  final Value<int> prevLapses;
  final Value<DateTime?> prevDueAt;
  final Value<int> durationMs;
  const ReviewLogCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.rating = const Value.absent(),
    this.prevInterval = const Value.absent(),
    this.newInterval = const Value.absent(),
    this.prevEase = const Value.absent(),
    this.newEase = const Value.absent(),
    this.prevState = const Value.absent(),
    this.prevRepetitions = const Value.absent(),
    this.prevLapses = const Value.absent(),
    this.prevDueAt = const Value.absent(),
    this.durationMs = const Value.absent(),
  });
  ReviewLogCompanion.insert({
    this.id = const Value.absent(),
    required String cardId,
    required DateTime reviewedAt,
    required String rating,
    required double prevInterval,
    required double newInterval,
    required double prevEase,
    required double newEase,
    required String prevState,
    required int prevRepetitions,
    required int prevLapses,
    this.prevDueAt = const Value.absent(),
    this.durationMs = const Value.absent(),
  }) : cardId = Value(cardId),
       reviewedAt = Value(reviewedAt),
       rating = Value(rating),
       prevInterval = Value(prevInterval),
       newInterval = Value(newInterval),
       prevEase = Value(prevEase),
       newEase = Value(newEase),
       prevState = Value(prevState),
       prevRepetitions = Value(prevRepetitions),
       prevLapses = Value(prevLapses);
  static Insertable<ReviewLogRow> custom({
    Expression<int>? id,
    Expression<String>? cardId,
    Expression<DateTime>? reviewedAt,
    Expression<String>? rating,
    Expression<double>? prevInterval,
    Expression<double>? newInterval,
    Expression<double>? prevEase,
    Expression<double>? newEase,
    Expression<String>? prevState,
    Expression<int>? prevRepetitions,
    Expression<int>? prevLapses,
    Expression<DateTime>? prevDueAt,
    Expression<int>? durationMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (rating != null) 'rating': rating,
      if (prevInterval != null) 'prev_interval': prevInterval,
      if (newInterval != null) 'new_interval': newInterval,
      if (prevEase != null) 'prev_ease': prevEase,
      if (newEase != null) 'new_ease': newEase,
      if (prevState != null) 'prev_state': prevState,
      if (prevRepetitions != null) 'prev_repetitions': prevRepetitions,
      if (prevLapses != null) 'prev_lapses': prevLapses,
      if (prevDueAt != null) 'prev_due_at': prevDueAt,
      if (durationMs != null) 'duration_ms': durationMs,
    });
  }

  ReviewLogCompanion copyWith({
    Value<int>? id,
    Value<String>? cardId,
    Value<DateTime>? reviewedAt,
    Value<String>? rating,
    Value<double>? prevInterval,
    Value<double>? newInterval,
    Value<double>? prevEase,
    Value<double>? newEase,
    Value<String>? prevState,
    Value<int>? prevRepetitions,
    Value<int>? prevLapses,
    Value<DateTime?>? prevDueAt,
    Value<int>? durationMs,
  }) {
    return ReviewLogCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      rating: rating ?? this.rating,
      prevInterval: prevInterval ?? this.prevInterval,
      newInterval: newInterval ?? this.newInterval,
      prevEase: prevEase ?? this.prevEase,
      newEase: newEase ?? this.newEase,
      prevState: prevState ?? this.prevState,
      prevRepetitions: prevRepetitions ?? this.prevRepetitions,
      prevLapses: prevLapses ?? this.prevLapses,
      prevDueAt: prevDueAt ?? this.prevDueAt,
      durationMs: durationMs ?? this.durationMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    if (rating.present) {
      map['rating'] = Variable<String>(rating.value);
    }
    if (prevInterval.present) {
      map['prev_interval'] = Variable<double>(prevInterval.value);
    }
    if (newInterval.present) {
      map['new_interval'] = Variable<double>(newInterval.value);
    }
    if (prevEase.present) {
      map['prev_ease'] = Variable<double>(prevEase.value);
    }
    if (newEase.present) {
      map['new_ease'] = Variable<double>(newEase.value);
    }
    if (prevState.present) {
      map['prev_state'] = Variable<String>(prevState.value);
    }
    if (prevRepetitions.present) {
      map['prev_repetitions'] = Variable<int>(prevRepetitions.value);
    }
    if (prevLapses.present) {
      map['prev_lapses'] = Variable<int>(prevLapses.value);
    }
    if (prevDueAt.present) {
      map['prev_due_at'] = Variable<DateTime>(prevDueAt.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('rating: $rating, ')
          ..write('prevInterval: $prevInterval, ')
          ..write('newInterval: $newInterval, ')
          ..write('prevEase: $prevEase, ')
          ..write('newEase: $newEase, ')
          ..write('prevState: $prevState, ')
          ..write('prevRepetitions: $prevRepetitions, ')
          ..write('prevLapses: $prevLapses, ')
          ..write('prevDueAt: $prevDueAt, ')
          ..write('durationMs: $durationMs')
          ..write(')'))
        .toString();
  }
}

class $SectionReadsTable extends SectionReads
    with TableInfo<$SectionReadsTable, SectionReadRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SectionReadsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  @override
  late final GeneratedColumn<String> sectionId = GeneratedColumn<String>(
    'section_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<DateTime> readAt = GeneratedColumn<DateTime>(
    'read_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
  @override
  List<GeneratedColumn> get $columns => [sectionId, readAt, source];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'section_reads';
  @override
  VerificationContext validateIntegrity(
    Insertable<SectionReadRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionIdMeta);
    }
    if (data.containsKey('read_at')) {
      context.handle(
        _readAtMeta,
        readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta),
      );
    } else if (isInserting) {
      context.missing(_readAtMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sectionId};
  @override
  SectionReadRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SectionReadRow(
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_id'],
      )!,
      readAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}read_at'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $SectionReadsTable createAlias(String alias) {
    return $SectionReadsTable(attachedDatabase, alias);
  }
}

class SectionReadRow extends DataClass implements Insertable<SectionReadRow> {
  final String sectionId;
  final DateTime readAt;
  final String source;
  const SectionReadRow({
    required this.sectionId,
    required this.readAt,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['section_id'] = Variable<String>(sectionId);
    map['read_at'] = Variable<DateTime>(readAt);
    map['source'] = Variable<String>(source);
    return map;
  }

  SectionReadsCompanion toCompanion(bool nullToAbsent) {
    return SectionReadsCompanion(
      sectionId: Value(sectionId),
      readAt: Value(readAt),
      source: Value(source),
    );
  }

  factory SectionReadRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SectionReadRow(
      sectionId: serializer.fromJson<String>(json['sectionId']),
      readAt: serializer.fromJson<DateTime>(json['readAt']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sectionId': serializer.toJson<String>(sectionId),
      'readAt': serializer.toJson<DateTime>(readAt),
      'source': serializer.toJson<String>(source),
    };
  }

  SectionReadRow copyWith({
    String? sectionId,
    DateTime? readAt,
    String? source,
  }) => SectionReadRow(
    sectionId: sectionId ?? this.sectionId,
    readAt: readAt ?? this.readAt,
    source: source ?? this.source,
  );
  SectionReadRow copyWithCompanion(SectionReadsCompanion data) {
    return SectionReadRow(
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SectionReadRow(')
          ..write('sectionId: $sectionId, ')
          ..write('readAt: $readAt, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sectionId, readAt, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SectionReadRow &&
          other.sectionId == this.sectionId &&
          other.readAt == this.readAt &&
          other.source == this.source);
}

class SectionReadsCompanion extends UpdateCompanion<SectionReadRow> {
  final Value<String> sectionId;
  final Value<DateTime> readAt;
  final Value<String> source;
  final Value<int> rowid;
  const SectionReadsCompanion({
    this.sectionId = const Value.absent(),
    this.readAt = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SectionReadsCompanion.insert({
    required String sectionId,
    required DateTime readAt,
    required String source,
    this.rowid = const Value.absent(),
  }) : sectionId = Value(sectionId),
       readAt = Value(readAt),
       source = Value(source);
  static Insertable<SectionReadRow> custom({
    Expression<String>? sectionId,
    Expression<DateTime>? readAt,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sectionId != null) 'section_id': sectionId,
      if (readAt != null) 'read_at': readAt,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SectionReadsCompanion copyWith({
    Value<String>? sectionId,
    Value<DateTime>? readAt,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return SectionReadsCompanion(
      sectionId: sectionId ?? this.sectionId,
      readAt: readAt ?? this.readAt,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sectionId.present) {
      map['section_id'] = Variable<String>(sectionId.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<DateTime>(readAt.value);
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
    return (StringBuffer('SectionReadsCompanion(')
          ..write('sectionId: $sectionId, ')
          ..write('readAt: $readAt, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TopicVisitsTable extends TopicVisits
    with TableInfo<$TopicVisitsTable, TopicVisitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TopicVisitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  @override
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  @override
  late final GeneratedColumn<String> sectionId = GeneratedColumn<String>(
    'section_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visitedAtMeta = const VerificationMeta(
    'visitedAt',
  );
  @override
  late final GeneratedColumn<DateTime> visitedAt = GeneratedColumn<DateTime>(
    'visited_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [topicId, sectionId, visitedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'topic_visits';
  @override
  VerificationContext validateIntegrity(
    Insertable<TopicVisitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_topicIdMeta);
    }
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    }
    if (data.containsKey('visited_at')) {
      context.handle(
        _visitedAtMeta,
        visitedAt.isAcceptableOrUnknown(data['visited_at']!, _visitedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_visitedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {topicId};
  @override
  TopicVisitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TopicVisitRow(
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      )!,
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_id'],
      ),
      visitedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}visited_at'],
      )!,
    );
  }

  @override
  $TopicVisitsTable createAlias(String alias) {
    return $TopicVisitsTable(attachedDatabase, alias);
  }
}

class TopicVisitRow extends DataClass implements Insertable<TopicVisitRow> {
  final String topicId;
  final String? sectionId;
  final DateTime visitedAt;
  const TopicVisitRow({
    required this.topicId,
    this.sectionId,
    required this.visitedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['topic_id'] = Variable<String>(topicId);
    if (!nullToAbsent || sectionId != null) {
      map['section_id'] = Variable<String>(sectionId);
    }
    map['visited_at'] = Variable<DateTime>(visitedAt);
    return map;
  }

  TopicVisitsCompanion toCompanion(bool nullToAbsent) {
    return TopicVisitsCompanion(
      topicId: Value(topicId),
      sectionId: sectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sectionId),
      visitedAt: Value(visitedAt),
    );
  }

  factory TopicVisitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TopicVisitRow(
      topicId: serializer.fromJson<String>(json['topicId']),
      sectionId: serializer.fromJson<String?>(json['sectionId']),
      visitedAt: serializer.fromJson<DateTime>(json['visitedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'topicId': serializer.toJson<String>(topicId),
      'sectionId': serializer.toJson<String?>(sectionId),
      'visitedAt': serializer.toJson<DateTime>(visitedAt),
    };
  }

  TopicVisitRow copyWith({
    String? topicId,
    Value<String?> sectionId = const Value.absent(),
    DateTime? visitedAt,
  }) => TopicVisitRow(
    topicId: topicId ?? this.topicId,
    sectionId: sectionId.present ? sectionId.value : this.sectionId,
    visitedAt: visitedAt ?? this.visitedAt,
  );
  TopicVisitRow copyWithCompanion(TopicVisitsCompanion data) {
    return TopicVisitRow(
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
      visitedAt: data.visitedAt.present ? data.visitedAt.value : this.visitedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TopicVisitRow(')
          ..write('topicId: $topicId, ')
          ..write('sectionId: $sectionId, ')
          ..write('visitedAt: $visitedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(topicId, sectionId, visitedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TopicVisitRow &&
          other.topicId == this.topicId &&
          other.sectionId == this.sectionId &&
          other.visitedAt == this.visitedAt);
}

class TopicVisitsCompanion extends UpdateCompanion<TopicVisitRow> {
  final Value<String> topicId;
  final Value<String?> sectionId;
  final Value<DateTime> visitedAt;
  final Value<int> rowid;
  const TopicVisitsCompanion({
    this.topicId = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.visitedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TopicVisitsCompanion.insert({
    required String topicId,
    this.sectionId = const Value.absent(),
    required DateTime visitedAt,
    this.rowid = const Value.absent(),
  }) : topicId = Value(topicId),
       visitedAt = Value(visitedAt);
  static Insertable<TopicVisitRow> custom({
    Expression<String>? topicId,
    Expression<String>? sectionId,
    Expression<DateTime>? visitedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (topicId != null) 'topic_id': topicId,
      if (sectionId != null) 'section_id': sectionId,
      if (visitedAt != null) 'visited_at': visitedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TopicVisitsCompanion copyWith({
    Value<String>? topicId,
    Value<String?>? sectionId,
    Value<DateTime>? visitedAt,
    Value<int>? rowid,
  }) {
    return TopicVisitsCompanion(
      topicId: topicId ?? this.topicId,
      sectionId: sectionId ?? this.sectionId,
      visitedAt: visitedAt ?? this.visitedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (sectionId.present) {
      map['section_id'] = Variable<String>(sectionId.value);
    }
    if (visitedAt.present) {
      map['visited_at'] = Variable<DateTime>(visitedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TopicVisitsCompanion(')
          ..write('topicId: $topicId, ')
          ..write('sectionId: $sectionId, ')
          ..write('visitedAt: $visitedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuizAttemptsTable extends QuizAttempts
    with TableInfo<$QuizAttemptsTable, QuizAttemptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuizAttemptsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  @override
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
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
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _answersJsonMeta = const VerificationMeta(
    'answersJson',
  );
  @override
  late final GeneratedColumn<String> answersJson = GeneratedColumn<String>(
    'answers_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    topicId,
    startedAt,
    completedAt,
    score,
    answersJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quiz_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuizAttemptRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_topicIdMeta);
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
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('answers_json')) {
      context.handle(
        _answersJsonMeta,
        answersJson.isAcceptableOrUnknown(
          data['answers_json']!,
          _answersJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuizAttemptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuizAttemptRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      )!,
      answersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answers_json'],
      )!,
    );
  }

  @override
  $QuizAttemptsTable createAlias(String alias) {
    return $QuizAttemptsTable(attachedDatabase, alias);
  }
}

class QuizAttemptRow extends DataClass implements Insertable<QuizAttemptRow> {
  final int id;
  final String topicId;
  final DateTime startedAt;
  final DateTime? completedAt;
  final double score;
  final String answersJson;
  const QuizAttemptRow({
    required this.id,
    required this.topicId,
    required this.startedAt,
    this.completedAt,
    required this.score,
    required this.answersJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['topic_id'] = Variable<String>(topicId);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['score'] = Variable<double>(score);
    map['answers_json'] = Variable<String>(answersJson);
    return map;
  }

  QuizAttemptsCompanion toCompanion(bool nullToAbsent) {
    return QuizAttemptsCompanion(
      id: Value(id),
      topicId: Value(topicId),
      startedAt: Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      score: Value(score),
      answersJson: Value(answersJson),
    );
  }

  factory QuizAttemptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuizAttemptRow(
      id: serializer.fromJson<int>(json['id']),
      topicId: serializer.fromJson<String>(json['topicId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      score: serializer.fromJson<double>(json['score']),
      answersJson: serializer.fromJson<String>(json['answersJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'topicId': serializer.toJson<String>(topicId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'score': serializer.toJson<double>(score),
      'answersJson': serializer.toJson<String>(answersJson),
    };
  }

  QuizAttemptRow copyWith({
    int? id,
    String? topicId,
    DateTime? startedAt,
    Value<DateTime?> completedAt = const Value.absent(),
    double? score,
    String? answersJson,
  }) => QuizAttemptRow(
    id: id ?? this.id,
    topicId: topicId ?? this.topicId,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    score: score ?? this.score,
    answersJson: answersJson ?? this.answersJson,
  );
  QuizAttemptRow copyWithCompanion(QuizAttemptsCompanion data) {
    return QuizAttemptRow(
      id: data.id.present ? data.id.value : this.id,
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      score: data.score.present ? data.score.value : this.score,
      answersJson: data.answersJson.present
          ? data.answersJson.value
          : this.answersJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuizAttemptRow(')
          ..write('id: $id, ')
          ..write('topicId: $topicId, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('score: $score, ')
          ..write('answersJson: $answersJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, topicId, startedAt, completedAt, score, answersJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuizAttemptRow &&
          other.id == this.id &&
          other.topicId == this.topicId &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.score == this.score &&
          other.answersJson == this.answersJson);
}

class QuizAttemptsCompanion extends UpdateCompanion<QuizAttemptRow> {
  final Value<int> id;
  final Value<String> topicId;
  final Value<DateTime> startedAt;
  final Value<DateTime?> completedAt;
  final Value<double> score;
  final Value<String> answersJson;
  const QuizAttemptsCompanion({
    this.id = const Value.absent(),
    this.topicId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.score = const Value.absent(),
    this.answersJson = const Value.absent(),
  });
  QuizAttemptsCompanion.insert({
    this.id = const Value.absent(),
    required String topicId,
    required DateTime startedAt,
    this.completedAt = const Value.absent(),
    this.score = const Value.absent(),
    this.answersJson = const Value.absent(),
  }) : topicId = Value(topicId),
       startedAt = Value(startedAt);
  static Insertable<QuizAttemptRow> custom({
    Expression<int>? id,
    Expression<String>? topicId,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<double>? score,
    Expression<String>? answersJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (topicId != null) 'topic_id': topicId,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (score != null) 'score': score,
      if (answersJson != null) 'answers_json': answersJson,
    });
  }

  QuizAttemptsCompanion copyWith({
    Value<int>? id,
    Value<String>? topicId,
    Value<DateTime>? startedAt,
    Value<DateTime?>? completedAt,
    Value<double>? score,
    Value<String>? answersJson,
  }) {
    return QuizAttemptsCompanion(
      id: id ?? this.id,
      topicId: topicId ?? this.topicId,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      score: score ?? this.score,
      answersJson: answersJson ?? this.answersJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (answersJson.present) {
      map['answers_json'] = Variable<String>(answersJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuizAttemptsCompanion(')
          ..write('id: $id, ')
          ..write('topicId: $topicId, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('score: $score, ')
          ..write('answersJson: $answersJson')
          ..write(')'))
        .toString();
  }
}

class $ExerciseProgressTable extends ExerciseProgress
    with TableInfo<$ExerciseProgressTable, ExerciseProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseProgressTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepNotesJsonMeta = const VerificationMeta(
    'stepNotesJson',
  );
  @override
  late final GeneratedColumn<String> stepNotesJson = GeneratedColumn<String>(
    'step_notes_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _revealedStepsJsonMeta = const VerificationMeta(
    'revealedStepsJson',
  );
  @override
  late final GeneratedColumn<String> revealedStepsJson =
      GeneratedColumn<String>(
        'revealed_steps_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _selfRatingMeta = const VerificationMeta(
    'selfRating',
  );
  @override
  late final GeneratedColumn<int> selfRating = GeneratedColumn<int>(
    'self_rating',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
    exerciseId,
    status,
    stepNotesJson,
    revealedStepsJson,
    selfRating,
    completedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseProgressRow> instance, {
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
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('step_notes_json')) {
      context.handle(
        _stepNotesJsonMeta,
        stepNotesJson.isAcceptableOrUnknown(
          data['step_notes_json']!,
          _stepNotesJsonMeta,
        ),
      );
    }
    if (data.containsKey('revealed_steps_json')) {
      context.handle(
        _revealedStepsJsonMeta,
        revealedStepsJson.isAcceptableOrUnknown(
          data['revealed_steps_json']!,
          _revealedStepsJsonMeta,
        ),
      );
    }
    if (data.containsKey('self_rating')) {
      context.handle(
        _selfRatingMeta,
        selfRating.isAcceptableOrUnknown(data['self_rating']!, _selfRatingMeta),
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
  Set<GeneratedColumn> get $primaryKey => {exerciseId};
  @override
  ExerciseProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseProgressRow(
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      stepNotesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}step_notes_json'],
      )!,
      revealedStepsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revealed_steps_json'],
      )!,
      selfRating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}self_rating'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ExerciseProgressTable createAlias(String alias) {
    return $ExerciseProgressTable(attachedDatabase, alias);
  }
}

class ExerciseProgressRow extends DataClass
    implements Insertable<ExerciseProgressRow> {
  final String exerciseId;
  final String status;
  final String stepNotesJson;
  final String revealedStepsJson;
  final int? selfRating;
  final DateTime? completedAt;
  final DateTime updatedAt;
  const ExerciseProgressRow({
    required this.exerciseId,
    required this.status,
    required this.stepNotesJson,
    required this.revealedStepsJson,
    this.selfRating,
    this.completedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exercise_id'] = Variable<String>(exerciseId);
    map['status'] = Variable<String>(status);
    map['step_notes_json'] = Variable<String>(stepNotesJson);
    map['revealed_steps_json'] = Variable<String>(revealedStepsJson);
    if (!nullToAbsent || selfRating != null) {
      map['self_rating'] = Variable<int>(selfRating);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ExerciseProgressCompanion toCompanion(bool nullToAbsent) {
    return ExerciseProgressCompanion(
      exerciseId: Value(exerciseId),
      status: Value(status),
      stepNotesJson: Value(stepNotesJson),
      revealedStepsJson: Value(revealedStepsJson),
      selfRating: selfRating == null && nullToAbsent
          ? const Value.absent()
          : Value(selfRating),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ExerciseProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseProgressRow(
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      status: serializer.fromJson<String>(json['status']),
      stepNotesJson: serializer.fromJson<String>(json['stepNotesJson']),
      revealedStepsJson: serializer.fromJson<String>(json['revealedStepsJson']),
      selfRating: serializer.fromJson<int?>(json['selfRating']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'exerciseId': serializer.toJson<String>(exerciseId),
      'status': serializer.toJson<String>(status),
      'stepNotesJson': serializer.toJson<String>(stepNotesJson),
      'revealedStepsJson': serializer.toJson<String>(revealedStepsJson),
      'selfRating': serializer.toJson<int?>(selfRating),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ExerciseProgressRow copyWith({
    String? exerciseId,
    String? status,
    String? stepNotesJson,
    String? revealedStepsJson,
    Value<int?> selfRating = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
    DateTime? updatedAt,
  }) => ExerciseProgressRow(
    exerciseId: exerciseId ?? this.exerciseId,
    status: status ?? this.status,
    stepNotesJson: stepNotesJson ?? this.stepNotesJson,
    revealedStepsJson: revealedStepsJson ?? this.revealedStepsJson,
    selfRating: selfRating.present ? selfRating.value : this.selfRating,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ExerciseProgressRow copyWithCompanion(ExerciseProgressCompanion data) {
    return ExerciseProgressRow(
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      status: data.status.present ? data.status.value : this.status,
      stepNotesJson: data.stepNotesJson.present
          ? data.stepNotesJson.value
          : this.stepNotesJson,
      revealedStepsJson: data.revealedStepsJson.present
          ? data.revealedStepsJson.value
          : this.revealedStepsJson,
      selfRating: data.selfRating.present
          ? data.selfRating.value
          : this.selfRating,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseProgressRow(')
          ..write('exerciseId: $exerciseId, ')
          ..write('status: $status, ')
          ..write('stepNotesJson: $stepNotesJson, ')
          ..write('revealedStepsJson: $revealedStepsJson, ')
          ..write('selfRating: $selfRating, ')
          ..write('completedAt: $completedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    exerciseId,
    status,
    stepNotesJson,
    revealedStepsJson,
    selfRating,
    completedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseProgressRow &&
          other.exerciseId == this.exerciseId &&
          other.status == this.status &&
          other.stepNotesJson == this.stepNotesJson &&
          other.revealedStepsJson == this.revealedStepsJson &&
          other.selfRating == this.selfRating &&
          other.completedAt == this.completedAt &&
          other.updatedAt == this.updatedAt);
}

class ExerciseProgressCompanion extends UpdateCompanion<ExerciseProgressRow> {
  final Value<String> exerciseId;
  final Value<String> status;
  final Value<String> stepNotesJson;
  final Value<String> revealedStepsJson;
  final Value<int?> selfRating;
  final Value<DateTime?> completedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ExerciseProgressCompanion({
    this.exerciseId = const Value.absent(),
    this.status = const Value.absent(),
    this.stepNotesJson = const Value.absent(),
    this.revealedStepsJson = const Value.absent(),
    this.selfRating = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExerciseProgressCompanion.insert({
    required String exerciseId,
    required String status,
    this.stepNotesJson = const Value.absent(),
    this.revealedStepsJson = const Value.absent(),
    this.selfRating = const Value.absent(),
    this.completedAt = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : exerciseId = Value(exerciseId),
       status = Value(status),
       updatedAt = Value(updatedAt);
  static Insertable<ExerciseProgressRow> custom({
    Expression<String>? exerciseId,
    Expression<String>? status,
    Expression<String>? stepNotesJson,
    Expression<String>? revealedStepsJson,
    Expression<int>? selfRating,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (status != null) 'status': status,
      if (stepNotesJson != null) 'step_notes_json': stepNotesJson,
      if (revealedStepsJson != null) 'revealed_steps_json': revealedStepsJson,
      if (selfRating != null) 'self_rating': selfRating,
      if (completedAt != null) 'completed_at': completedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExerciseProgressCompanion copyWith({
    Value<String>? exerciseId,
    Value<String>? status,
    Value<String>? stepNotesJson,
    Value<String>? revealedStepsJson,
    Value<int?>? selfRating,
    Value<DateTime?>? completedAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ExerciseProgressCompanion(
      exerciseId: exerciseId ?? this.exerciseId,
      status: status ?? this.status,
      stepNotesJson: stepNotesJson ?? this.stepNotesJson,
      revealedStepsJson: revealedStepsJson ?? this.revealedStepsJson,
      selfRating: selfRating ?? this.selfRating,
      completedAt: completedAt ?? this.completedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (stepNotesJson.present) {
      map['step_notes_json'] = Variable<String>(stepNotesJson.value);
    }
    if (revealedStepsJson.present) {
      map['revealed_steps_json'] = Variable<String>(revealedStepsJson.value);
    }
    if (selfRating.present) {
      map['self_rating'] = Variable<int>(selfRating.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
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
    return (StringBuffer('ExerciseProgressCompanion(')
          ..write('exerciseId: $exerciseId, ')
          ..write('status: $status, ')
          ..write('stepNotesJson: $stepNotesJson, ')
          ..write('revealedStepsJson: $revealedStepsJson, ')
          ..write('selfRating: $selfRating, ')
          ..write('completedAt: $completedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookmarksTable extends Bookmarks
    with TableInfo<$BookmarksTable, BookmarkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _targetTypeMeta = const VerificationMeta(
    'targetType',
  );
  @override
  late final GeneratedColumn<String> targetType = GeneratedColumn<String>(
    'target_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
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
  List<GeneratedColumn> get $columns => [id, targetType, targetId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookmarkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('target_type')) {
      context.handle(
        _targetTypeMeta,
        targetType.isAcceptableOrUnknown(data['target_type']!, _targetTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_targetTypeMeta);
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_targetIdMeta);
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {targetType, targetId},
  ];
  @override
  BookmarkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookmarkRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      targetType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_type'],
      )!,
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class BookmarkRow extends DataClass implements Insertable<BookmarkRow> {
  final int id;
  final String targetType;
  final String targetId;
  final DateTime createdAt;
  const BookmarkRow({
    required this.id,
    required this.targetType,
    required this.targetId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['target_type'] = Variable<String>(targetType);
    map['target_id'] = Variable<String>(targetId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      id: Value(id),
      targetType: Value(targetType),
      targetId: Value(targetId),
      createdAt: Value(createdAt),
    );
  }

  factory BookmarkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookmarkRow(
      id: serializer.fromJson<int>(json['id']),
      targetType: serializer.fromJson<String>(json['targetType']),
      targetId: serializer.fromJson<String>(json['targetId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'targetType': serializer.toJson<String>(targetType),
      'targetId': serializer.toJson<String>(targetId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BookmarkRow copyWith({
    int? id,
    String? targetType,
    String? targetId,
    DateTime? createdAt,
  }) => BookmarkRow(
    id: id ?? this.id,
    targetType: targetType ?? this.targetType,
    targetId: targetId ?? this.targetId,
    createdAt: createdAt ?? this.createdAt,
  );
  BookmarkRow copyWithCompanion(BookmarksCompanion data) {
    return BookmarkRow(
      id: data.id.present ? data.id.value : this.id,
      targetType: data.targetType.present
          ? data.targetType.value
          : this.targetType,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookmarkRow(')
          ..write('id: $id, ')
          ..write('targetType: $targetType, ')
          ..write('targetId: $targetId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, targetType, targetId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookmarkRow &&
          other.id == this.id &&
          other.targetType == this.targetType &&
          other.targetId == this.targetId &&
          other.createdAt == this.createdAt);
}

class BookmarksCompanion extends UpdateCompanion<BookmarkRow> {
  final Value<int> id;
  final Value<String> targetType;
  final Value<String> targetId;
  final Value<DateTime> createdAt;
  const BookmarksCompanion({
    this.id = const Value.absent(),
    this.targetType = const Value.absent(),
    this.targetId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BookmarksCompanion.insert({
    this.id = const Value.absent(),
    required String targetType,
    required String targetId,
    required DateTime createdAt,
  }) : targetType = Value(targetType),
       targetId = Value(targetId),
       createdAt = Value(createdAt);
  static Insertable<BookmarkRow> custom({
    Expression<int>? id,
    Expression<String>? targetType,
    Expression<String>? targetId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (targetType != null) 'target_type': targetType,
      if (targetId != null) 'target_id': targetId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BookmarksCompanion copyWith({
    Value<int>? id,
    Value<String>? targetType,
    Value<String>? targetId,
    Value<DateTime>? createdAt,
  }) {
    return BookmarksCompanion(
      id: id ?? this.id,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (targetType.present) {
      map['target_type'] = Variable<String>(targetType.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('id: $id, ')
          ..write('targetType: $targetType, ')
          ..write('targetId: $targetId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $DailyActivityTable extends DailyActivity
    with TableInfo<$DailyActivityTable, DailyActivityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyActivityTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewsMeta = const VerificationMeta(
    'reviews',
  );
  @override
  late final GeneratedColumn<int> reviews = GeneratedColumn<int>(
    'reviews',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _newCardsMeta = const VerificationMeta(
    'newCards',
  );
  @override
  late final GeneratedColumn<int> newCards = GeneratedColumn<int>(
    'new_cards',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sectionsReadMeta = const VerificationMeta(
    'sectionsRead',
  );
  @override
  late final GeneratedColumn<int> sectionsRead = GeneratedColumn<int>(
    'sections_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _quizAnswersMeta = const VerificationMeta(
    'quizAnswers',
  );
  @override
  late final GeneratedColumn<int> quizAnswers = GeneratedColumn<int>(
    'quiz_answers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _exercisesCompletedMeta =
      const VerificationMeta('exercisesCompleted');
  @override
  late final GeneratedColumn<int> exercisesCompleted = GeneratedColumn<int>(
    'exercises_completed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _studySecondsMeta = const VerificationMeta(
    'studySeconds',
  );
  @override
  late final GeneratedColumn<int> studySeconds = GeneratedColumn<int>(
    'study_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    day,
    reviews,
    newCards,
    sectionsRead,
    quizAnswers,
    exercisesCompleted,
    studySeconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_activity';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyActivityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('reviews')) {
      context.handle(
        _reviewsMeta,
        reviews.isAcceptableOrUnknown(data['reviews']!, _reviewsMeta),
      );
    }
    if (data.containsKey('new_cards')) {
      context.handle(
        _newCardsMeta,
        newCards.isAcceptableOrUnknown(data['new_cards']!, _newCardsMeta),
      );
    }
    if (data.containsKey('sections_read')) {
      context.handle(
        _sectionsReadMeta,
        sectionsRead.isAcceptableOrUnknown(
          data['sections_read']!,
          _sectionsReadMeta,
        ),
      );
    }
    if (data.containsKey('quiz_answers')) {
      context.handle(
        _quizAnswersMeta,
        quizAnswers.isAcceptableOrUnknown(
          data['quiz_answers']!,
          _quizAnswersMeta,
        ),
      );
    }
    if (data.containsKey('exercises_completed')) {
      context.handle(
        _exercisesCompletedMeta,
        exercisesCompleted.isAcceptableOrUnknown(
          data['exercises_completed']!,
          _exercisesCompletedMeta,
        ),
      );
    }
    if (data.containsKey('study_seconds')) {
      context.handle(
        _studySecondsMeta,
        studySeconds.isAcceptableOrUnknown(
          data['study_seconds']!,
          _studySecondsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  DailyActivityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyActivityRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      reviews: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reviews'],
      )!,
      newCards: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_cards'],
      )!,
      sectionsRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sections_read'],
      )!,
      quizAnswers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quiz_answers'],
      )!,
      exercisesCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercises_completed'],
      )!,
      studySeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}study_seconds'],
      )!,
    );
  }

  @override
  $DailyActivityTable createAlias(String alias) {
    return $DailyActivityTable(attachedDatabase, alias);
  }
}

class DailyActivityRow extends DataClass
    implements Insertable<DailyActivityRow> {
  final String day;
  final int reviews;
  final int newCards;
  final int sectionsRead;
  final int quizAnswers;
  final int exercisesCompleted;
  final int studySeconds;
  const DailyActivityRow({
    required this.day,
    required this.reviews,
    required this.newCards,
    required this.sectionsRead,
    required this.quizAnswers,
    required this.exercisesCompleted,
    required this.studySeconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['reviews'] = Variable<int>(reviews);
    map['new_cards'] = Variable<int>(newCards);
    map['sections_read'] = Variable<int>(sectionsRead);
    map['quiz_answers'] = Variable<int>(quizAnswers);
    map['exercises_completed'] = Variable<int>(exercisesCompleted);
    map['study_seconds'] = Variable<int>(studySeconds);
    return map;
  }

  DailyActivityCompanion toCompanion(bool nullToAbsent) {
    return DailyActivityCompanion(
      day: Value(day),
      reviews: Value(reviews),
      newCards: Value(newCards),
      sectionsRead: Value(sectionsRead),
      quizAnswers: Value(quizAnswers),
      exercisesCompleted: Value(exercisesCompleted),
      studySeconds: Value(studySeconds),
    );
  }

  factory DailyActivityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyActivityRow(
      day: serializer.fromJson<String>(json['day']),
      reviews: serializer.fromJson<int>(json['reviews']),
      newCards: serializer.fromJson<int>(json['newCards']),
      sectionsRead: serializer.fromJson<int>(json['sectionsRead']),
      quizAnswers: serializer.fromJson<int>(json['quizAnswers']),
      exercisesCompleted: serializer.fromJson<int>(json['exercisesCompleted']),
      studySeconds: serializer.fromJson<int>(json['studySeconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'reviews': serializer.toJson<int>(reviews),
      'newCards': serializer.toJson<int>(newCards),
      'sectionsRead': serializer.toJson<int>(sectionsRead),
      'quizAnswers': serializer.toJson<int>(quizAnswers),
      'exercisesCompleted': serializer.toJson<int>(exercisesCompleted),
      'studySeconds': serializer.toJson<int>(studySeconds),
    };
  }

  DailyActivityRow copyWith({
    String? day,
    int? reviews,
    int? newCards,
    int? sectionsRead,
    int? quizAnswers,
    int? exercisesCompleted,
    int? studySeconds,
  }) => DailyActivityRow(
    day: day ?? this.day,
    reviews: reviews ?? this.reviews,
    newCards: newCards ?? this.newCards,
    sectionsRead: sectionsRead ?? this.sectionsRead,
    quizAnswers: quizAnswers ?? this.quizAnswers,
    exercisesCompleted: exercisesCompleted ?? this.exercisesCompleted,
    studySeconds: studySeconds ?? this.studySeconds,
  );
  DailyActivityRow copyWithCompanion(DailyActivityCompanion data) {
    return DailyActivityRow(
      day: data.day.present ? data.day.value : this.day,
      reviews: data.reviews.present ? data.reviews.value : this.reviews,
      newCards: data.newCards.present ? data.newCards.value : this.newCards,
      sectionsRead: data.sectionsRead.present
          ? data.sectionsRead.value
          : this.sectionsRead,
      quizAnswers: data.quizAnswers.present
          ? data.quizAnswers.value
          : this.quizAnswers,
      exercisesCompleted: data.exercisesCompleted.present
          ? data.exercisesCompleted.value
          : this.exercisesCompleted,
      studySeconds: data.studySeconds.present
          ? data.studySeconds.value
          : this.studySeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyActivityRow(')
          ..write('day: $day, ')
          ..write('reviews: $reviews, ')
          ..write('newCards: $newCards, ')
          ..write('sectionsRead: $sectionsRead, ')
          ..write('quizAnswers: $quizAnswers, ')
          ..write('exercisesCompleted: $exercisesCompleted, ')
          ..write('studySeconds: $studySeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    day,
    reviews,
    newCards,
    sectionsRead,
    quizAnswers,
    exercisesCompleted,
    studySeconds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyActivityRow &&
          other.day == this.day &&
          other.reviews == this.reviews &&
          other.newCards == this.newCards &&
          other.sectionsRead == this.sectionsRead &&
          other.quizAnswers == this.quizAnswers &&
          other.exercisesCompleted == this.exercisesCompleted &&
          other.studySeconds == this.studySeconds);
}

class DailyActivityCompanion extends UpdateCompanion<DailyActivityRow> {
  final Value<String> day;
  final Value<int> reviews;
  final Value<int> newCards;
  final Value<int> sectionsRead;
  final Value<int> quizAnswers;
  final Value<int> exercisesCompleted;
  final Value<int> studySeconds;
  final Value<int> rowid;
  const DailyActivityCompanion({
    this.day = const Value.absent(),
    this.reviews = const Value.absent(),
    this.newCards = const Value.absent(),
    this.sectionsRead = const Value.absent(),
    this.quizAnswers = const Value.absent(),
    this.exercisesCompleted = const Value.absent(),
    this.studySeconds = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyActivityCompanion.insert({
    required String day,
    this.reviews = const Value.absent(),
    this.newCards = const Value.absent(),
    this.sectionsRead = const Value.absent(),
    this.quizAnswers = const Value.absent(),
    this.exercisesCompleted = const Value.absent(),
    this.studySeconds = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day);
  static Insertable<DailyActivityRow> custom({
    Expression<String>? day,
    Expression<int>? reviews,
    Expression<int>? newCards,
    Expression<int>? sectionsRead,
    Expression<int>? quizAnswers,
    Expression<int>? exercisesCompleted,
    Expression<int>? studySeconds,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (reviews != null) 'reviews': reviews,
      if (newCards != null) 'new_cards': newCards,
      if (sectionsRead != null) 'sections_read': sectionsRead,
      if (quizAnswers != null) 'quiz_answers': quizAnswers,
      if (exercisesCompleted != null) 'exercises_completed': exercisesCompleted,
      if (studySeconds != null) 'study_seconds': studySeconds,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyActivityCompanion copyWith({
    Value<String>? day,
    Value<int>? reviews,
    Value<int>? newCards,
    Value<int>? sectionsRead,
    Value<int>? quizAnswers,
    Value<int>? exercisesCompleted,
    Value<int>? studySeconds,
    Value<int>? rowid,
  }) {
    return DailyActivityCompanion(
      day: day ?? this.day,
      reviews: reviews ?? this.reviews,
      newCards: newCards ?? this.newCards,
      sectionsRead: sectionsRead ?? this.sectionsRead,
      quizAnswers: quizAnswers ?? this.quizAnswers,
      exercisesCompleted: exercisesCompleted ?? this.exercisesCompleted,
      studySeconds: studySeconds ?? this.studySeconds,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (reviews.present) {
      map['reviews'] = Variable<int>(reviews.value);
    }
    if (newCards.present) {
      map['new_cards'] = Variable<int>(newCards.value);
    }
    if (sectionsRead.present) {
      map['sections_read'] = Variable<int>(sectionsRead.value);
    }
    if (quizAnswers.present) {
      map['quiz_answers'] = Variable<int>(quizAnswers.value);
    }
    if (exercisesCompleted.present) {
      map['exercises_completed'] = Variable<int>(exercisesCompleted.value);
    }
    if (studySeconds.present) {
      map['study_seconds'] = Variable<int>(studySeconds.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyActivityCompanion(')
          ..write('day: $day, ')
          ..write('reviews: $reviews, ')
          ..write('newCards: $newCards, ')
          ..write('sectionsRead: $sectionsRead, ')
          ..write('quizAnswers: $quizAnswers, ')
          ..write('exercisesCompleted: $exercisesCompleted, ')
          ..write('studySeconds: $studySeconds, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecentSearchesTable extends RecentSearches
    with TableInfo<$RecentSearchesTable, RecentSearchRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecentSearchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _queryMeta = const VerificationMeta('query');
  @override
  late final GeneratedColumn<String> query = GeneratedColumn<String>(
    'query',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
    'last_used_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [query, lastUsedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recent_searches';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecentSearchRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('query')) {
      context.handle(
        _queryMeta,
        query.isAcceptableOrUnknown(data['query']!, _queryMeta),
      );
    } else if (isInserting) {
      context.missing(_queryMeta);
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastUsedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {query};
  @override
  RecentSearchRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecentSearchRow(
      query: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}query'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_used_at'],
      )!,
    );
  }

  @override
  $RecentSearchesTable createAlias(String alias) {
    return $RecentSearchesTable(attachedDatabase, alias);
  }
}

class RecentSearchRow extends DataClass implements Insertable<RecentSearchRow> {
  final String query;
  final DateTime lastUsedAt;
  const RecentSearchRow({required this.query, required this.lastUsedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['query'] = Variable<String>(query);
    map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    return map;
  }

  RecentSearchesCompanion toCompanion(bool nullToAbsent) {
    return RecentSearchesCompanion(
      query: Value(query),
      lastUsedAt: Value(lastUsedAt),
    );
  }

  factory RecentSearchRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecentSearchRow(
      query: serializer.fromJson<String>(json['query']),
      lastUsedAt: serializer.fromJson<DateTime>(json['lastUsedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'query': serializer.toJson<String>(query),
      'lastUsedAt': serializer.toJson<DateTime>(lastUsedAt),
    };
  }

  RecentSearchRow copyWith({String? query, DateTime? lastUsedAt}) =>
      RecentSearchRow(
        query: query ?? this.query,
        lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      );
  RecentSearchRow copyWithCompanion(RecentSearchesCompanion data) {
    return RecentSearchRow(
      query: data.query.present ? data.query.value : this.query,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecentSearchRow(')
          ..write('query: $query, ')
          ..write('lastUsedAt: $lastUsedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(query, lastUsedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecentSearchRow &&
          other.query == this.query &&
          other.lastUsedAt == this.lastUsedAt);
}

class RecentSearchesCompanion extends UpdateCompanion<RecentSearchRow> {
  final Value<String> query;
  final Value<DateTime> lastUsedAt;
  final Value<int> rowid;
  const RecentSearchesCompanion({
    this.query = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecentSearchesCompanion.insert({
    required String query,
    required DateTime lastUsedAt,
    this.rowid = const Value.absent(),
  }) : query = Value(query),
       lastUsedAt = Value(lastUsedAt);
  static Insertable<RecentSearchRow> custom({
    Expression<String>? query,
    Expression<DateTime>? lastUsedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (query != null) 'query': query,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecentSearchesCompanion copyWith({
    Value<String>? query,
    Value<DateTime>? lastUsedAt,
    Value<int>? rowid,
  }) {
    return RecentSearchesCompanion(
      query: query ?? this.query,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (query.present) {
      map['query'] = Variable<String>(query.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecentSearchesCompanion(')
          ..write('query: $query, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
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
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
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

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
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
  SettingRow copyWithCompanion(SettingsCompanion data) {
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

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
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

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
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
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnalyticsQueueTable extends AnalyticsQueue
    with TableInfo<$AnalyticsQueueTable, AnalyticsEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnalyticsQueueTable(this.attachedDatabase, [this._alias]);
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _propsJsonMeta = const VerificationMeta(
    'propsJson',
  );
  @override
  late final GeneratedColumn<String> propsJson = GeneratedColumn<String>(
    'props_json',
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
  List<GeneratedColumn> get $columns => [id, name, propsJson, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'analytics_queue';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnalyticsEventRow> instance, {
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
    if (data.containsKey('props_json')) {
      context.handle(
        _propsJsonMeta,
        propsJson.isAcceptableOrUnknown(data['props_json']!, _propsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_propsJsonMeta);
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
  AnalyticsEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnalyticsEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      propsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}props_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AnalyticsQueueTable createAlias(String alias) {
    return $AnalyticsQueueTable(attachedDatabase, alias);
  }
}

class AnalyticsEventRow extends DataClass
    implements Insertable<AnalyticsEventRow> {
  final int id;
  final String name;
  final String propsJson;
  final DateTime createdAt;
  const AnalyticsEventRow({
    required this.id,
    required this.name,
    required this.propsJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['props_json'] = Variable<String>(propsJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AnalyticsQueueCompanion toCompanion(bool nullToAbsent) {
    return AnalyticsQueueCompanion(
      id: Value(id),
      name: Value(name),
      propsJson: Value(propsJson),
      createdAt: Value(createdAt),
    );
  }

  factory AnalyticsEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnalyticsEventRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      propsJson: serializer.fromJson<String>(json['propsJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'propsJson': serializer.toJson<String>(propsJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AnalyticsEventRow copyWith({
    int? id,
    String? name,
    String? propsJson,
    DateTime? createdAt,
  }) => AnalyticsEventRow(
    id: id ?? this.id,
    name: name ?? this.name,
    propsJson: propsJson ?? this.propsJson,
    createdAt: createdAt ?? this.createdAt,
  );
  AnalyticsEventRow copyWithCompanion(AnalyticsQueueCompanion data) {
    return AnalyticsEventRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      propsJson: data.propsJson.present ? data.propsJson.value : this.propsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnalyticsEventRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('propsJson: $propsJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, propsJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnalyticsEventRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.propsJson == this.propsJson &&
          other.createdAt == this.createdAt);
}

class AnalyticsQueueCompanion extends UpdateCompanion<AnalyticsEventRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> propsJson;
  final Value<DateTime> createdAt;
  const AnalyticsQueueCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.propsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AnalyticsQueueCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String propsJson,
    required DateTime createdAt,
  }) : name = Value(name),
       propsJson = Value(propsJson),
       createdAt = Value(createdAt);
  static Insertable<AnalyticsEventRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? propsJson,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (propsJson != null) 'props_json': propsJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AnalyticsQueueCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? propsJson,
    Value<DateTime>? createdAt,
  }) {
    return AnalyticsQueueCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      propsJson: propsJson ?? this.propsJson,
      createdAt: createdAt ?? this.createdAt,
    );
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
    if (propsJson.present) {
      map['props_json'] = Variable<String>(propsJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnalyticsQueueCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('propsJson: $propsJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final SearchIndex searchIndex = SearchIndex(this);
  late final $NotesTable notes = $NotesTable(this);
  late final Trigger notesAi = Trigger(
    'CREATE TRIGGER notes_ai AFTER INSERT ON notes BEGIN INSERT INTO search_index (title, body, content_type, ref_id, topic_id) VALUES (coalesce(new.quote_text, \'\'), new.body, \'note\', new.id, \'\');END',
    'notes_ai',
  );
  late final Trigger notesAu = Trigger(
    'CREATE TRIGGER notes_au AFTER UPDATE ON notes BEGIN DELETE FROM search_index WHERE content_type = \'note\' AND ref_id = old.id;INSERT INTO search_index (title, body, content_type, ref_id, topic_id) VALUES (coalesce(new.quote_text, \'\'), new.body, \'note\', new.id, \'\');END',
    'notes_au',
  );
  late final Trigger notesAd = Trigger(
    'CREATE TRIGGER notes_ad AFTER DELETE ON notes BEGIN DELETE FROM search_index WHERE content_type = \'note\' AND ref_id = old.id;END',
    'notes_ad',
  );
  late final $ContentMetaTable contentMeta = $ContentMetaTable(this);
  late final $TracksTable tracks = $TracksTable(this);
  late final $ModulesTable modules = $ModulesTable(this);
  late final $TopicsTable topics = $TopicsTable(this);
  late final $SectionsTable sections = $SectionsTable(this);
  late final $ContentImagesTable contentImages = $ContentImagesTable(this);
  late final $CardsTable cards = $CardsTable(this);
  late final $QuizQuestionsTable quizQuestions = $QuizQuestionsTable(this);
  late final $ExercisesTable exercises = $ExercisesTable(this);
  late final $GlossaryTable glossary = $GlossaryTable(this);
  late final $CardStatesTable cardStates = $CardStatesTable(this);
  late final $ReviewLogTable reviewLog = $ReviewLogTable(this);
  late final $SectionReadsTable sectionReads = $SectionReadsTable(this);
  late final $TopicVisitsTable topicVisits = $TopicVisitsTable(this);
  late final $QuizAttemptsTable quizAttempts = $QuizAttemptsTable(this);
  late final $ExerciseProgressTable exerciseProgress = $ExerciseProgressTable(
    this,
  );
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $DailyActivityTable dailyActivity = $DailyActivityTable(this);
  late final $RecentSearchesTable recentSearches = $RecentSearchesTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $AnalyticsQueueTable analyticsQueue = $AnalyticsQueueTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    searchIndex,
    notes,
    notesAi,
    notesAu,
    notesAd,
    contentMeta,
    tracks,
    modules,
    topics,
    sections,
    contentImages,
    cards,
    quizQuestions,
    exercises,
    glossary,
    cardStates,
    reviewLog,
    sectionReads,
    topicVisits,
    quizAttempts,
    exerciseProgress,
    bookmarks,
    dailyActivity,
    recentSearches,
    settings,
    analyticsQueue,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'notes',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('search_index', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'notes',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('search_index', kind: UpdateKind.delete),
        TableUpdate('search_index', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'notes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('search_index', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $SearchIndexCreateCompanionBuilder = SearchIndexCompanion Function({
  required String title,
  required String body,
  required String contentType,
  required String refId,
  required String topicId,
  Value<int> rowid,
});
typedef $SearchIndexUpdateCompanionBuilder = SearchIndexCompanion Function({
  Value<String> title,
  Value<String> body,
  Value<String> contentType,
  Value<String> refId,
  Value<String> topicId,
  Value<int> rowid,
});

class $SearchIndexFilterComposer extends Composer<_$AppDatabase, SearchIndex> {
  $SearchIndexFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refId => $composableBuilder(
    column: $table.refId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnFilters(column),
  );
}

class $SearchIndexOrderingComposer
    extends Composer<_$AppDatabase, SearchIndex> {
  $SearchIndexOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refId => $composableBuilder(
    column: $table.refId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SearchIndexAnnotationComposer
    extends Composer<_$AppDatabase, SearchIndex> {
  $SearchIndexAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get refId =>
      $composableBuilder(column: $table.refId, builder: (column) => column);

  GeneratedColumn<String> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);
}

class $SearchIndexTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          SearchIndex,
          SearchIndexData,
          $SearchIndexFilterComposer,
          $SearchIndexOrderingComposer,
          $SearchIndexAnnotationComposer,
          $SearchIndexCreateCompanionBuilder,
          $SearchIndexUpdateCompanionBuilder,
          (
            SearchIndexData,
            BaseReferences<_$AppDatabase, SearchIndex, SearchIndexData>,
          ),
          SearchIndexData,
          PrefetchHooks Function()
        > {
  $SearchIndexTableManager(_$AppDatabase db, SearchIndex table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SearchIndexFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SearchIndexOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SearchIndexAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> contentType = const Value.absent(),
                Value<String> refId = const Value.absent(),
                Value<String> topicId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SearchIndexCompanion(
                title: title,
                body: body,
                contentType: contentType,
                refId: refId,
                topicId: topicId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String title,
                required String body,
                required String contentType,
                required String refId,
                required String topicId,
                Value<int> rowid = const Value.absent(),
              }) => SearchIndexCompanion.insert(
                title: title,
                body: body,
                contentType: contentType,
                refId: refId,
                topicId: topicId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<SearchIndex, SearchIndexData>(table),
                  BaseReferences<_$AppDatabase, SearchIndex, SearchIndexData>(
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

typedef $SearchIndexProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      SearchIndex,
      SearchIndexData,
      $SearchIndexFilterComposer,
      $SearchIndexOrderingComposer,
      $SearchIndexAnnotationComposer,
      $SearchIndexCreateCompanionBuilder,
      $SearchIndexUpdateCompanionBuilder,
      (
        SearchIndexData,
        BaseReferences<_$AppDatabase, SearchIndex, SearchIndexData>,
      ),
      SearchIndexData,
      PrefetchHooks Function()
    >;
typedef $$NotesTableCreateCompanionBuilder = NotesCompanion Function({
  required String id,
  Value<String?> targetType,
  Value<String?> targetId,
  Value<String?> quoteText,
  required String body,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<String> kind,
  Value<String?> topicId,
  Value<String?> sectionId,
  Value<String?> anchors,
  Value<String?> color,
  Value<String?> imagePath,
  Value<String?> imageCaption,
  Value<double?> imageAspect,
  Value<int> rowid,
});
typedef $$NotesTableUpdateCompanionBuilder = NotesCompanion Function({
  Value<String> id,
  Value<String?> targetType,
  Value<String?> targetId,
  Value<String?> quoteText,
  Value<String> body,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> kind,
  Value<String?> topicId,
  Value<String?> sectionId,
  Value<String?> anchors,
  Value<String?> color,
  Value<String?> imagePath,
  Value<String?> imageCaption,
  Value<double?> imageAspect,
  Value<int> rowid,
});

class $$NotesTableFilterComposer extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableFilterComposer({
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

  ColumnFilters<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quoteText => $composableBuilder(
    column: $table.quoteText,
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

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anchors => $composableBuilder(
    column: $table.anchors,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageCaption => $composableBuilder(
    column: $table.imageCaption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get imageAspect => $composableBuilder(
    column: $table.imageAspect,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotesTableOrderingComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableOrderingComposer({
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

  ColumnOrderings<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quoteText => $composableBuilder(
    column: $table.quoteText,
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

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anchors => $composableBuilder(
    column: $table.anchors,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageCaption => $composableBuilder(
    column: $table.imageCaption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get imageAspect => $composableBuilder(
    column: $table.imageAspect,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  GeneratedColumn<String> get quoteText =>
      $composableBuilder(column: $table.quoteText, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<String> get sectionId =>
      $composableBuilder(column: $table.sectionId, builder: (column) => column);

  GeneratedColumn<String> get anchors =>
      $composableBuilder(column: $table.anchors, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<String> get imageCaption => $composableBuilder(
    column: $table.imageCaption,
    builder: (column) => column,
  );

  GeneratedColumn<double> get imageAspect => $composableBuilder(
    column: $table.imageAspect,
    builder: (column) => column,
  );
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotesTable,
          NoteRow,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (NoteRow, BaseReferences<_$AppDatabase, $NotesTable, NoteRow>),
          NoteRow,
          PrefetchHooks Function()
        > {
  $$NotesTableTableManager(_$AppDatabase db, $NotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> targetType = const Value.absent(),
                Value<String?> targetId = const Value.absent(),
                Value<String?> quoteText = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> topicId = const Value.absent(),
                Value<String?> sectionId = const Value.absent(),
                Value<String?> anchors = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String?> imageCaption = const Value.absent(),
                Value<double?> imageAspect = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion(
                id: id,
                targetType: targetType,
                targetId: targetId,
                quoteText: quoteText,
                body: body,
                createdAt: createdAt,
                updatedAt: updatedAt,
                kind: kind,
                topicId: topicId,
                sectionId: sectionId,
                anchors: anchors,
                color: color,
                imagePath: imagePath,
                imageCaption: imageCaption,
                imageAspect: imageAspect,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> targetType = const Value.absent(),
                Value<String?> targetId = const Value.absent(),
                Value<String?> quoteText = const Value.absent(),
                required String body,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String> kind = const Value.absent(),
                Value<String?> topicId = const Value.absent(),
                Value<String?> sectionId = const Value.absent(),
                Value<String?> anchors = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String?> imageCaption = const Value.absent(),
                Value<double?> imageAspect = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion.insert(
                id: id,
                targetType: targetType,
                targetId: targetId,
                quoteText: quoteText,
                body: body,
                createdAt: createdAt,
                updatedAt: updatedAt,
                kind: kind,
                topicId: topicId,
                sectionId: sectionId,
                anchors: anchors,
                color: color,
                imagePath: imagePath,
                imageCaption: imageCaption,
                imageAspect: imageAspect,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotesTable, NoteRow>(table),
                  BaseReferences<_$AppDatabase, $NotesTable, NoteRow>(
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

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotesTable,
      NoteRow,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (NoteRow, BaseReferences<_$AppDatabase, $NotesTable, NoteRow>),
      NoteRow,
      PrefetchHooks Function()
    >;
typedef $$ContentMetaTableCreateCompanionBuilder =
    ContentMetaCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$ContentMetaTableUpdateCompanionBuilder =
    ContentMetaCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$ContentMetaTableFilterComposer
    extends Composer<_$AppDatabase, $ContentMetaTable> {
  $$ContentMetaTableFilterComposer({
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

class $$ContentMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $ContentMetaTable> {
  $$ContentMetaTableOrderingComposer({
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

class $$ContentMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContentMetaTable> {
  $$ContentMetaTableAnnotationComposer({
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

class $$ContentMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContentMetaTable,
          ContentMetaRow,
          $$ContentMetaTableFilterComposer,
          $$ContentMetaTableOrderingComposer,
          $$ContentMetaTableAnnotationComposer,
          $$ContentMetaTableCreateCompanionBuilder,
          $$ContentMetaTableUpdateCompanionBuilder,
          (
            ContentMetaRow,
            BaseReferences<_$AppDatabase, $ContentMetaTable, ContentMetaRow>,
          ),
          ContentMetaRow,
          PrefetchHooks Function()
        > {
  $$ContentMetaTableTableManager(_$AppDatabase db, $ContentMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContentMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContentMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContentMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => ContentMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => ContentMetaCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContentMetaTable, ContentMetaRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ContentMetaTable,
                    ContentMetaRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContentMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContentMetaTable,
      ContentMetaRow,
      $$ContentMetaTableFilterComposer,
      $$ContentMetaTableOrderingComposer,
      $$ContentMetaTableAnnotationComposer,
      $$ContentMetaTableCreateCompanionBuilder,
      $$ContentMetaTableUpdateCompanionBuilder,
      (
        ContentMetaRow,
        BaseReferences<_$AppDatabase, $ContentMetaTable, ContentMetaRow>,
      ),
      ContentMetaRow,
      PrefetchHooks Function()
    >;
typedef $$TracksTableCreateCompanionBuilder = TracksCompanion Function({
  required String id,
  required String title,
  required String icon,
  required String tint,
  required bool isCore,
  required int orderIndex,
  Value<String> code,
  Value<String> summary,
  Value<int> rowid,
});
typedef $$TracksTableUpdateCompanionBuilder = TracksCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> icon,
  Value<String> tint,
  Value<bool> isCore,
  Value<int> orderIndex,
  Value<String> code,
  Value<String> summary,
  Value<int> rowid,
});

class $$TracksTableFilterComposer
    extends Composer<_$AppDatabase, $TracksTable> {
  $$TracksTableFilterComposer({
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

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tint => $composableBuilder(
    column: $table.tint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCore => $composableBuilder(
    column: $table.isCore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TracksTableOrderingComposer
    extends Composer<_$AppDatabase, $TracksTable> {
  $$TracksTableOrderingComposer({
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

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tint => $composableBuilder(
    column: $table.tint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCore => $composableBuilder(
    column: $table.isCore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TracksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TracksTable> {
  $$TracksTableAnnotationComposer({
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

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get tint =>
      $composableBuilder(column: $table.tint, builder: (column) => column);

  GeneratedColumn<bool> get isCore =>
      $composableBuilder(column: $table.isCore, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);
}

class $$TracksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TracksTable,
          TrackRow,
          $$TracksTableFilterComposer,
          $$TracksTableOrderingComposer,
          $$TracksTableAnnotationComposer,
          $$TracksTableCreateCompanionBuilder,
          $$TracksTableUpdateCompanionBuilder,
          (TrackRow, BaseReferences<_$AppDatabase, $TracksTable, TrackRow>),
          TrackRow,
          PrefetchHooks Function()
        > {
  $$TracksTableTableManager(_$AppDatabase db, $TracksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TracksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TracksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TracksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> tint = const Value.absent(),
                Value<bool> isCore = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TracksCompanion(
                id: id,
                title: title,
                icon: icon,
                tint: tint,
                isCore: isCore,
                orderIndex: orderIndex,
                code: code,
                summary: summary,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String icon,
                required String tint,
                required bool isCore,
                required int orderIndex,
                Value<String> code = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TracksCompanion.insert(
                id: id,
                title: title,
                icon: icon,
                tint: tint,
                isCore: isCore,
                orderIndex: orderIndex,
                code: code,
                summary: summary,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TracksTable, TrackRow>(table),
                  BaseReferences<_$AppDatabase, $TracksTable, TrackRow>(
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

typedef $$TracksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TracksTable,
      TrackRow,
      $$TracksTableFilterComposer,
      $$TracksTableOrderingComposer,
      $$TracksTableAnnotationComposer,
      $$TracksTableCreateCompanionBuilder,
      $$TracksTableUpdateCompanionBuilder,
      (TrackRow, BaseReferences<_$AppDatabase, $TracksTable, TrackRow>),
      TrackRow,
      PrefetchHooks Function()
    >;
typedef $$ModulesTableCreateCompanionBuilder = ModulesCompanion Function({
  required String id,
  required String code,
  required String trackId,
  required String title,
  Value<String?> refs,
  required int orderIndex,
  required bool hasExercise,
  required int quizSize,
  required String summaryJson,
  required String lessonIdsJson,
  Value<int> rowid,
});
typedef $$ModulesTableUpdateCompanionBuilder = ModulesCompanion Function({
  Value<String> id,
  Value<String> code,
  Value<String> trackId,
  Value<String> title,
  Value<String?> refs,
  Value<int> orderIndex,
  Value<bool> hasExercise,
  Value<int> quizSize,
  Value<String> summaryJson,
  Value<String> lessonIdsJson,
  Value<int> rowid,
});

class $$ModulesTableFilterComposer
    extends Composer<_$AppDatabase, $ModulesTable> {
  $$ModulesTableFilterComposer({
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

  ColumnFilters<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refs => $composableBuilder(
    column: $table.refs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasExercise => $composableBuilder(
    column: $table.hasExercise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quizSize => $composableBuilder(
    column: $table.quizSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summaryJson => $composableBuilder(
    column: $table.summaryJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lessonIdsJson => $composableBuilder(
    column: $table.lessonIdsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ModulesTableOrderingComposer
    extends Composer<_$AppDatabase, $ModulesTable> {
  $$ModulesTableOrderingComposer({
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

  ColumnOrderings<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refs => $composableBuilder(
    column: $table.refs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasExercise => $composableBuilder(
    column: $table.hasExercise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quizSize => $composableBuilder(
    column: $table.quizSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summaryJson => $composableBuilder(
    column: $table.summaryJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lessonIdsJson => $composableBuilder(
    column: $table.lessonIdsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ModulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ModulesTable> {
  $$ModulesTableAnnotationComposer({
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

  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get refs =>
      $composableBuilder(column: $table.refs, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasExercise => $composableBuilder(
    column: $table.hasExercise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quizSize =>
      $composableBuilder(column: $table.quizSize, builder: (column) => column);

  GeneratedColumn<String> get summaryJson => $composableBuilder(
    column: $table.summaryJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lessonIdsJson => $composableBuilder(
    column: $table.lessonIdsJson,
    builder: (column) => column,
  );
}

class $$ModulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ModulesTable,
          ModuleRow,
          $$ModulesTableFilterComposer,
          $$ModulesTableOrderingComposer,
          $$ModulesTableAnnotationComposer,
          $$ModulesTableCreateCompanionBuilder,
          $$ModulesTableUpdateCompanionBuilder,
          (ModuleRow, BaseReferences<_$AppDatabase, $ModulesTable, ModuleRow>),
          ModuleRow,
          PrefetchHooks Function()
        > {
  $$ModulesTableTableManager(_$AppDatabase db, $ModulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ModulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ModulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ModulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> trackId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> refs = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<bool> hasExercise = const Value.absent(),
                Value<int> quizSize = const Value.absent(),
                Value<String> summaryJson = const Value.absent(),
                Value<String> lessonIdsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ModulesCompanion(
                id: id,
                code: code,
                trackId: trackId,
                title: title,
                refs: refs,
                orderIndex: orderIndex,
                hasExercise: hasExercise,
                quizSize: quizSize,
                summaryJson: summaryJson,
                lessonIdsJson: lessonIdsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String code,
                required String trackId,
                required String title,
                Value<String?> refs = const Value.absent(),
                required int orderIndex,
                required bool hasExercise,
                required int quizSize,
                required String summaryJson,
                required String lessonIdsJson,
                Value<int> rowid = const Value.absent(),
              }) => ModulesCompanion.insert(
                id: id,
                code: code,
                trackId: trackId,
                title: title,
                refs: refs,
                orderIndex: orderIndex,
                hasExercise: hasExercise,
                quizSize: quizSize,
                summaryJson: summaryJson,
                lessonIdsJson: lessonIdsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ModulesTable, ModuleRow>(table),
                  BaseReferences<_$AppDatabase, $ModulesTable, ModuleRow>(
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

typedef $$ModulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ModulesTable,
      ModuleRow,
      $$ModulesTableFilterComposer,
      $$ModulesTableOrderingComposer,
      $$ModulesTableAnnotationComposer,
      $$ModulesTableCreateCompanionBuilder,
      $$ModulesTableUpdateCompanionBuilder,
      (ModuleRow, BaseReferences<_$AppDatabase, $ModulesTable, ModuleRow>),
      ModuleRow,
      PrefetchHooks Function()
    >;
typedef $$TopicsTableCreateCompanionBuilder = TopicsCompanion Function({
  required String id,
  required String trackId,
  required String title,
  required String summary,
  required bool isCore,
  required int orderIndex,
  required int words,
  required int estMinutes,
  required String sourceUrl,
  Value<String> moduleId,
  Value<String> code,
  Value<bool> available,
  Value<String> prereqJson,
  Value<int> rowid,
});
typedef $$TopicsTableUpdateCompanionBuilder = TopicsCompanion Function({
  Value<String> id,
  Value<String> trackId,
  Value<String> title,
  Value<String> summary,
  Value<bool> isCore,
  Value<int> orderIndex,
  Value<int> words,
  Value<int> estMinutes,
  Value<String> sourceUrl,
  Value<String> moduleId,
  Value<String> code,
  Value<bool> available,
  Value<String> prereqJson,
  Value<int> rowid,
});

class $$TopicsTableFilterComposer
    extends Composer<_$AppDatabase, $TopicsTable> {
  $$TopicsTableFilterComposer({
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

  ColumnFilters<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCore => $composableBuilder(
    column: $table.isCore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get words => $composableBuilder(
    column: $table.words,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estMinutes => $composableBuilder(
    column: $table.estMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moduleId => $composableBuilder(
    column: $table.moduleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get available => $composableBuilder(
    column: $table.available,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prereqJson => $composableBuilder(
    column: $table.prereqJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TopicsTableOrderingComposer
    extends Composer<_$AppDatabase, $TopicsTable> {
  $$TopicsTableOrderingComposer({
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

  ColumnOrderings<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCore => $composableBuilder(
    column: $table.isCore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get words => $composableBuilder(
    column: $table.words,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estMinutes => $composableBuilder(
    column: $table.estMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moduleId => $composableBuilder(
    column: $table.moduleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get available => $composableBuilder(
    column: $table.available,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prereqJson => $composableBuilder(
    column: $table.prereqJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TopicsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TopicsTable> {
  $$TopicsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<bool> get isCore =>
      $composableBuilder(column: $table.isCore, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get words =>
      $composableBuilder(column: $table.words, builder: (column) => column);

  GeneratedColumn<int> get estMinutes => $composableBuilder(
    column: $table.estMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<String> get moduleId =>
      $composableBuilder(column: $table.moduleId, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<bool> get available =>
      $composableBuilder(column: $table.available, builder: (column) => column);

  GeneratedColumn<String> get prereqJson => $composableBuilder(
    column: $table.prereqJson,
    builder: (column) => column,
  );
}

class $$TopicsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TopicsTable,
          TopicRow,
          $$TopicsTableFilterComposer,
          $$TopicsTableOrderingComposer,
          $$TopicsTableAnnotationComposer,
          $$TopicsTableCreateCompanionBuilder,
          $$TopicsTableUpdateCompanionBuilder,
          (TopicRow, BaseReferences<_$AppDatabase, $TopicsTable, TopicRow>),
          TopicRow,
          PrefetchHooks Function()
        > {
  $$TopicsTableTableManager(_$AppDatabase db, $TopicsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TopicsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TopicsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TopicsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> trackId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<bool> isCore = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<int> words = const Value.absent(),
                Value<int> estMinutes = const Value.absent(),
                Value<String> sourceUrl = const Value.absent(),
                Value<String> moduleId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<bool> available = const Value.absent(),
                Value<String> prereqJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TopicsCompanion(
                id: id,
                trackId: trackId,
                title: title,
                summary: summary,
                isCore: isCore,
                orderIndex: orderIndex,
                words: words,
                estMinutes: estMinutes,
                sourceUrl: sourceUrl,
                moduleId: moduleId,
                code: code,
                available: available,
                prereqJson: prereqJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String trackId,
                required String title,
                required String summary,
                required bool isCore,
                required int orderIndex,
                required int words,
                required int estMinutes,
                required String sourceUrl,
                Value<String> moduleId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<bool> available = const Value.absent(),
                Value<String> prereqJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TopicsCompanion.insert(
                id: id,
                trackId: trackId,
                title: title,
                summary: summary,
                isCore: isCore,
                orderIndex: orderIndex,
                words: words,
                estMinutes: estMinutes,
                sourceUrl: sourceUrl,
                moduleId: moduleId,
                code: code,
                available: available,
                prereqJson: prereqJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TopicsTable, TopicRow>(table),
                  BaseReferences<_$AppDatabase, $TopicsTable, TopicRow>(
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

typedef $$TopicsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TopicsTable,
      TopicRow,
      $$TopicsTableFilterComposer,
      $$TopicsTableOrderingComposer,
      $$TopicsTableAnnotationComposer,
      $$TopicsTableCreateCompanionBuilder,
      $$TopicsTableUpdateCompanionBuilder,
      (TopicRow, BaseReferences<_$AppDatabase, $TopicsTable, TopicRow>),
      TopicRow,
      PrefetchHooks Function()
    >;
typedef $$SectionsTableCreateCompanionBuilder = SectionsCompanion Function({
  required String id,
  required String topicId,
  required String title,
  required int level,
  required String kind,
  Value<String?> parentId,
  required int orderIndex,
  required int words,
  required String blocksJson,
  Value<int> rowid,
});
typedef $$SectionsTableUpdateCompanionBuilder = SectionsCompanion Function({
  Value<String> id,
  Value<String> topicId,
  Value<String> title,
  Value<int> level,
  Value<String> kind,
  Value<String?> parentId,
  Value<int> orderIndex,
  Value<int> words,
  Value<String> blocksJson,
  Value<int> rowid,
});

class $$SectionsTableFilterComposer
    extends Composer<_$AppDatabase, $SectionsTable> {
  $$SectionsTableFilterComposer({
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

  ColumnFilters<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get words => $composableBuilder(
    column: $table.words,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blocksJson => $composableBuilder(
    column: $table.blocksJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SectionsTable> {
  $$SectionsTableOrderingComposer({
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

  ColumnOrderings<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get words => $composableBuilder(
    column: $table.words,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blocksJson => $composableBuilder(
    column: $table.blocksJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SectionsTable> {
  $$SectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get words =>
      $composableBuilder(column: $table.words, builder: (column) => column);

  GeneratedColumn<String> get blocksJson => $composableBuilder(
    column: $table.blocksJson,
    builder: (column) => column,
  );
}

class $$SectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SectionsTable,
          SectionRow,
          $$SectionsTableFilterComposer,
          $$SectionsTableOrderingComposer,
          $$SectionsTableAnnotationComposer,
          $$SectionsTableCreateCompanionBuilder,
          $$SectionsTableUpdateCompanionBuilder,
          (
            SectionRow,
            BaseReferences<_$AppDatabase, $SectionsTable, SectionRow>,
          ),
          SectionRow,
          PrefetchHooks Function()
        > {
  $$SectionsTableTableManager(_$AppDatabase db, $SectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> topicId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<int> words = const Value.absent(),
                Value<String> blocksJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SectionsCompanion(
                id: id,
                topicId: topicId,
                title: title,
                level: level,
                kind: kind,
                parentId: parentId,
                orderIndex: orderIndex,
                words: words,
                blocksJson: blocksJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String topicId,
                required String title,
                required int level,
                required String kind,
                Value<String?> parentId = const Value.absent(),
                required int orderIndex,
                required int words,
                required String blocksJson,
                Value<int> rowid = const Value.absent(),
              }) => SectionsCompanion.insert(
                id: id,
                topicId: topicId,
                title: title,
                level: level,
                kind: kind,
                parentId: parentId,
                orderIndex: orderIndex,
                words: words,
                blocksJson: blocksJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SectionsTable, SectionRow>(table),
                  BaseReferences<_$AppDatabase, $SectionsTable, SectionRow>(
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

typedef $$SectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SectionsTable,
      SectionRow,
      $$SectionsTableFilterComposer,
      $$SectionsTableOrderingComposer,
      $$SectionsTableAnnotationComposer,
      $$SectionsTableCreateCompanionBuilder,
      $$SectionsTableUpdateCompanionBuilder,
      (SectionRow, BaseReferences<_$AppDatabase, $SectionsTable, SectionRow>),
      SectionRow,
      PrefetchHooks Function()
    >;
typedef $$ContentImagesTableCreateCompanionBuilder =
    ContentImagesCompanion Function({
      required String id,
      required String file,
      required int width,
      required int height,
      required String avgColor,
      Value<int> rowid,
    });
typedef $$ContentImagesTableUpdateCompanionBuilder =
    ContentImagesCompanion Function({
      Value<String> id,
      Value<String> file,
      Value<int> width,
      Value<int> height,
      Value<String> avgColor,
      Value<int> rowid,
    });

class $$ContentImagesTableFilterComposer
    extends Composer<_$AppDatabase, $ContentImagesTable> {
  $$ContentImagesTableFilterComposer({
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

  ColumnFilters<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avgColor => $composableBuilder(
    column: $table.avgColor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContentImagesTableOrderingComposer
    extends Composer<_$AppDatabase, $ContentImagesTable> {
  $$ContentImagesTableOrderingComposer({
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

  ColumnOrderings<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avgColor => $composableBuilder(
    column: $table.avgColor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContentImagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContentImagesTable> {
  $$ContentImagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get file =>
      $composableBuilder(column: $table.file, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<String> get avgColor =>
      $composableBuilder(column: $table.avgColor, builder: (column) => column);
}

class $$ContentImagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContentImagesTable,
          ContentImageRow,
          $$ContentImagesTableFilterComposer,
          $$ContentImagesTableOrderingComposer,
          $$ContentImagesTableAnnotationComposer,
          $$ContentImagesTableCreateCompanionBuilder,
          $$ContentImagesTableUpdateCompanionBuilder,
          (
            ContentImageRow,
            BaseReferences<_$AppDatabase, $ContentImagesTable, ContentImageRow>,
          ),
          ContentImageRow,
          PrefetchHooks Function()
        > {
  $$ContentImagesTableTableManager(_$AppDatabase db, $ContentImagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContentImagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContentImagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContentImagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> file = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<String> avgColor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContentImagesCompanion(
                id: id,
                file: file,
                width: width,
                height: height,
                avgColor: avgColor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String file,
                required int width,
                required int height,
                required String avgColor,
                Value<int> rowid = const Value.absent(),
              }) => ContentImagesCompanion.insert(
                id: id,
                file: file,
                width: width,
                height: height,
                avgColor: avgColor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContentImagesTable, ContentImageRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ContentImagesTable,
                    ContentImageRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContentImagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContentImagesTable,
      ContentImageRow,
      $$ContentImagesTableFilterComposer,
      $$ContentImagesTableOrderingComposer,
      $$ContentImagesTableAnnotationComposer,
      $$ContentImagesTableCreateCompanionBuilder,
      $$ContentImagesTableUpdateCompanionBuilder,
      (
        ContentImageRow,
        BaseReferences<_$AppDatabase, $ContentImagesTable, ContentImageRow>,
      ),
      ContentImageRow,
      PrefetchHooks Function()
    >;
typedef $$CardsTableCreateCompanionBuilder = CardsCompanion Function({
  required String id,
  required String deck,
  required String origin,
  Value<String?> derivedKind,
  Value<String?> topicId,
  Value<String?> sectionId,
  Value<String?> exerciseId,
  required int orderIndex,
  required String frontJson,
  required String backJson,
  required String frontText,
  required String backText,
  Value<int> rowid,
});
typedef $$CardsTableUpdateCompanionBuilder = CardsCompanion Function({
  Value<String> id,
  Value<String> deck,
  Value<String> origin,
  Value<String?> derivedKind,
  Value<String?> topicId,
  Value<String?> sectionId,
  Value<String?> exerciseId,
  Value<int> orderIndex,
  Value<String> frontJson,
  Value<String> backJson,
  Value<String> frontText,
  Value<String> backText,
  Value<int> rowid,
});

class $$CardsTableFilterComposer extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableFilterComposer({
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

  ColumnFilters<String> get deck => $composableBuilder(
    column: $table.deck,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get derivedKind => $composableBuilder(
    column: $table.derivedKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frontJson => $composableBuilder(
    column: $table.frontJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backJson => $composableBuilder(
    column: $table.backJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frontText => $composableBuilder(
    column: $table.frontText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backText => $composableBuilder(
    column: $table.backText,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CardsTableOrderingComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableOrderingComposer({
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

  ColumnOrderings<String> get deck => $composableBuilder(
    column: $table.deck,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get derivedKind => $composableBuilder(
    column: $table.derivedKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frontJson => $composableBuilder(
    column: $table.frontJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backJson => $composableBuilder(
    column: $table.backJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frontText => $composableBuilder(
    column: $table.frontText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backText => $composableBuilder(
    column: $table.backText,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deck =>
      $composableBuilder(column: $table.deck, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get derivedKind => $composableBuilder(
    column: $table.derivedKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<String> get sectionId =>
      $composableBuilder(column: $table.sectionId, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get frontJson =>
      $composableBuilder(column: $table.frontJson, builder: (column) => column);

  GeneratedColumn<String> get backJson =>
      $composableBuilder(column: $table.backJson, builder: (column) => column);

  GeneratedColumn<String> get frontText =>
      $composableBuilder(column: $table.frontText, builder: (column) => column);

  GeneratedColumn<String> get backText =>
      $composableBuilder(column: $table.backText, builder: (column) => column);
}

class $$CardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardsTable,
          CardRow,
          $$CardsTableFilterComposer,
          $$CardsTableOrderingComposer,
          $$CardsTableAnnotationComposer,
          $$CardsTableCreateCompanionBuilder,
          $$CardsTableUpdateCompanionBuilder,
          (CardRow, BaseReferences<_$AppDatabase, $CardsTable, CardRow>),
          CardRow,
          PrefetchHooks Function()
        > {
  $$CardsTableTableManager(_$AppDatabase db, $CardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> deck = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String?> derivedKind = const Value.absent(),
                Value<String?> topicId = const Value.absent(),
                Value<String?> sectionId = const Value.absent(),
                Value<String?> exerciseId = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<String> frontJson = const Value.absent(),
                Value<String> backJson = const Value.absent(),
                Value<String> frontText = const Value.absent(),
                Value<String> backText = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardsCompanion(
                id: id,
                deck: deck,
                origin: origin,
                derivedKind: derivedKind,
                topicId: topicId,
                sectionId: sectionId,
                exerciseId: exerciseId,
                orderIndex: orderIndex,
                frontJson: frontJson,
                backJson: backJson,
                frontText: frontText,
                backText: backText,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String deck,
                required String origin,
                Value<String?> derivedKind = const Value.absent(),
                Value<String?> topicId = const Value.absent(),
                Value<String?> sectionId = const Value.absent(),
                Value<String?> exerciseId = const Value.absent(),
                required int orderIndex,
                required String frontJson,
                required String backJson,
                required String frontText,
                required String backText,
                Value<int> rowid = const Value.absent(),
              }) => CardsCompanion.insert(
                id: id,
                deck: deck,
                origin: origin,
                derivedKind: derivedKind,
                topicId: topicId,
                sectionId: sectionId,
                exerciseId: exerciseId,
                orderIndex: orderIndex,
                frontJson: frontJson,
                backJson: backJson,
                frontText: frontText,
                backText: backText,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardsTable, CardRow>(table),
                  BaseReferences<_$AppDatabase, $CardsTable, CardRow>(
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

typedef $$CardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardsTable,
      CardRow,
      $$CardsTableFilterComposer,
      $$CardsTableOrderingComposer,
      $$CardsTableAnnotationComposer,
      $$CardsTableCreateCompanionBuilder,
      $$CardsTableUpdateCompanionBuilder,
      (CardRow, BaseReferences<_$AppDatabase, $CardsTable, CardRow>),
      CardRow,
      PrefetchHooks Function()
    >;
typedef $$QuizQuestionsTableCreateCompanionBuilder =
    QuizQuestionsCompanion Function({
      required String id,
      required String topicId,
      required String kind,
      required String promptJson,
      required String optionsJson,
      required int answer,
      Value<String?> sourceSectionId,
      required int orderIndex,
      Value<String> explanationJson,
      Value<String?> lessonId,
      Value<int> rowid,
    });
typedef $$QuizQuestionsTableUpdateCompanionBuilder =
    QuizQuestionsCompanion Function({
      Value<String> id,
      Value<String> topicId,
      Value<String> kind,
      Value<String> promptJson,
      Value<String> optionsJson,
      Value<int> answer,
      Value<String?> sourceSectionId,
      Value<int> orderIndex,
      Value<String> explanationJson,
      Value<String?> lessonId,
      Value<int> rowid,
    });

class $$QuizQuestionsTableFilterComposer
    extends Composer<_$AppDatabase, $QuizQuestionsTable> {
  $$QuizQuestionsTableFilterComposer({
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

  ColumnFilters<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get promptJson => $composableBuilder(
    column: $table.promptJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceSectionId => $composableBuilder(
    column: $table.sourceSectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanationJson => $composableBuilder(
    column: $table.explanationJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuizQuestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuizQuestionsTable> {
  $$QuizQuestionsTableOrderingComposer({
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

  ColumnOrderings<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get promptJson => $composableBuilder(
    column: $table.promptJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceSectionId => $composableBuilder(
    column: $table.sourceSectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanationJson => $composableBuilder(
    column: $table.explanationJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuizQuestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuizQuestionsTable> {
  $$QuizQuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get promptJson => $composableBuilder(
    column: $table.promptJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get answer =>
      $composableBuilder(column: $table.answer, builder: (column) => column);

  GeneratedColumn<String> get sourceSectionId => $composableBuilder(
    column: $table.sourceSectionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get explanationJson => $composableBuilder(
    column: $table.explanationJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);
}

class $$QuizQuestionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuizQuestionsTable,
          QuizQuestionRow,
          $$QuizQuestionsTableFilterComposer,
          $$QuizQuestionsTableOrderingComposer,
          $$QuizQuestionsTableAnnotationComposer,
          $$QuizQuestionsTableCreateCompanionBuilder,
          $$QuizQuestionsTableUpdateCompanionBuilder,
          (
            QuizQuestionRow,
            BaseReferences<_$AppDatabase, $QuizQuestionsTable, QuizQuestionRow>,
          ),
          QuizQuestionRow,
          PrefetchHooks Function()
        > {
  $$QuizQuestionsTableTableManager(_$AppDatabase db, $QuizQuestionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuizQuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuizQuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuizQuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> topicId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> promptJson = const Value.absent(),
                Value<String> optionsJson = const Value.absent(),
                Value<int> answer = const Value.absent(),
                Value<String?> sourceSectionId = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<String> explanationJson = const Value.absent(),
                Value<String?> lessonId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuizQuestionsCompanion(
                id: id,
                topicId: topicId,
                kind: kind,
                promptJson: promptJson,
                optionsJson: optionsJson,
                answer: answer,
                sourceSectionId: sourceSectionId,
                orderIndex: orderIndex,
                explanationJson: explanationJson,
                lessonId: lessonId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String topicId,
                required String kind,
                required String promptJson,
                required String optionsJson,
                required int answer,
                Value<String?> sourceSectionId = const Value.absent(),
                required int orderIndex,
                Value<String> explanationJson = const Value.absent(),
                Value<String?> lessonId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuizQuestionsCompanion.insert(
                id: id,
                topicId: topicId,
                kind: kind,
                promptJson: promptJson,
                optionsJson: optionsJson,
                answer: answer,
                sourceSectionId: sourceSectionId,
                orderIndex: orderIndex,
                explanationJson: explanationJson,
                lessonId: lessonId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuizQuestionsTable, QuizQuestionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $QuizQuestionsTable,
                    QuizQuestionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuizQuestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuizQuestionsTable,
      QuizQuestionRow,
      $$QuizQuestionsTableFilterComposer,
      $$QuizQuestionsTableOrderingComposer,
      $$QuizQuestionsTableAnnotationComposer,
      $$QuizQuestionsTableCreateCompanionBuilder,
      $$QuizQuestionsTableUpdateCompanionBuilder,
      (
        QuizQuestionRow,
        BaseReferences<_$AppDatabase, $QuizQuestionsTable, QuizQuestionRow>,
      ),
      QuizQuestionRow,
      PrefetchHooks Function()
    >;
typedef $$ExercisesTableCreateCompanionBuilder = ExercisesCompanion Function({
  required String id,
  required String kind,
  required String title,
  required int orderIndex,
  Value<String?> coverImage,
  required String relatedTopicsJson,
  required String sourceUrl,
  required String problemJson,
  required String stepsJson,
  Value<String?> moduleId,
  Value<String> rubricJson,
  Value<int> rowid,
});
typedef $$ExercisesTableUpdateCompanionBuilder = ExercisesCompanion Function({
  Value<String> id,
  Value<String> kind,
  Value<String> title,
  Value<int> orderIndex,
  Value<String?> coverImage,
  Value<String> relatedTopicsJson,
  Value<String> sourceUrl,
  Value<String> problemJson,
  Value<String> stepsJson,
  Value<String?> moduleId,
  Value<String> rubricJson,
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverImage => $composableBuilder(
    column: $table.coverImage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relatedTopicsJson => $composableBuilder(
    column: $table.relatedTopicsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get problemJson => $composableBuilder(
    column: $table.problemJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stepsJson => $composableBuilder(
    column: $table.stepsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moduleId => $composableBuilder(
    column: $table.moduleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rubricJson => $composableBuilder(
    column: $table.rubricJson,
    builder: (column) => ColumnFilters(column),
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverImage => $composableBuilder(
    column: $table.coverImage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relatedTopicsJson => $composableBuilder(
    column: $table.relatedTopicsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get problemJson => $composableBuilder(
    column: $table.problemJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stepsJson => $composableBuilder(
    column: $table.stepsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moduleId => $composableBuilder(
    column: $table.moduleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rubricJson => $composableBuilder(
    column: $table.rubricJson,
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

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverImage => $composableBuilder(
    column: $table.coverImage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relatedTopicsJson => $composableBuilder(
    column: $table.relatedTopicsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<String> get problemJson => $composableBuilder(
    column: $table.problemJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stepsJson =>
      $composableBuilder(column: $table.stepsJson, builder: (column) => column);

  GeneratedColumn<String> get moduleId =>
      $composableBuilder(column: $table.moduleId, builder: (column) => column);

  GeneratedColumn<String> get rubricJson => $composableBuilder(
    column: $table.rubricJson,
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
                Value<String> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<String?> coverImage = const Value.absent(),
                Value<String> relatedTopicsJson = const Value.absent(),
                Value<String> sourceUrl = const Value.absent(),
                Value<String> problemJson = const Value.absent(),
                Value<String> stepsJson = const Value.absent(),
                Value<String?> moduleId = const Value.absent(),
                Value<String> rubricJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExercisesCompanion(
                id: id,
                kind: kind,
                title: title,
                orderIndex: orderIndex,
                coverImage: coverImage,
                relatedTopicsJson: relatedTopicsJson,
                sourceUrl: sourceUrl,
                problemJson: problemJson,
                stepsJson: stepsJson,
                moduleId: moduleId,
                rubricJson: rubricJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String title,
                required int orderIndex,
                Value<String?> coverImage = const Value.absent(),
                required String relatedTopicsJson,
                required String sourceUrl,
                required String problemJson,
                required String stepsJson,
                Value<String?> moduleId = const Value.absent(),
                Value<String> rubricJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExercisesCompanion.insert(
                id: id,
                kind: kind,
                title: title,
                orderIndex: orderIndex,
                coverImage: coverImage,
                relatedTopicsJson: relatedTopicsJson,
                sourceUrl: sourceUrl,
                problemJson: problemJson,
                stepsJson: stepsJson,
                moduleId: moduleId,
                rubricJson: rubricJson,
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
typedef $$GlossaryTableCreateCompanionBuilder = GlossaryCompanion Function({
  required String id,
  required String term,
  required String definition,
  required String sectionId,
  Value<int> rowid,
});
typedef $$GlossaryTableUpdateCompanionBuilder = GlossaryCompanion Function({
  Value<String> id,
  Value<String> term,
  Value<String> definition,
  Value<String> sectionId,
  Value<int> rowid,
});

class $$GlossaryTableFilterComposer
    extends Composer<_$AppDatabase, $GlossaryTable> {
  $$GlossaryTableFilterComposer({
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

  ColumnFilters<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GlossaryTableOrderingComposer
    extends Composer<_$AppDatabase, $GlossaryTable> {
  $$GlossaryTableOrderingComposer({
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

  ColumnOrderings<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GlossaryTableAnnotationComposer
    extends Composer<_$AppDatabase, $GlossaryTable> {
  $$GlossaryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get term =>
      $composableBuilder(column: $table.term, builder: (column) => column);

  GeneratedColumn<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sectionId =>
      $composableBuilder(column: $table.sectionId, builder: (column) => column);
}

class $$GlossaryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GlossaryTable,
          GlossaryRow,
          $$GlossaryTableFilterComposer,
          $$GlossaryTableOrderingComposer,
          $$GlossaryTableAnnotationComposer,
          $$GlossaryTableCreateCompanionBuilder,
          $$GlossaryTableUpdateCompanionBuilder,
          (
            GlossaryRow,
            BaseReferences<_$AppDatabase, $GlossaryTable, GlossaryRow>,
          ),
          GlossaryRow,
          PrefetchHooks Function()
        > {
  $$GlossaryTableTableManager(_$AppDatabase db, $GlossaryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GlossaryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GlossaryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GlossaryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> term = const Value.absent(),
                Value<String> definition = const Value.absent(),
                Value<String> sectionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GlossaryCompanion(
                id: id,
                term: term,
                definition: definition,
                sectionId: sectionId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String term,
                required String definition,
                required String sectionId,
                Value<int> rowid = const Value.absent(),
              }) => GlossaryCompanion.insert(
                id: id,
                term: term,
                definition: definition,
                sectionId: sectionId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GlossaryTable, GlossaryRow>(table),
                  BaseReferences<_$AppDatabase, $GlossaryTable, GlossaryRow>(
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

typedef $$GlossaryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GlossaryTable,
      GlossaryRow,
      $$GlossaryTableFilterComposer,
      $$GlossaryTableOrderingComposer,
      $$GlossaryTableAnnotationComposer,
      $$GlossaryTableCreateCompanionBuilder,
      $$GlossaryTableUpdateCompanionBuilder,
      (GlossaryRow, BaseReferences<_$AppDatabase, $GlossaryTable, GlossaryRow>),
      GlossaryRow,
      PrefetchHooks Function()
    >;
typedef $$CardStatesTableCreateCompanionBuilder = CardStatesCompanion Function({
  required String cardId,
  required String state,
  Value<DateTime?> dueAt,
  Value<double> intervalDays,
  Value<double> easeFactor,
  Value<int> repetitions,
  Value<int> lapses,
  Value<DateTime?> lastReviewedAt,
  Value<bool> suspended,
  Value<int> rowid,
});
typedef $$CardStatesTableUpdateCompanionBuilder = CardStatesCompanion Function({
  Value<String> cardId,
  Value<String> state,
  Value<DateTime?> dueAt,
  Value<double> intervalDays,
  Value<double> easeFactor,
  Value<int> repetitions,
  Value<int> lapses,
  Value<DateTime?> lastReviewedAt,
  Value<bool> suspended,
  Value<int> rowid,
});

class $$CardStatesTableFilterComposer
    extends Composer<_$AppDatabase, $CardStatesTable> {
  $$CardStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get easeFactor => $composableBuilder(
    column: $table.easeFactor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get suspended => $composableBuilder(
    column: $table.suspended,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CardStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $CardStatesTable> {
  $$CardStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get easeFactor => $composableBuilder(
    column: $table.easeFactor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get suspended => $composableBuilder(
    column: $table.suspended,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardStatesTable> {
  $$CardStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<double> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<double> get easeFactor => $composableBuilder(
    column: $table.easeFactor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get suspended =>
      $composableBuilder(column: $table.suspended, builder: (column) => column);
}

class $$CardStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardStatesTable,
          CardStateRow,
          $$CardStatesTableFilterComposer,
          $$CardStatesTableOrderingComposer,
          $$CardStatesTableAnnotationComposer,
          $$CardStatesTableCreateCompanionBuilder,
          $$CardStatesTableUpdateCompanionBuilder,
          (
            CardStateRow,
            BaseReferences<_$AppDatabase, $CardStatesTable, CardStateRow>,
          ),
          CardStateRow,
          PrefetchHooks Function()
        > {
  $$CardStatesTableTableManager(_$AppDatabase db, $CardStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cardId = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
                Value<double> intervalDays = const Value.absent(),
                Value<double> easeFactor = const Value.absent(),
                Value<int> repetitions = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<bool> suspended = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardStatesCompanion(
                cardId: cardId,
                state: state,
                dueAt: dueAt,
                intervalDays: intervalDays,
                easeFactor: easeFactor,
                repetitions: repetitions,
                lapses: lapses,
                lastReviewedAt: lastReviewedAt,
                suspended: suspended,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cardId,
                required String state,
                Value<DateTime?> dueAt = const Value.absent(),
                Value<double> intervalDays = const Value.absent(),
                Value<double> easeFactor = const Value.absent(),
                Value<int> repetitions = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<bool> suspended = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardStatesCompanion.insert(
                cardId: cardId,
                state: state,
                dueAt: dueAt,
                intervalDays: intervalDays,
                easeFactor: easeFactor,
                repetitions: repetitions,
                lapses: lapses,
                lastReviewedAt: lastReviewedAt,
                suspended: suspended,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardStatesTable, CardStateRow>(table),
                  BaseReferences<_$AppDatabase, $CardStatesTable, CardStateRow>(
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

typedef $$CardStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardStatesTable,
      CardStateRow,
      $$CardStatesTableFilterComposer,
      $$CardStatesTableOrderingComposer,
      $$CardStatesTableAnnotationComposer,
      $$CardStatesTableCreateCompanionBuilder,
      $$CardStatesTableUpdateCompanionBuilder,
      (
        CardStateRow,
        BaseReferences<_$AppDatabase, $CardStatesTable, CardStateRow>,
      ),
      CardStateRow,
      PrefetchHooks Function()
    >;
typedef $$ReviewLogTableCreateCompanionBuilder = ReviewLogCompanion Function({
  Value<int> id,
  required String cardId,
  required DateTime reviewedAt,
  required String rating,
  required double prevInterval,
  required double newInterval,
  required double prevEase,
  required double newEase,
  required String prevState,
  required int prevRepetitions,
  required int prevLapses,
  Value<DateTime?> prevDueAt,
  Value<int> durationMs,
});
typedef $$ReviewLogTableUpdateCompanionBuilder = ReviewLogCompanion Function({
  Value<int> id,
  Value<String> cardId,
  Value<DateTime> reviewedAt,
  Value<String> rating,
  Value<double> prevInterval,
  Value<double> newInterval,
  Value<double> prevEase,
  Value<double> newEase,
  Value<String> prevState,
  Value<int> prevRepetitions,
  Value<int> prevLapses,
  Value<DateTime?> prevDueAt,
  Value<int> durationMs,
});

class $$ReviewLogTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewLogTable> {
  $$ReviewLogTableFilterComposer({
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

  ColumnFilters<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get prevInterval => $composableBuilder(
    column: $table.prevInterval,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get newInterval => $composableBuilder(
    column: $table.newInterval,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get prevEase => $composableBuilder(
    column: $table.prevEase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get newEase => $composableBuilder(
    column: $table.newEase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prevState => $composableBuilder(
    column: $table.prevState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prevRepetitions => $composableBuilder(
    column: $table.prevRepetitions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prevLapses => $composableBuilder(
    column: $table.prevLapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get prevDueAt => $composableBuilder(
    column: $table.prevDueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewLogTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewLogTable> {
  $$ReviewLogTableOrderingComposer({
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

  ColumnOrderings<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get prevInterval => $composableBuilder(
    column: $table.prevInterval,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get newInterval => $composableBuilder(
    column: $table.newInterval,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get prevEase => $composableBuilder(
    column: $table.prevEase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get newEase => $composableBuilder(
    column: $table.newEase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prevState => $composableBuilder(
    column: $table.prevState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prevRepetitions => $composableBuilder(
    column: $table.prevRepetitions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prevLapses => $composableBuilder(
    column: $table.prevLapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get prevDueAt => $composableBuilder(
    column: $table.prevDueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewLogTable> {
  $$ReviewLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<double> get prevInterval => $composableBuilder(
    column: $table.prevInterval,
    builder: (column) => column,
  );

  GeneratedColumn<double> get newInterval => $composableBuilder(
    column: $table.newInterval,
    builder: (column) => column,
  );

  GeneratedColumn<double> get prevEase =>
      $composableBuilder(column: $table.prevEase, builder: (column) => column);

  GeneratedColumn<double> get newEase =>
      $composableBuilder(column: $table.newEase, builder: (column) => column);

  GeneratedColumn<String> get prevState =>
      $composableBuilder(column: $table.prevState, builder: (column) => column);

  GeneratedColumn<int> get prevRepetitions => $composableBuilder(
    column: $table.prevRepetitions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get prevLapses => $composableBuilder(
    column: $table.prevLapses,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get prevDueAt =>
      $composableBuilder(column: $table.prevDueAt, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );
}

class $$ReviewLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewLogTable,
          ReviewLogRow,
          $$ReviewLogTableFilterComposer,
          $$ReviewLogTableOrderingComposer,
          $$ReviewLogTableAnnotationComposer,
          $$ReviewLogTableCreateCompanionBuilder,
          $$ReviewLogTableUpdateCompanionBuilder,
          (
            ReviewLogRow,
            BaseReferences<_$AppDatabase, $ReviewLogTable, ReviewLogRow>,
          ),
          ReviewLogRow,
          PrefetchHooks Function()
        > {
  $$ReviewLogTableTableManager(_$AppDatabase db, $ReviewLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> cardId = const Value.absent(),
                Value<DateTime> reviewedAt = const Value.absent(),
                Value<String> rating = const Value.absent(),
                Value<double> prevInterval = const Value.absent(),
                Value<double> newInterval = const Value.absent(),
                Value<double> prevEase = const Value.absent(),
                Value<double> newEase = const Value.absent(),
                Value<String> prevState = const Value.absent(),
                Value<int> prevRepetitions = const Value.absent(),
                Value<int> prevLapses = const Value.absent(),
                Value<DateTime?> prevDueAt = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
              }) => ReviewLogCompanion(
                id: id,
                cardId: cardId,
                reviewedAt: reviewedAt,
                rating: rating,
                prevInterval: prevInterval,
                newInterval: newInterval,
                prevEase: prevEase,
                newEase: newEase,
                prevState: prevState,
                prevRepetitions: prevRepetitions,
                prevLapses: prevLapses,
                prevDueAt: prevDueAt,
                durationMs: durationMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String cardId,
                required DateTime reviewedAt,
                required String rating,
                required double prevInterval,
                required double newInterval,
                required double prevEase,
                required double newEase,
                required String prevState,
                required int prevRepetitions,
                required int prevLapses,
                Value<DateTime?> prevDueAt = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
              }) => ReviewLogCompanion.insert(
                id: id,
                cardId: cardId,
                reviewedAt: reviewedAt,
                rating: rating,
                prevInterval: prevInterval,
                newInterval: newInterval,
                prevEase: prevEase,
                newEase: newEase,
                prevState: prevState,
                prevRepetitions: prevRepetitions,
                prevLapses: prevLapses,
                prevDueAt: prevDueAt,
                durationMs: durationMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewLogTable, ReviewLogRow>(table),
                  BaseReferences<_$AppDatabase, $ReviewLogTable, ReviewLogRow>(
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

typedef $$ReviewLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewLogTable,
      ReviewLogRow,
      $$ReviewLogTableFilterComposer,
      $$ReviewLogTableOrderingComposer,
      $$ReviewLogTableAnnotationComposer,
      $$ReviewLogTableCreateCompanionBuilder,
      $$ReviewLogTableUpdateCompanionBuilder,
      (
        ReviewLogRow,
        BaseReferences<_$AppDatabase, $ReviewLogTable, ReviewLogRow>,
      ),
      ReviewLogRow,
      PrefetchHooks Function()
    >;
typedef $$SectionReadsTableCreateCompanionBuilder =
    SectionReadsCompanion Function({
      required String sectionId,
      required DateTime readAt,
      required String source,
      Value<int> rowid,
    });
typedef $$SectionReadsTableUpdateCompanionBuilder =
    SectionReadsCompanion Function({
      Value<String> sectionId,
      Value<DateTime> readAt,
      Value<String> source,
      Value<int> rowid,
    });

class $$SectionReadsTableFilterComposer
    extends Composer<_$AppDatabase, $SectionReadsTable> {
  $$SectionReadsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SectionReadsTableOrderingComposer
    extends Composer<_$AppDatabase, $SectionReadsTable> {
  $$SectionReadsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SectionReadsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SectionReadsTable> {
  $$SectionReadsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sectionId =>
      $composableBuilder(column: $table.sectionId, builder: (column) => column);

  GeneratedColumn<DateTime> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$SectionReadsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SectionReadsTable,
          SectionReadRow,
          $$SectionReadsTableFilterComposer,
          $$SectionReadsTableOrderingComposer,
          $$SectionReadsTableAnnotationComposer,
          $$SectionReadsTableCreateCompanionBuilder,
          $$SectionReadsTableUpdateCompanionBuilder,
          (
            SectionReadRow,
            BaseReferences<_$AppDatabase, $SectionReadsTable, SectionReadRow>,
          ),
          SectionReadRow,
          PrefetchHooks Function()
        > {
  $$SectionReadsTableTableManager(_$AppDatabase db, $SectionReadsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SectionReadsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SectionReadsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SectionReadsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sectionId = const Value.absent(),
                Value<DateTime> readAt = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SectionReadsCompanion(
                sectionId: sectionId,
                readAt: readAt,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sectionId,
                required DateTime readAt,
                required String source,
                Value<int> rowid = const Value.absent(),
              }) => SectionReadsCompanion.insert(
                sectionId: sectionId,
                readAt: readAt,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SectionReadsTable, SectionReadRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SectionReadsTable,
                    SectionReadRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SectionReadsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SectionReadsTable,
      SectionReadRow,
      $$SectionReadsTableFilterComposer,
      $$SectionReadsTableOrderingComposer,
      $$SectionReadsTableAnnotationComposer,
      $$SectionReadsTableCreateCompanionBuilder,
      $$SectionReadsTableUpdateCompanionBuilder,
      (
        SectionReadRow,
        BaseReferences<_$AppDatabase, $SectionReadsTable, SectionReadRow>,
      ),
      SectionReadRow,
      PrefetchHooks Function()
    >;
typedef $$TopicVisitsTableCreateCompanionBuilder =
    TopicVisitsCompanion Function({
      required String topicId,
      Value<String?> sectionId,
      required DateTime visitedAt,
      Value<int> rowid,
    });
typedef $$TopicVisitsTableUpdateCompanionBuilder =
    TopicVisitsCompanion Function({
      Value<String> topicId,
      Value<String?> sectionId,
      Value<DateTime> visitedAt,
      Value<int> rowid,
    });

class $$TopicVisitsTableFilterComposer
    extends Composer<_$AppDatabase, $TopicVisitsTable> {
  $$TopicVisitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get visitedAt => $composableBuilder(
    column: $table.visitedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TopicVisitsTableOrderingComposer
    extends Composer<_$AppDatabase, $TopicVisitsTable> {
  $$TopicVisitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get visitedAt => $composableBuilder(
    column: $table.visitedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TopicVisitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TopicVisitsTable> {
  $$TopicVisitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<String> get sectionId =>
      $composableBuilder(column: $table.sectionId, builder: (column) => column);

  GeneratedColumn<DateTime> get visitedAt =>
      $composableBuilder(column: $table.visitedAt, builder: (column) => column);
}

class $$TopicVisitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TopicVisitsTable,
          TopicVisitRow,
          $$TopicVisitsTableFilterComposer,
          $$TopicVisitsTableOrderingComposer,
          $$TopicVisitsTableAnnotationComposer,
          $$TopicVisitsTableCreateCompanionBuilder,
          $$TopicVisitsTableUpdateCompanionBuilder,
          (
            TopicVisitRow,
            BaseReferences<_$AppDatabase, $TopicVisitsTable, TopicVisitRow>,
          ),
          TopicVisitRow,
          PrefetchHooks Function()
        > {
  $$TopicVisitsTableTableManager(_$AppDatabase db, $TopicVisitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TopicVisitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TopicVisitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TopicVisitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> topicId = const Value.absent(),
                Value<String?> sectionId = const Value.absent(),
                Value<DateTime> visitedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TopicVisitsCompanion(
                topicId: topicId,
                sectionId: sectionId,
                visitedAt: visitedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String topicId,
                Value<String?> sectionId = const Value.absent(),
                required DateTime visitedAt,
                Value<int> rowid = const Value.absent(),
              }) => TopicVisitsCompanion.insert(
                topicId: topicId,
                sectionId: sectionId,
                visitedAt: visitedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TopicVisitsTable, TopicVisitRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TopicVisitsTable,
                    TopicVisitRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TopicVisitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TopicVisitsTable,
      TopicVisitRow,
      $$TopicVisitsTableFilterComposer,
      $$TopicVisitsTableOrderingComposer,
      $$TopicVisitsTableAnnotationComposer,
      $$TopicVisitsTableCreateCompanionBuilder,
      $$TopicVisitsTableUpdateCompanionBuilder,
      (
        TopicVisitRow,
        BaseReferences<_$AppDatabase, $TopicVisitsTable, TopicVisitRow>,
      ),
      TopicVisitRow,
      PrefetchHooks Function()
    >;
typedef $$QuizAttemptsTableCreateCompanionBuilder =
    QuizAttemptsCompanion Function({
      Value<int> id,
      required String topicId,
      required DateTime startedAt,
      Value<DateTime?> completedAt,
      Value<double> score,
      Value<String> answersJson,
    });
typedef $$QuizAttemptsTableUpdateCompanionBuilder =
    QuizAttemptsCompanion Function({
      Value<int> id,
      Value<String> topicId,
      Value<DateTime> startedAt,
      Value<DateTime?> completedAt,
      Value<double> score,
      Value<String> answersJson,
    });

class $$QuizAttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $QuizAttemptsTable> {
  $$QuizAttemptsTableFilterComposer({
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

  ColumnFilters<String> get topicId => $composableBuilder(
    column: $table.topicId,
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

  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answersJson => $composableBuilder(
    column: $table.answersJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuizAttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuizAttemptsTable> {
  $$QuizAttemptsTableOrderingComposer({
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

  ColumnOrderings<String> get topicId => $composableBuilder(
    column: $table.topicId,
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

  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answersJson => $composableBuilder(
    column: $table.answersJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuizAttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuizAttemptsTable> {
  $$QuizAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<String> get answersJson => $composableBuilder(
    column: $table.answersJson,
    builder: (column) => column,
  );
}

class $$QuizAttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuizAttemptsTable,
          QuizAttemptRow,
          $$QuizAttemptsTableFilterComposer,
          $$QuizAttemptsTableOrderingComposer,
          $$QuizAttemptsTableAnnotationComposer,
          $$QuizAttemptsTableCreateCompanionBuilder,
          $$QuizAttemptsTableUpdateCompanionBuilder,
          (
            QuizAttemptRow,
            BaseReferences<_$AppDatabase, $QuizAttemptsTable, QuizAttemptRow>,
          ),
          QuizAttemptRow,
          PrefetchHooks Function()
        > {
  $$QuizAttemptsTableTableManager(_$AppDatabase db, $QuizAttemptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuizAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuizAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuizAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> topicId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<double> score = const Value.absent(),
                Value<String> answersJson = const Value.absent(),
              }) => QuizAttemptsCompanion(
                id: id,
                topicId: topicId,
                startedAt: startedAt,
                completedAt: completedAt,
                score: score,
                answersJson: answersJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String topicId,
                required DateTime startedAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<double> score = const Value.absent(),
                Value<String> answersJson = const Value.absent(),
              }) => QuizAttemptsCompanion.insert(
                id: id,
                topicId: topicId,
                startedAt: startedAt,
                completedAt: completedAt,
                score: score,
                answersJson: answersJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuizAttemptsTable, QuizAttemptRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $QuizAttemptsTable,
                    QuizAttemptRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuizAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuizAttemptsTable,
      QuizAttemptRow,
      $$QuizAttemptsTableFilterComposer,
      $$QuizAttemptsTableOrderingComposer,
      $$QuizAttemptsTableAnnotationComposer,
      $$QuizAttemptsTableCreateCompanionBuilder,
      $$QuizAttemptsTableUpdateCompanionBuilder,
      (
        QuizAttemptRow,
        BaseReferences<_$AppDatabase, $QuizAttemptsTable, QuizAttemptRow>,
      ),
      QuizAttemptRow,
      PrefetchHooks Function()
    >;
typedef $$ExerciseProgressTableCreateCompanionBuilder =
    ExerciseProgressCompanion Function({
      required String exerciseId,
      required String status,
      Value<String> stepNotesJson,
      Value<String> revealedStepsJson,
      Value<int?> selfRating,
      Value<DateTime?> completedAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ExerciseProgressTableUpdateCompanionBuilder =
    ExerciseProgressCompanion Function({
      Value<String> exerciseId,
      Value<String> status,
      Value<String> stepNotesJson,
      Value<String> revealedStepsJson,
      Value<int?> selfRating,
      Value<DateTime?> completedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ExerciseProgressTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseProgressTable> {
  $$ExerciseProgressTableFilterComposer({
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

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stepNotesJson => $composableBuilder(
    column: $table.stepNotesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revealedStepsJson => $composableBuilder(
    column: $table.revealedStepsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get selfRating => $composableBuilder(
    column: $table.selfRating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExerciseProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseProgressTable> {
  $$ExerciseProgressTableOrderingComposer({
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

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stepNotesJson => $composableBuilder(
    column: $table.stepNotesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revealedStepsJson => $composableBuilder(
    column: $table.revealedStepsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get selfRating => $composableBuilder(
    column: $table.selfRating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExerciseProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseProgressTable> {
  $$ExerciseProgressTableAnnotationComposer({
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

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get stepNotesJson => $composableBuilder(
    column: $table.stepNotesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get revealedStepsJson => $composableBuilder(
    column: $table.revealedStepsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get selfRating => $composableBuilder(
    column: $table.selfRating,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ExerciseProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExerciseProgressTable,
          ExerciseProgressRow,
          $$ExerciseProgressTableFilterComposer,
          $$ExerciseProgressTableOrderingComposer,
          $$ExerciseProgressTableAnnotationComposer,
          $$ExerciseProgressTableCreateCompanionBuilder,
          $$ExerciseProgressTableUpdateCompanionBuilder,
          (
            ExerciseProgressRow,
            BaseReferences<
              _$AppDatabase,
              $ExerciseProgressTable,
              ExerciseProgressRow
            >,
          ),
          ExerciseProgressRow,
          PrefetchHooks Function()
        > {
  $$ExerciseProgressTableTableManager(
    _$AppDatabase db,
    $ExerciseProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExerciseProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExerciseProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> exerciseId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> stepNotesJson = const Value.absent(),
                Value<String> revealedStepsJson = const Value.absent(),
                Value<int?> selfRating = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseProgressCompanion(
                exerciseId: exerciseId,
                status: status,
                stepNotesJson: stepNotesJson,
                revealedStepsJson: revealedStepsJson,
                selfRating: selfRating,
                completedAt: completedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String exerciseId,
                required String status,
                Value<String> stepNotesJson = const Value.absent(),
                Value<String> revealedStepsJson = const Value.absent(),
                Value<int?> selfRating = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ExerciseProgressCompanion.insert(
                exerciseId: exerciseId,
                status: status,
                stepNotesJson: stepNotesJson,
                revealedStepsJson: revealedStepsJson,
                selfRating: selfRating,
                completedAt: completedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExerciseProgressTable, ExerciseProgressRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ExerciseProgressTable,
                    ExerciseProgressRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExerciseProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExerciseProgressTable,
      ExerciseProgressRow,
      $$ExerciseProgressTableFilterComposer,
      $$ExerciseProgressTableOrderingComposer,
      $$ExerciseProgressTableAnnotationComposer,
      $$ExerciseProgressTableCreateCompanionBuilder,
      $$ExerciseProgressTableUpdateCompanionBuilder,
      (
        ExerciseProgressRow,
        BaseReferences<
          _$AppDatabase,
          $ExerciseProgressTable,
          ExerciseProgressRow
        >,
      ),
      ExerciseProgressRow,
      PrefetchHooks Function()
    >;
typedef $$BookmarksTableCreateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  required String targetType,
  required String targetId,
  required DateTime createdAt,
});
typedef $$BookmarksTableUpdateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  Value<String> targetType,
  Value<String> targetId,
  Value<DateTime> createdAt,
});

class $$BookmarksTableFilterComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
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

  ColumnFilters<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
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

  ColumnOrderings<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookmarksTable,
          BookmarkRow,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (
            BookmarkRow,
            BaseReferences<_$AppDatabase, $BookmarksTable, BookmarkRow>,
          ),
          BookmarkRow,
          PrefetchHooks Function()
        > {
  $$BookmarksTableTableManager(_$AppDatabase db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> targetType = const Value.absent(),
                Value<String> targetId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BookmarksCompanion(
                id: id,
                targetType: targetType,
                targetId: targetId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String targetType,
                required String targetId,
                required DateTime createdAt,
              }) => BookmarksCompanion.insert(
                id: id,
                targetType: targetType,
                targetId: targetId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookmarksTable, BookmarkRow>(table),
                  BaseReferences<_$AppDatabase, $BookmarksTable, BookmarkRow>(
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

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookmarksTable,
      BookmarkRow,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (
        BookmarkRow,
        BaseReferences<_$AppDatabase, $BookmarksTable, BookmarkRow>,
      ),
      BookmarkRow,
      PrefetchHooks Function()
    >;
typedef $$DailyActivityTableCreateCompanionBuilder =
    DailyActivityCompanion Function({
      required String day,
      Value<int> reviews,
      Value<int> newCards,
      Value<int> sectionsRead,
      Value<int> quizAnswers,
      Value<int> exercisesCompleted,
      Value<int> studySeconds,
      Value<int> rowid,
    });
typedef $$DailyActivityTableUpdateCompanionBuilder =
    DailyActivityCompanion Function({
      Value<String> day,
      Value<int> reviews,
      Value<int> newCards,
      Value<int> sectionsRead,
      Value<int> quizAnswers,
      Value<int> exercisesCompleted,
      Value<int> studySeconds,
      Value<int> rowid,
    });

class $$DailyActivityTableFilterComposer
    extends Composer<_$AppDatabase, $DailyActivityTable> {
  $$DailyActivityTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviews => $composableBuilder(
    column: $table.reviews,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newCards => $composableBuilder(
    column: $table.newCards,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sectionsRead => $composableBuilder(
    column: $table.sectionsRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quizAnswers => $composableBuilder(
    column: $table.quizAnswers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get exercisesCompleted => $composableBuilder(
    column: $table.exercisesCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get studySeconds => $composableBuilder(
    column: $table.studySeconds,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyActivityTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyActivityTable> {
  $$DailyActivityTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviews => $composableBuilder(
    column: $table.reviews,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newCards => $composableBuilder(
    column: $table.newCards,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sectionsRead => $composableBuilder(
    column: $table.sectionsRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quizAnswers => $composableBuilder(
    column: $table.quizAnswers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get exercisesCompleted => $composableBuilder(
    column: $table.exercisesCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get studySeconds => $composableBuilder(
    column: $table.studySeconds,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyActivityTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyActivityTable> {
  $$DailyActivityTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get reviews =>
      $composableBuilder(column: $table.reviews, builder: (column) => column);

  GeneratedColumn<int> get newCards =>
      $composableBuilder(column: $table.newCards, builder: (column) => column);

  GeneratedColumn<int> get sectionsRead => $composableBuilder(
    column: $table.sectionsRead,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quizAnswers => $composableBuilder(
    column: $table.quizAnswers,
    builder: (column) => column,
  );

  GeneratedColumn<int> get exercisesCompleted => $composableBuilder(
    column: $table.exercisesCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get studySeconds => $composableBuilder(
    column: $table.studySeconds,
    builder: (column) => column,
  );
}

class $$DailyActivityTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyActivityTable,
          DailyActivityRow,
          $$DailyActivityTableFilterComposer,
          $$DailyActivityTableOrderingComposer,
          $$DailyActivityTableAnnotationComposer,
          $$DailyActivityTableCreateCompanionBuilder,
          $$DailyActivityTableUpdateCompanionBuilder,
          (
            DailyActivityRow,
            BaseReferences<
              _$AppDatabase,
              $DailyActivityTable,
              DailyActivityRow
            >,
          ),
          DailyActivityRow,
          PrefetchHooks Function()
        > {
  $$DailyActivityTableTableManager(_$AppDatabase db, $DailyActivityTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyActivityTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyActivityTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyActivityTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<int> reviews = const Value.absent(),
                Value<int> newCards = const Value.absent(),
                Value<int> sectionsRead = const Value.absent(),
                Value<int> quizAnswers = const Value.absent(),
                Value<int> exercisesCompleted = const Value.absent(),
                Value<int> studySeconds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyActivityCompanion(
                day: day,
                reviews: reviews,
                newCards: newCards,
                sectionsRead: sectionsRead,
                quizAnswers: quizAnswers,
                exercisesCompleted: exercisesCompleted,
                studySeconds: studySeconds,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                Value<int> reviews = const Value.absent(),
                Value<int> newCards = const Value.absent(),
                Value<int> sectionsRead = const Value.absent(),
                Value<int> quizAnswers = const Value.absent(),
                Value<int> exercisesCompleted = const Value.absent(),
                Value<int> studySeconds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyActivityCompanion.insert(
                day: day,
                reviews: reviews,
                newCards: newCards,
                sectionsRead: sectionsRead,
                quizAnswers: quizAnswers,
                exercisesCompleted: exercisesCompleted,
                studySeconds: studySeconds,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyActivityTable, DailyActivityRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyActivityTable,
                    DailyActivityRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyActivityTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyActivityTable,
      DailyActivityRow,
      $$DailyActivityTableFilterComposer,
      $$DailyActivityTableOrderingComposer,
      $$DailyActivityTableAnnotationComposer,
      $$DailyActivityTableCreateCompanionBuilder,
      $$DailyActivityTableUpdateCompanionBuilder,
      (
        DailyActivityRow,
        BaseReferences<_$AppDatabase, $DailyActivityTable, DailyActivityRow>,
      ),
      DailyActivityRow,
      PrefetchHooks Function()
    >;
typedef $$RecentSearchesTableCreateCompanionBuilder =
    RecentSearchesCompanion Function({
      required String query,
      required DateTime lastUsedAt,
      Value<int> rowid,
    });
typedef $$RecentSearchesTableUpdateCompanionBuilder =
    RecentSearchesCompanion Function({
      Value<String> query,
      Value<DateTime> lastUsedAt,
      Value<int> rowid,
    });

class $$RecentSearchesTableFilterComposer
    extends Composer<_$AppDatabase, $RecentSearchesTable> {
  $$RecentSearchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get query => $composableBuilder(
    column: $table.query,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecentSearchesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecentSearchesTable> {
  $$RecentSearchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get query => $composableBuilder(
    column: $table.query,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecentSearchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecentSearchesTable> {
  $$RecentSearchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get query =>
      $composableBuilder(column: $table.query, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );
}

class $$RecentSearchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecentSearchesTable,
          RecentSearchRow,
          $$RecentSearchesTableFilterComposer,
          $$RecentSearchesTableOrderingComposer,
          $$RecentSearchesTableAnnotationComposer,
          $$RecentSearchesTableCreateCompanionBuilder,
          $$RecentSearchesTableUpdateCompanionBuilder,
          (
            RecentSearchRow,
            BaseReferences<
              _$AppDatabase,
              $RecentSearchesTable,
              RecentSearchRow
            >,
          ),
          RecentSearchRow,
          PrefetchHooks Function()
        > {
  $$RecentSearchesTableTableManager(
    _$AppDatabase db,
    $RecentSearchesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecentSearchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecentSearchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecentSearchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> query = const Value.absent(),
                Value<DateTime> lastUsedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecentSearchesCompanion(
                query: query,
                lastUsedAt: lastUsedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String query,
                required DateTime lastUsedAt,
                Value<int> rowid = const Value.absent(),
              }) => RecentSearchesCompanion.insert(
                query: query,
                lastUsedAt: lastUsedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecentSearchesTable, RecentSearchRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RecentSearchesTable,
                    RecentSearchRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecentSearchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecentSearchesTable,
      RecentSearchRow,
      $$RecentSearchesTableFilterComposer,
      $$RecentSearchesTableOrderingComposer,
      $$RecentSearchesTableAnnotationComposer,
      $$RecentSearchesTableCreateCompanionBuilder,
      $$RecentSearchesTableUpdateCompanionBuilder,
      (
        RecentSearchRow,
        BaseReferences<_$AppDatabase, $RecentSearchesTable, RecentSearchRow>,
      ),
      RecentSearchRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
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

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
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

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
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

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$AnalyticsQueueTableCreateCompanionBuilder =
    AnalyticsQueueCompanion Function({
      Value<int> id,
      required String name,
      required String propsJson,
      required DateTime createdAt,
    });
typedef $$AnalyticsQueueTableUpdateCompanionBuilder =
    AnalyticsQueueCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> propsJson,
      Value<DateTime> createdAt,
    });

class $$AnalyticsQueueTableFilterComposer
    extends Composer<_$AppDatabase, $AnalyticsQueueTable> {
  $$AnalyticsQueueTableFilterComposer({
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

  ColumnFilters<String> get propsJson => $composableBuilder(
    column: $table.propsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AnalyticsQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $AnalyticsQueueTable> {
  $$AnalyticsQueueTableOrderingComposer({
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

  ColumnOrderings<String> get propsJson => $composableBuilder(
    column: $table.propsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnalyticsQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnalyticsQueueTable> {
  $$AnalyticsQueueTableAnnotationComposer({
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

  GeneratedColumn<String> get propsJson =>
      $composableBuilder(column: $table.propsJson, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AnalyticsQueueTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnalyticsQueueTable,
          AnalyticsEventRow,
          $$AnalyticsQueueTableFilterComposer,
          $$AnalyticsQueueTableOrderingComposer,
          $$AnalyticsQueueTableAnnotationComposer,
          $$AnalyticsQueueTableCreateCompanionBuilder,
          $$AnalyticsQueueTableUpdateCompanionBuilder,
          (
            AnalyticsEventRow,
            BaseReferences<
              _$AppDatabase,
              $AnalyticsQueueTable,
              AnalyticsEventRow
            >,
          ),
          AnalyticsEventRow,
          PrefetchHooks Function()
        > {
  $$AnalyticsQueueTableTableManager(
    _$AppDatabase db,
    $AnalyticsQueueTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnalyticsQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnalyticsQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnalyticsQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> propsJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AnalyticsQueueCompanion(
                id: id,
                name: name,
                propsJson: propsJson,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String propsJson,
                required DateTime createdAt,
              }) => AnalyticsQueueCompanion.insert(
                id: id,
                name: name,
                propsJson: propsJson,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnalyticsQueueTable, AnalyticsEventRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AnalyticsQueueTable,
                    AnalyticsEventRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AnalyticsQueueTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnalyticsQueueTable,
      AnalyticsEventRow,
      $$AnalyticsQueueTableFilterComposer,
      $$AnalyticsQueueTableOrderingComposer,
      $$AnalyticsQueueTableAnnotationComposer,
      $$AnalyticsQueueTableCreateCompanionBuilder,
      $$AnalyticsQueueTableUpdateCompanionBuilder,
      (
        AnalyticsEventRow,
        BaseReferences<_$AppDatabase, $AnalyticsQueueTable, AnalyticsEventRow>,
      ),
      AnalyticsEventRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $SearchIndexTableManager get searchIndex =>
      $SearchIndexTableManager(_db, _db.searchIndex);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$ContentMetaTableTableManager get contentMeta =>
      $$ContentMetaTableTableManager(_db, _db.contentMeta);
  $$TracksTableTableManager get tracks =>
      $$TracksTableTableManager(_db, _db.tracks);
  $$ModulesTableTableManager get modules =>
      $$ModulesTableTableManager(_db, _db.modules);
  $$TopicsTableTableManager get topics =>
      $$TopicsTableTableManager(_db, _db.topics);
  $$SectionsTableTableManager get sections =>
      $$SectionsTableTableManager(_db, _db.sections);
  $$ContentImagesTableTableManager get contentImages =>
      $$ContentImagesTableTableManager(_db, _db.contentImages);
  $$CardsTableTableManager get cards =>
      $$CardsTableTableManager(_db, _db.cards);
  $$QuizQuestionsTableTableManager get quizQuestions =>
      $$QuizQuestionsTableTableManager(_db, _db.quizQuestions);
  $$ExercisesTableTableManager get exercises =>
      $$ExercisesTableTableManager(_db, _db.exercises);
  $$GlossaryTableTableManager get glossary =>
      $$GlossaryTableTableManager(_db, _db.glossary);
  $$CardStatesTableTableManager get cardStates =>
      $$CardStatesTableTableManager(_db, _db.cardStates);
  $$ReviewLogTableTableManager get reviewLog =>
      $$ReviewLogTableTableManager(_db, _db.reviewLog);
  $$SectionReadsTableTableManager get sectionReads =>
      $$SectionReadsTableTableManager(_db, _db.sectionReads);
  $$TopicVisitsTableTableManager get topicVisits =>
      $$TopicVisitsTableTableManager(_db, _db.topicVisits);
  $$QuizAttemptsTableTableManager get quizAttempts =>
      $$QuizAttemptsTableTableManager(_db, _db.quizAttempts);
  $$ExerciseProgressTableTableManager get exerciseProgress =>
      $$ExerciseProgressTableTableManager(_db, _db.exerciseProgress);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$DailyActivityTableTableManager get dailyActivity =>
      $$DailyActivityTableTableManager(_db, _db.dailyActivity);
  $$RecentSearchesTableTableManager get recentSearches =>
      $$RecentSearchesTableTableManager(_db, _db.recentSearches);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$AnalyticsQueueTableTableManager get analyticsQueue =>
      $$AnalyticsQueueTableTableManager(_db, _db.analyticsQueue);
}
