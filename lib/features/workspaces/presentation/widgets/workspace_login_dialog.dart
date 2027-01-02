import 'package:flutter/material.dart';

import '../../../../core/diagnostics/app_log.dart';
import '../../../../core/l10n/error_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/links/external_links.dart';
import '../../../../core/sync/sync_exceptions.dart';
import '../../domain/server_address.dart';
import 'account_password_dialogs.dart';

/// "Server URL, then credentials" dialog shared by the flows that need to
/// talk to a Polypodium server: adding a new remote workspace, reconnecting
/// an existing one, and (when [checkHasUsers] reports an empty server) the
/// first-run onboarding to create that server's very first account.
///
/// [onSubmit] performs a normal login and should rethrow on failure so the
/// dialog can show it. When [checkHasUsers] is provided and reports the
/// server has no accounts yet, the credentials step switches to a
/// registration form and calls [onRegister] instead. After either, if
/// [hasLocalDataToMigrate] resolves true, a final step offers to send the
/// local workspace's data to the server via [onMigrate]. Before that, when
/// [supportsWeather] reports the server just registered on can fetch weather
/// forecasts, a step asks the new admin whether to turn that on
/// ([onEnableWeather]).
class WorkspaceLoginDialog extends StatefulWidget {
  const WorkspaceLoginDialog({
    super.key,
    required this.title,
    required this.checkServer,
    required this.onSubmit,
    this.initialServerUrl,
    this.initialEmail,
    this.serverUrlEditable = true,
    this.checkHasUsers,
    this.onRegister,
    this.hasLocalDataToMigrate,
    this.onMigrate,
    this.supportsWeather,
    this.onEnableWeather,
  });

  final String title;
  final Future<void> Function(String serverUrl) checkServer;
  final Future<void> Function(String serverUrl, String email, String password)
      onSubmit;
  final String? initialServerUrl;
  final String? initialEmail;

  /// When false, the server-URL step is skipped (used for reconnecting an
  /// existing workspace, whose serverUrl is already fixed).
  final bool serverUrlEditable;

  /// When provided, checked right after the server responds to decide
  /// whether to show the login form or the first-account onboarding form.
  final Future<bool> Function(String serverUrl)? checkHasUsers;

  /// Creates the server's first account. Required when [checkHasUsers] is
  /// provided.
  /// Throws [RegistrationTokenRequiredException] when the server wants a
  /// registration token, which the form then asks for.
  final Future<void> Function(
      String serverUrl, String workspaceName, String email, String password,
      {String? registrationToken})? onRegister;

  /// Whether the local workspace has data worth offering to migrate. Checked
  /// right after [onSubmit] or [onRegister] succeeds.
  final Future<bool> Function()? hasLocalDataToMigrate;

  /// Copies the local workspace's data to the server just signed in to.
  final Future<void> Function()? onMigrate;

  /// Whether the server just registered on offers weather forecasts.
  /// Checked right after [onRegister] succeeds.
  final Future<bool> Function()? supportsWeather;

  /// Turns weather forecasts on for the server just registered on.
  final Future<void> Function()? onEnableWeather;

  @override
  State<WorkspaceLoginDialog> createState() => _WorkspaceLoginDialogState();
}

class _WorkspaceLoginDialogState extends State<WorkspaceLoginDialog> {
  final _serverFormKey = GlobalKey<FormState>();
  final _credFormKey = GlobalKey<FormState>();
  late final _urlController =
      TextEditingController(text: widget.initialServerUrl ?? '');
  late final _emailController =
      TextEditingController(text: widget.initialEmail ?? '');
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _workspaceNameController = TextEditingController();
  final _registrationTokenController = TextEditingController();

  static const _stepServer = 0;
  static const _stepCredentials = 1;
  static const _stepWeather = 2;
  static const _stepMigrate = 3;

  late int _step = widget.serverUrlEditable ? _stepServer : _stepCredentials;
  bool _loading = false;
  bool _obscurePassword = true;
  bool _isRegisterMode = false;
  bool _needsRegistrationToken = false;
  bool _insecureAccepted = false;
  String? _error;

  /// Reconnecting a workspace: its data belongs to this account.
  bool get _emailFixed =>
      !widget.serverUrlEditable && widget.initialEmail != null;

