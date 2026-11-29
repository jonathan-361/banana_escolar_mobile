import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/di/providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../users/domain/entities/technician.dart';

/// Lista de técnicos activos; usada por el admin desde el perfil.
final profileTechniciansProvider = FutureProvider<List<Technician>>((ref) {
  return ref.watch(profileRepositoryProvider).technicians();
});

/// Acciones disponibles en la pantalla de perfil.
class ProfileActionsController extends Notifier<void> {
  @override
  void build() {}

  /// Cambia la disponibilidad del técnico autenticado y actualiza
  /// el estado del [authControllerProvider] para reflejarlo en toda la app.
  Future<bool> setMyAvailability(bool disponible) async {
    final updated =
        await ref.read(profileRepositoryProvider).setMyAvailability(disponible);
    ref.read(authControllerProvider.notifier).setAvailability(updated);
    ref.invalidate(profileTechniciansProvider);
    return updated;
  }

  /// Crea un nuevo técnico y refresca la lista.
  Future<Technician> createTechnician({
    required String nombre,
    required String correo,
    required String password,
  }) async {
    final tech = await ref.read(profileRepositoryProvider).createTechnician(
          nombre: nombre,
          correo: correo,
          password: password,
        );
    ref.invalidate(profileTechniciansProvider);
    return tech;
  }

  /// Cierra la sesión del usuario autenticado.
  /// Delega a [authControllerProvider] para que el estado de autenticación
  /// se actualice globalmente (redirección al login mediante el router).
  Future<void> logout() async {
    await ref.read(authControllerProvider.notifier).logout();
  }
}

final profileActionsProvider =
    NotifierProvider<ProfileActionsController, void>(
  ProfileActionsController.new,
);
