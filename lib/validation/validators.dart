import 'validation_limits.dart';

/// Validações dos formulários. Cada função devolve a mensagem de erro,
/// ou `null` quando o valor é válido. As mensagens seguem as da API.
abstract final class Validators {
  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _amountRegex = RegExp(r'^\d+([.,]\d+)?$');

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
    if (!_amountRegex.hasMatch(text)) return 'Informe um valor válido.';

    final parts = text.split(RegExp('[.,]'));
    if (parts.length == 2 &&
        parts[1].length > ValidationLimits.amountDecimalPlaces) {
      return 'O valor deve ter no máximo '
          '${ValidationLimits.amountDecimalPlaces} casas decimais.';
    }

    final amount = parseAmount(text)!;
    if (amount < ValidationLimits.expenseAmountMin ||
        amount > ValidationLimits.expenseAmountMax) {
      return 'O valor deve ser maior que zero e de no máximo 1.000.000.';
    }
    return null;
  }

  /// Converte o texto digitado em valor, aceitando vírgula ou ponto
  /// como separador decimal (ex.: "12,50" ou "12.50").
  static double? parseAmount(String value) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }
}
