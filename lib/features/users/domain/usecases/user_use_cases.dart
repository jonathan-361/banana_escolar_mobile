import '../entities/technician.dart';
import '../repositories/user_repository.dart';

class UserUseCases {
  const UserUseCases(this._repository);

  final UserRepository _repository;

  Future<List<Technician>> technicians() => _repository.technicians();

  Future<bool> setMyAvailability(bool disponible) =>
      _repository.setMyAvailability(disponible);

  Future<Technician> createTechnician({
    required String nombre,
    required String correo,
    required String password,
  }) =>
      _repository.createTechnician(
        nombre: nombre,
        correo: correo,
        password: password,
      );
}
