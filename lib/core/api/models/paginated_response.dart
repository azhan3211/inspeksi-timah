import '../../utils/json_utils.dart';

class PaginatedResponse<T> {
  const PaginatedResponse({
    required this.data,
    required this.meta,
    required this.links,
  });

  final List<T> data;
  final Map<String, dynamic> meta;
  final Map<String, dynamic> links;

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final rawData = (json['data'] as List?) ?? const [];
    return PaginatedResponse(
      data: rawData
          .map((item) => JsonUtils.asMap(item))
          .whereType<Map<String, dynamic>>()
          .map(fromJson)
          .toList(),
      meta: JsonUtils.ensureMap(JsonUtils.asMap(json['meta'])) ?? const {},
      links: JsonUtils.ensureMap(JsonUtils.asMap(json['links'])) ?? const {},
    );
  }
}
