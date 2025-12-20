import 'package:json_annotation/json_annotation.dart';
import '../enums/booking_status.dart';

part 'booking_model.g.dart';

@JsonSerializable()
class BookingModel {
  final String id;
  final String clientId;
  final String professionalId;
  final String serviceId;
  final BookingStatus status;
  final DateTime scheduledDate;
  final int durationMinutes;
  final double price;
  final String currency;
  final String? notes;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? chatId;
  final String? paymentId;
  final bool canReview;
  final DateTime createdAt;
  final DateTime updatedAt;

  BookingModel({
    required this.id,
    required this.clientId,
    required this.professionalId,
    required this.serviceId,
    required this.status,
    required this.scheduledDate,
    required this.durationMinutes,
    required this.price,
    this.currency = 'USD',
    this.notes,
    this.address,
    this.latitude,
    this.longitude,
    this.chatId,
    this.paymentId,
    this.canReview = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) =>
      _$BookingModelFromJson(json);

  Map<String, dynamic> toJson() => _$BookingModelToJson(this);

  BookingModel copyWith({
    String? id,
    String? clientId,
    String? professionalId,
    String? serviceId,
    BookingStatus? status,
    DateTime? scheduledDate,
    int? durationMinutes,
    double? price,
    String? currency,
    String? notes,
    String? address,
    double? latitude,
    double? longitude,
    String? chatId,
    String? paymentId,
    bool? canReview,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      professionalId: professionalId ?? this.professionalId,
      serviceId: serviceId ?? this.serviceId,
      status: status ?? this.status,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      notes: notes ?? this.notes,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      chatId: chatId ?? this.chatId,
      paymentId: paymentId ?? this.paymentId,
      canReview: canReview ?? this.canReview,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
