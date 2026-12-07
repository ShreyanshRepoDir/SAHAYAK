import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/chat_message.dart';

/// Error with a code the UI turns into a friendly message (see strings.dart: err_*).
class ApiException implements Exception {
  final String code; // network | timeout | busy | not_configured | server
  ApiException(this.code);
  @override
  String toString() => 'ApiException($code)';
}

/// Talks to the SAHAYAK FastAPI backend. The Gemini key is NOT here — only the server has it.
class ApiService {
  final String Function() baseUrl;
  final http.Client _client;
  static const _timeout = Duration(seconds: 30);

  ApiService(this.baseUrl, {http.Client? client}) : _client = client ?? http.Client();

  /// POST /api/chat → Gemini's reply text.
  Future<String> sendChat({
    required String message,
    required String language,
    required List<ChatMessage> history,
  }) async {
    final body = jsonEncode({
      'message': message,
      'language': language,
      'history': history.map((m) => {'role': m.fromUser ? 'user' : 'model', 'text': m.text}).toList(),
    });
    final http.Response response;
    try {
      response = await _client
          .post(Uri.parse('${baseUrl()}/api/chat'),
              headers: {'Content-Type': 'application/json; charset=utf-8'}, body: body)
          .timeout(_timeout);
    } on TimeoutException {
      throw ApiException('timeout');
    } on SocketException {
      throw ApiException('network');
    } on http.ClientException {
      throw ApiException('network');
    } on FormatException {
      throw ApiException('network'); // bad server address
    }

    final data = _decode(response);
    if (response.statusCode == 200 && data['reply'] is String) {
      return data['reply'] as String;
    }
    final code = (data['error'] is Map) ? data['error']['code'] as String? : null;
    throw ApiException(switch (code) {
      'ai_timeout' => 'timeout',
      'quota_exceeded' || 'rate_limited' || 'ai_busy' => 'busy',
      'ai_not_configured' => 'not_configured',
      _ => 'server',
    });
  }

  /// GET /health → model name if reachable, else null.
  Future<String?> checkHealth() async {
    try {
      final r = await _client.get(Uri.parse('${baseUrl()}/health')).timeout(const Duration(seconds: 6));
      if (r.statusCode != 200) return null;
      final data = _decode(r);
      return '${data['model']}${data['gemini_configured'] == true ? '' : ' (no API key)'}';
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _decode(http.Response r) {
    try {
      final decoded = jsonDecode(utf8.decode(r.bodyBytes));
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (_) {
      return {};
    }
  }
}
