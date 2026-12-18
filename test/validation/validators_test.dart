import 'package:divider/validation/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('userName', () {
    test('aceita nome com até 100 caracteres', () {
      expect(Validators.userName('Ana'), isNull);
      expect(Validators.userName('a' * 100), isNull);
    });

    test('recusa nome vazio ou só com espaços', () {
      expect(Validators.userName('   '), 'Informe o seu nome.');
    });

    test('recusa nome com mais de 100 caracteres', () {
      expect(
        Validators.userName('a' * 101),
        'O nome deve ter no máximo 100 caracteres.',
      );
    });
  });

  group('email', () {
    test('aceita e-mail válido, ignorando espaços nas pontas', () {
      expect(Validators.email(' ana@exemplo.com '), isNull);
    });

    test('recusa e-mail vazio', () {
      expect(Validators.email(''), 'Informe o e-mail.');
    });

    test('recusa e-mail sem formato válido', () {
      expect(Validators.email('ana@exemplo'), 'Informe um e-mail válido.');
      expect(Validators.email('ana exemplo.com'), 'Informe um e-mail válido.');
    });

    test('recusa e-mail com mais de 254 caracteres', () {
      final email = '${'a' * 245}@site.com';
      expect(email.length, 254);
      expect(Validators.email(email), isNull);
      expect(
        Validators.email('a$email'),
        'O e-mail deve ter no máximo 254 caracteres.',
      );
    });
  });

  group('password', () {
    test('aceita senha entre 6 e 64 caracteres', () {
      expect(Validators.password('123456'), isNull);
      expect(Validators.password('a' * 64), isNull);
    });

    test('recusa senha vazia, curta ou longa demais', () {
      expect(Validators.password(''), 'Informe a senha.');
      expect(
        Validators.password('12345'),
        'A senha deve ter ao menos 6 caracteres.',
      );
      expect(
        Validators.password('a' * 65),
        'A senha deve ter no máximo 64 caracteres.',
      );
    });
  });

  group('groupName', () {
    test('aceita nome com até 100 caracteres', () {
      expect(Validators.groupName('Viagem'), isNull);
      expect(Validators.groupName('a' * 100), isNull);
    });

    test('recusa nome vazio ou longo demais', () {
      expect(Validators.groupName(' '), 'Informe um nome de grupo.');
      expect(
        Validators.groupName('a' * 101),
        'O nome do grupo deve ter no máximo 100 caracteres.',
      );
    });
  });

  group('expenseDescription', () {
    test('aceita descrição com até 200 caracteres', () {
      expect(Validators.expenseDescription('Mercado'), isNull);
      expect(Validators.expenseDescription('a' * 200), isNull);
    });

    test('recusa descrição vazia ou longa demais', () {
      expect(
        Validators.expenseDescription(''),
        'Informe a descrição da despesa.',
      );
      expect(
        Validators.expenseDescription('a' * 201),
        'A descrição deve ter no máximo 200 caracteres.',
      );
    });
  });

  group('expenseAmount', () {
    test('aceita valores com vírgula ou ponto e até 2 casas', () {
      for (final value in ['0,01', '12', '12,5', '12.50', '1000000']) {
        expect(Validators.expenseAmount(value), isNull, reason: value);
      }
    });

    test('recusa valor vazio ou que não é número', () {
      expect(Validators.expenseAmount(' '), 'Informe o valor.');
      for (final value in [
        'abc',
        '-5',
        '12,',
        ',5',
        '1.00,50',
        '1.000.5',
        '1,000.50',
      ]) {
        expect(
          Validators.expenseAmount(value),
          'Informe um valor válido.',
          reason: value,
        );
      }
    });

    test('recusa mais de 2 casas decimais', () {
      expect(
        Validators.expenseAmount('10,999'),
        'O valor deve ter no máximo 2 casas decimais.',
      );
      expect(
        Validators.expenseAmount('1.000,999'),
        'O valor deve ter no máximo 2 casas decimais.',
      );
    });

    test('aceita separador de milhar no formato brasileiro', () {
      for (final value in ['1.000', '1.000,50', '12.345,6', '1.000.000']) {
        expect(Validators.expenseAmount(value), isNull, reason: value);
      }
    });

    test('recusa valor fora do intervalo', () {
      const message =
          'O valor deve ser maior que zero e de no máximo 1.000.000.';
      expect(Validators.expenseAmount('0'), message);
      expect(Validators.expenseAmount('0,00'), message);
      expect(Validators.expenseAmount('1000000,01'), message);
      expect(Validators.expenseAmount('1.000.000,01'), message);
    });
  });

  group('parseAmount', () {
    test('aceita vírgula ou ponto como separador decimal', () {
      expect(Validators.parseAmount('12,50'), 12.5);
      expect(Validators.parseAmount('12.50'), 12.5);
    });

    test('lê pontos agrupando de 3 em 3 como milhar', () {
      expect(Validators.parseAmount('1.000'), 1000);
      expect(Validators.parseAmount('1.234,56'), 1234.56);
      expect(Validators.parseAmount('1.000.000'), 1000000);
    });

    test('devolve null para valor inválido', () {
      expect(Validators.parseAmount('abc'), isNull);
      expect(Validators.parseAmount('1,000.50'), isNull);
    });
  });
}
