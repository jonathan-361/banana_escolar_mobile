import '../entities/technician.dart';

abstract interface class UserRepository {
  Future<List<Technician>> technicians();

  Future<bool> setMyAvailability(bool disponible);

  Future<Technician> createTechnician({
    required String nombre,
    required String correo,
    required String password,
  });
}
