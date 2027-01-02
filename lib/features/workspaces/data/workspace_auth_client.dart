import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/sync/sync_exceptions.dart';

class WorkspaceLoginResult {
  final String token;
  final String deviceId;
  final String? role;
  const WorkspaceLoginResult({
    required this.token,
    required this.deviceId,
    this.role,
  });
}

/// Talks to a Polypodium server's auth endpoints. Extracted out of
/// SyncService because creating a new remote workspace needs to authenticate
/// before that workspace (and the SyncService tied to it) exists.
class WorkspaceAuthClient {
  const WorkspaceAuthClient();

  Future<void> checkServer(String serverUrl) async {
    final response = await http
        .get(Uri.parse('$serverUrl/api/v1/health'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw const ServerUnavailableException();
    }
  }

  /// Whether [serverUrl] already has at least one registered account. Used
  /// to decide whether to show a login form or the first-account onboarding.
  Future<bool> hasUsers(String serverUrl) async {
    final response = await http
        .get(Uri.parse('$serverUrl/api/v1/auth/status'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw const ServerUnavailableException();
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['hasUsers'] as bool? ?? true;
  }

  /// Creates the very first account on [serverUrl], which becomes the
  /// server's admin. Only works when [hasUsers] returned false — the server
  /// rejects this once any account exists; after that, only an existing
  /// admin can create new accounts (see AdminClient.createUser).
  ///
  /// Throws [RegistrationTokenRequiredException] when the server asks for a
  /// [registrationToken] and it is missing or wrong.
  Future<WorkspaceLoginResult> register({
    required String serverUrl,
    required String email,
    required String password,
    String? registrationToken,
  }) async {
    final response = await http
        .post(
          Uri.parse('$serverUrl/api/v1/auth/register'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': email,
            'password': password,
            if (registrationToken != null)
              'registrationToken': registrationToken,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 201) {
      final message = _errorOf(response);
      if (response.statusCode == 403 &&
          (message?.contains('registration token') ?? false)) {
        throw RegistrationTokenRequiredException(
            tokenSent: registrationToken != null);
      }
      throw AuthFailedException(
        serverMessage: message,
        isRegistration: true,
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return WorkspaceLoginResult(
      token: data['token'] as String,
      deviceId: data['deviceId'] as String,
      role: data['role'] as String?,
    );
  }

  Future<WorkspaceLoginResult> login({
    required String serverUrl,
    required String email,
    required String password,
    required String deviceId,
  }) async {
    final response = await http
        .post(
          Uri.parse('$serverUrl/api/v1/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': email,
            'password': password,
            'deviceId': deviceId,
            'deviceName': 'Polypodium',
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw AuthFailedException(serverMessage: _errorOf(response));
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return WorkspaceLoginResult(
      token: data['token'] as String,
      deviceId: data['deviceId'] as String,
      role: data['role'] as String?,
    );
  }

  /// Changes the password of the account behind [token]. Every earlier token
  /// of the account stops working, [token] included: the one in the result
  /// takes its place.
  Future<WorkspaceLoginResult> changePassword({
    required String serverUrl,
    required String token,
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await http
        .post(
          Uri.parse('$serverUrl/api/v1/auth/password'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'currentPassword': currentPassword,
            'newPassword': newPassword,
          }),
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 403) throw const WrongPasswordException();
    _checkAccountResponse(response);

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return WorkspaceLoginResult(
      token: data['token'] as String,
      deviceId: data['deviceId'] as String,
      role: data['role'] as String?,
    );
  }

  /// Ends every session of the account behind [token], this one included.
  Future<void> logoutEverywhere({
    required String serverUrl,
    required String token,
  }) async {
    final response = await http.post(
      Uri.parse('$serverUrl/api/v1/auth/logout-all'),
      headers: {'Authorization': 'Bearer $token'},
    ).timeout(const Duration(seconds: 15));
    _checkAccountResponse(response);
  }

  static void _checkAccountResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
        return;
      case 401:
        throw const SessionExpiredException();
      case 404 || 405:
        throw const AccountUnsupportedException();
      case 429:
        throw const TooManyAttemptsException();
      default:
        throw ServerErrorException(_errorOf(response));
    }
  }

  /// The reason in an error [response]. A proxy answering for a server that
  /// is down sends an HTML page instead.
  static String? _errorOf(http.Response response) {
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return body['error'] as String?;
    } on FormatException {
      if (response.statusCode >= 500) throw const ServerUnavailableException();
      rethrow;
    }
  }
}
