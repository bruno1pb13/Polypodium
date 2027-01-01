import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/features/data_transfer/presentation/providers/data_transfer_providers.dart';
import 'package:polypodium/features/workspaces/presentation/providers/workspace_providers.dart';
import 'package:polypodium/features/settings/presentation/providers/settings_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the last backup is remembered for each workspace', () async {
    SharedPreferences.setMockInitialValues({});
    Future<ProviderContainer> launch() async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(sharedPreferencesProvider.future);
      return container;
    }

    final app = await launch();
    final active = app.read(activeWorkspaceIdNotifierProvider);
    expect(app.read(lastBackupAtProvider), isNull);

    final when = DateTime(2026, 5, 1, 10);
    final notifier = app.read(lastBackupAtProvider.notifier);
    await notifier.record('another', DateTime(2026, 6, 1));
    expect(app.read(lastBackupAtProvider), isNull);
    await notifier.record(active, when);
    expect(app.read(lastBackupAtProvider), when);

    expect((await launch()).read(lastBackupAtProvider), when);
  });
}
