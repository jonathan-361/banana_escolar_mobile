enum UserRole {
  admin,
  tecnico,
  usuario,
}

class User {
  const User({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.rol,
    required this.activo,
  });

  final int id;
  final String nombre;
  final String correo;
  final UserRole rol;
  final bool activo;
}
