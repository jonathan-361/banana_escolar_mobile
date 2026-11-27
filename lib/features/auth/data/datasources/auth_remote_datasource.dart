import 'package:dio/dio.dart';

import '../../domain/entities/user.dart';

UserRole userRoleFromApi(String value) {
  switch (value) {
    case 'ADMIN':
      return UserRole.admin;
    case 'TECNICO':
      return UserRole.tecnico;
    default:
      return UserRole.usuario;
  }
}

User userFromJson(Map<String, dynamic> json) {
  return User(
    id: (json['id'] as num).toInt(),
    nombre: json['nombre'] as String,
    correo: json['correo'] as String,
    rol: userRoleFromApi(json['rol'] as String),
    activo: json['activo'] as bool? ?? true,
    disponible: json['disponible'] as bool? ?? true,
  );
}

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dio);

  final Dio _dio;

  Future<({String accessToken, String refreshToken, User user})> login({
    required String correo,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'correo': correo, 'password': password},
    );
    final data = response.data!;
    return (
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
      user: userFromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<User> me() async {
    final response = await _dio.get<Map<String, dynamic>>('/auth/me');
    return userFromJson(response.data!);
  }

  Future<void> logout() async {
    await _dio.post<void>('/auth/logout');
  }
}
