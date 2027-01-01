import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/widgets/form_scroll_view.dart';

void main() {
  testWidgets('validates fields scrolled out of view and reveals the first',
      (tester) async {
    final formKey = GlobalKey<FormState>();
    bool? valid;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Form(
          key: formKey,
          child: FormScrollView(
            padding: EdgeInsets.zero,
            children: [
              TextFormField(validator: (v) => v!.isEmpty ? 'missing' : null),
              const SizedBox(height: 4000),
              TextButton(
                onPressed: () => valid = validateAndReveal(formKey),
                child: const Text('save'),
              ),
            ],
          ),
        ),
      ),
    ));
    await tester.scrollUntilVisible(find.text('save'), 500,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('save'));
    await tester.pumpAndSettle();

    expect(valid, isFalse);
    expect(find.text('missing').hitTestable(), findsOneWidget);
  });
}
