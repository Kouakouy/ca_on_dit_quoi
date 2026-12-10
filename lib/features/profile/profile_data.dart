import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api.dart';
import '../../core/storage/local_state.dart';

final authProvider = AsyncNotifierProvider<PlayerAuth, String?>(PlayerAuth.new);

class PlayerAuth extends AsyncNotifier<String?> {
  @override
  Future<String?> build() => ref.watch(localStateProvider).readToken();

  Future<void> createProfile(String nickname, String avatarKey) async {
    final result = await ref
        .read(apiProvider)
        .post<Json>(
          'players/anonymous',
          body: {'nickname': nickname, 'avatarKey': avatarKey},
        );
    final token = result['accessToken'] as String;
    await ref.read(localStateProvider).saveToken(token);
    state = AsyncData(token);
  }
}

String playerToken(Ref ref) {
  final token = ref.read(authProvider).asData?.value;
  if (token == null) throw const ApiFailure('UNAUTHORIZED');
  return token;
}

final profileProvider = FutureProvider.autoDispose<PlayerProfile>((ref) async {
  final token = await ref.watch(authProvider.future);
  if (token == null) throw const ApiFailure('UNAUTHORIZED');
  final json = await ref
      .watch(apiProvider)
      .get<Json>('players/me', token: token);
  return PlayerProfile.fromJson(json);
});

class PlayerProfile {
  const PlayerProfile({
    required this.nickname,
    required this.avatarKey,
    required this.totalXp,
    required this.level,
    required this.badges,
  });

  factory PlayerProfile.fromJson(Json data) => PlayerProfile(
    nickname: data['nickname'] as String,
    avatarKey: data['avatarKey'] as String,
    totalXp: data['totalXp'] as int,
    level: data['level'] as String,
    badges: readBadges(data['badges']),
  );

  final String nickname;
  final String avatarKey;
  final int totalXp;
  final String level;
  final List<BadgeAward> badges;
}

List<BadgeAward> readBadges(Object? data) => [
  for (final row in data as List<dynamic>) BadgeAward.fromJson(row as Json),
];

class BadgeAward {
  const BadgeAward({required this.code, required this.name});

  factory BadgeAward.fromJson(Json data) =>
      BadgeAward(code: data['code'] as String, name: data['name'] as String);

  final String code;
  final String name;
}
