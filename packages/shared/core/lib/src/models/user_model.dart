import 'package:json_annotation/json_annotation.dart';
import '../enums/user_role.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final String id;
  final String email;
  final String name;
  final UserRole role;
  final String? phoneNumber;
  final String? photoUrl;
  final String? bio;
  final String? address;
  final double? latitude;
  final double? longitude;
  
  // Professional-specific fields
  final String? stripeAccountId;
  final String? stripeAccountStatus;
  final double? rating;
  final int? reviewCount;
  final List<String>? serviceCategories;
  final String? status; // pending, approved, rejected (for professionals)
  
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.phoneNumber,
    this.photoUrl,
    this.bio,
    this.address,
    this.latitude,
    this.longitude,
    this.stripeAccountId,
    this.stripeAccountStatus,
    this.rating,
    this.reviewCount,
    this.serviceCategories,
    this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    UserRole? role,
    String? phoneNumber,
    String? photoUrl,
    String? bio,
    String? address,
    double? latitude,
    double? longitude,
    String? stripeAccountId,
    String? stripeAccountStatus,
    double? rating,
    int? reviewCount,
    List<String>? serviceCategories,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      bio: bio ?? this.bio,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      stripeAccountId: stripeAccountId ?? this.stripeAccountId,
      stripeAccountStatus: stripeAccountStatus ?? this.stripeAccountStatus,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      serviceCategories: serviceCategories ?? this.serviceCategories,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
