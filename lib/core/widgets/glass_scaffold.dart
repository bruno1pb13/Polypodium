import 'package:flutter/material.dart';

import '../theme/glass_colors.dart';

/// Scaffold of the glass screens: a transparent app bar over the leaf
/// illustration, which also shows behind [body].
class GlassScaffold extends StatelessWidget {
  const GlassScaffold({
    super.key,
    this.title,
    this.actions,
    this.bottom,
    this.appBar,
    this.drawer,
    required this.body,
    this.floatingActionButton,
    this.bottomScrim = 0.3,
  });

  final String? title;
  final List<Widget>? actions;

  /// Below the title, inside the bar.
  final PreferredSizeWidget? bottom;

  /// Takes the place of the bar with [title] and [actions], e.g. while
  /// selecting.
  final PreferredSizeWidget? appBar;
  final Widget? drawer;

  /// Laid out inside the safe area.
  final Widget body;
  final Widget? floatingActionButton;

  /// How much the foot of the background is darkened.
  final double bottomScrim;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: appBar ??
          AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: IconThemeData(color: context.glass.fg),
            title: title == null
                ? null
                : Text(
                    title,
                    style: TextStyle(
                      color: context.glass.fg,
                      fontWeight: FontWeight.w600,
                      shadows: [
                        Shadow(
                          color: context.glass.shadow(Colors.black45),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
            actions: actions,
            bottom: bottom,
          ),
      drawer: drawer,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/background.png',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    context.glass.scrim(0.5),
                    Colors.transparent,
                    context.glass.scrim(bottomScrim),
                  ],
                ),
              ),
            ),
          ),
          // The cards that ask for it share one blur pass.
          SafeArea(child: BackdropGroup(child: body)),
        ],
      ),
      floatingActionButton: floatingActionButton,
    );
  }
}
