import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/storage/local_state.dart';
import '../../core/widgets/components.dart';
import 'game_data.dart';
import 'mode_style.dart';

class StartPage extends ConsumerStatefulWidget {
  const StartPage({super.key, this.modeCode});

  final String? modeCode;

  @override
  ConsumerState<StartPage> createState() => _StartPageState();
}

class _StartPageState extends ConsumerState<StartPage> {
  late final String _idempotencyKey = _requestKey();
  GameSession? _createdSession;
  bool _busy = false;
  Object? _error;

  String _requestKey() {
    final rng = Random.secure();
    return base64UrlEncode(List.generate(18, (_) => rng.nextInt(256)));
  }

  Future<void> _start() async {
    if (_busy) return;
    final api = ref.read(gameApiProvider);
    final storage = ref.read(localStateProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final mode = widget.modeCode;
      final session = _createdSession ??= mode == null
          ? await api.startDaily()
          : await api.start(mode, _idempotencyKey);
      final saved = await storage.readGame();
      if (saved?.id != session.id) {
        await storage.saveGame(SavedGame(session.id));
      }
      if (!mounted) return;
      ref.invalidate(savedGameProvider);
      context.pushReplacement('/partie/${session.id}', extra: session);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.modeCode;
    final daily = code == null;
    final modes = ref.watch(modesProvider).asData?.value;
    final challenge = daily ? ref.watch(challengeProvider).asData?.value : null;
    final effectiveCode = code ?? challenge?.modeCode;
    GameMode? mode;
    if (modes != null) {
      for (final item in modes) {
        if (item.code == effectiveCode) mode = item;
      }
    }
    final style = modeStyle(mode);
    final text = Theme.of(context).textTheme;
    final saved = ref.watch(savedGameProvider).asData?.value;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(daily ? 'Défi du jour' : 'Comment jouer')),
        body: SafeArea(
          child: ScreenBody(
            children: [
              Artwork(
                minimumHeight: 218,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      daily ? 'DÉFI No 01' : style.artworkKey.toUpperCase(),
                      style: const TextStyle(
                        color: Palette.orange,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      daily ? 'Le défi\ndu jour' : mode?.name ?? style.name,
                      style: text.headlineMedium?.copyWith(color: Colors.white),
                    ),
                    if (mode?.description case final description?) ...[
                      const SizedBox(height: 7),
                      Text(
                        description,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Row(
                children: [
                  Expanded(
                    child: _RuleCard(
                      mark: '01',
                      title: '10',
                      detail: 'questions',
                      color: Palette.paleGreen,
                    ),
                  ),
                  SizedBox(width: 9),
                  Expanded(
                    child: _RuleCard(
                      mark: '15″',
                      title: '15 s',
                      detail: 'par question',
                      color: Palette.paleOrange,
                    ),
                  ),
                ],
              ),
              if (daily) ...[
                const SizedBox(height: 9),
                const _RuleCard(
                  mark: 'UNIQUE',
                  title: 'Même défi pour tout le monde',
                  detail: 'Une seule tentative par jour',
                  color: Palette.palePlum,
                ),
              ],
              if (saved != null) ...[
                const SizedBox(height: 12),
                const Text(
                  'Une nouvelle partie remplacera la reprise actuelle.',
                  style: TextStyle(color: Palette.muted),
                ),
              ],
              const SizedBox(height: 20),
              if (_error case final error?) ...[
                StatusCard.error(error, _start),
              ] else
                FilledButton(
                  onPressed: _busy ? null : _start,
                  child: Text(_busy ? 'Chargement…' : 'C’est parti !'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  const _RuleCard({
    required this.mark,
    required this.title,
    required this.detail,
    required this.color,
  });

  final String mark;
  final String title;
  final String detail;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 87),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          mark,
          style: const TextStyle(
            color: Palette.forest,
            fontWeight: FontWeight.w900,
            fontSize: 11,
            letterSpacing: .6,
          ),
        ),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
        Text(
          detail,
          style: const TextStyle(color: Palette.muted, fontSize: 12),
        ),
      ],
    ),
  );
}
