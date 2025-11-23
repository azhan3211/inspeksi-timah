import 'dart:convert';

class JsonUtils {
  JsonUtils._();

  static Map<String, dynamic>? asMap(dynamic value) {
    if (value == null) return null;
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, dynamic value) => MapEntry(key.toString(), value));
    }
    if (value is String && value.trim().startsWith('{')) {
      try {
        final decoded = jsonDecode(value);
        return asMap(decoded);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  static List<Map<String, dynamic>> asMapList(dynamic value) {
    if (value is List) {
      return value
          .map((item) => asMap(item))
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    return const [];
  }

  static int? asInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static bool? asBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true') return true;
      if (normalized == 'false') return false;
    }
    return null;
  }

  static DateTime? asDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  static List<String> asStringList(dynamic value) {
    if (value is List) {
      return value.map((item) => item?.toString() ?? '').where((item) => item.isNotEmpty).toList();
    }
    return const [];
  }

  static Map<String, dynamic>? ensureMap(Map<String, dynamic>? value) => value == null ? null : {...value};
}
