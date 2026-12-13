import '../../../core/utils/json_parser.dart';

class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String message;
  final String type;
  final String? referenceType;
  final String? referenceId;
  final bool isRead;
  final DateTime? readAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    this.referenceType,
    this.referenceId,
    required this.isRead,
    this.readAt,
    this.createdAt,
    this.updatedAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: JsonParser.string(json['id']),
      userId: JsonParser.string(json['user_id']),
      title: JsonParser.string(json['title']),
      message: JsonParser.string(json['message']),
      type: JsonParser.string(json['type']),
      referenceType: _nullableString(json['reference_type']),
      referenceId: _nullableString(json['reference_id']),
      isRead: JsonParser.boolValue(json['is_read']),
      readAt: _date(json['read_at']),
      createdAt: _date(json['created_at']),
      updatedAt: _date(json['updated_at']),
    );
  }

  NotificationModel copyWith({
    bool? isRead,
    DateTime? readAt,
  }) {
    return NotificationModel(
      id: id,
      userId: userId,
      title: title,
      message: message,
      type: type,
      referenceType: referenceType,
      referenceId: referenceId,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static String? _nullableString(dynamic value) {
    if (value == null) return null;
    final result = value.toString();
    return result.isEmpty ? null : result;
  }

  static DateTime? _date(dynamic value) {
    final text = _nullableString(value);
    if (text == null) return null;
    return DateTime.tryParse(text)?.toLocal();
  }
}