  @override
  void dispose() {
    _urlController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _workspaceNameController.dispose();
    _registrationTokenController.dispose();
    super.dispose();
  }

  Future<void> _checkServer() async {
    if (!_serverFormKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final url = await _findServer(_urlController.text);
      _urlController.text = url;
      final hasUsers =
          widget.checkHasUsers != null ? await widget.checkHasUsers!(url) : true;
      if (mounted) {
        setState(() {
          _isRegisterMode = !hasUsers;
          _step = _stepCredentials;
          _loading = false;
        });
      }
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _error = localizedErrorMessage(e, context.l10n);
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = context.l10n.unexpectedConnectError;
          _loading = false;
        });
      }
    }
  }

  /// The first address [typed] can stand for that answers; the last failure
  /// when none does.
  Future<String> _findServer(String typed) async {
    final candidates = serverUrlCandidates(typed);
    for (final url in candidates.take(candidates.length - 1)) {
      try {
        await widget.checkServer(url);
        return url;
      } on Exception catch (_) {
        // The next one may answer.
      }
    }
    await widget.checkServer(candidates.last);
    return candidates.last;
  }

  /// Warns once before a password goes out where others can read it.
  Future<bool> _confirmInsecure(String url) async {
    if (_insecureAccepted || !exposesPassword(url)) return true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.no_encryption_outlined),
        title: Text(ctx.l10n.insecurePasswordTitle),
        content: SingleChildScrollView(
            child: Text(ctx.l10n.insecurePasswordBody(Uri.parse(url).host))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l10n.insecurePasswordConfirm),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l10n.cancel),
          ),
        ],
      ),
    );
    return _insecureAccepted = confirmed ?? false;
  }

  Future<void> _submit() async {
    if (!_credFormKey.currentState!.validate()) {
      return;
    }
    if (!await _confirmInsecure(_urlController.text.trim()) || !mounted) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final url = _urlController.text.trim();
      if (_isRegisterMode) {
        await widget.onRegister!(
          url,
          _workspaceNameController.text.trim(),
          _emailController.text.trim(),
          _passwordController.text,
          registrationToken: _needsRegistrationToken
              ? _registrationTokenController.text.trim()
              : null,
        );
        if (await _offersWeather()) {
          if (mounted) {
            setState(() {
              _step = _stepWeather;
              _loading = false;
            });
          }
          return;
        }
        await _continueToMigrateOrClose();
      } else {
        await widget.onSubmit(
          url,
          _emailController.text.trim(),
          _passwordController.text,
        );
        await _continueToMigrateOrClose();
      }
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          if (e is RegistrationTokenRequiredException) {
            _needsRegistrationToken = true;
          }
          _error = localizedErrorMessage(e, context.l10n);
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = _isRegisterMode
              ? context.l10n.unexpectedRegisterError
              : context.l10n.unexpectedLoginError;
          _loading = false;
        });
      }
    }
  }

  /// Failing to ask the server is no reason to fail the registration that
  /// already succeeded: the admin screen can turn weather on later.
  Future<bool> _offersWeather() async {
    if (widget.supportsWeather == null || widget.onEnableWeather == null) {
      return false;
    }
    try {
      return await widget.supportsWeather!();
    } catch (_) {
      return false;
    }
  }

  /// Once signed in: offers copying the local data when there is any,
  /// otherwise closes the dialog.
  Future<void> _continueToMigrateOrClose() async {
    var hasLocalData = false;
    try {
      hasLocalData = await widget.hasLocalDataToMigrate?.call() ?? false;
    } catch (e) {
      // The account is in place already: not a reason to say it isn't.
      AppLog.instance.write('Workspaces', 'local data not checked', error: e);
    }
    if (!mounted) return;
    if (hasLocalData) {
      setState(() {
        _step = _stepMigrate;
        _loading = false;
        _error = null;
      });
    } else {
      Navigator.pop(context, true);
    }
  }

  Future<void> _answerWeather(bool enable) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    if (enable) {
      try {
        await widget.onEnableWeather!();
      } on Exception catch (e) {
        if (mounted) {
          setState(() {
            _error = localizedErrorMessage(e, context.l10n);
            _loading = false;
          });
        }
        return;
      }
    }
    await _continueToMigrateOrClose();
  }

  Future<void> _migrate() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.onMigrate!();
      if (mounted) Navigator.pop(context, true);
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _error = localizedErrorMessage(e, context.l10n);
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = context.l10n.unexpectedMigrateError;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = switch (_step) {
      _stepServer => context.l10n.serverAddressTitle,
      _stepCredentials => _isRegisterMode
          ? context.l10n.createFirstAccountTitle
          : widget.title,
      _stepWeather => context.l10n.weatherSetupTitle,
      _ => context.l10n.migrateLocalDataTitle,
    };
    final content = switch (_step) {
      _stepServer => _buildServerStep(),
      _stepCredentials => _buildCredStep(),
      _stepWeather => _buildWeatherStep(),
      _ => _buildMigrateStep(),
    };
    final actions = switch (_step) {
      _stepServer => _serverActions(),
      _stepCredentials => _credActions(),
      _stepWeather => _weatherActions(),
      _ => _migrateActions(),
    };
    final icon = switch (_step) {
      _stepServer => Icons.dns_outlined,
      _stepCredentials => _isRegisterMode
          ? Icons.admin_panel_settings_outlined
          : Icons.account_circle_outlined,
      _stepWeather => Icons.wb_sunny_outlined,
      _ => Icons.cloud_upload_outlined,
    };
    return AlertDialog(
      icon: Icon(icon),
      title: Text(title),
      content: content,
      actions: actions,
    );
  }

  Widget _buildServerStep() {
    return Form(
      key: _serverFormKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.serverStepBody),
            const SizedBox(height: 16),
            TextFormField(
              controller: _urlController,
              decoration: InputDecoration(
                labelText: context.l10n.serverUrlLabel,
                hintText: 'https://my-server.com',
                helperText: context.l10n.serverUrlHelper,
                helperMaxLines: 2,
                prefixIcon: const Icon(Icons.dns_outlined),
              ),
              keyboardType: TextInputType.url,
              autocorrect: false,
              autofocus: true,
              onFieldSubmitted: (_) => _checkServer(),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return context.l10n.requiredShort;
                }
                if (serverUrlCandidates(v).isEmpty) {
                  return context.l10n.serverUrlInvalid;
                }
                return null;
              },
            ),
            if (_error != null) _buildErrorRow(),
            const SizedBox(height: 8),
            TextButton.icon(
              icon: const Icon(Icons.menu_book_outlined, size: 18),
              label: Text(context.l10n.noServerYet),
              onPressed: () => openExternalLink(
                  context, ExternalLinks.serverDocs(context.l10n.localeName)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCredStep() {
    return Form(
      key: _credFormKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.dns_outlined, size: 14),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    _urlController.text.trim(),
                    style: Theme.of(context).textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_isRegisterMode) ..._buildRegisterFields(),
            if (!_isRegisterMode) ..._buildLoginFields(),
            if (_error != null) _buildErrorRow(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildRegisterFields() {
    return [
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.celebration_outlined,
                size: 18, color: Theme.of(context).colorScheme.onPrimaryContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.l10n.firstAccountInfo,
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _workspaceNameController,
        decoration: InputDecoration(
          labelText: context.l10n.workspaceNameLabel,
          hintText: context.l10n.workspaceNameHint,
          prefixIcon: const Icon(Icons.label_outline),
        ),
        autofocus: true,
        validator: (v) => (v == null || v.trim().isEmpty)
            ? context.l10n.requiredShort
            : null,
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _emailController,
        decoration: InputDecoration(
          labelText: context.l10n.emailLabel,
          prefixIcon: const Icon(Icons.email_outlined),
        ),
        keyboardType: TextInputType.emailAddress,
        autocorrect: false,
        validator: (v) => (v == null || v.trim().isEmpty)
            ? context.l10n.requiredShort
            : null,
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _passwordController,
        decoration: InputDecoration(
          labelText: context.l10n.passwordLabel,
          prefixIcon: const Icon(Icons.lock_outlined),
          suffixIcon: IconButton(
            icon: Icon(_obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined),
            tooltip: _obscurePassword
                ? context.l10n.showPassword
                : context.l10n.hidePassword,
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
        ),
        obscureText: _obscurePassword,
        validator: (v) {
          if (v == null || v.isEmpty) return context.l10n.requiredShort;
          return passwordProblemText(v, context.l10n);
        },
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _confirmPasswordController,
        decoration: InputDecoration(
          labelText: context.l10n.confirmPasswordLabel,
          prefixIcon: const Icon(Icons.lock_outlined),
        ),
        obscureText: _obscurePassword,
        onFieldSubmitted: (_) => _submit(),
        validator: (v) => v != _passwordController.text
            ? context.l10n.passwordsDontMatch
            : null,
      ),
      if (_needsRegistrationToken) ...[
        const SizedBox(height: 16),
        TextFormField(
          controller: _registrationTokenController,
          decoration: InputDecoration(
            labelText: context.l10n.registrationTokenLabel,
            prefixIcon: const Icon(Icons.key_outlined),
          ),
          autocorrect: false,
          enableSuggestions: false,
          autofocus: true,
          onFieldSubmitted: (_) => _submit(),
          validator: (v) => (v == null || v.trim().isEmpty)
              ? context.l10n.requiredShort
              : null,
        ),
      ],
    ];
  }

  List<Widget> _buildLoginFields() {
    return [
      Text(context.l10n.loginStepBody),
      const SizedBox(height: 16),
      TextFormField(
        controller: _emailController,
        readOnly: _emailFixed,
        decoration: InputDecoration(
          labelText: context.l10n.emailLabel,
          prefixIcon: const Icon(Icons.email_outlined),
        ),
        keyboardType: TextInputType.emailAddress,
        autocorrect: false,
        autofocus: !_emailFixed,
        validator: (v) => (v == null || v.trim().isEmpty)
            ? context.l10n.requiredShort
            : null,
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _passwordController,
        autofocus: _emailFixed,
        decoration: InputDecoration(
          labelText: context.l10n.passwordLabel,
          prefixIcon: const Icon(Icons.lock_outlined),
          suffixIcon: IconButton(
            icon: Icon(_obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined),
            tooltip: _obscurePassword
                ? context.l10n.showPassword
                : context.l10n.hidePassword,
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
        ),
        obscureText: _obscurePassword,
        onFieldSubmitted: (_) => _submit(),
        validator: (v) =>
            (v == null || v.isEmpty) ? context.l10n.requiredShort : null,
      ),
    ];
  }

  Widget _buildWeatherStep() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.weatherSetupBody),
        const SizedBox(height: 12),
        Text(
          context.l10n.weatherSetupPrivacy,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (_error != null) _buildErrorRow(),
      ],
    );
  }

  Widget _buildMigrateStep() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_isRegisterMode
            ? context.l10n.migrateLocalDataBody
            : context.l10n.copyLocalToExistingBody),
        if (_error != null) _buildErrorRow(),
      ],
    );
  }

  Widget _buildErrorRow() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline,
              color: Theme.of(context).colorScheme.error, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              _error!,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.error, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _serverActions() => [
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: _loading ? null : _checkServer,
          child: _loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Text(context.l10n.next),
        ),
      ];

  List<Widget> _credActions() => [
        TextButton(
          onPressed: _loading
              ? null
              : () => widget.serverUrlEditable
                  ? setState(() {
                      _step = _stepServer;
                      _error = null;
                    })
                  : Navigator.pop(context),
          child: Text(widget.serverUrlEditable
              ? context.l10n.back
              : context.l10n.cancel),
        ),
        FilledButton(
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Text(_isRegisterMode
                  ? context.l10n.createAccount
                  : context.l10n.signIn),
        ),
      ];

  List<Widget> _weatherActions() => [
        TextButton(
          onPressed: _loading ? null : () => _answerWeather(false),
          child: Text(context.l10n.notNow),
        ),
        FilledButton(
          onPressed: _loading ? null : () => _answerWeather(true),
          child: _loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Text(context.l10n.weatherSetupEnable),
        ),
      ];

  List<Widget> _migrateActions() => [
        TextButton(
          onPressed:
              _loading ? null : () => Navigator.pop(context, true),
          child: Text(context.l10n.notNow),
        ),
        FilledButton(
          onPressed: _loading ? null : _migrate,
          child: _loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Text(_isRegisterMode
                  ? context.l10n.migrate
                  : context.l10n.copyLocalAction),
        ),
      ];
}
