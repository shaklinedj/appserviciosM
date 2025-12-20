import 'package:json_annotation/json_annotation.dart';
import '../enums/payment_status.dart';

part 'payment_model.g.dart';

@JsonSerializable()
class PaymentModel {
  final String id;
  final String bookingId;
  final String clientId;
  final String professionalId;
  final double amount;
  final double platformFee;
  final double professionalAmount;
  final String currency;
  final PaymentStatus status;
  final String? stripePaymentIntentId;
  final String? failureMessage;
  final DateTime createdAt;

  PaymentModel({
    required this.id,
    required this.bookingId,
    required this.clientId,
    required this.professionalId,
    required this.amount,
    required this.platformFee,
    required this.professionalAmount,
    this.currency = 'USD',
    required this.status,
    this.stripePaymentIntentId,
    this.failureMessage,
    required this.createdAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentModelFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentModelToJson(this);

  PaymentModel copyWith({
    String? id,
    String? bookingId,
    String? clientId,
    String? professionalId,
    double? amount,
    double? platformFee,
    double? professionalAmount,
    String? currency,
    PaymentStatus? status,
    String? stripePaymentIntentId,
    String? failureMessage,
    DateTime? createdAt,
  }) {
    return PaymentModel(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      clientId: clientId ?? this.clientId,
      professionalId: professionalId ?? this.professionalId,
      amount: amount ?? this.amount,
      platformFee: platformFee ?? this.platformFee,
      professionalAmount: professionalAmount ?? this.professionalAmount,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      stripePaymentIntentId: stripePaymentIntentId ?? this.stripePaymentIntentId,
      failureMessage: failureMessage ?? this.failureMessage,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
