enum BookingStatus {
  pending,
  confirmed,
  paid,
  inProgress,
  completed,
  cancelled,
  refunded;

  String get displayName {
    switch (this) {
      case BookingStatus.pending:
        return 'Pendiente';
      case BookingStatus.confirmed:
        return 'Confirmado';
      case BookingStatus.paid:
        return 'Pagado';
      case BookingStatus.inProgress:
        return 'En Progreso';
      case BookingStatus.completed:
        return 'Completado';
      case BookingStatus.cancelled:
        return 'Cancelado';
      case BookingStatus.refunded:
        return 'Reembolsado';
    }
  }
}
