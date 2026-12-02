import 'package:flutter/material.dart';

/// Collects validation messages from every FormField under [formContext].
/// Each field carries a ValueKey with its label, so the dialog can name it.
List<String> collectFormErrors(BuildContext formContext) {
  final errors = <String>[];

  formContext.visitChildElements((element) {
    if (element is! StatefulElement) return;

    final state = element.state;
    if (state is! FormFieldState || !state.hasError) return;

    final fieldKey = state.widget.key;
    final label = fieldKey is ValueKey ? fieldKey.value.toString() : 'Input';
    errors.add('$label: ${state.errorText}');
  });

  return errors;
}
