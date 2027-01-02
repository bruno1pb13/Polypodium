import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Ctrl (⌘ on a Mac) plus [key].
SingleActivator commandShortcut(LogicalKeyboardKey key) {
  final mac = defaultTargetPlatform == TargetPlatform.macOS;
  return SingleActivator(key,
      control: !mac, meta: mac, includeRepeats: false);
}

/// Keyboard shortcuts of the screen [child] is on, whatever has the focus
/// there, if anything. They rest while a dialog, menu or other screen is on
/// top. A null callback leaves the key alone.
class ScreenShortcuts extends StatefulWidget {
  const ScreenShortcuts(
      {super.key, required this.bindings, required this.child});

  final Map<ShortcutActivator, VoidCallback?> bindings;
  final Widget child;

  @override
  State<ScreenShortcuts> createState() => _ScreenShortcutsState();
}

class _ScreenShortcutsState extends State<ScreenShortcuts> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    for (final MapEntry(key: activator, value: callback)
        in widget.bindings.entries) {
      if (callback != null &&
          activator.accepts(event, HardwareKeyboard.instance) &&
          _isOnTop()) {
        callback();
        return true;
      }
    }
    return false;
  }

  bool _isOnTop() {
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    // Also the routes around a nested navigator.
    var navigator = context.findAncestorStateOfType<NavigatorState>();
    while (navigator != null) {
      if (!(ModalRoute.of(navigator.context)?.isCurrent ?? true)) return false;
      navigator =
          navigator.context.findAncestorStateOfType<NavigatorState>();
    }
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
