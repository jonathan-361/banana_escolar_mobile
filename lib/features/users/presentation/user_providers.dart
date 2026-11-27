import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/di/providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/entities/technician.dart';

final techniciansProvider = FutureProvider<List<Technician>>((ref) {
  return ref.watch(userRepositoryProvider).technicians();
});

class UserActionsController extends Notifier<void> {
  @override
  void build() {}

  Future<bool> setMyAvailability(bool disponible) async {
    final updated = await ref
        .read(userRepositoryProvider)
        .setMyAvailability(disponible);
    ref.read(authControllerProvider.notifier).setAvailability(updated);
    ref.invalidate(techniciansProvider);
    return updated;
  }

  Future<Technician> createTechnician({
    required String nombre,
    required String correo,
    required String password,
  }) async {
    final tech = await ref.read(userRepositoryProvider).createTechnician(
          nombre: nombre,
          correo: correo,
          password: password,
        );
    ref.invalidate(techniciansProvider);
    return tech;
  }
}

final userActionsProvider =
    NotifierProvider<UserActionsController, void>(UserActionsController.new);
