import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/widgets/components.dart';
import 'avatars.dart';
import 'profile_data.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SafeArea(
    child: ScreenBody(
      onRefresh: () async {
        ref.invalidate(profileProvider);
        await ref
            .read(profileProvider.future)
            .then<void>((_) {}, onError: (Object _) {});
      },
      children: [
        Text('Mon profil', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 14),
        ref
            .watch(profileProvider)
            .when(
              loading: () => const LoadingBlock(),
              error: (error, _) => StatusCard.error(
                error,
                () => ref.invalidate(profileProvider),
              ),
              data: (profile) => _ProfileStats(profile: profile),
            ),
        const SizedBox(height: 16),
        SurfaceCard(
          onTap: () => context.push('/historique'),
          child: const Row(
            children: [
              Text(
                'PARTIES',
                style: TextStyle(
                  color: Palette.forest,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .5,
                ),
              ),
              SizedBox(width: 12),
              Expanded(child: Text('Historique des parties')),
              Text(
                '→',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ProfileStats extends StatelessWidget {
  const _ProfileStats({required this.profile});

  final PlayerProfile profile;

  @override
  Widget build(BuildContext context) {
    final xp = profile.totalXp;
    final (floor, ceiling) = switch (xp) {
      < 1000 => (0, 1000),
      < 5000 => (1000, 5000),
      < 10000 => (5000, 10000),
      _ => (10000, null),
    };
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Artwork(
          minimumHeight: 170,
          child: Row(
            children: [
              Avatar(avatarKey: profile.avatarKey, size: 67),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TON ESPACE',
                      style: TextStyle(
                        color: Palette.orange,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      profile.nickname,
                      style: text.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontSize: 27,
                      ),
                    ),
                    Text(
                      profile.level,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SurfaceCard(
          color: Palette.paleGreen,
          padding: const EdgeInsets.all(19),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Avatar(avatarKey: profile.avatarKey, size: 57),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(profile.nickname, style: text.titleLarge),
                        Text(
                          profile.level,
                          style: const TextStyle(color: Palette.forest),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text(
                    'XP',
                    style: TextStyle(
                      color: Palette.cocoa,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '$xp XP',
                    style: text.titleLarge?.copyWith(fontSize: 25),
                  ),
                ],
              ),
              if (ceiling != null) ...[
                const SizedBox(height: 7),
                LinearProgressIndicator(
                  value: (xp - floor) / (ceiling - floor),
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(4),
                  semanticsLabel: 'Progression vers le prochain niveau',
                ),
                const SizedBox(height: 7),
                Text('${ceiling - xp} XP avant le prochain niveau'),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text('Mes badges', style: text.titleLarge),
        const SizedBox(height: 8),
        if (profile.badges.isEmpty)
          const StatusCard(
            message: 'Les badges que tu gagnes apparaissent ici.',
            mark: 'BADGES',
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final badge in profile.badges) Chip(label: Text(badge.name)),
            ],
          ),
      ],
    );
  }
}
