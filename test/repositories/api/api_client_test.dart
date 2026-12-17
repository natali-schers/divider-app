import 'dart:convert';

import 'package:divider/repositories/api/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

const _fallback = 'Algo deu errado. Tente novamente.';

http.Response _response(
  String body, {
  int statusCode = 400,
  String contentType = 'application/problem+json',
}) {
  return http.Response.bytes(
    utf8.encode(body),
    statusCode,
    headers: {'content-type': contentType},
  );
}

String _messageFrom(http.Response response) =>
    ApiClient.messageFrom(response, fallback: _fallback);

void main() {
  group('ApiClient.messageFrom', () {
    test('usa o corpo quando a API devolve texto simples', () {
      final response = _response(
        'Informe ao menos 1 membro convidado, além de você.',
        contentType: 'text/plain; charset=utf-8',
      );

      expect(
        _messageFrom(response),
        'Informe ao menos 1 membro convidado, além de você.',
      );
    });

    test('usa o campo detail do ProblemDetails', () {
      final response = _response(jsonEncode({
        'type': 'https://tools.ietf.org/html/rfc9110#section-15.5.4',
        'title': 'Forbidden',
        'status': 403,
        'detail': 'Apenas o membro que pagou a despesa pode deletá-la.',
      }));

      expect(
        _messageFrom(response),
        'Apenas o membro que pagou a despesa pode deletá-la.',
      );
    });

    test('prioriza o primeiro erro de validação em errors', () {
      final response = _response(jsonEncode({
        'title': 'One or more validation errors occurred.',
        'status': 400,
        'detail': 'Detalhe genérico',
        'errors': {
          'Email': ['O e-mail informado é inválido.'],
          'Password': ['A senha deve ter ao menos 6 caracteres.'],
        },
      }));

      expect(_messageFrom(response), 'O e-mail informado é inválido.');
    });

    test('ignora mensagens vazias em errors e usa o detail', () {
      final response = _response(jsonEncode({
        'errors': {
          'Name': ['  '],
        },
        'detail': 'Grupo não encontrado.',
      }));

      expect(_messageFrom(response), 'Grupo não encontrado.');
    });

    test('preserva acentos quando o Content-Type não informa charset', () {
      final response = _response(
        jsonEncode({'detail': 'Não é possível excluir o grupo.'}),
        contentType: 'application/problem+json',
      );

      expect(_messageFrom(response), 'Não é possível excluir o grupo.');
    });

    test('cai no fallback quando o ProblemDetails não tem mensagem', () {
      final response = _response(jsonEncode({
        'title': 'Not Found',
        'status': 404,
      }));

      expect(_messageFrom(response), _fallback);
    });

    test('cai no fallback quando o corpo está vazio', () {
      expect(_messageFrom(_response('')), _fallback);
    });

    test('cai no fallback quando o JSON é inválido', () {
      expect(_messageFrom(_response('{ quebrado')), _fallback);
    });
  });
}
