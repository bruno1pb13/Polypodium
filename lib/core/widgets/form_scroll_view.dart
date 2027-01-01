import 'package:flutter/material.dart';

/// Scrolling body of a form. Unlike a [ListView], it keeps every field built
/// while it is off-screen: a field a lazy list has dropped is skipped by
/// [FormState.validate] and would be saved unchecked.
class FormScrollView extends StatelessWidget {
  const FormScrollView({
    super.key,
    required this.padding,
    required this.children,
  });

  final EdgeInsetsGeometry padding;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );
}

/// Validates the form and, when something is wrong, scrolls to the first
/// field with an error.
bool validateAndReveal(GlobalKey<FormState> formKey) {
  if (formKey.currentState!.validate()) return true;
  BuildContext? first;
  void visit(Element element) {
    if (first != null) return;
    if (element is StatefulElement) {
      final state = element.state;
      if (state is FormFieldState && state.hasError) {
        first = element;
        return;
      }
    }
    element.visitChildElements(visit);
  }

  formKey.currentContext!.visitChildElements(visit);
  if (first != null) {
    Scrollable.ensureVisible(
      first!,
      alignment: 0.1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }
  return false;
}
