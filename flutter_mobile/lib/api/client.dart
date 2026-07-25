import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

/// Thrown for any non-2xx response; [message] is a human-readable (Arabic
/// where the server provides it) string, mirroring the RN app's apiError().
class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

/// One client for the whole app. The auth token is kept here and attached to
/// every request. AuthProvider sets it on login and clears it on logout.
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  String? _authToken;
  final Duration _timeout = const Duration(seconds: 10);

  void setAuthToken(String? token) => _authToken = token;

  Map<String, String> _headers() => {
        'Content-Type': 'application/json',
        if (_authToken != null) 'Authorization': 'Token $_authToken',
      };

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final q = query?.map((k, v) => MapEntry(k, '$v'));
    return Uri.parse('$apiBaseUrl$path').replace(queryParameters: q);
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    final res = await http
        .get(_uri(path, query), headers: _headers())
        .timeout(_timeout);
    return _handle(res);
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final res = await http
        .post(_uri(path), headers: _headers(), body: jsonEncode(body))
        .timeout(_timeout);
    return _handle(res);
  }

  Future<dynamic> patch(String path, Map<String, dynamic> body) async {
    final res = await http
        .patch(_uri(path), headers: _headers(), body: jsonEncode(body))
        .timeout(_timeout);
    return _handle(res);
  }

  Future<void> delete(String path) async {
    final res =
        await http.delete(_uri(path), headers: _headers()).timeout(_timeout);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(_errorFrom(res));
    }
  }

  dynamic _handle(http.Response res) {
    final ok = res.statusCode >= 200 && res.statusCode < 300;
    dynamic data;
    if (res.body.isNotEmpty) {
      try {
        data = jsonDecode(utf8.decode(res.bodyBytes));
      } catch (_) {
        data = res.body;
      }
    }
    if (!ok) {
      throw ApiException(_messageFromData(data));
    }
    return data;
  }

  String _errorFrom(http.Response res) {
    dynamic data;
    if (res.body.isNotEmpty) {
      try {
        data = jsonDecode(utf8.decode(res.bodyBytes));
      } catch (_) {
        data = res.body;
      }
    }
    return _messageFromData(data);
  }

  /// Pull a human-readable error message out of a DRF error body.
  String _messageFromData(dynamic data) {
    if (data == null) return 'تعذّر الاتصال بالخادم.';
    if (data is String) return data;
    if (data is Map) {
      if (data['detail'] != null) return '${data['detail']}';
      // DRF validation errors come back as {field: [messages]}.
      final first = data.values.isNotEmpty ? data.values.first : null;
      if (first is List && first.isNotEmpty) return '${first.first}';
      if (first != null) return '$first';
    }
    return 'حدث خطأ ما.';
  }
}

/// Convert any thrown error into a user-facing message.
String apiError(Object err) {
  if (err is ApiException) return err.message;
  return 'تعذّر الاتصال بالخادم.';
}

final api = ApiClient.instance;
