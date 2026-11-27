import 'package:dio/dio.dart';

import '../../domain/entities/technician.dart';

Technician technicianFromJson(Map<String, dynamic> json) {
  return Technician(
    id: (json['id'] as num).toInt(),
    nombre: json['nombre'] as String,
    correo: json['correo'] as String,
    activo: json['activo'] as bool? ?? true,
    disponible: json['disponible'] as bool? ?? true,
    reportesAbiertos: (json['reportesAbiertos'] as num?)?.toInt() ?? 0,
  );
}

class UserRemoteDataSource {
  UserRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<Technician>> technicians() async {
    final response = await _dio.get<List<dynamic>>('/users/technicians');
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(technicianFromJson)
        .toList(growable: false);
  }

  Future<bool> setMyAvailability(bool disponible) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/users/me/availability',
      data: {'disponible': disponible},
    );
    return response.data?['disponible'] as bool? ?? disponible;
  }

  Future<Technician> createTechnician({
    required String nombre,
    required String correo,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/users/technicians',
      data: {
        'nombre': nombre,
        'correo': correo,
        'password': password,
      },
    );
    return technicianFromJson(response.data!);
  }
}
