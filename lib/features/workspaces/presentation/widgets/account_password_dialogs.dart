import 'package:flutter/material.dart';

import '../../../../core/l10n/error_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../domain/account_password.dart';

/// What to tell about a new password the server would refuse; null when it
/// is fine.
String? passwordProblemText(String password, AppLocalizations l10n) =>
    switch (passwordProblem(password)) {
      null => null,
      PasswordProblem.tooShort => l10n.passwordMinChars,
      PasswordProblem.tooLong => l10n.passwordTooLong,
    };

/// Asks for a new password and stays open while [onSubmit] runs, showing its
/// error. Pops true once it went through.
///
/// With [asksCurrent] it is the user's own password: the current one is asked
/// first and the new one typed twice. Otherwise an admin is choosing it for
/// someone else, and sees what they type.
class NewPasswordDialog extends StatefulWidget {
  const NewPasswordDialog({
    super.key,
    required this.title,
    required this.body,
    required this.confirmLabel,
    this.asksCurrent = false,
    required this.onSubmit,
  });

  final String title;
  final String body;
  final String confirmLabel;
  final bool asksCurrent;
  final Future<void> Function(String current, String password) onSubmit;

  @override
  State<NewPasswordDialog> createState() => _NewPasswordDialogState();
}

class _NewPasswordDialogState extends State<NewPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _currentCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  late bool _obscure = widget.asksCurrent;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSubmit(_currentCtrl.text, _passwordCtrl.text);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = localizedErrorMessage(e, context.l10n);
      });
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool autofocus = false,
    bool last = false,
    Widget? suffix,
    required String? Function(String) validator,
  }) =>
      Padding(
        padding: const EdgeInsets.only(top: 16),
        child: TextFormField(
          controller: controller,
          autofocus: autofocus,
          enabled: !_busy,
          obscureText: _obscure,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: last ? TextInputAction.done : TextInputAction.next,
          onFieldSubmitted: last ? (_) => _submit() : null,
          decoration: InputDecoration(
            labelText: label,
            errorMaxLines: 4,
            suffixIcon: suffix,
          ),
          validator: (v) => v == null || v.isEmpty
              ? context.l10n.requiredShort
              : validator(v),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final toggle = IconButton(
      icon: Icon(_obscure
          ? Icons.visibility_outlined
          : Icons.visibility_off_outlined),
      tooltip: _obscure ? l10n.showPassword : l10n.hidePassword,
      onPressed: () => setState(() => _obscure = !_obscure),
    );

    // Closing it mid-request would hide whether the password changed.
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        title: Text(widget.title),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.body),
                if (widget.asksCurrent)
                  _field(_currentCtrl, l10n.currentPasswordLabel,
                      autofocus: true,
                      suffix: toggle,
                      validator: (_) => null),
                _field(_passwordCtrl, l10n.newPasswordLabel,
                    autofocus: !widget.asksCurrent,
                    last: !widget.asksCurrent,
                    suffix: widget.asksCurrent ? null : toggle,
                    validator: (v) => passwordProblemText(v, l10n)),
                if (widget.asksCurrent)
                  _field(_confirmCtrl, l10n.confirmNewPasswordLabel,
                      last: true,
                      validator: (v) => v == _passwordCtrl.text
                          ? null
                          : l10n.passwordsDontMatch),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        _error!,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Text(widget.confirmLabel),
          ),
        ],
      ),
    );
  }
}
