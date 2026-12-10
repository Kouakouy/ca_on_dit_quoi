import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/network/api.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/paged_feed.dart';
import '../game/game_data.dart';
import '../game/mode_style.dart';
import 'profile_data.dart';

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  int _refresh = 0;

  @override
  Widget build(BuildContext context) {
    final api = ref.watch(apiProvider);
    final token = ref.watch(authProvider).asData?.value;
    final modes = ref.watch(modesProvider).asData?.value ?? const <GameMode>[];
    return Scaffold(
      appBar: AppBar(title: const Text('Historique')),
      body: SafeArea(
        child: ScreenBody(
          onRefresh: () async => setState(() => _refresh++),
          children: [
            PagedFeed<GameResult>(
              key: ValueKey(_refresh),
              empty: 'Tes parties terminées apparaîtront ici.',
              load: (page) async => FeedPage.fromJson(
                await api.get<Json>(
                  'players/me/history',
                  token: token,
                  query: {'page': page},
                ),
                GameResult.fromJson,
              ),
              tile: (result) => _HistoryTile(
                result: result,
                mode: modes
                    .where((mode) => mode.code == result.modeCode)
                    .firstOrNull,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.result, required this.mode});

  final GameResult result;
  final GameMode? mode;

  @override
  Widget build(BuildContext context) {
    final style = modeStyle(mode);
    final text = Theme.of(context).textTheme;
    final duration = Duration(milliseconds: result.durationMs);
    return SurfaceCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: style.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                mode?.name.substring(0, 1).toUpperCase() ?? '',
                style: TextStyle(
                  color: style.foreground,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(style.name, style: text.titleMedium),
                Text(
                  formatDay(context, result.completedAt),
                  style: const TextStyle(color: Palette.muted),
                ),
                const SizedBox(height: 5),
                Text('${result.score} pts · +${result.xp} XP'),
                Text(
                  '${result.correct} bonnes · ${result.wrong} incorrectes · ${result.timedOut} expirées · ${duration.inSeconds} s',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
