import 'dart:async' show TimeoutException;
import 'dart:io' show SocketException, TlsException;

import 'package:http/http.dart' show ClientException;

import '../domain_exceptions.dart';
import '../location/location_service.dart';
import '../sync/sync_exceptions.dart';
import '../../l10n/app_localizations.dart';

/// Maps typed exceptions thrown by services/clients to localized,
/// user-facing messages. Falls back to the error's own text for
/// anything unknown.
String localizedErrorMessage(Object error, AppLocalizations l10n) {
  return switch (error) {
    SessionExpiredException() => l10n.errorSessionExpired,
    SyncReceiveException() => l10n.errorSyncReceive,
    SyncSendException() => l10n.errorSyncSend,
    NotAuthenticatedException() => l10n.errorNotAuthenticated,
    ServerUnavailableException() => l10n.errorServerUnavailable,
    AdminForbiddenException() => l10n.errorAdminForbidden,
    GardenAccessDeniedException() => l10n.errorGardenAccessDenied,
    GardensUnsupportedException() => l10n.errorGardensUnsupported,
    McpUnsupportedException() => l10n.errorMcpUnsupported,
    McpDisabledException() => l10n.mcpDisabledOnServer,
    GardenAccountNotFoundException() => l10n.errorGardenAccountNotFound,
    GardenAlreadyMemberException() => l10n.errorGardenAlreadyMember,
    AuthFailedException(:final serverMessage, :final isRegistration) =>
      serverMessage ??
          (isRegistration ? l10n.errorRegisterFailed : l10n.errorLoginFailed),
    ServerErrorException(:final serverMessage) =>
      serverMessage ?? l10n.errorServerCommunication,
    AccountUnsupportedException() => l10n.errorAccountUnsupported,
    WrongPasswordException() => l10n.errorWrongPassword,
    TooManyAttemptsException() => l10n.errorTooManyAttempts,
    SpeciesInUseException() => l10n.errorSpeciesInUse,
    SoilInUseException() => l10n.errorSoilInUse,
    LocationServiceException(:final error) => switch (error) {
        LocationError.unsupportedPlatform => l10n.locationUnsupportedPlatform,
        LocationError.serviceDisabled => l10n.locationServiceDisabled,
        LocationError.permissionDenied => l10n.locationPermissionDenied,
        LocationError.permissionDeniedForever =>
          l10n.locationPermissionDeniedForever,
      },
    RegistrationTokenRequiredException(:final tokenSent) => tokenSent
        ? l10n.errorRegistrationTokenWrong
        : l10n.errorRegistrationTokenRequired,
    // package:http's own socket failures are both a ClientException and a
    // SocketException: the latter says more.
    SocketException() => l10n.errorNoConnection,
    TimeoutException() => l10n.errorTimeout,
    TlsException() => l10n.errorInsecureConnection,
    // An HTML page (a proxy, a captive portal) where JSON was expected.
    FormatException() => l10n.errorUnexpectedResponse,
    ClientException() => l10n.errorConnectionInterrupted,
    _ => '$error',
  };
}
