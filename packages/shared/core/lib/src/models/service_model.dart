import 'package:json_annotation/json_annotation.dart';

part 'service_model.g.dart';

@JsonSerializable()
class ServiceModel {
  final String id;
  final String professionalId;
  final String title;
  final String description;
  final String category;
  final double price;
  final String currency;
  final int durationMinutes;
  final List<String> imageUrls;
  final String? address;
  final double? latitude;
  final double? longitude;
  final bool isActive;
  final String status; // pending, approved, rejected
  final DateTime createdAt;
  final DateTime updatedAt;

  ServiceModel({
    required this.id,
    required this.professionalId,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    this.currency = 'USD',
    required this.durationMinutes,
    this.imageUrls = const [],
    this.address,
    this.latitude,
    this.longitude,
    this.isActive = true,
    this.status = 'pending',
    required this.createdAt,
    required this.updatedAt,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) =>
      _$ServiceModelFromJson(json);

  Map<String, dynamic> toJson() => _$ServiceModelToJson(this);

  ServiceModel copyWith({
    String? id,
    String? professionalId,
    String? title,
    String? description,
    String? category,
    double? price,
    String? currency,
    int? durationMinutes,
    List<String>? imageUrls,
    String? address,
    double? latitude,
    double? longitude,
    bool? isActive,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ServiceModel(
      id: id ?? this.id,
      professionalId: professionalId ?? this.professionalId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      imageUrls: imageUrls ?? this.imageUrls,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isActive: isActive ?? this.isActive,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
