sealed class AppFailure implements Exception {
  const AppFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure([
    super.message = 'No se pudo conectar con el servidor. Revisa tu red.',
  ]);
}

final class TimeoutFailure extends AppFailure {
  const TimeoutFailure([
    super.message = 'El servidor tardó demasiado en responder.',
  ]);
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure([
    super.message = 'Tu sesión expiró o no tienes autorización.',
  ]);
}

final class ServerFailure extends AppFailure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;
}

final class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure([
    super.message = 'No fue posible completar la solicitud.',
  ]);
}

String describeFailure(Object error) {
  if (error is AppFailure) return error.message;
  return error.toString();
}
