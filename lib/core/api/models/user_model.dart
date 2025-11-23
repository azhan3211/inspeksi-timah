import '../../utils/json_utils.dart';
import 'role_model.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.roleId,
    this.employeeId,
    this.phoneNumber,
    this.actionTeamType,
    this.profileNotes,
    this.role,
  });

  final int id;
  final String name;
  final String email;
  final int? roleId;
  final String? employeeId;
  final String? phoneNumber;
  final String? actionTeamType;
  final String? profileNotes;
  final RoleModel? role;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as int,
        name: json['name'] as String,
        email: json['email'] as String,
        roleId: json['role_id'] as int?,
        employeeId: json['employee_id'] as String?,
        phoneNumber: json['phone_number'] as String?,
        actionTeamType: json['action_team_type'] as String?,
        profileNotes: json['profile_notes'] as String?,
        role: _parseRole(json['role']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role_id': roleId,
        'employee_id': employeeId,
        'phone_number': phoneNumber,
        'action_team_type': actionTeamType,
        'profile_notes': profileNotes,
        if (role != null) 'role': role!.toJson(),
      };

  static RoleModel? _parseRole(dynamic value) {
    final map = JsonUtils.asMap(value);
    if (map == null) return null;
    return RoleModel.fromJson(map);
  }
}
