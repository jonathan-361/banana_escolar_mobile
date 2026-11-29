import '../../../auth/domain/entities/user.dart';
import '../../../users/domain/entities/technician.dart';

/// Contrato del dominio para operaciones sobre el perfil del usuario
/// autenticado y la gestión de técnicos (exclusiva del rol admin).
abstract interface class ProfileRepository {
  /// Cambia la disponibilidad del técnico autenticado.
  /// Devuelve el valor confirmado por el servidor.
  Future<bool> setMyAvailability(bool disponible);

  /// Devuelve la lista de técnicos activos registrados en el sistema.
  Future<List<Technician>> technicians();

  /// Crea un nuevo técnico (solo admin).
  Future<Technician> createTechnician({
    required String nombre,
    required String correo,
    required String password,
  });

  /// Cierra la sesión del usuario autenticado.
  Future<void> logout();

  /// Devuelve el perfil del usuario autenticado desde el servidor.
  Future<User> me();
}
