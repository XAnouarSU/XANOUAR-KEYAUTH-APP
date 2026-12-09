import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../core/errors/api_exception.dart';
import 'session_storage.dart';

/// Low-level HTTP client. Injects the admin session cookie, captures the
/// Set-Cookie session from responses, and normalizes every failure into
/// an [ApiException].
class ApiClient {
  final http.Client _http;
  final SessionStorage _session;

  ApiClient({http.Client? httpClient, required SessionStorage session})
      : _http = httpClient ?? http.Client(),
        _session = session;

  Future<Map<String, String>> _headers({
    required bool withCookie,
    required bool isWrite,
  }) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (isWrite) {
      headers['Content-Type'] = 'application/json';
      // The dashboard backend enforces same-origin on writes.
      headers['Origin'] = Uri.parse(ApiConfig.baseUrl).origin;
    }
    if (withCookie) {
      final cookie = await _session.getSessionCookie();
      if (cookie != null && cookie.isNotEmpty) {
        headers['Cookie'] = '${ApiConfig.sessionCookieName}=$cookie';
      }
    }
    return headers;
  }

  Future<Map<String, dynamic>> _handle(http.Response res) async {
    // Persist (or clear) the session cookie the server hands back.
    final token = SessionStorage.extractTokenFromSetCookie(
        res.headers['set-cookie'], ApiConfig.sessionCookieName);
    if (token != null) {
      if (token.isEmpty) {
        await _session.clear();
      } else {
        await _session.saveSession(token, null);
      }
    }

    Map<String, dynamic> body = {};
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) body = decoded;
    } catch (_) {}

    if (res.statusCode >= 200 && res.statusCode < 300) return body;

    final retryAfter = res.headers['retry-after'];
    throw ApiException.fromResponse(
      res.statusCode,
      body['reason'] as String?,
      body['error'] as String? ?? body['message'] as String? ?? 'Request failed.',
      retryAfter: retryAfter != null
          ? Duration(seconds: int.tryParse(retryAfter) ?? 60)
          : null,
    );
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    bool withCookie = true,
  }) async {
    final base = Uri.parse('${ApiConfig.baseUrl}$path');
    final uri = (query != null && query.isNotEmpty)
        ? base.replace(queryParameters: query)
        : base;
    try {
      final req = http.Request(method, uri);
      req.headers.addAll(await _headers(
          withCookie: withCookie, isWrite: method != 'GET'));
      if (body != null) req.body = jsonEncode(body);
      final streamed = await _http.send(req).timeout(ApiConfig.receiveTimeout);
      final res = await http.Response.fromStream(streamed);
      return await _handle(res);
    } on TimeoutException {
      throw ApiException.network('Request timed out.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException.network("Network error: $e");
    }
  }

  Future<Map<String, dynamic>> get(String path,
          {Map<String, String>? query, bool withCookie = true}) =>
      _send('GET', path, query: query, withCookie: withCookie);

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body,
          {bool withCookie = true}) =>
      _send('POST', path, body: body, withCookie: withCookie);

  Future<Map<String, dynamic>> patch(String path, Map<String, dynamic> body,
          {bool withCookie = true}) =>
      _send('PATCH', path, body: body, withCookie: withCookie);

  void dispose() => _http.close();
}
