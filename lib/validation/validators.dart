import 'validation_limits.dart';

/// Validações dos formulários. Cada função devolve a mensagem de erro,
/// ou `null` quando o valor é válido. As mensagens seguem as da API.
abstract final class Validators {
  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Número com pontos separando os milhares (ex.: "1.000" ou "1.234,56").
  static final _amountWithThousandsRegex = RegExp(
    r'^\d{1,3}(\.\d{3})+(,\d+)?$',
  );

  /// Número sem separador de milhar (ex.: "1000", "12,50" ou "12.50").
  static final _plainAmountRegex = RegExp(r'^\d+([.,]\d+)?$');

  static String? userName(String value) {
    final name = value.trim();
    if (name.isEmpty) return 'Informe o seu nome.';
    if (name.length > ValidationLimits.userNameMaxLength) {
      return 'O nome deve ter no máximo '
          '${ValidationLimits.userNameMaxLength} caracteres.';
    }
    return null;
  }

  static String? email(String value) {
    final email = value.trim();
    if (email.isEmpty) return 'Informe o e-mail.';
    if (email.length > ValidationLimits.emailMaxLength) {
      return 'O e-mail deve ter no máximo '
          '${ValidationLimits.emailMaxLength} caracteres.';
    }
    if (!_emailRegex.hasMatch(email)) return 'Informe um e-mail válido.';
    return null;
  }

  static String? password(String value) {
    if (value.isEmpty) return 'Informe a senha.';
    if (value.length < ValidationLimits.passwordMinLength) {
      return 'A senha deve ter ao menos '
          '${ValidationLimits.passwordMinLength} caracteres.';
    }
    if (value.length > ValidationLimits.passwordMaxLength) {
      return 'A senha deve ter no máximo '
          '${ValidationLimits.passwordMaxLength} caracteres.';
    }
    return null;
  }

  static String? groupName(String value) {
    final name = value.trim();
    if (name.isEmpty) return 'Informe um nome de grupo.';
    if (name.length > ValidationLimits.groupNameMaxLength) {
      return 'O nome do grupo deve ter no máximo '
          '${ValidationLimits.groupNameMaxLength} caracteres.';
    }
    return null;
  }

  static String? expenseDescription(String value) {
    final description = value.trim();
    if (description.isEmpty) return 'Informe a descrição da despesa.';
    if (description.length > ValidationLimits.expenseDescriptionMaxLength) {
      return 'A descrição deve ter no máximo '
          '${ValidationLimits.expenseDescriptionMaxLength} caracteres.';
    }
    return null;
  }

  static String? expenseAmount(String value) {
    final text = value.trim();
    if (text.isEmpty) return 'Informe o valor.';
    final normalized = _normalizeAmount(text);
    if (normalized == null) return 'Informe um valor válido.';

    final parts = normalized.split('.');
    if (parts.length == 2 &&
        parts[1].length > ValidationLimits.amountDecimalPlaces) {
      return 'O valor deve ter no máximo '
          '${ValidationLimits.amountDecimalPlaces} casas decimais.';
    }

    final amount = double.parse(normalized);
    if (amount < ValidationLimits.expenseAmountMin ||
        amount > ValidationLimits.expenseAmountMax) {
      return 'O valor deve ser maior que zero e de no máximo 1.000.000.';
    }
    return null;
  }

  /// Converte o texto digitado em valor. Aceita o formato brasileiro
  /// ("1.234,56"), vírgula ou ponto como decimal ("12,50" ou "12.50").
  /// Devolve `null` se o texto não for um valor válido.
  static double? parseAmount(String value) {
    final normalized = _normalizeAmount(value.trim());
    return normalized == null ? null : double.parse(normalized);
  }

  /// Deixa o valor no formato "1234.56", ou devolve `null` se for inválido.
  ///
  /// Pontos agrupando de 3 em 3 dígitos são lidos como milhar ("1.000" é mil);
  /// nos outros casos, o ponto é decimal ("12.50"), para quem digita num
  /// teclado que só tem ponto.
  static String? _normalizeAmount(String text) {
    if (_amountWithThousandsRegex.hasMatch(text)) {
      return text.replaceAll('.', '').replaceAll(',', '.');
    }
    if (_plainAmountRegex.hasMatch(text)) {
      return text.replaceAll(',', '.');
    }
    return null;
  }
}
