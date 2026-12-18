/// Limites dos campos, iguais aos da API (`Validation/ValidationLimits.cs`).
///
/// Se algum valor mudar na API, atualize aqui também.
abstract final class ValidationLimits {
  static const userNameMaxLength = 100;
  static const emailMaxLength = 254;
  static const passwordMinLength = 6;
  static const passwordMaxLength = 64;
  static const groupNameMaxLength = 100;
  static const expenseDescriptionMaxLength = 200;
  static const expenseAmountMin = 0.01;
  static const expenseAmountMax = 1000000;
  static const amountDecimalPlaces = 2;
}
