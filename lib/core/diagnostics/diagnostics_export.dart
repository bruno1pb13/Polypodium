import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart' show Rect;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../features/workspaces/presentation/providers/workspace_providers.dart';
import '../notifications/reminder_availability.dart';
import '../updates/update_controller.dart';
import 'app_log.dart';

const diagnosticsFileName = 'polypodium-diagnostico.txt';

/// What helps to investigate a problem: the app and system versions, how
/// this copy is set up and the local log. No names, addresses, tokens or
/// garden contents.
Future<String> buildDiagnostics(WidgetRef ref, {AppLog? log}) async {
  // Resolved up front: the screen may be gone by the time the rest answers.
  final version = ref.read(appVersionProvider.future);
  final reminders = ref.read(reminderAvailabilityProvider).value;
  final channel = ref.read(distributionChannelProvider);
  final workspace = ref.read(activeWorkspaceProvider);

  String yesNo(bool? value) => switch (value) {
        null => '?',
        true => 'sim',
        false => 'não',
      };

  String appVersion;
  try {
    // A failing provider is retried for a long time.
    appVersion = await version.timeout(const Duration(seconds: 3));
  } catch (_) {
    appVersion = '?';
  }
  return '''
Polypodium $appVersion (${channel.name})
Sistema: ${Platform.operatingSystem} ${redact(Platform.operatingSystemVersion)}
Idioma: ${Platform.localeName}
Workspace: ${workspace.type.name}, conectado: ${yesNo(workspace.isLoggedIn)}
Última sincronização: ${workspace.lastSyncAt?.toIso8601String() ?? '-'}
Lembretes: ativados: ${yesNo(reminders?.enabled)}, permitidos: ${yesNo(reminders?.permissionGranted)}, hora exata: ${yesNo(reminders?.exactTime)}

${await (log ?? AppLog.instance).read()}''';
}

/// Hands [text] to the user as a file: the share sheet on phones, a save
/// dialog on desktops. Returns where it was saved, when they chose a place.
Future<String?> exportDiagnostics(String text, {Rect? shareOrigin}) async {
  final bytes = utf8.encode(text);
  if (Platform.isAndroid || Platform.isIOS) {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, diagnosticsFileName));
    await file.writeAsBytes(bytes);
    await SharePlus.instance.share(ShareParams(
      files: [XFile(file.path, mimeType: 'text/plain')],
      sharePositionOrigin: shareOrigin,
    ));
    return null;
  }
  final location = await getSaveLocation(suggestedName: diagnosticsFileName);
  if (location == null) return null;
  await File(location.path).writeAsBytes(bytes);
  return location.path;
}
