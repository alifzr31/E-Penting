import 'package:flutter/services.dart';

class MaxValueInputFormatter extends TextInputFormatter {
  final double max;

  MaxValueInputFormatter({required this.max});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final integerPart = newValue.text.split('.').first;
    if (integerPart.length > 4) return oldValue;

    final value = double.tryParse(newValue.text);
    if (value != null && value > max) return oldValue;

    return newValue;
  }
}