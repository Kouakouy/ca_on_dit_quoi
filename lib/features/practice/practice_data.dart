import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/network/api.dart';
import '../game/game_data.dart';

part 'practice_data.g.dart';

final practiceStoreProvider = Provider<PracticeStore>((ref) {
  final store = PracticeStore(
    LazyDatabase(() async {
      final directory = await getApplicationSupportDirectory();
      final file = File('${directory.path}/entrainement.sqlite');
      return NativeDatabase.createInBackground(file);
    }),
  );
  ref.onDispose(store.close);
  return store;
});

class ReviewedItems extends Table {
  TextColumn get questionId => text()();
  TextColumn get payload => text()();
  DateTimeColumn get reviewedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {questionId};
}

@DriftDatabase(tables: [ReviewedItems])
class PracticeStore extends _$PracticeStore {
  PracticeStore(super.executor);

  @override
  int get schemaVersion => 1;

  Future<void> remember(GameQuestion question, AnswerFeedback feedback) async {
    // Text-only items are self-contained even when the device is offline.
    if (question.mediaUrl != null || question.id != feedback.questionId) return;
    final payload = {
      'id': question.id,
      'statement': question.statement,
      'categoryName': question.categoryName,
      'options': question.options.map((option) => option.toJson()).toList(),
      'correctOptionId': feedback.correctOptionId,
      'explanation': feedback.explanation,
    };
    await into(reviewedItems).insertOnConflictUpdate(
      ReviewedItemsCompanion.insert(
        questionId: question.id,
        payload: jsonEncode(payload),
        reviewedAt: DateTime.now(),
      ),
    );
  }

  Future<List<PracticeQuestion>> questions() async {
    final query = select(reviewedItems)
      ..orderBy([(table) => OrderingTerm.desc(table.reviewedAt)])
      ..limit(10);
    return [
      for (final item in await query.get())
        PracticeQuestion.fromJson(jsonDecode(item.payload) as Json),
    ];
  }
}

class PracticeQuestion {
  const PracticeQuestion({
    required this.statement,
    required this.options,
    required this.correctOptionId,
    required this.explanation,
    this.categoryName,
  });

  factory PracticeQuestion.fromJson(Json json) => PracticeQuestion(
    statement: json['statement'] as String,
    categoryName: json['categoryName'] as String?,
    options: readOptions(json['options']),
    correctOptionId: json['correctOptionId'] as String,
    explanation: json['explanation'] as String?,
  );

  final String statement;
  final String? categoryName;
  final List<AnswerOption> options;
  final String correctOptionId;
  final String? explanation;
}
