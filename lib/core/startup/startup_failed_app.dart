import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// Shown instead of a blank window when the app can't read its own
/// settings. Nothing is erased: the user can try again or ask for help with
/// the [details].
class StartupFailedApp extends StatelessWidget {
  const StartupFailedApp(
      {super.key, required this.details, required this.onRetry});

  final String details;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Polypodium',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 48),
                      const SizedBox(height: 16),
                      Text(context.l10n.startupFailedTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                          textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      Text(context.l10n.startupFailedBody,
                          textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      SelectableText(details,
                          style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: onRetry,
                        child: Text(context.l10n.startupRetry),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
