import '../../utils/json_utils.dart';
import 'user_model.dart';

class AreaModel {
  const AreaModel({
    required this.id,
    required this.name,
    required this.code,
    this.description,
    this.createdBy,
    this.supervisorId,
    this.metadata,
    this.creator,
    this.supervisor,
  });

  final int id;
  final String name;
  final String code;
  final String? description;
  final int? createdBy;
  final int? supervisorId;
  final Map<String, dynamic>? metadata;
  final UserModel? creator;
  final UserModel? supervisor;

  factory AreaModel.fromJson(Map<String, dynamic> json) => AreaModel(
        id: json['id'] as int,
        name: json['name'] as String,
        code: json['code'] as String,
        description: json['description'] as String?,
        createdBy: json['created_by'] as int?,
        supervisorId: json['supervisor_id'] as int?,
        metadata: JsonUtils.ensureMap(JsonUtils.asMap(json['metadata'])),
        creator: _parseUser(json['creator']),
        supervisor: _parseUser(json['supervisor']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'code': code,
        'description': description,
        'created_by': createdBy,
        'supervisor_id': supervisorId,
        'metadata': metadata,
        if (creator != null) 'creator': creator!.toJson(),
        if (supervisor != null) 'supervisor': supervisor!.toJson(),
      };

  static UserModel? _parseUser(dynamic value) {
    final map = JsonUtils.asMap(value);
    if (map == null) return null;
    return UserModel.fromJson(map);
  }
}
