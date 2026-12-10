import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/network/api.dart';
import '../../core/storage/local_state.dart';
import '../../core/widgets/components.dart';
import '../practice/practice_data.dart';
import '../profile/profile_data.dart';
import 'game_data.dart';
import 'mode_style.dart';
import 'report_sheet.dart';

class GamePage extends ConsumerStatefulWidget {
  const GamePage({super.key, required this.id, this.initialSession});

  final String id;
  final GameSession? initialSession;

  @override
  ConsumerState<GamePage> createState() => _GamePageState();
}

class _GamePageState extends ConsumerState<GamePage> {
  final _scroll = ScrollController();
  GameSession? _session;
  SavedGame? _pending;
  AnswerFeedback? _feedback;
  String? _correctLabel;
  GameResult? _result;
  Object? _error;
  Timer? _timer;
  DateTime? _nextTimeoutAttempt;
  int _seconds = 15;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_load(initial: widget.initialSession));
    });
    _timer = Timer.periodic(const Duration(milliseconds: 125), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load({GameSession? initial}) async {
    if (_busy) return;
    final api = ref.read(gameApiProvider);
    final store = ref.read(localStateProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final saved = await store.readGame();
      final session = initial?.id == widget.id
          ? initial!
          : await api.session(widget.id);
      if (!mounted) return;
      if (session.isExpired) {
        await store.clearGame(widget.id);
        if (!mounted) return;
        ref.invalidate(savedGameProvider);
      } else {
        _pending = saved?.id == session.id && saved?.questionId != null
            ? saved
            : null;
      }
      _showSession(session);
      if (session.isExpired) return;
      final pending = _pending;
      if (pending != null) {
        await _send(pending);
      } else if (session.question == null) {
        await _finish();
      }
    } catch (error) {
      if (error is ApiFailure && error.code == 'SESSION_NOT_FOUND') {
        await _discardExpired(store, error);
      } else {
        _showError(error);
      }
    }
  }

  void _showSession(GameSession session) {
    final question = session.question;
    final seconds = question == null ? 0 : _secondsLeft(question);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() {
      _session = session;
      _seconds = seconds;
      _busy = false;
    });
  }

  int _secondsLeft(GameQuestion question) =>
      (question.deadline
                  .difference(ref.read(gameApiProvider).now)
                  .inMilliseconds /
              1000)
          .ceil()
          .clamp(0, 15);

  void _tick() {
    final question = _session?.question;
    if (!mounted || question == null || _result != null) return;
    final seconds = _secondsLeft(question);
    if (seconds != _seconds) setState(() => _seconds = seconds);
    if (seconds != 0 || _busy || _error != null || _pending != null) return;
    final retryAfter = _nextTimeoutAttempt;
    if (retryAfter == null ||
        !ref.read(gameApiProvider).now.isBefore(retryAfter)) {
      unawaited(_choose(null));
    }
  }

  Future<void> _choose(String? optionId) async {
    final question = _session?.question;
    if (_busy || _pending != null || question == null) return;
    final pending = SavedGame(
      widget.id,
      questionId: question.id,
      optionId: optionId,
    );
    await _send(pending);
  }

  Future<void> _send(SavedGame pending) async {
    if (_busy) return;
    final api = ref.read(gameApiProvider);
    final store = ref.read(localStateProvider);
    final question = _session?.question;
    setState(() {
      _busy = true;
      _error = null;
      _pending = pending;
    });
    try {
      await store.saveGame(pending);
      final response = await api.answer(
        widget.id,
        pending.questionId!,
        pending.optionId,
      );
      await store.saveGame(SavedGame(widget.id));
      if (!mounted) return;
      final feedback = response.feedback;
      if (question?.id == feedback.questionId) {
        _correctLabel = question!.options
            .where((item) => item.id == feedback.correctOptionId)
            .firstOrNull
            ?.label;
        unawaited(_cacheQuestion(question, feedback));
      } else {
        _correctLabel = null;
      }
      _feedback = feedback;
      _pending = null;
      _nextTimeoutAttempt = null;
      _showSession(response.session);
      if (response.session.isExpired) {
        await _discardExpired(store);
      } else if (response.session.question == null) {
        await _finish();
      }
    } on ApiFailure catch (error) {
      if (!mounted) return;
      switch (error.code) {
        case 'QUESTION_STILL_OPEN':
          setState(() {
            _busy = false;
            _pending = null;
            _nextTimeoutAttempt = api.now.add(
              const Duration(milliseconds: 800),
            );
          });
        case 'ANSWER_ALREADY_RECORDED':
        case 'QUESTION_OUT_OF_ORDER':
          try {
            await store.saveGame(SavedGame(widget.id));
            if (!mounted) return;
            setState(() {
              _busy = false;
              _pending = null;
            });
            await _load();
          } catch (storageError) {
            _showError(storageError);
          }
        case 'SESSION_EXPIRED':
        case 'SESSION_NOT_FOUND':
          await _discardExpired(store, error);
        default:
          _showError(error);
      }
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _cacheQuestion(
    GameQuestion question,
    AnswerFeedback feedback,
  ) async {
    try {
      await ref.read(practiceStoreProvider).remember(question, feedback);
    } catch (_) {
      // A local cache failure must not interrupt an official game.
    }
  }

  void _showError(Object error) {
    if (mounted) {
      setState(() {
        _error = error;
        _busy = false;
      });
    }
  }

  Future<void> _discardExpired(LocalState store, [ApiFailure? error]) async {
    try {
      await store.clearGame(widget.id);
      if (!mounted) return;
      ref.invalidate(savedGameProvider);
      setState(() {
        _pending = null;
        _error = error ?? const ApiFailure('SESSION_EXPIRED');
        _busy = false;
        _session = null;
      });
    } catch (storageError) {
      _showError(storageError);
    }
  }

  Future<void> _finish() async {
    if (!mounted || _busy) return;
    final api = ref.read(gameApiProvider);
    final store = ref.read(localStateProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await api.complete(widget.id);
      await store.clearGame(widget.id);
      if (!mounted) return;
      ref.invalidate(savedGameProvider);
      ref.invalidate(profileProvider);
      setState(() {
        _result = result;
        _busy = false;
      });
    } on ApiFailure catch (error) {
      if (error.code == 'SESSION_EXPIRED' ||
          error.code == 'SESSION_NOT_FOUND') {
        await _discardExpired(store, error);
      } else {
        _showError(error);
      }
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _retry() async {
    final pending = _pending;
    if (pending != null) {
      await _send(pending);
    } else if (_session != null && _session?.question == null) {
      await _finish();
    } else {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaBaseUrl = ref.watch(apiProvider).namespace;
    final session = _session;
    final result = _result;
    final modes = ref.watch(modesProvider).asData?.value ?? const <GameMode>[];
    final resultMode = result == null
        ? null
        : modes.where((mode) => mode.code == result.modeCode).firstOrNull;
    final question = session?.question;
    final error = _error;
    final terminalError =
        error is ApiFailure &&
        (error.code == 'SESSION_EXPIRED' || error.code == 'SESSION_NOT_FOUND');
    final correction = _feedback;
    final feedback = correction == null
        ? null
        : _FeedbackCard(feedback: correction, correctLabel: _correctLabel);
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(result == null ? 'Partie' : 'Résultat officiel'),
          actions: [
            if (question != null && question.mediaUrl != null)
              TextButton(
                onPressed: () => showReportSheet(context, question.id),
                child: const Text('SIGNALER'),
              ),
          ],
        ),
        body: SafeArea(
          child: ScreenBody(
            controller: _scroll,
            children: [
              if (result != null) ...[
                _ResultCard(result: result, mode: resultMode),
                const SizedBox(height: 12),
                ?feedback,
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () => context.go('/'),
                  child: const Text('Retour à l’accueil  →'),
                ),
              ] else if (session?.isExpired == true || terminalError) ...[
                StatusCard(
                  message: errorMessage(
                    error ?? const ApiFailure('SESSION_EXPIRED'),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () => context.go('/'),
                  child: const Text('Retour à l’accueil'),
                ),
              ] else ...[
                if (error != null) ...[
                  StatusCard.error(error, _retry),
                  const SizedBox(height: 12),
                ],
                if (question != null)
                  _QuestionView(
                    question: question,
                    questionCount: session!.questionCount,
                    seconds: _seconds,
                    mediaBaseUrl: mediaBaseUrl,
                    onAnswer: _busy || _pending != null || _seconds == 0
                        ? null
                        : _choose,
                  ),
                if (error == null && _busy) ...[
                  if (question != null) const SizedBox(height: 10),
                  const LoadingBlock(),
                ],
                if (feedback != null) ...[const SizedBox(height: 12), feedback],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    required this.question,
    required this.questionCount,
    required this.seconds,
    required this.mediaBaseUrl,
    required this.onAnswer,
  });

  final GameQuestion question;
  final int questionCount;
  final int seconds;
  final String mediaBaseUrl;
  final ValueChanged<String>? onAnswer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = seconds <= 4
        ? Theme.of(context).colorScheme.error
        : Palette.forest;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _QuestionProgress(
                position: question.position,
                total: questionCount,
              ),
            ),
            const SizedBox(width: 12),
            _Countdown(seconds: seconds, color: color),
          ],
        ),
        const SizedBox(height: 16),
        SurfaceCard(
          color: Palette.paper,
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 19),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (question.categoryName case final category?) ...[
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Palette.paleOrange,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          category.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: Palette.cocoa,
                            letterSpacing: .55,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    question.difficultyLabel.toUpperCase(),
                    style: const TextStyle(
                      color: Palette.forest,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                      fontSize: 11,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${question.position.toString().padLeft(2, '0')} / ${questionCount.toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      color: Palette.muted,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                question.statement,
                style: text.headlineMedium?.copyWith(
                  fontSize: 26,
                  height: 1.12,
                ),
              ),
            ],
          ),
        ),
        if (question.mediaUrl case final url?) ...[
          const SizedBox(height: 12),
          _QuestionImage(
            url: url,
            mediaBaseUrl: mediaBaseUrl,
            credit: question.mediaCredit,
          ),
        ],
        const SizedBox(height: 16),
        const Text(
          'CHOISIS TA RÉPONSE',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.1,
            color: Palette.muted,
          ),
        ),
        const SizedBox(height: 9),
        for (final (index, option) in question.options.indexed) ...[
          AnswerTile(
            label: option.label,
            index: index,
            onTap: onAnswer == null ? null : () => onAnswer!(option.id),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _QuestionProgress extends StatelessWidget {
  const _QuestionProgress({required this.position, required this.total});

  final int position;
  final int total;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'TA PARTIE',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Palette.muted,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        ),
      ),
      const SizedBox(height: 6),
      Row(
        children: [
          for (var index = 1; index <= total; index++) ...[
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: index <= position ? 7 : 4,
                decoration: BoxDecoration(
                  color: index < position
                      ? Palette.forest
                      : index == position
                      ? Palette.orange
                      : Palette.line,
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
            if (index != total) const SizedBox(width: 3),
          ],
        ],
      ),
    ],
  );
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.seconds, required this.color});

  final int seconds;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$seconds secondes restantes',
    excludeSemantics: true,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 53,
      height: 53,
      decoration: BoxDecoration(
        color: seconds <= 4
            ? color.withValues(alpha: 0.12)
            : Palette.paleOrange,
        shape: BoxShape.circle,
        border: Border.all(
          color: seconds <= 4 ? color : Palette.orange,
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          '$seconds',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: color, fontSize: 22),
        ),
      ),
    ),
  );
}

