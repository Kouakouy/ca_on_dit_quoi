import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/widgets/components.dart';
import '../game/game_page.dart';
import 'practice_data.dart';

final _practiceQuestions = FutureProvider.autoDispose<List<PracticeQuestion>>(
  (ref) => ref.watch(practiceStoreProvider).questions(),
);

class PracticePage extends ConsumerWidget {
  const PracticePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Entraînement hors ligne')),
    body: SafeArea(
      child: ref
          .watch(_practiceQuestions)
          .when(
            loading: () => const LoadingBlock(),
            error: (error, _) => ScreenBody(
              children: [
                StatusCard.error(
                  error,
                  () => ref.invalidate(_practiceQuestions),
                ),
              ],
            ),
            data: (questions) => questions.isEmpty
                ? const ScreenBody(
                    children: [
                      StatusCard(
                        mark: 'À GARDER',
                        message: 'Joue une partie en ligne pour retrouver ici les questions texte déjà corrigées.',
                      ),
                    ],
                  )
                : _PracticeRound(questions: questions),
          ),
    ),
  );
}

class _PracticeRound extends StatefulWidget {
  const _PracticeRound({required this.questions});

  final List<PracticeQuestion> questions;

  @override
  State<_PracticeRound> createState() => _PracticeRoundState();
}

class _PracticeRoundState extends State<_PracticeRound> {
  int _index = 0;
  int _correct = 0;
  String? _choice;

  void _choose(PracticeQuestion question, String optionId) {
    if (_choice != null) return;
    setState(() {
      _choice = optionId;
      if (optionId == question.correctOptionId) _correct++;
    });
  }

  void _next() => setState(() {
    _index++;
    _choice = null;
  });

  @override
  Widget build(BuildContext context) {
    final count = widget.questions.length;
    final text = Theme.of(context).textTheme;
    if (_index >= count) {
      final label = _correct == 1 ? 'bonne réponse' : 'bonnes réponses';
      return ScreenBody(
        children: [
          Text('Entraînement terminé', style: text.headlineMedium),
          const SizedBox(height: 12),
          SurfaceCard(
            child: Text('$_correct $label sur $count', style: text.titleLarge),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () => setState(() {
              _index = 0;
              _correct = 0;
              _choice = null;
            }),
            child: const Text('Rejouer'),
          ),
        ],
      );
    }

    final question = widget.questions[_index];
    return ScreenBody(
      key: ValueKey(_index),
      children: [
        const Text(
          'Partie locale · sans XP ni classement',
          style: TextStyle(color: Palette.muted),
        ),
        const SizedBox(height: 7),
        Text('Question ${_index + 1} sur $count', style: text.titleMedium),
        if (question.categoryName case final category?) ...[
          const SizedBox(height: 6),
          Text(
            category.toUpperCase(),
            style: const TextStyle(
              color: Palette.forest,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(question.statement, style: text.headlineMedium),
        const SizedBox(height: 16),
        for (final (index, option) in question.options.indexed) ...[
          AnswerTile(
            label: option.label,
            index: index,
            color: _choice == null
                ? Palette.paper
                : option.id == question.correctOptionId
                ? Palette.paleGreen
                : option.id == _choice
                ? Palette.paleOrange
                : Palette.paper,
            onTap: _choice == null ? () => _choose(question, option.id) : null,
          ),
          const SizedBox(height: 8),
        ],
        if (_choice != null) ...[
          const SizedBox(height: 5),
          Text(
            _choice == question.correctOptionId
                ? 'Bonne réponse !'
                : 'Réponse incorrecte',
            style: text.titleMedium,
          ),
          if (question.explanation case final explanation?) Text(explanation),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _next,
            child: Text(
              _index + 1 == count ? 'Voir le bilan' : 'Question suivante',
            ),
          ),
        ],
      ],
    );
  }
}
