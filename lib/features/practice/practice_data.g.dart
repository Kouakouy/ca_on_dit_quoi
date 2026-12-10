// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'practice_data.dart';

// ignore_for_file: type=lint
class $ReviewedItemsTable extends ReviewedItems
    with TableInfo<$ReviewedItemsTable, ReviewedItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewedItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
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
  @override
  List<GeneratedColumn> get $columns => [questionId, payload, reviewedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reviewed_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewedItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {questionId};
  @override
  ReviewedItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewedItem(
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reviewed_at'],
      )!,
    );
  }

  @override
  $ReviewedItemsTable createAlias(String alias) {
    return $ReviewedItemsTable(attachedDatabase, alias);
  }
}

class ReviewedItem extends DataClass implements Insertable<ReviewedItem> {
  final String questionId;
  final String payload;
  final DateTime reviewedAt;
  const ReviewedItem({
    required this.questionId,
    required this.payload,
    required this.reviewedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['question_id'] = Variable<String>(questionId);
    map['payload'] = Variable<String>(payload);
    map['reviewed_at'] = Variable<DateTime>(reviewedAt);
    return map;
  }

  ReviewedItemsCompanion toCompanion(bool nullToAbsent) {
    return ReviewedItemsCompanion(
      questionId: Value(questionId),
      payload: Value(payload),
      reviewedAt: Value(reviewedAt),
    );
  }

  factory ReviewedItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewedItem(
      questionId: serializer.fromJson<String>(json['questionId']),
      payload: serializer.fromJson<String>(json['payload']),
      reviewedAt: serializer.fromJson<DateTime>(json['reviewedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'questionId': serializer.toJson<String>(questionId),
      'payload': serializer.toJson<String>(payload),
      'reviewedAt': serializer.toJson<DateTime>(reviewedAt),
    };
  }

  ReviewedItem copyWith({
    String? questionId,
    String? payload,
    DateTime? reviewedAt,
  }) => ReviewedItem(
    questionId: questionId ?? this.questionId,
    payload: payload ?? this.payload,
    reviewedAt: reviewedAt ?? this.reviewedAt,
  );
  ReviewedItem copyWithCompanion(ReviewedItemsCompanion data) {
    return ReviewedItem(
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      payload: data.payload.present ? data.payload.value : this.payload,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewedItem(')
          ..write('questionId: $questionId, ')
          ..write('payload: $payload, ')
          ..write('reviewedAt: $reviewedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(questionId, payload, reviewedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewedItem &&
          other.questionId == this.questionId &&
          other.payload == this.payload &&
          other.reviewedAt == this.reviewedAt);
}

class ReviewedItemsCompanion extends UpdateCompanion<ReviewedItem> {
  final Value<String> questionId;
  final Value<String> payload;
  final Value<DateTime> reviewedAt;
  final Value<int> rowid;
  const ReviewedItemsCompanion({
    this.questionId = const Value.absent(),
    this.payload = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewedItemsCompanion.insert({
    required String questionId,
    required String payload,
    required DateTime reviewedAt,
    this.rowid = const Value.absent(),
  }) : questionId = Value(questionId),
       payload = Value(payload),
       reviewedAt = Value(reviewedAt);
  static Insertable<ReviewedItem> custom({
    Expression<String>? questionId,
    Expression<String>? payload,
    Expression<DateTime>? reviewedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (questionId != null) 'question_id': questionId,
      if (payload != null) 'payload': payload,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewedItemsCompanion copyWith({
    Value<String>? questionId,
    Value<String>? payload,
    Value<DateTime>? reviewedAt,
    Value<int>? rowid,
  }) {
    return ReviewedItemsCompanion(
      questionId: questionId ?? this.questionId,
      payload: payload ?? this.payload,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewedItemsCompanion(')
          ..write('questionId: $questionId, ')
          ..write('payload: $payload, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$PracticeStore extends GeneratedDatabase {
  _$PracticeStore(QueryExecutor e) : super(e);
  $PracticeStoreManager get managers => $PracticeStoreManager(this);
  late final $ReviewedItemsTable reviewedItems = $ReviewedItemsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [reviewedItems];
}

typedef $$ReviewedItemsTableCreateCompanionBuilder =
    ReviewedItemsCompanion Function({
      required String questionId,
      required String payload,
      required DateTime reviewedAt,
      Value<int> rowid,
    });
typedef $$ReviewedItemsTableUpdateCompanionBuilder =
    ReviewedItemsCompanion Function({
      Value<String> questionId,
      Value<String> payload,
      Value<DateTime> reviewedAt,
      Value<int> rowid,
    });

class $$ReviewedItemsTableFilterComposer
    extends Composer<_$PracticeStore, $ReviewedItemsTable> {
  $$ReviewedItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewedItemsTableOrderingComposer
    extends Composer<_$PracticeStore, $ReviewedItemsTable> {
  $$ReviewedItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewedItemsTableAnnotationComposer
    extends Composer<_$PracticeStore, $ReviewedItemsTable> {
  $$ReviewedItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );
}

class $$ReviewedItemsTableTableManager
    extends
        RootTableManager<
          _$PracticeStore,
          $ReviewedItemsTable,
          ReviewedItem,
          $$ReviewedItemsTableFilterComposer,
          $$ReviewedItemsTableOrderingComposer,
          $$ReviewedItemsTableAnnotationComposer,
          $$ReviewedItemsTableCreateCompanionBuilder,
          $$ReviewedItemsTableUpdateCompanionBuilder,
          (
            ReviewedItem,
            BaseReferences<_$PracticeStore, $ReviewedItemsTable, ReviewedItem>,
          ),
          ReviewedItem,
          PrefetchHooks Function()
        > {
  $$ReviewedItemsTableTableManager(
    _$PracticeStore db,
    $ReviewedItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewedItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewedItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewedItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> questionId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> reviewedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewedItemsCompanion(
                questionId: questionId,
                payload: payload,
                reviewedAt: reviewedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String questionId,
                required String payload,
                required DateTime reviewedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReviewedItemsCompanion.insert(
                questionId: questionId,
                payload: payload,
                reviewedAt: reviewedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewedItemsTable, ReviewedItem>(table),
                  BaseReferences<
                    _$PracticeStore,
                    $ReviewedItemsTable,
                    ReviewedItem
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReviewedItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$PracticeStore,
      $ReviewedItemsTable,
      ReviewedItem,
      $$ReviewedItemsTableFilterComposer,
      $$ReviewedItemsTableOrderingComposer,
      $$ReviewedItemsTableAnnotationComposer,
      $$ReviewedItemsTableCreateCompanionBuilder,
      $$ReviewedItemsTableUpdateCompanionBuilder,
      (
        ReviewedItem,
        BaseReferences<_$PracticeStore, $ReviewedItemsTable, ReviewedItem>,
      ),
      ReviewedItem,
      PrefetchHooks Function()
    >;

class $PracticeStoreManager {
  final _$PracticeStore _db;
  $PracticeStoreManager(this._db);
  $$ReviewedItemsTableTableManager get reviewedItems =>
      $$ReviewedItemsTableTableManager(_db, _db.reviewedItems);
}