class AnswerTile extends StatelessWidget {
  const AnswerTile({
    super.key,
    required this.label,
    required this.index,
    this.onTap,
    this.color = Palette.paper,
  });

  final String label;
  final int index;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    child: SurfaceCard(
      color: color,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: Palette.paleGreen,
              borderRadius: BorderRadius.circular(11),
            ),
            child: SizedBox(
              width: 33,
              height: 33,
              child: Center(
                child: Text(
                  index < 26 ? String.fromCharCode(65 + index) : '${index + 1}',
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.titleMedium),
          ),
        ],
      ),
    ),
  );
}

class _QuestionImage extends StatelessWidget {
  const _QuestionImage({
    required this.url,
    required this.mediaBaseUrl,
    this.credit,
  });

  final String url;
  final String mediaBaseUrl;
  final String? credit;

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = url.startsWith('/media/')
        ? Uri.parse('$mediaBaseUrl/').resolve(url.substring(1)).toString()
        : url;
    final uri = Uri.tryParse(resolvedUrl);
    final safe =
        uri != null &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        (uri.scheme == 'https' || (!kReleaseMode && uri.scheme == 'http'));
    if (!safe) return const StatusCard(message: 'Image indisponible.');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxHeight: 200,
              minWidth: double.infinity,
            ),
            child: Image.network(
              resolvedUrl,
              fit: BoxFit.contain,
              semanticLabel: 'Illustration de la question',
              errorBuilder: (_, _, _) =>
                  const StatusCard(message: 'Image indisponible.'),
            ),
          ),
        ),
        if (credit != null)
          Text(credit!, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({required this.feedback, required this.correctLabel});

  final AnswerFeedback feedback;
  final String? correctLabel;

  @override
  Widget build(BuildContext context) {
    final (mark, label, color) = feedback.isCorrect
        ? ('OK', 'Bonne réponse  ·  +${feedback.points} pts', Palette.paleGreen)
        : feedback.timedOut
        ? ('00', 'Temps écoulé', Palette.paleOrange)
        : ('OUPS', 'Réponse incorrecte', Palette.paleOrange);
    return SurfaceCard(
      color: color,
      padding: const EdgeInsets.fromLTRB(14, 8, 6, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              mark,
              style: const TextStyle(
                color: Palette.forest,
                fontSize: 10,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.titleMedium),
                  if (correctLabel != null && !feedback.isCorrect)
                    Text(correctLabel!),
                  if (feedback.explanation case final explanation?)
                    Text(explanation),
                ],
              ),
            ),
          ),
          TextButton(
            onPressed: () => showReportSheet(context, feedback.questionId),
            child: const Text('!'),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result, required this.mode});

  final GameResult result;
  final GameMode? mode;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SurfaceCard(
          color: Palette.forest,
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'RÉSULTAT',
                style: TextStyle(
                  color: Palette.orange,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                modeStyle(mode).name,
                style: text.titleMedium?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 6),
              Text(
                '${result.score} pts',
                style: text.headlineLarge?.copyWith(
                  color: Colors.white,
                  fontSize: 47,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '+${result.xp} XP',
                style: text.titleMedium?.copyWith(
                  color: const Color(0xFFFFCA9C),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SurfaceCard(
          child: Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              Text('${result.correct} bonnes'),
              Text('${result.wrong} incorrectes'),
              Text('${result.timedOut} expirées'),
              Text('${Duration(milliseconds: result.durationMs).inSeconds} s'),
            ],
          ),
        ),
        if (result.badges.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text('Badges gagnés', style: text.titleLarge),
          const SizedBox(height: 7),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final badge in result.badges) Chip(label: Text(badge.name)),
            ],
          ),
        ],
      ],
    );
  }
}
