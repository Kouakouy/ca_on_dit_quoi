import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/components.dart';
import '../features/game/game_data.dart';
import '../features/game/game_page.dart';
import '../features/game/start_page.dart';
import '../features/home/home.dart';
import '../features/leaderboard/leaderboard.dart';
import '../features/onboarding/onboarding.dart';
import '../features/practice/practice_page.dart';
import '../features/profile/history_page.dart';
import '../features/profile/profile_data.dart';
import '../features/profile/profile_page.dart';
import 'theme.dart';

final _routerProvider = Provider<GoRouter>((ref) {
  final signal = ValueNotifier(0);
  ref.listen(authProvider, (_, _) => signal.value++);
  final router = GoRouter(
    refreshListenable: signal,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final path = state.uri.path;
      final welcome = path == '/bienvenue' || path == '/bienvenue/profil';
      if (auth.isLoading) return path == '/chargement' ? null : '/chargement';
      if (auth.asData?.value == null) {
        if (welcome || path == '/entrainement') return null;
        return '/bienvenue';
      }
      return welcome || path == '/chargement' ? '/' : null;
    },
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ScreenBody(
          children: [
            const StatusCard(message: 'Cette page est introuvable.'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.go('/'),
              child: const Text('Retour à l’accueil'),
            ),
          ],
        ),
      ),
    ),
    routes: [
      GoRoute(
        path: '/chargement',
        builder: (_, _) => const Scaffold(body: Center(child: LoadingBlock())),
      ),
      GoRoute(
        path: '/bienvenue',
        builder: (_, _) => const WelcomePage(),
        routes: [
          GoRoute(path: 'profil', builder: (_, _) => const CreateProfilePage()),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => _Navigation(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (_, _) => const HomePage())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/classements',
                builder: (_, _) => const LeaderboardsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/profil', builder: (_, _) => const ProfilePage()),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/jouer/:mode',
        builder: (_, state) =>
            StartPage(modeCode: state.pathParameters['mode']!),
      ),
      GoRoute(path: '/defi', builder: (_, _) => const StartPage()),
      GoRoute(
        path: '/partie/:id',
        builder: (_, state) {
          final initial = state.extra;
          return GamePage(
            key: ValueKey(state.pathParameters['id']),
            id: state.pathParameters['id']!,
            initialSession: initial is GameSession ? initial : null,
          );
        },
      ),
      GoRoute(path: '/historique', builder: (_, _) => const HistoryPage()),
      GoRoute(path: '/entrainement', builder: (_, _) => const PracticePage()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    signal.dispose();
  });
  return router;
});

class QuizApp extends ConsumerWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'ÇA DIT QUOI ?',
    debugShowCheckedModeBanner: false,
    theme: quizTheme(),
    routerConfig: ref.watch(_routerProvider),
    locale: const Locale('fr'),
    supportedLocales: const [Locale('fr')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
  );
}

class _Navigation extends StatelessWidget {
  const _Navigation({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: shell.currentIndex,
      onDestinationSelected: (index) =>
          shell.goBranch(index, initialLocation: index == shell.currentIndex),
      destinations: const [
        NavigationDestination(
          icon: Text('JOUER'),
          selectedIcon: Text(
            'JOUER',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          label: 'Accueil',
        ),
        NavigationDestination(
          icon: Text('#'),
          selectedIcon: Text(
            '#',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
          ),
          label: 'Classements',
        ),
        NavigationDestination(
          icon: Text('MOI'),
          selectedIcon: Text(
            'MOI',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          label: 'Profil',
        ),
      ],
    ),
  );
}
