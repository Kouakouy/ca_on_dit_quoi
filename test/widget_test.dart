import 'dart:convert';
import 'dart:typed_data';

import 'package:ca_dit_quoi/app/app.dart';
import 'package:ca_dit_quoi/core/network/api.dart';
import 'package:ca_dit_quoi/features/game/game_data.dart';
import 'package:ca_dit_quoi/features/practice/practice_data.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

const _baseUrl = 'http://127.0.0.1:3000/api/v1';

void main() {
  testWidgets('crée le profil puis affiche le résultat officiel de la partie', (
    tester,
  ) async {
    final server = _TestServer();
    final cache = await _openApp(tester, server);

    expect(find.text('Tu connais vraiment\nton pays ?'), findsOneWidget);
    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Awa 225');
    await tester.ensureVisible(find.text('Créer mon profil'));
    await tester.tap(find.text('Créer mon profil'));
    await tester.pumpAndSettle();
    expect(server.registration, {
      'nickname': 'Awa 225',
      'avatarKey': 'avatar-01',
    });
    expect(find.text('On joue, Awa 225 ?'), findsOneWidget);

    await _startGame(tester);

    expect(
      find.text('Quelle est la capitale politique de la Côte d’Ivoire ?'),
      findsOneWidget,
    );
    expect(find.text('Résultat officiel'), findsNothing);
    await tester.tap(find.text('Yamoussoukro'));
    await tester.pumpAndSettle();
    expect(server.answers, [
      {'questionId': 'question-1', 'optionId': 'a'},
    ]);
    expect(server.completed, 1);
    expect(find.text('Résultat officiel'), findsOneWidget);
    expect(find.text('133 pts'), findsOneWidget);
    expect(find.text('+10 XP'), findsOneWidget);
    expect(find.text('Première partie'), findsOneWidget);
    expect(cache.items, hasLength(1));
  });

  testWidgets('reprend la même soumission après une coupure réseau', (
    tester,
  ) async {
    final server = _TestServer()..loseFirstAnswerResponse = true;
    await _openApp(tester, server, signedIn: true);
    await _startGame(tester);

    await tester.tap(find.text('Yamoussoukro'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Connexion indisponible'), findsOneWidget);
    expect(server.answers, hasLength(1));

    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(server.answers, hasLength(2));
    expect(server.answers[1], server.answers[0]);
    expect(server.completed, 1);
    expect(find.text('133 pts'), findsOneWidget);
  });

  testWidgets('soumet une expiration après la fin du compte à rebours', (
    tester,
  ) async {
    final server = _TestServer();
    await _openApp(tester, server, signedIn: true);
    await _startGame(tester);

    expect(server.answers, isEmpty);
    server.now = server.now.add(const Duration(seconds: 16));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(server.answers, [
      {'questionId': 'question-1', 'optionId': null},
    ]);
    expect(find.text('Temps écoulé'), findsOneWidget);
    expect(find.text('0 pts'), findsOneWidget);
  });

  testWidgets('joue hors ligne avec une correction mise en cache', (
    tester,
  ) async {
    final server = _TestServer();
    final cache = await _openApp(tester, server, signedIn: true);
    cache.items.add(
      const PracticeQuestion(
        statement: 'Une question déjà corrigée',
        options: [AnswerOption('a', 'Choix A'), AnswerOption('b', 'Choix B')],
        correctOptionId: 'a',
        explanation: null,
      ),
    );
    final requests = server.requests;
    await tester.scrollUntilVisible(find.text('Entraînement hors ligne'), 150);
    await tester.tap(find.text('Entraînement hors ligne'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Choix A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voir le bilan'));
    await tester.pumpAndSettle();

    expect(find.text('1 bonne réponse sur 1'), findsOneWidget);
    expect(server.requests, requests);
  });
}

Future<_TestPracticeStore> _openApp(
  WidgetTester tester,
  _TestServer server, {
  bool signedIn = false,
}) async {
  tester.view.physicalSize = const Size(410, 870);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  FlutterSecureStorage.setMockInitialValues(
    signedIn ? {'player:$_baseUrl': 'demo-token'} : {},
  );
  final cache = _TestPracticeStore();
  final api = ApiClient(
    _baseUrl,
    clock: () => server.now,
    transport: Dio()..httpClientAdapter = server,
  );
  addTearDown(api.close);
  addTearDown(cache.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiProvider.overrideWithValue(api),
        practiceStoreProvider.overrideWithValue(cache),
      ],
      child: const QuizApp(),
    ),
  );
  await tester.pumpAndSettle();
  return cache;
}

Future<void> _startGame(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Quiz ivoirien'));
  await tester.tap(find.text('Quiz ivoirien'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('C’est parti !'));
  await tester.tap(find.text('C’est parti !'));
  await tester.pumpAndSettle();
}

class _TestPracticeStore extends PracticeStore {
  _TestPracticeStore() : super(NativeDatabase.memory());

  final items = <PracticeQuestion>[];

  @override
  Future<void> remember(GameQuestion question, AnswerFeedback feedback) async {
    items.add(
      PracticeQuestion(
        statement: question.statement,
        options: question.options,
        correctOptionId: feedback.correctOptionId,
        explanation: feedback.explanation,
      ),
    );
  }

  @override
  Future<List<PracticeQuestion>> questions() async => List.of(items);
}

class _TestServer implements HttpClientAdapter {
  DateTime now = DateTime.utc(2026, 12, 9, 17);
  bool loseFirstAnswerResponse = false;
  int requests = 0;
  int completed = 0;
  Json? registration;
  final answers = <Json>[];

  Json _session({bool hasQuestion = true}) => {
    'id': 'session-1',
    'status': 'IN_PROGRESS',
    'questionCount': 1,
    'question': hasQuestion
        ? {
            'id': 'question-1',
            'position': 1,
            'statement':
                'Quelle est la capitale politique de la Côte d’Ivoire ?',
            'difficulty': 'EASY',
            'options': [
              {'id': 'a', 'label': 'Yamoussoukro'},
              {'id': 'b', 'label': 'Abidjan'},
            ],
            'deadlineAt': now
                .add(const Duration(seconds: 15))
                .toIso8601String(),
          }
        : null,
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests++;
    final path = options.uri.path.replaceFirst('/api/v1/', '');
    final body = options.data;
    if (path == 'players/anonymous') {
      registration = body as Json;
      return _json({'accessToken': 'demo-token'}, 201);
    }
    if (path == 'game-modes') {
      return _json([
        {
          'code': 'quiz-ivoirien',
          'name': 'Quiz ivoirien',
          'description': 'Culture et histoire.',
        },
      ]);
    }
    if (path == 'daily-challenges/current') {
      return _json({'date': '2026-12-09', 'questionCount': 10});
    }
    expect(options.headers['authorization'], 'Bearer demo-token');

    if (path == 'players/me') {
      return _json({
        'nickname': 'Awa 225',
        'avatarKey': 'avatar-01',
        'totalXp': 10 * completed,
        'level': 'Débutant',
        'badges': [],
      });
    }
    if (path == 'game-sessions' && options.method == 'POST') {
      expect(options.headers['Idempotency-Key'], isNotEmpty);
      expect(body, {'modeCode': 'quiz-ivoirien'});
      return _json(_session(), 201);
    }
    if (path == 'game-sessions/session-1/answers') {
      final answer = body as Json;
      answers.add(answer);
      if (loseFirstAnswerResponse && answers.length == 1) {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      }
      final timeout = answer['optionId'] == null;
      return _json({
        'answer': {
          'questionId': 'question-1',
          'correctOptionId': 'a',
          'explanation': 'La capitale politique est Yamoussoukro.',
          'isCorrect': !timeout,
          'timedOut': timeout,
          'pointsAwarded': timeout ? 0 : 133,
        },
        'session': _session(hasQuestion: false),
      });
    }
    if (path == 'game-sessions/session-1/complete') {
      expect(body, isNull);
      completed++;
      final timeout = answers.last['optionId'] == null;
      return _json({
        'modeCode': 'quiz-ivoirien',
        'completedAt': now.toIso8601String(),
        'score': timeout ? 0 : 133,
        'correct': timeout ? 0 : 1,
        'wrong': 0,
        'timedOut': timeout ? 1 : 0,
        'durationMs': 4200,
        'xpEarned': timeout ? 0 : 10,
        'badges': [
          {'code': 'FIRST_GAME', 'name': 'Première partie'},
        ],
      });
    }
    return _json({'code': 'NOT_FOUND'}, 404);
  }

  ResponseBody _json(Object value, [int status = 200]) =>
      ResponseBody.fromString(
        jsonEncode(value),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}
