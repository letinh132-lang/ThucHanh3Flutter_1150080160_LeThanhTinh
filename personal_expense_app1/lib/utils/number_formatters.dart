import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// TextInputFormatter that inserts thousand separators while typing.
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat.decimalPattern('vi_VN');

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return const TextEditingValue(text: '');

    final intValue = int.tryParse(digitsOnly) ?? 0;
    final newText = _formatter.format(intValue);

    // Calculate the updated selection offset
    int selectionIndex =
        newText.length - (oldValue.text.length - oldValue.selection.end);
    if (selectionIndex < 0) selectionIndex = 0;
    if (selectionIndex > newText.length) selectionIndex = newText.length;

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: selectionIndex),
    );
  }
}
