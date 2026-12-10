import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/network/api.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/paged_feed.dart';
import '../profile/avatars.dart';

enum _Period {
  daily('Jour'),
  weekly('Semaine'),
  general('Général');

  const _Period(this.label);

  final String label;
}

class LeaderboardsPage extends ConsumerStatefulWidget {
  const LeaderboardsPage({super.key});

  @override
  ConsumerState<LeaderboardsPage> createState() => _LeaderboardsPageState();
}

class _LeaderboardsPageState extends ConsumerState<LeaderboardsPage> {
  _Period _period = _Period.daily;
  int _refresh = 0;

  @override
  Widget build(BuildContext context) {
    final api = ref.watch(apiProvider);
    final vertical = MediaQuery.textScalerOf(context).scale(14) > 19;
    final period = _period;
    return SafeArea(
      child: ScreenBody(
        onRefresh: () async => setState(() => _refresh++),
        children: [
          Container(
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Palette.forest, Color(0xFF327350)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(23),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'QUI MÈNE\nLA DANSE ?',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(color: Colors.white, fontSize: 27),
                      ),
                      const SizedBox(height: 7),
                      const Text(
                        'Les meilleurs scores du moment',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  '#1',
                  style: TextStyle(
                    color: Palette.orange,
                    fontSize: 53,
                    fontWeight: FontWeight.w900,
                    height: .95,
                    letterSpacing: -3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SegmentedButton<_Period>(
            direction: vertical ? Axis.vertical : Axis.horizontal,
            segments: [
              for (final period in _Period.values)
                ButtonSegment(value: period, label: Text(period.label)),
            ],
            showSelectedIcon: false,
            selected: {_period},
            onSelectionChanged: (selected) =>
                setState(() => _period = selected.first),
          ),
          const SizedBox(height: 12),
          Text(switch (_period) {
            _Period.daily => 'Résultats du défi du jour',
            _Period.weekly => 'Meilleure partie de la semaine par joueur',
            _Period.general => 'XP total de chaque joueur',
          }, style: const TextStyle(color: Palette.muted)),
          const SizedBox(height: 10),
          PagedFeed<_Rank>(
            key: ValueKey((period, _refresh)),
            empty: 'Aucun résultat publié pour cette période.',
            load: (page) async => FeedPage.fromJson(
              await api.get<Json>(
                'leaderboards/${period.name}',
                query: {'page': page},
              ),
              _Rank.fromJson,
            ),
            tile: (entry) => _RankTile(rank: entry),
          ),
        ],
      ),
    );
  }
}

class _Rank {
  const _Rank(this.number, this.nickname, this.avatarKey, this.value);

  factory _Rank.fromJson(Json data) => _Rank(
    data['rank'] as int,
    data['nickname'] as String,
    data['avatarKey'] as String,
    data['totalXp'] != null ? '${data['totalXp']} XP' : '${data['score']} pts',
  );

  final int number;
  final String nickname;
  final String avatarKey;
  final String value;
}

class _RankTile extends StatelessWidget {
  const _RankTile({required this.rank});

  final _Rank rank;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(13, 10, 13, 10),
      child: Row(
        children: [
          Text(
            '${rank.number}',
            style: text.titleMedium?.copyWith(color: Palette.forest),
          ),
          const SizedBox(width: 12),
          Avatar(avatarKey: rank.avatarKey, size: 37),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(rank.nickname, style: text.titleMedium),
                Text(rank.value, style: const TextStyle(color: Palette.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
