import 'package:dio/dio.dart';

import '../network/api_client.dart';
import '../network/api_exception.dart';
import '../storage/token_storage.dart';
import '../utils/json_utils.dart';
import 'models/action_task_model.dart';
import 'models/action_task_update_model.dart';
import 'models/area_model.dart';
import 'models/auth_session.dart';
import 'models/inspection_report_model.dart';
import 'models/inspector_assignment_model.dart';
import 'models/paginated_response.dart';
import 'models/supervisor_review_model.dart';
import 'models/user_model.dart';

class InspeksiTimahApi {
  InspeksiTimahApi(this._client, {required this.tokenStorage});

  final ApiClient _client;
  final TokenStorage tokenStorage;

  Future<AuthSession> login({
    required String email,
    required String password,
    String? deviceName,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
        if (deviceName != null) 'device_name': deviceName,
      },
    );

    final session = AuthSession.fromJson(_resource(response));
    await tokenStorage.saveSession(session);
    return session;
  }

  Future<void> logout({bool allDevices = false}) async {
    await _client.post('/auth/logout', data: {'all_devices': allDevices});
    await tokenStorage.clear();
  }

  Future<AuthSession> refreshToken({String? deviceName}) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/auth/token/refresh',
      data: {if (deviceName != null) 'device_name': deviceName},
    );
    final session = AuthSession.fromJson(_resource(response));
    await tokenStorage.saveSession(session);
    return session;
  }

  Future<void> forgotPassword(String email) async {
    await _client.post('/auth/password/forgot', data: {'email': email});
  }

  Future<void> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _client.post('/auth/password/reset', data: {
      'email': email,
      'token': token,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
    await tokenStorage.clear();
  }

  // Users
  Future<PaginatedResponse<UserModel>> listUsers({Map<String, dynamic>? filters}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/users',
      queryParameters: filters,
    );
    return PaginatedResponse<UserModel>.fromJson(
      _map(response),
      (json) => UserModel.fromJson(json),
    );
  }

  Future<UserModel> createUser(Map<String, dynamic> payload) async {
    final response = await _client.post<Map<String, dynamic>>('/users', data: payload);
    return UserModel.fromJson(_resource(response));
  }

  Future<UserModel> getUser(int id) async {
    final response = await _client.get<Map<String, dynamic>>('/users/$id');
    return UserModel.fromJson(_map(response));
  }

  Future<UserModel> updateUser(int id, Map<String, dynamic> payload) async {
    final response = await _client.put<Map<String, dynamic>>('/users/$id', data: payload);
    return UserModel.fromJson(_resource(response));
  }

  Future<void> deleteUser(int id) async {
    await _client.delete('/users/$id');
  }

  // Areas
  Future<PaginatedResponse<AreaModel>> listAreas({Map<String, dynamic>? filters}) async {
    final response = await _client.get<Map<String, dynamic>>('/areas', queryParameters: filters);
    return PaginatedResponse<AreaModel>.fromJson(
      _map(response),
      (json) => AreaModel.fromJson(json),
    );
  }

  Future<AreaModel> createArea(Map<String, dynamic> payload) async {
    final response = await _client.post<Map<String, dynamic>>('/areas', data: payload);
    return AreaModel.fromJson(_resource(response));
  }

  Future<AreaModel> getArea(int id) async {
    final response = await _client.get<Map<String, dynamic>>('/areas/$id');
    return AreaModel.fromJson(_map(response));
  }

  Future<AreaModel> updateArea(int id, Map<String, dynamic> payload) async {
    final response = await _client.put<Map<String, dynamic>>('/areas/$id', data: payload);
    return AreaModel.fromJson(_resource(response));
  }

  Future<void> deleteArea(int id) async {
    await _client.delete('/areas/$id');
  }

  // Inspector assignments
  Future<PaginatedResponse<InspectorAssignmentModel>> listInspectorAssignments({
    Map<String, dynamic>? filters,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/inspector-assignments',
      queryParameters: filters,
    );
    return PaginatedResponse<InspectorAssignmentModel>.fromJson(
      _map(response),
      (json) => InspectorAssignmentModel.fromJson(json),
    );
  }

  Future<InspectorAssignmentModel> createInspectorAssignment(Map<String, dynamic> payload) async {
    final response = await _client.post<Map<String, dynamic>>('/inspector-assignments', data: payload);
    return InspectorAssignmentModel.fromJson(_resource(response));
  }

  Future<InspectorAssignmentModel> getInspectorAssignment(int id) async {
    final response = await _client.get<Map<String, dynamic>>('/inspector-assignments/$id');
    return InspectorAssignmentModel.fromJson(_map(response));
  }

  Future<InspectorAssignmentModel> updateInspectorAssignment(
    int id,
    Map<String, dynamic> payload,
  ) async {
    final response =
        await _client.put<Map<String, dynamic>>('/inspector-assignments/$id', data: payload);
    return InspectorAssignmentModel.fromJson(_resource(response));
  }

  Future<void> deleteInspectorAssignment(int id) async {
    await _client.delete('/inspector-assignments/$id');
  }

  // Inspection reports
  Future<PaginatedResponse<InspectionReportModel>> listInspectionReports({
    Map<String, dynamic>? filters,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/inspection-reports',
      queryParameters: filters,
    );
    return PaginatedResponse<InspectionReportModel>.fromJson(
      _map(response),
      (json) => InspectionReportModel.fromJson(json),
    );
  }

  Future<InspectionReportModel> createInspectionReport({
    required int areaId,
    required DateTime reportDate,
    required String status,
    int? assignmentId,
    String? comment,
    String? photoPath,
    List<String>? attachments,
  }) async {
    final formData = await _buildReportFormData(
      areaId: areaId,
      reportDate: reportDate,
      status: status,
      assignmentId: assignmentId,
      comment: comment,
      photoPath: photoPath,
      attachments: attachments,
    );

    final response =
        await _client.post<Map<String, dynamic>>('/inspection-reports', data: formData);
    return InspectionReportModel.fromJson(_resource(response));
  }

  Future<InspectionReportModel> getInspectionReport(int id) async {
    final response = await _client.get<Map<String, dynamic>>('/inspection-reports/$id');
    return InspectionReportModel.fromJson(_map(response));
  }

  Future<InspectionReportModel> updateInspectionReport({
    required int id,
    String? status,
    String? comment,
    DateTime? reportDate,
    List<String>? attachments,
    String? photoPath,
  }) async {
    final Map<String, dynamic> payload = {};
    if (status != null) payload['status'] = status;
    if (comment != null) payload['comment'] = comment;
    if (reportDate != null) payload['report_date'] = _dateOnly(reportDate);
    if (attachments != null) payload['attachments'] = attachments;

    dynamic data = payload;
    if (photoPath != null) {
      final formData = FormData.fromMap(payload);
      formData.files.add(MapEntry('photo', await MultipartFile.fromFile(photoPath)));
      data = formData;
    }

    final response =
        await _client.post<Map<String, dynamic>>('/inspection-reports/$id?_method=PUT', data: data);
    return InspectionReportModel.fromJson(_resource(response));
  }

  Future<void> deleteInspectionReport(int id) async {
    await _client.delete('/inspection-reports/$id');
  }

  // Supervisor reviews
  Future<PaginatedResponse<SupervisorReviewModel>> listSupervisorReviews({
    Map<String, dynamic>? filters,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/supervisor-reviews',
      queryParameters: filters,
    );
    return PaginatedResponse<SupervisorReviewModel>.fromJson(
      _map(response),
      (json) => SupervisorReviewModel.fromJson(json),
    );
  }

  Future<SupervisorReviewModel> createSupervisorReview(Map<String, dynamic> payload) async {
    final response = await _client.post<Map<String, dynamic>>('/supervisor-reviews', data: payload);
    return SupervisorReviewModel.fromJson(_resource(response));
  }

  Future<SupervisorReviewModel> getSupervisorReview(int id) async {
    final response = await _client.get<Map<String, dynamic>>('/supervisor-reviews/$id');
    return SupervisorReviewModel.fromJson(_map(response));
  }

  Future<SupervisorReviewModel> updateSupervisorReview(int id, Map<String, dynamic> payload) async {
    final response =
        await _client.put<Map<String, dynamic>>('/supervisor-reviews/$id', data: payload);
    return SupervisorReviewModel.fromJson(_resource(response));
  }

  Future<void> deleteSupervisorReview(int id) async {
    await _client.delete('/supervisor-reviews/$id');
  }

  // Action tasks
  Future<PaginatedResponse<ActionTaskModel>> listActionTasks({
    Map<String, dynamic>? filters,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/action-tasks',
      queryParameters: filters,
    );
    return PaginatedResponse<ActionTaskModel>.fromJson(
      _map(response),
      (json) => ActionTaskModel.fromJson(json),
    );
  }

  Future<ActionTaskModel> createActionTask(Map<String, dynamic> payload) async {
    final response = await _client.post<Map<String, dynamic>>('/action-tasks', data: payload);
    return ActionTaskModel.fromJson(_resource(response));
  }

  Future<ActionTaskModel> getActionTask(int id) async {
    final response = await _client.get<Map<String, dynamic>>('/action-tasks/$id');
    return ActionTaskModel.fromJson(_map(response));
  }

  Future<ActionTaskModel> updateActionTask(int id, Map<String, dynamic> payload) async {
    final response = await _client.put<Map<String, dynamic>>('/action-tasks/$id', data: payload);
    return ActionTaskModel.fromJson(_resource(response));
  }

  Future<void> deleteActionTask(int id) async {
    await _client.delete('/action-tasks/$id');
  }

  // Action task updates
  Future<PaginatedResponse<ActionTaskUpdateModel>> listActionTaskUpdates({
    Map<String, dynamic>? filters,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/action-task-updates',
      queryParameters: filters,
    );
    return PaginatedResponse<ActionTaskUpdateModel>.fromJson(
      _map(response),
      (json) => ActionTaskUpdateModel.fromJson(json),
    );
  }

  Future<ActionTaskUpdateModel> createActionTaskUpdate({
    required int actionTaskId,
    String? status,
    String? notes,
    String? attachmentPath,
  }) async {
    final formData = FormData.fromMap({
      'action_task_id': actionTaskId,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
    });

    if (attachmentPath != null) {
      formData.files.add(MapEntry('attachment', await MultipartFile.fromFile(attachmentPath)));
    }

    final response =
        await _client.post<Map<String, dynamic>>('/action-task-updates', data: formData);
    return ActionTaskUpdateModel.fromJson(_resource(response));
  }

  Future<void> deleteActionTaskUpdate(int id) async {
    await _client.delete('/action-task-updates/$id');
  }

  Map<String, dynamic> _resource(Response<Map<String, dynamic>> response) {
    final json = _map(response);
    final data = JsonUtils.asMap(json['data']);
    if (data != null) {
      return data;
    }
    return json;
  }

  Map<String, dynamic> _map(Response<Map<String, dynamic>> response) {
    final data = response.data;
    if (data == null) {
      throw ApiException(statusCode: response.statusCode, message: 'Empty response from server.');
    }
    return data;
  }

  Future<FormData> _buildReportFormData({
    required int areaId,
    required DateTime reportDate,
    required String status,
    int? assignmentId,
    String? comment,
    String? photoPath,
    List<String>? attachments,
  }) async {
    final map = <String, dynamic>{
      'area_id': areaId,
      'report_date': _dateOnly(reportDate),
      'status': status,
      if (assignmentId != null) 'assignment_id': assignmentId,
      if (comment != null) 'comment': comment,
      if (attachments != null) 'attachments': attachments,
    };

    final formData = FormData.fromMap(map);
    if (photoPath != null) {
      formData.files.add(MapEntry('photo', await MultipartFile.fromFile(photoPath)));
    }
    return formData;
  }

  String _dateOnly(DateTime date) => '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
