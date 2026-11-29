import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/di/providers.dart';
import '../domain/entities/user.dart';

final authControllerProvider = AsyncNotifierProvider<AuthController, User?>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<User?> {
  @override
  Future<User?> build() async {
    return ref.watch(authUseCasesProvider).restore();
  }

  Future<void> login({required String correo, required String password}) async {
    final user = await ref
        .read(authUseCasesProvider)
        .login(correo: correo, password: password);
    state = AsyncData(user);
  }

  Future<void> logout() async {
    await ref.read(authUseCasesProvider).logout();
    state = const AsyncData(null);
  }

  void setAvailability(bool disponible) {
    final current = state.asData?.value;
    if (current != null) {
      state = AsyncData(current.copyWith(disponible: disponible));
    }
  }
}
