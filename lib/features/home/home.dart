import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/network/api.dart';
import '../../core/widgets/components.dart';
import '../game/game_data.dart';
import '../game/mode_artwork.dart';
import '../game/mode_style.dart';
import '../profile/avatars.dart';
import '../profile/profile_data.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(modesProvider);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final challenge = ref.watch(challengeProvider);
    final modes = ref.watch(modesProvider);
    final modeCount = modes.asData?.value.length;
    final saved = ref.watch(savedGameProvider).asData?.value;
    final player = profile.asData?.value;
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: ScreenBody(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
        onRefresh: () async {
          ref.invalidate(profileProvider);
          ref.invalidate(challengeProvider);
          ref.invalidate(modesProvider);
          ref.invalidate(savedGameProvider);
          await ref
              .read(modesProvider.future)
              .then<void>((_) {}, onError: (Object _) {});
        },
        children: [
          Row(
            children: [
              const Expanded(child: Brand()),
              if (player != null)
                Semantics(
                  button: true,
                  label: 'Profil de ${player.nickname}',
                  child: GestureDetector(
                    onTap: () => context.go('/profil'),
                    child: Avatar(avatarKey: player.avatarKey, size: 42),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          _WelcomeBanner(player: player),
          const SizedBox(height: 14),
          _ChallengeCard(challenge: challenge),
          if (saved != null) ...[
            const SizedBox(height: 12),
            _ResumeCard(onTap: () => context.push('/partie/${saved.id}')),
          ],
          const SizedBox(height: 25),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: Text('À chacun son jeu', style: text.titleLarge)),
              Text(
                modeCount == null
                    ? 'Modes'
                    : '$modeCount mode${modeCount == 1 ? '' : 's'}',
                style: text.labelLarge?.copyWith(color: Palette.muted),
              ),
            ],
          ),
          const SizedBox(height: 5),
          const Text(
            'Choisis l’ambiance. On s’occupe du chrono.',
            style: TextStyle(color: Palette.muted),
          ),
          const SizedBox(height: 13),
          modes.when(
            loading: () => const LoadingBlock(),
            error: (error, _) =>
                StatusCard.error(error, () => ref.invalidate(modesProvider)),
            data: (modes) => modes.isEmpty
                ? const StatusCard(
                    message: 'Aucun mode disponible pour le moment.',
                  )
                : _ModeGrid(modes: modes),
          ),
          const SizedBox(height: 18),
          _PracticeCard(onTap: () => context.push('/entrainement')),
        ],
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({required this.player});

  final PlayerProfile? player;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final player = this.player;
    return Artwork(
      minimumHeight: 210,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const _MiniPill(
            label: 'ABIDJAN, CÔTE D’IVOIRE',
            background: Color(0x53FFFFFF),
            foreground: Colors.white,
          ),
          const SizedBox(height: 13),
          Text(
            player == null
                ? 'On joue chez nous ?'
                : 'On joue, ${player.nickname} ?',
            style: text.headlineLarge?.copyWith(
              color: Colors.white,
              fontSize: 36,
            ),
          ),
          if (player != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Text(
                  'NIVEAU',
                  style: TextStyle(
                    color: Palette.orange,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${player.level}  ·  ${player.totalXp} XP',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({required this.challenge});

  final AsyncValue<DailyChallenge> challenge;

  @override
  Widget build(BuildContext context) => Material(
    color: Palette.orange,
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: challenge.asData == null ? null : () => context.push('/defi'),
      child: Stack(
        children: [
          const Positioned(
            right: 10,
            top: 9,
            child: Text(
              '01',
              style: TextStyle(
                fontSize: 52,
                height: 1,
                fontWeight: FontWeight.w900,
                color: Color(0x28FFFFFF),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 17, 15, 17),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF6E8),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text(
                      'D',
                      style: TextStyle(
                        color: Palette.plum,
                        fontWeight: FontWeight.w900,
                        fontSize: 26,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Le défi du jour',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 3),
                      challenge.when(
                        loading: () => const Text('Le chrono est bientôt prêt'),
                        error: (error, _) => Text(
                          error is ApiFailure &&
                                  error.code == 'QUESTION_POOL_INCOMPLETE'
                              ? 'Le quiz du jour arrive bientôt'
                              : 'Défi momentanément indisponible.',
                        ),
                        data: (day) => Text(
                          '${day.questionCount} questions · une seule tentative',
                        ),
                      ),
                    ],
                  ),
                ),
                const Text(
                  'JOUER  →',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .7,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _ResumeCard extends StatelessWidget {
  const _ResumeCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    color: Palette.paleGreen,
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: const Row(
      children: [
        Text(
          '↗',
          style: TextStyle(
            color: Palette.forest,
            fontSize: 25,
            fontWeight: FontWeight.w900,
          ),
        ),
        SizedBox(width: 11),
        Expanded(
          child: Text(
            'Reprendre ma partie',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        Text('→', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      ],
    ),
  );
}

class _ModeGrid extends StatelessWidget {
  const _ModeGrid({required this.modes});

  final List<GameMode> modes;

  @override
  Widget build(BuildContext context) {
    final ordered = [...modes]
      ..sort((a, b) {
        final order = a.sortOrder.compareTo(b.sortOrder);
        return order == 0 ? a.name.compareTo(b.name) : order;
      });
    return LayoutBuilder(
      builder: (context, constraints) {
        final condensed =
            constraints.maxWidth >= 340 &&
            MediaQuery.textScalerOf(context).scale(16) < 22;
        final width = condensed
            ? (constraints.maxWidth - 11) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: 11,
          runSpacing: 11,
          children: [
            for (final (index, mode) in ordered.indexed)
              SizedBox(
                width: width,
                child: _ModeTile(mode: mode, index: index),
              ),
          ],
        );
      },
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({required this.mode, required this.index});

  final GameMode mode;
  final int index;

  @override
  Widget build(BuildContext context) {
    final style = modeStyle(mode);
    return SizedBox(
      height: 224,
      child: Material(
        color: style.background,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/jouer/${Uri.encodeComponent(mode.code)}'),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: style.foreground.withValues(alpha: .16),
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ModeArtwork(
                  artworkKey: style.artworkKey,
                  color: style.foreground,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 13, 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                mode.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                mode.description ?? 'À toi de jouer',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: style.foreground.withValues(
                                    alpha: .82,
                                  ),
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '0${index + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: style.foreground.withValues(alpha: .65),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PracticeCard extends StatelessWidget {
  const _PracticeCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    onTap: onTap,
    color: Palette.palePlum,
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
    child: const Row(
      children: [
        Text(
          'LOCAL',
          style: TextStyle(
            color: Palette.plum,
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: .7,
          ),
        ),
        SizedBox(width: 11),
        Expanded(
          child: Text(
            'Tes questions à revoir, même hors ligne',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        Text('→', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      ],
    ),
  );
}

class _MiniPill extends StatelessWidget {
  const _MiniPill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: const BoxDecoration(
            color: Palette.orange,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: TextStyle(
            color: foreground,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
            fontSize: 10,
          ),
        ),
      ],
    ),
  );
}
