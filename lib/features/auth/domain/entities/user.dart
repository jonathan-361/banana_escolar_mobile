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
    this.disponible = true,
  });

  final int id;
  final String nombre;
  final String correo;
  final UserRole rol;
  final bool activo;
  final bool disponible;

  User copyWith({bool? disponible}) {
    return User(
      id: id,
      nombre: nombre,
      correo: correo,
      rol: rol,
      activo: activo,
      disponible: disponible ?? this.disponible,
    );
  }
}
