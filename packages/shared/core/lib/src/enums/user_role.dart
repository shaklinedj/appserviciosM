enum UserRole {
  admin,
  professional,
  client;

  String get displayName {
    switch (this) {
      case UserRole.admin:
        return 'Administrador';
      case UserRole.professional:
        return 'Profesional';
      case UserRole.client:
        return 'Cliente';
    }
  }
}
