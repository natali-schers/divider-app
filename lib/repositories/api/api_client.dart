import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiClient {
  static const _secureStorage = FlutterSecureStorage();
  static const tokenKey = 'auth_token';

  /// Chamado quando uma requisição autenticada recebe 401 (token expirado ou
  /// inválido). Registrado pelo AuthProvider para encerrar a sessão.
  static void Function()? onUnauthorized;

  static Future<Map<String, String>> authHeaders() async {
    final token = await _secureStorage.read(key: tokenKey);

    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Lança uma exceção com mensagem amigável se a resposta não for 2xx.
  static void throwIfError(http.Response response) {
    final statusCode = response.statusCode;
    if (statusCode >= 200 && statusCode < 300) return;

    if (statusCode == 401) {
      onUnauthorized?.call();
      throw Exception('Sessão expirada. Faça login novamente.');
    }

    final fallback = statusCode == 403
        ? 'Você não tem acesso a esse recurso.'
        : 'Algo deu errado. Tente novamente.';

    throw Exception(messageFrom(response, fallback: fallback));
  }

  static String messageFrom(http.Response response, {required String fallback}) {
    final body = utf8.decode(response.bodyBytes, allowMalformed: true).trim();
    if (body.isEmpty) return fallback;

    if (!body.startsWith('{')) return body;

    try {
      final json = jsonDecode(body);
      if (json is! Map<String, dynamic>) return fallback;

      return _firstValidationError(json['errors']) ??
          _nonEmptyString(json['detail']) ??
          fallback;
    } on FormatException {
      return fallback;
    }
  }

  static String? _firstValidationError(Object? errors) {
    if (errors is! Map) return null;

    for (final messages in errors.values) {
      if (messages is List) {
        for (final message in messages) {
          final text = _nonEmptyString(message);
          if (text != null) return text;
        }
      }
    }
    return null;
  }

  static String? _nonEmptyString(Object? value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty ? null : text;
  }
}
