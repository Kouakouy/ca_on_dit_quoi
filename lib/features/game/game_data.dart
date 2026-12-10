import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api.dart';
import '../../core/storage/local_state.dart';
import '../profile/profile_data.dart';

final gameApiProvider = Provider<GameApi>(
  (ref) => GameApi(ref.watch(apiProvider), () => playerToken(ref)),
);

final modesProvider = FutureProvider.autoDispose<List<GameMode>>(
  (ref) => ref.watch(gameApiProvider).modes(),
);

final challengeProvider = FutureProvider.autoDispose<DailyChallenge>(
  (ref) => ref.watch(gameApiProvider).challenge(),
);

final savedGameProvider = FutureProvider.autoDispose<SavedGame?>(
  (ref) => ref.watch(localStateProvider).readGame(),
);

class GameApi {
  GameApi(this._api, this._token);

  final ApiClient _api;
  final String Function() _token;

  DateTime get now => _api.serverNow;

  Future<List<GameMode>> modes() async => [
    for (final row in await _api.get<List<dynamic>>('game-modes'))
      GameMode.fromJson(row as Json),
  ];

  Future<DailyChallenge> challenge() async =>
      DailyChallenge.fromJson(await _api.get<Json>('daily-challenges/current'));

  Future<GameSession> start(String mode, String key) async =>
      GameSession.fromJson(
        await _api.post<Json>(
          'game-sessions',
          token: _token(),
          body: {'modeCode': mode},
          idempotencyKey: key,
        ),
      );

  Future<GameSession> startDaily() async => GameSession.fromJson(
    await _api.post<Json>('daily-challenges/current/attempts', token: _token()),
  );

  Future<GameSession> session(String id) async => GameSession.fromJson(
    await _api.get<Json>('game-sessions/$id', token: _token()),
  );

  Future<AnswerSubmission> answer(
    String sessionId,
    String questionId,
    String? optionId,
  ) async => AnswerSubmission.fromJson(
    await _api.post<Json>(
      'game-sessions/$sessionId/answers',
      token: _token(),
      body: {'questionId': questionId, 'optionId': optionId},
    ),
  );

  Future<GameResult> complete(String id) async => GameResult.fromJson(
    await _api.post<Json>('game-sessions/$id/complete', token: _token()),
  );

  Future<void> report(String questionId, String reason, String details) async {
    await _api.post<Json>(
      'questions/$questionId/reports',
      token: _token(),
      body: {'reason': reason, if (details.isNotEmpty) 'details': details},
    );
  }
}

class GameMode {
  const GameMode({
    required this.code,
    required this.name,
    required this.description,
    required this.sortOrder,
    required this.accentColor,
    required this.artworkKey,
    required this.requiresMedia,
  });

  factory GameMode.fromJson(Json data) => GameMode(
    code: data['code'] as String,
    name: data['name'] as String,
    description: data['description'] as String?,
    sortOrder: data['sortOrder'] as int? ?? 100,
    accentColor: data['accentColor'] as String? ?? '#17623C',
    artworkKey: data['artworkKey'] as String? ?? 'generic',
    requiresMedia: data['requiresMedia'] as bool? ?? false,
  );

  final String code;
  final String name;
  final String? description;
  final int sortOrder;
  final String accentColor;
  final String artworkKey;
  final bool requiresMedia;
}

class DailyChallenge {
  const DailyChallenge(this.date, this.modeCode, this.questionCount);

  factory DailyChallenge.fromJson(Json data) => DailyChallenge(
    data['date'] as String,
    data['modeCode'] as String,
    data['questionCount'] as int,
  );

  final String date;
  final String modeCode;
  final int questionCount;
}

class GameSession {
  const GameSession({
    required this.id,
    required this.status,
    required this.questionCount,
    required this.question,
  });

  factory GameSession.fromJson(Json data) => GameSession(
    id: data['id'] as String,
    status: data['status'] as String,
    questionCount: data['questionCount'] as int,
    question: data['question'] == null
        ? null
        : GameQuestion.fromJson(data['question'] as Json),
  );

