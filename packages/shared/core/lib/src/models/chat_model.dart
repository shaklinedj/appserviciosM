import 'package:json_annotation/json_annotation.dart';

part 'chat_model.g.dart';

@JsonSerializable()
class ChatModel {
  final String id;
  final String bookingId;
  final List<String> participants;
  final Map<String, ParticipantInfo> participantInfo;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final DateTime createdAt;

  ChatModel({
    required this.id,
    required this.bookingId,
    required this.participants,
    required this.participantInfo,
    this.lastMessage,
    this.lastMessageAt,
    required this.createdAt,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) =>
      _$ChatModelFromJson(json);

  Map<String, dynamic> toJson() => _$ChatModelToJson(this);

  ChatModel copyWith({
    String? id,
    String? bookingId,
    List<String>? participants,
    Map<String, ParticipantInfo>? participantInfo,
    String? lastMessage,
    DateTime? lastMessageAt,
    DateTime? createdAt,
  }) {
    return ChatModel(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      participants: participants ?? this.participants,
      participantInfo: participantInfo ?? this.participantInfo,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

@JsonSerializable()
class ParticipantInfo {
  final String role;
  final int unreadCount;

  ParticipantInfo({
    required this.role,
    this.unreadCount = 0,
  });

  factory ParticipantInfo.fromJson(Map<String, dynamic> json) =>
      _$ParticipantInfoFromJson(json);

  Map<String, dynamic> toJson() => _$ParticipantInfoToJson(this);
}
