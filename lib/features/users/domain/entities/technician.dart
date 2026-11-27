class Technician {
  const Technician({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.activo,
    required this.disponible,
    required this.reportesAbiertos,
  });

  final int id;
  final String nombre;
  final String correo;
  final bool activo;
  final bool disponible;
  final int reportesAbiertos;
}
