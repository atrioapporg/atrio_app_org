import 'package:atrio/modelos/user_model.dart';

/// Estado resultado de una operación de unión de cuenta existente
/// o vinculación de proveedor social (Apple / Google).
enum AccountLinkStatus {
  success,
  canceled,
  alreadyLinkedAfterDisconnect,
  failure,
}

/// Resultado tipado de `UserProvider.linkExistingAccount`,
/// `UserProvider.linkAppleProvider` y `UserProvider.linkGoogleProvider`.
class AccountLinkResult {
  final AccountLinkStatus status;
  final int? statusCode;
  final String? code;
  final String? message;
  final UserModel? user;

  const AccountLinkResult({
    required this.status,
    this.statusCode,
    this.code,
    this.message,
    this.user,
  });

  bool get isSuccess => status == AccountLinkStatus.success;
  bool get isCanceled => status == AccountLinkStatus.canceled;
  bool get isAlreadyLinkedAfterDisconnect =>
      status == AccountLinkStatus.alreadyLinkedAfterDisconnect;
  bool get isFailure => status == AccountLinkStatus.failure;

  bool get isRetryableServerUnavailable =>
      code == 'firebase_unavailable' ||
      code == 'firebase_disabled' ||
      statusCode == 502 ||
      statusCode == 503;
}