  final String id;
  final String status;
  final int questionCount;
  final GameQuestion? question;

  bool get isExpired => status == 'EXPIRED' || status == 'ABANDONED';
}

class GameQuestion {
  const GameQuestion({
    required this.id,
    required this.position,
    required this.statement,
    required this.difficulty,
    required this.options,
    required this.deadline,
    this.categoryName,
    this.mediaUrl,
    this.mediaCredit,
  });

  factory GameQuestion.fromJson(Json data) => GameQuestion(
    id: data['id'] as String,
    position: data['position'] as int,
    statement: data['statement'] as String,
    categoryName: data['categoryName'] as String?,
    difficulty: data['difficulty'] as String,
    options: readOptions(data['options']),
    deadline: DateTime.parse(data['deadlineAt'] as String).toUtc(),
    mediaUrl: data['mediaUrl'] as String?,
    mediaCredit: data['mediaCredit'] as String?,
  );

  final String id;
  final int position;
  final String statement;
  final String? categoryName;
  final String difficulty;
  final List<AnswerOption> options;
  final DateTime deadline;
  final String? mediaUrl;
  final String? mediaCredit;

  String get difficultyLabel => switch (difficulty) {
    'EASY' => 'Facile',
    'MEDIUM' => 'Intermédiaire',
    'HARD' => 'Difficile',
    _ => 'Question',
  };
}

List<AnswerOption> readOptions(Object? data) => [
  for (final row in data as List<dynamic>) AnswerOption.fromJson(row as Json),
];

class AnswerOption {
  const AnswerOption(this.id, this.label);

  factory AnswerOption.fromJson(Json data) =>
      AnswerOption(data['id'] as String, data['label'] as String);

  final String id;
  final String label;

  Json toJson() => {'id': id, 'label': label};
}

class AnswerSubmission {
  const AnswerSubmission(this.feedback, this.session);

  factory AnswerSubmission.fromJson(Json data) => AnswerSubmission(
    AnswerFeedback.fromJson(data['answer'] as Json),
    GameSession.fromJson(data['session'] as Json),
  );

  final AnswerFeedback feedback;
  final GameSession session;
}

class AnswerFeedback {
  const AnswerFeedback({
    required this.questionId,
    required this.correctOptionId,
    required this.isCorrect,
    required this.timedOut,
    required this.points,
    this.explanation,
  });

  factory AnswerFeedback.fromJson(Json data) => AnswerFeedback(
    questionId: data['questionId'] as String,
    correctOptionId: data['correctOptionId'] as String,
    isCorrect: data['isCorrect'] as bool,
    timedOut: data['timedOut'] as bool,
    points: data['pointsAwarded'] as int,
    explanation: data['explanation'] as String?,
  );

  final String questionId;
  final String correctOptionId;
  final bool isCorrect;
  final bool timedOut;
  final int points;
  final String? explanation;
}

class GameResult {
  const GameResult({
    required this.modeCode,
    required this.completedAt,
    required this.score,
    required this.correct,
    required this.wrong,
    required this.timedOut,
    required this.durationMs,
    required this.xp,
    required this.badges,
  });

  factory GameResult.fromJson(Json data) => GameResult(
    modeCode: data['modeCode'] as String,
    completedAt: DateTime.parse(data['completedAt'] as String).toUtc(),
    score: data['score'] as int,
    correct: data['correct'] as int,
    wrong: data['wrong'] as int,
    timedOut: data['timedOut'] as int,
    durationMs: data['durationMs'] as int,
    xp: data['xpEarned'] as int,
    badges: data.containsKey('badges') ? readBadges(data['badges']) : [],
  );

  final String modeCode;
  final DateTime completedAt;
  final int score;
  final int correct;
  final int wrong;
  final int timedOut;
  final int durationMs;
  final int xp;
  final List<BadgeAward> badges;
}
