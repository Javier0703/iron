import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';

/// Translates repository/domain exceptions into user-friendly Spanish UI messages
/// without importing network-layer (`dio`) dependencies into presentation widgets.
String describeUiError(Object error) {
  if (error is DomainValidationFailure) {
    return error.message;
  }
  final raw = error.toString();
  if (raw.startsWith('ApiFailure(')) {
    final idx = raw.indexOf('): ');
    if (idx != -1) {
      return raw.substring(idx + 3);
    }
  }
  if (raw.startsWith('Bad state: ')) {
    return raw.substring('Bad state: '.length);
  }
  return 'Ha ocurrido un error inesperado. Inténtalo de nuevo.';
}
