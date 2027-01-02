import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/notifications/reminder_availability.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../../core/theme/glass_colors.dart';

/// Asks the OS for the notification permission; whether it was granted.
/// Behind a provider so tests can answer for the OS.
final notificationPermissionRequestProvider =
    Provider<Future<bool> Function()>(
        (ref) => ref.watch(reminderPermissionsProvider).request);

/// One-time introduction shown on the first launch of the app.
///
/// Three swipeable pages: what the app is, where the data lives and the
/// reminders. Once dismissed (skipped or completed) it is never shown again.
/// The weather analysis is offered when the first location gets coordinates,
/// and a server is connected from the workspaces screen.
class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  /// Answer to the permission request made on the reminders page, null until
  /// asked. Kept here (not in the page) so it survives swiping away and back.
  bool? _remindersGranted;

  static const _pageCount = 3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(settingsRepositoryProvider).setIntroSeen();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AppShell()),
    );
  }

  void _back() => _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );

  void _next() {
    if (_currentPage == _pageCount - 1) {
      _finish();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  /// Explicit opt-in: only here (and via the settings toggle) does the app
  /// ask the OS for notification permissions — never at startup.
  Future<void> _enableReminders() async {
    final granted = await ref.read(notificationPermissionRequestProvider)();
    if (mounted) ref.invalidate(reminderPermissionStateProvider);
    // Without the permission none would arrive: leave the setting off, so it
    // doesn't say otherwise and turning it on asks again.
    await ref.read(settingsRepositoryProvider).setNotificationsEnabled(granted);
    if (!mounted) return;
    setState(() => _remindersGranted = granted);
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: ref.read(notificationTimeNotifierProvider),
    );
    if (picked != null) {
      await ref.read(notificationTimeNotifierProvider.notifier).setTime(picked);
    }
  }

  List<_IntroPageData> _pages(BuildContext context) => [
    _IntroPageData(
      icon: null, // welcome page shows the logo instead
      title: context.l10n.introWelcomeTitle,
      body: context.l10n.introWelcomeBody,
    ),
    _IntroPageData(
      icon: Icons.lock_outline,
      title: context.l10n.introDataTitle,
      body: context.l10n.introDataBody,
      child: const _DataOptions(),
    ),
    if (_remindersSupported)
      _IntroPageData(
        icon: Icons.water_drop,
        title: context.l10n.introRemindersTitle,
        body: context.l10n.introRemindersBody,
        child: _ReminderSetup(
          granted: _remindersGranted,
          onEnable: _enableReminders,
          onPickTime: _pickReminderTime,
        ),
      )
    else
      _IntroPageData(
        icon: Icons.water_drop,
        title: context.l10n.introCareTitle,
        body: context.l10n.introRemindersUnsupported,
      ),
  ];

  /// Nothing to allow or schedule on Linux nor Windows: reminders show there
  /// while the app is open.
  bool get _remindersSupported => switch (defaultTargetPlatform) {
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.macOS =>
          true,
        _ => false,
      };

  @override
  Widget build(BuildContext context) {
    final pages = _pages(context);
    final isLastPage = _currentPage == _pageCount - 1;

    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/background.png',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          // Gradient overlay for better readability - darkened at top
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    context.glass.scrim(0.5),
                    Colors.transparent,
                    context.glass.scrim(0.4),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: TextButton(
                      onPressed: _finish,
                      style: TextButton.styleFrom(
                        foregroundColor: context.glass.fgMuted,
                      ),
                      child: Text(context.l10n.introSkip),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: pages.length,
                    onPageChanged: (index) =>
                        setState(() => _currentPage = index),
                    itemBuilder: (_, index) => _IntroPage(data: pages[index]),
                  ),
                ),
                _PageDots(count: _pageCount, current: _currentPage),
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
                  child: SizedBox(
                    width: double.infinity,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: Row(
                        children: [
                          if (_currentPage > 0) ...[
                            TextButton(
                              onPressed: _back,
                              style: TextButton.styleFrom(
                                foregroundColor: context.glass.fg,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 16, horizontal: 20),
                              ),
                              child: Text(context.l10n.back),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: FilledButton(
                              onPressed: _next,
                              style: FilledButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: Text(
                                isLastPage
                                    ? context.l10n.introGetStarted
                                    : context.l10n.next,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroPageData {
  const _IntroPageData({
    required this.icon,
    required this.title,
    required this.body,
    this.child,
  });

  final IconData? icon;
  final String title;
  final String body;

  /// Optional interactive content shown below the body inside the card.
  final Widget? child;
}

class _IntroPage extends StatelessWidget {
  const _IntroPage({required this.data});

  final _IntroPageData data;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 36,
                ),
                decoration: BoxDecoration(
                  color: context.glass.glassFill,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: context.glass.tint(0.1),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (data.icon == null)
                      Image.asset(
                        'assets/images/logo_small.png',
                        width: 96,
                        height: 96,
                        excludeFromSemantics: true,
                      )
                    else
                      Icon(data.icon, size: 72, color: context.glass.fg),
                    const SizedBox(height: 28),
                    Text(
                      data.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'CormorantGaramond',
                        fontWeight: FontWeight.w600,
                        fontSize: 30,
                        letterSpacing: 0.5,
                        color: context.glass.fg,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      data.body,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        color: context.glass.fgMuted,
                      ),
                    ),
                    if (data.child != null) ...[
                      const SizedBox(height: 24),
                      data.child!,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opt-in block on the reminders page: pick the reminder time and, if the
/// user wants reminders, request the OS notification permission — the app
/// never asks for it unprompted.
class _ReminderSetup extends ConsumerWidget {
  const _ReminderSetup({
    required this.granted,
    required this.onEnable,
    required this.onPickTime,
  });

  /// Null until the permission is asked for.
  final bool? granted;
  final Future<void> Function() onEnable;
  final Future<void> Function() onPickTime;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final time = ref.watch(notificationTimeNotifierProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              context.l10n.introRemindersTimeLabel,
              style: TextStyle(color: context.glass.fgMuted, fontSize: 15),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: onPickTime,
              style: OutlinedButton.styleFrom(
                foregroundColor: context.glass.fg,
                side: BorderSide(color: context.glass.tint(0.38)),
              ),
              icon: const Icon(Icons.schedule, size: 18),
              label: Text(
                time.format(context),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: granted == true
              ? FilledButton.tonalIcon(
                  onPressed: null,
                  icon: const Icon(Icons.check),
                  label: Text(context.l10n.introRemindersEnabled),
                )
              : FilledButton.icon(
                  onPressed: onEnable,
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(context.l10n.introRemindersEnable),
                ),
        ),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: granted == false,
          child: Text(
            granted == false
                ? context.l10n.introRemindersDenied
                : context.l10n.introRemindersLaterNote,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.glass.fgMuted, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

/// What the user can do with the data later, on the data page.
class _DataOptions extends StatelessWidget {
  const _DataOptions();

  @override
  Widget build(BuildContext context) {
    Widget option(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: context.glass.fg),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: context.glass.fgMuted,
                  ),
                ),
              ),
            ],
          ),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        option(Icons.save_outlined, context.l10n.introDataBackup),
        option(Icons.cloud_sync_outlined, context.l10n.introDataServer),
      ],
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == current ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == current ? context.glass.fg : context.glass.tint(0.38),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
