import 'package:flutter/material.dart';

/// The app's [child] (its Navigator) under the [strips] that show on top of
/// any screen.
class AppFrame extends StatelessWidget {
  const AppFrame({super.key, required this.strips, required this.child});

  final List<Widget> strips;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The strips sit outside the Navigator and its overlay, which their
    // tooltips need.
    return Overlay.wrap(
      child: Column(children: [...strips, Expanded(child: child)]),
    );
  }
}
