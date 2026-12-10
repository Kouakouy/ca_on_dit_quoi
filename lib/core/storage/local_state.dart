import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../network/api.dart';

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(),
);

final localStateProvider = Provider<LocalState>(
  (ref) => LocalState(
    ref.watch(secureStorageProvider),
    ref.watch(apiProvider).namespace,
  ),
);

class LocalState {
  LocalState(this._storage, String namespace)
    : _tokenKey = 'player:$namespace',
      _gameKey = 'game:$namespace';

  final FlutterSecureStorage _storage;
  final String _tokenKey;
  final String _gameKey;

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<SavedGame?> readGame() async {
    final raw = await _storage.read(key: _gameKey);
    if (raw == null) return null;
    try {
      return SavedGame.fromJson(jsonDecode(raw) as Json);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> saveGame(SavedGame game) =>
      _storage.write(key: _gameKey, value: jsonEncode(game.toJson()));

  Future<void> clearGame(String id) async {
    if ((await readGame())?.id == id) {
      await _storage.delete(key: _gameKey);
    }
  }
}

class SavedGame {
  const SavedGame(this.id, {this.questionId, this.optionId});

  factory SavedGame.fromJson(Json data) => SavedGame(
    data['id'] as String,
    questionId: data['questionId'] as String?,
    optionId: data['optionId'] as String?,
  );

  final String id;
  final String? questionId;
  final String? optionId;

  Json toJson() => {'id': id, 'questionId': questionId, 'optionId': optionId};
}
