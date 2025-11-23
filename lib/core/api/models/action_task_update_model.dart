import '../../utils/json_utils.dart';
import 'user_model.dart';

class ActionTaskUpdateModel {
  const ActionTaskUpdateModel({
    required this.id,
    required this.actionTaskId,
    required this.userId,
    this.status,
    this.notes,
    this.attachmentPath,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  final int id;
  final int actionTaskId;
  final int userId;
  final String? status;
  final String? notes;
  final String? attachmentPath;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final UserModel? user;

  factory ActionTaskUpdateModel.fromJson(Map<String, dynamic> json) => ActionTaskUpdateModel(
        id: json['id'] as int,
        actionTaskId: json['action_task_id'] as int,
        userId: json['user_id'] as int,
        status: json['status'] as String?,
        notes: json['notes'] as String?,
        attachmentPath: json['attachment_path'] as String?,
        createdAt: JsonUtils.asDate(json['created_at']),
        updatedAt: JsonUtils.asDate(json['updated_at']),
        user: _parseUser(json['user']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'action_task_id': actionTaskId,
        'user_id': userId,
        'status': status,
        'notes': notes,
        'attachment_path': attachmentPath,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        if (user != null) 'user': user!.toJson(),
      };

  static UserModel? _parseUser(dynamic value) {
    final map = JsonUtils.asMap(value);
    if (map == null) return null;
    return UserModel.fromJson(map);
  }
}
