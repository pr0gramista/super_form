import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:super_form/super_form.dart';

import '../utils.dart';

const _entries = [
  DropdownMenuEntry(value: 1, label: "One"),
  DropdownMenuEntry(value: 2, label: "Two"),
];

void main() {
  testWidgets('sends value to SuperForm', (WidgetTester tester) async {
    final formKey = GlobalKey<SuperFormState>();
    const key = Key('dropdown');
    const fieldName = 'field';

    await tester.pumpWidget(
      boilerplate(
        child: SuperForm(
          key: formKey,
          child: DropdownMenuSuperFormField<int>(
            name: fieldName,
            key: key,
            dropdownMenuEntries: _entries,
          ),
        ),
      ),
    );

    expect(formKey.currentState?.values[fieldName], isNull);
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Two").last);
    await tester.pumpAndSettle();
    expect(formKey.currentState?.values[fieldName], equals(2));
  });

  testWidgets('displays value from SuperForm', (WidgetTester tester) async {
    const fieldName = 'field';

    await tester.pumpWidget(
      boilerplate(
        child: SuperForm(
          initialValues: const {fieldName: 2},
          child: DropdownMenuSuperFormField<int>(
            name: fieldName,
            dropdownMenuEntries: _entries,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.controller?.text, "Two");
  });

  testWidgets('validates when onChange', (WidgetTester tester) async {
    final formKey = GlobalKey<SuperFormState>();
    const key = Key('dropdown');
    const fieldName = 'field';

    await tester.pumpWidget(
      boilerplate(
        child: SuperForm(
          validationMode: ValidationMode.onChange,
          key: formKey,
          child: Column(
            children: [
              DropdownMenuSuperFormField<int>(
                name: fieldName,
                key: key,
                rules: [MinValueRule(2, "Must be at least 2")],
                dropdownMenuEntries: _entries,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text("Must be at least 2"), findsNothing);
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
    await tester.tap(find.text("One").last);
    await tester.pumpAndSettle();
    expect(find.text("Must be at least 2"), findsOneWidget);
  });

  testWidgets('validates when onBlur', (WidgetTester tester) async {
    const inputKey = Key('input');
    const anotherInput = Key('anotherInput');

    await tester.pumpWidget(
      boilerplate(
        child: SuperForm(
          validationMode: ValidationMode.onBlur,
          child: Column(
            children: [
              DropdownMenuSuperFormField<int>(
                key: inputKey,
                name: "one",
                rules: [MinValueRule(2, "Must be at least 2")],
                dropdownMenuEntries: _entries,
              ),
              const SizedBox(height: 200),
              TextSuperFormField(name: "two", key: anotherInput),
            ],
          ),
        ),
      ),
    );

    expect(find.text("Must be at least 2"), findsNothing);
    await tester.tap(find.byKey(inputKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text("One").last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(anotherInput));
    await tester.pumpAndSettle();
    expect(find.text("Must be at least 2"), findsOneWidget);
  });

  testWidgets('onChanged is called', (WidgetTester tester) async {
    const key = Key('dropdown');
    final listener = DropdownListener<int?>();

    await tester.pumpWidget(
      boilerplate(
        child: SuperForm(
          child: DropdownMenuSuperFormField<int>(
            name: 'field',
            key: key,
            onChanged: listener.call,
            dropdownMenuEntries: _entries,
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Two").last);
    await tester.pumpAndSettle();

    verify(listener(2)).called(1);
    verifyNoMoreInteractions(listener);
  });

  testWidgets('can be disabled', (WidgetTester tester) async {
    final formKey = GlobalKey<SuperFormState>();
    const key = Key('dropdown');
    const fieldName = 'field';

    Widget build({bool? enabled, bool formEnabled = true}) => boilerplate(
      child: SuperForm(
        key: formKey,
        enabled: formEnabled,
        child: DropdownMenuSuperFormField<int>(
          name: fieldName,
          key: key,
          enabled: enabled,
          dropdownMenuEntries: _entries,
        ),
      ),
    );

    await tester.pumpWidget(build(enabled: true));
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Two").last);
    await tester.pumpAndSettle();
    expect(formKey.currentState?.values[fieldName], equals(2));

    await tester.pumpWidget(build(enabled: false));
    await tester.pumpAndSettle();
    expect(
      tester.widget<DropdownMenu<int>>(find.byType(DropdownMenu<int>)).enabled,
      isFalse,
    );
    await tester.tap(find.byKey(key), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text("One").last, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(formKey.currentState?.values[fieldName], equals(2));

    await tester.pumpWidget(build(formEnabled: false));
    await tester.pumpAndSettle();
    expect(
      tester.widget<DropdownMenu<int>>(find.byType(DropdownMenu<int>)).enabled,
      isFalse,
    );
    await tester.tap(find.byKey(key), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text("One").last, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(formKey.currentState?.values[fieldName], equals(2));
  });
}
