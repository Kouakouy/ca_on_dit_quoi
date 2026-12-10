import 'package:ca_dit_quoi/features/game/game_data.dart';
import 'package:ca_dit_quoi/features/practice/practice_data.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('conserve une seule correction par question texte', () async {
    final store = PracticeStore(NativeDatabase.memory());
    addTearDown(store.close);

    GameQuestion question(String id, {String? media}) => GameQuestion(
      id: id,
      position: 1,
      statement: 'Question $id',
      difficulty: 'EASY',
      options: const [
        AnswerOption('a', 'Choix A'),
        AnswerOption('b', 'Choix B'),
      ],
      deadline: DateTime.utc(2026, 12, 9),
      mediaUrl: media,
    );

    AnswerFeedback feedback(String id, String correctOptionId) =>
        AnswerFeedback(
          questionId: id,
          correctOptionId: correctOptionId,
          isCorrect: true,
          timedOut: false,
          points: 100,
        );

    expect(await store.questions(), isEmpty);
    await store.remember(question('texte'), feedback('texte', 'a'));
    await store.remember(question('texte'), feedback('texte', 'b'));
    await store.remember(
      question('image', media: 'https://example.test/illustration.jpg'),
      feedback('image', 'a'),
    );

    final cached = await store.questions();
    expect(cached, hasLength(1));
    expect(cached.single.correctOptionId, 'b');
    expect(cached.single.options, hasLength(2));
  });
}
