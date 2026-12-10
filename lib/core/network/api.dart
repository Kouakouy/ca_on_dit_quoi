import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef Json = Map<String, dynamic>;

final apiProvider = Provider<ApiClient>((ref) {
  const configuredUrl = String.fromEnvironment('API_BASE_URL');
  final host = defaultTargetPlatform == TargetPlatform.android
      ? '10.0.2.2'
      : '127.0.0.1';
  final url = configuredUrl.isEmpty
      ? 'http://$host:3000/api/v1'
      : configuredUrl;
  final api = ApiClient(url, requireHttps: kReleaseMode);
  ref.onDispose(api.close);
  return api;
});

class ApiClient {
  ApiClient(
    String baseUrl, {
    bool requireHttps = false,
    Dio? transport,
    DateTime Function()? clock,
  }) : namespace = _validatedUrl(baseUrl, requireHttps),
       _clock = clock ?? DateTime.now,
       _dio = transport ?? Dio() {
    _dio.options = BaseOptions(
      baseUrl: '$namespace/',
      connectTimeout: const Duration(seconds: 8),
      sendTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 10),
      responseType: ResponseType.json,
      followRedirects: false,
    );
  }

  final String namespace;
  final Dio _dio;
  final DateTime Function() _clock;
  Duration _serverOffset = Duration.zero;

  DateTime get serverNow => _clock().toUtc().add(_serverOffset);

  Future<T> get<T>(String path, {String? token, Map<String, Object>? query}) =>
      _request(path, 'GET', token: token, query: query);

  Future<T> post<T>(
    String path, {
    String? token,
    Json? body,
    String? idempotencyKey,
  }) => _request(
    path,
    'POST',
    token: token,
    body: body,
    idempotencyKey: idempotencyKey,
  );

  Future<T> _request<T>(
    String path,
    String method, {
    String? token,
    Json? body,
    Map<String, Object>? query,
    String? idempotencyKey,
  }) async {
    try {
      final response = await _dio.request<T>(
        path,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          headers: {
            if (token != null) HttpHeaders.authorizationHeader: 'Bearer $token',
            'Idempotency-Key': ?idempotencyKey,
          },
        ),
      );
      _syncClock(response);
      final data = response.data;
      if (data == null) throw const ApiFailure('INVALID_RESPONSE');
      return data;
    } on DioException catch (error) {
      final response = error.response;
      if (response != null) _syncClock(response);
      final data = response?.data;
      if (data is Map && data['code'] is String) {
        throw ApiFailure(data['code'] as String);
      }
      if (response?.statusCode == 401) throw const ApiFailure('UNAUTHORIZED');
      if (response == null && error.type != DioExceptionType.badCertificate) {
        throw const ApiFailure('NETWORK', isNetwork: true);
      }
      throw const ApiFailure('REQUEST_FAILED');
    }
  }

  void _syncClock(Response<dynamic> response) {
    final date = response.headers.value(HttpHeaders.dateHeader);
    if (date == null) return;
    try {
      // Date HTTP has second precision. The API still validates every timeout.
      _serverOffset = HttpDate.parse(date)
          .add(const Duration(milliseconds: 500))
          .difference(_clock().toUtc());
    } on FormatException {
      // Keep the last known offset for this server.
    } on HttpException {
      // Keep the last known offset for this server.
    }
  }

  void close() => _dio.close(force: true);

  static String _validatedUrl(String value, bool requireHttps) {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.scheme != 'https' && (uri.scheme != 'http' || requireHttps))) {
      throw const ApiFailure('INVALID_CONFIGURATION');
    }
    return value.replaceFirst(RegExp(r'/+$'), '');
  }
}

class ApiFailure implements Exception {
  const ApiFailure(this.code, {this.isNetwork = false});

  final String code;
  final bool isNetwork;

  String get message => switch (code) {
    'NETWORK' => 'Connexion indisponible. Réessaie quand le réseau revient.',
    'UNAUTHORIZED' => 'Ce profil n’est plus reconnu par le serveur.',
    'PLAYER_SUSPENDED' =>
      'Ce profil est temporairement suspendu. Contacte l’équipe.',
    'NICKNAME_TAKEN' => 'Ce pseudo est déjà utilisé. Essaie un autre nom.',
    'VALIDATION_ERROR' => 'Vérifie les informations saisies.',
    'QUESTION_POOL_INCOMPLETE' =>
      'Les questions de ce mode sont en préparation.',
    'MODE_NOT_FOUND' => 'Ce mode est indisponible.',
    'SESSION_EXPIRED' => 'Cette partie a expiré.',
    'SESSION_NOT_FOUND' => 'Cette partie est introuvable.',
    'SESSION_INCOMPLETE' => 'Des questions restent à jouer.',
    'ANSWER_ALREADY_RECORDED' => 'Une réponse a déjà été enregistrée.',
    'QUESTION_OUT_OF_ORDER' => 'Une autre question est déjà ouverte.',
    'REPORT_ALREADY_RECORDED' => 'Tu as déjà signalé ce motif.',
    'RATE_LIMITED' => 'Trop de demandes. Réessaie dans un instant.',
    'INVALID_CONFIGURATION' => 'L’adresse de l’API doit être configurée.',
    _ => 'Une erreur est survenue. Réessaie dans un instant.',
  };
}

String errorMessage(Object? error) =>
    error is ApiFailure ? error.message : 'Une erreur est survenue. Réessaie.';
