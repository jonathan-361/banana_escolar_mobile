import '../domain/entities/user.dart';

extension UserRoleUiX on UserRole {
  String get label => switch (this) {
        UserRole.admin => 'Administrador',
        UserRole.tecnico => 'Técnico',
        UserRole.usuario => 'Solicitante',
      };
}
