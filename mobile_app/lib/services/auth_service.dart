import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_config.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthSession {
  const AuthSession({
    required this.token,
    required this.user,
    this.professional,
  });

  final String token;
  final Map<String, dynamic> user;
  final Map<String, dynamic>? professional;
}

class AuthService {
  AuthService({http.Client? client}) : _client = client ?? http.Client();

  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';
  static const _professionalKey = 'auth_professional';

  final http.Client _client;

  Future<AuthSession> register(Map<String, dynamic> payload) async {
    final response = await _post(
      Uri.parse('${ApiConfig.baseUrl}/auth/register'),
      payload,
    );
    final session = _sessionFromResponse(response, 201);
    await _saveSession(session);
    return session;
  }

  Future<AuthSession> login(String identifier, String password) async {
    final response = await _post(Uri.parse('${ApiConfig.baseUrl}/auth/login'), {
      'identifier': identifier,
      'password': password,
    });
    final session = _sessionFromResponse(response, 200);
    await _saveSession(session);
    return session;
  }

  Future<AuthSession?> getSavedSession() async {
    final preferences = await SharedPreferences.getInstance();
    final token = preferences.getString(_tokenKey);
    final userJson = preferences.getString(_userKey);
    final professionalJson = preferences.getString(_professionalKey);

    if (token == null || userJson == null) {
      return null;
    }

    try {
      final user = jsonDecode(userJson);
      final professional = professionalJson == null
          ? null
          : jsonDecode(professionalJson);
      if (user is! Map<String, dynamic>) {
        await logout();
        return null;
      }
      if (professional != null && professional is! Map<String, dynamic>) {
        await logout();
        return null;
      }
      return AuthSession(
        token: token,
        user: user,
        professional: professional as Map<String, dynamic>?,
      );
    } on FormatException {
      await logout();
      return null;
    }
  }

  Future<void> logout() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_tokenKey);
    await preferences.remove(_userKey);
    await preferences.remove(_professionalKey);
  }

  Future<http.Response> _post(Uri uri, Map<String, dynamic> payload) async {
    try {
      return await _client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );
    } on http.ClientException {
      throw const AuthException(
        'Unable to connect to the server. Check your connection.',
      );
    }
  }

  AuthSession _sessionFromResponse(http.Response response, int successCode) {
    dynamic body;
    try {
      body = jsonDecode(response.body);
    } on FormatException {
      throw const AuthException('The server returned an invalid response.');
    }

    if (response.statusCode != successCode) {
      final message = body is Map<String, dynamic> ? body['message'] : null;
      throw AuthException(
        message is String ? message : 'Request failed. Please try again.',
      );
    }

    if (body is! Map<String, dynamic>) {
      throw const AuthException('The server returned an invalid response.');
    }

    final token = body['token'];
    final user = body['user'];
    final professional = body['professional'];
    if (token is! String ||
        user is! Map<String, dynamic> ||
        (professional != null && professional is! Map<String, dynamic>)) {
      throw const AuthException('The server returned an invalid session.');
    }

    return AuthSession(
      token: token,
      user: user,
      professional: professional as Map<String, dynamic>?,
    );
  }

  Future<void> _saveSession(AuthSession session) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_tokenKey, session.token);
    await preferences.setString(_userKey, jsonEncode(session.user));
    if (session.professional == null) {
      await preferences.remove(_professionalKey);
    } else {
      await preferences.setString(
        _professionalKey,
        jsonEncode(session.professional),
      );
    }
  }
}
