import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/sync/sync_exceptions.dart';
import '../domain/account_info.dart';
import '../domain/server_data_settings.dart';
import '../domain/server_status.dart';
import '../domain/server_user.dart';
import '../domain/server_watering_settings.dart';
import '../domain/server_weather_status.dart';

/// Talks to a Polypodium server's admin endpoints (`/api/v1/admin/*`).
/// Every call needs a token belonging to an account with role == 'admin' --
/// the server re-checks that on every request regardless of what the client
/// thinks the cached Workspace.role is.
class AdminClient {
  const AdminClient();

  /// The role and effective permissions of the account behind [token]. Any
  /// authenticated account can call this (not just admins) -- used to decide
  /// whether to show admin UI and whether export/import is allowed.
  Future<AccountInfo> me({
    required String serverUrl,
    required String token,
  }) async {
    final response = await http
        .get(Uri.parse('$serverUrl/api/v1/admin/me'),
            headers: _authHeaders(token))
        .timeout(const Duration(seconds: 10));
    _checkStatus(response, 200);
    return AccountInfo.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<ServerDataSettings> getDataSettings({
    required String serverUrl,
    required String token,
  }) async {
    final response = await http
        .get(Uri.parse('$serverUrl/api/v1/admin/settings'),
            headers: _authHeaders(token))
        .timeout(const Duration(seconds: 10));
    _checkStatus(response, 200);
    return ServerDataSettings.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<ServerDataSettings> updateDataSettings({
    required String serverUrl,
    required String token,
    bool? allowMemberExport,
    bool? allowMemberImport,
    bool? weatherEnabled,
    bool? mcpEnabled,
  }) async {
    final response = await http
        .patch(
          Uri.parse('$serverUrl/api/v1/admin/settings'),
          headers: _authHeaders(token),
          body: jsonEncode({
            if (allowMemberExport != null)
              'allowMemberExport': allowMemberExport,
            if (allowMemberImport != null)
              'allowMemberImport': allowMemberImport,
            if (weatherEnabled != null) 'weatherEnabled': weatherEnabled,
            if (mcpEnabled != null) 'mcpEnabled': mcpEnabled,
          }),
        )
        .timeout(const Duration(seconds: 15));
    _checkStatus(response, 200);
    return ServerDataSettings.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<ServerWeatherStatus> weatherStatus({
    required String serverUrl,
    required String token,
  }) async {
    final response = await http
        .get(Uri.parse('$serverUrl/api/v1/admin/weather'),
            headers: _authHeaders(token))
        .timeout(const Duration(seconds: 10));
    _checkStatus(response, 200);
    return ServerWeatherStatus.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>);
  }

  /// Makes the server fetch every region's forecast now instead of waiting
  /// for its daily schedule.
  Future<void> refreshWeather({
    required String serverUrl,
    required String token,
  }) async {
    final response = await http
        .post(Uri.parse('$serverUrl/api/v1/admin/weather/refresh'),
            headers: _authHeaders(token))
        .timeout(const Duration(seconds: 120));
    _checkStatus(response, 200);
  }

  /// The rules that move watering dates with the weather, or null on a
  /// server from before them (404).
  Future<ServerWateringSettings?> wateringSettings({
    required String serverUrl,
    required String token,
  }) async {
    final response = await http
        .get(Uri.parse('$serverUrl/api/v1/admin/watering'),
            headers: _authHeaders(token))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode == 404) return null;
    _checkStatus(response, 200);
    return ServerWateringSettings.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>);
  }

  /// Changes [enabled] and/or the [rules] given; a rule mapped to null goes
  /// back to the server's default.
  Future<ServerWateringSettings> updateWateringSettings({
    required String serverUrl,
    required String token,
    bool? enabled,
    Map<WateringRule, double?> rules = const {},
  }) async {
    final response = await http
        .patch(
          Uri.parse('$serverUrl/api/v1/admin/watering'),
          headers: _authHeaders(token),
          body: jsonEncode({
            if (enabled != null) 'enabled': enabled,
            for (final MapEntry(key: rule, value: value) in rules.entries)
              rule.name: rule.isWholeDays ? value?.round() : value,
          }),
        )
        .timeout(const Duration(seconds: 15));
    _checkStatus(response, 200);
    return ServerWateringSettings.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<ServerStatus> status({
    required String serverUrl,
    required String token,
  }) async {
    final response = await http
        .get(Uri.parse('$serverUrl/api/v1/admin/status'),
            headers: _authHeaders(token))
        .timeout(const Duration(seconds: 10));
    _checkStatus(response, 200);
    return ServerStatus.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<List<ServerUser>> listUsers({
    required String serverUrl,
    required String token,
  }) async {
    final response = await http
        .get(Uri.parse('$serverUrl/api/v1/admin/users'),
            headers: _authHeaders(token))
        .timeout(const Duration(seconds: 15));
    _checkStatus(response, 200);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['users'] as List<dynamic>)
        .map((u) => ServerUser.fromJson(u as Map<String, dynamic>))
        .toList();
  }

  Future<void> createUser({
    required String serverUrl,
    required String token,
    required String email,
    required String password,
  }) async {
    final response = await http
        .post(
          Uri.parse('$serverUrl/api/v1/admin/users'),
          headers: _authHeaders(token),
          body: jsonEncode({'email': email, 'password': password}),
        )
        .timeout(const Duration(seconds: 15));
    _checkStatus(response, 201);
  }

  Future<void> setRole({
    required String serverUrl,
    required String token,
    required String userId,
    required String role,
  }) async {
    final response = await http
        .patch(
          Uri.parse('$serverUrl/api/v1/admin/users/$userId/role'),
          headers: _authHeaders(token),
          body: jsonEncode({'role': role}),
        )
        .timeout(const Duration(seconds: 15));
    _checkStatus(response, 200);
  }

  Future<void> setDisabled({
    required String serverUrl,
    required String token,
    required String userId,
    required bool disabled,
  }) async {
    final response = await http
        .patch(
          Uri.parse('$serverUrl/api/v1/admin/users/$userId/status'),
          headers: _authHeaders(token),
          body: jsonEncode({'disabled': disabled}),
        )
        .timeout(const Duration(seconds: 15));
    _checkStatus(response, 200);
  }

  /// Sets a new password for another account, ending its sessions.
  Future<void> resetPassword({
    required String serverUrl,
    required String token,
    required String userId,
    required String password,
  }) async {
    final response = await http
        .post(
          Uri.parse('$serverUrl/api/v1/admin/users/$userId/password'),
          headers: _authHeaders(token),
          body: jsonEncode({'password': password}),
        )
        .timeout(const Duration(seconds: 15));
    // An unknown account answers in JSON, a server without the route doesn't.
    if (response.statusCode == 404 && !response.body.startsWith('{')) {
      throw const AccountUnsupportedException();
    }
    _checkStatus(response, 200);
  }

  void _checkStatus(http.Response response, int expected) {
    if (response.statusCode == 401) {
      throw const SessionExpiredException();
    }
    if (response.statusCode == 403) {
      throw const AdminForbiddenException();
    }
    if (response.statusCode != expected) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw ServerErrorException(body['error'] as String?);
    }
  }

  Map<String, String> _authHeaders(String token) => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };
}
