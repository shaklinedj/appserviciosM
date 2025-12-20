import 'package:json_annotation/json_annotation.dart';

part 'review_model.g.dart';

@JsonSerializable()
class ReviewModel {
  final String id;
  final String bookingId;
  final String clientId;
  final String professionalId;
  final String serviceId;
  final int rating;
  final String comment;
  final String status; // pending, approved, rejected
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.bookingId,
    required this.clientId,
    required this.professionalId,
    required this.serviceId,
    required this.rating,
    required this.comment,
    this.status = 'pending',
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReviewModelToJson(this);

  ReviewModel copyWith({
    String? id,
    String? bookingId,
    String? clientId,
    String? professionalId,
    String? serviceId,
    int? rating,
    String? comment,
    String? status,
    DateTime? createdAt,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      clientId: clientId ?? this.clientId,
      professionalId: professionalId ?? this.professionalId,
      serviceId: serviceId ?? this.serviceId,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
