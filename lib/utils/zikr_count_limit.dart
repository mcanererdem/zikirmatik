import 'package:flutter/services.dart';

/// A dhikr round target above this is not usable on the home counter.
/// 335555 is rejected; 9999 is the highest accepted default count.
abstract final class ZikrCountLimit {
  static const int max = 9999;
  static const int min = 1;

  static bool isValid(int? count) =>
      count != null && count >= min && count <= max;

  static int clamp(int count, {int fallback = 33}) {
    if (count < min) return fallback;
    if (count > max) return max;
    return count;
  }

  static List<TextInputFormatter> inputFormatters() => [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
        _MaxCountFormatter(max),
      ];
}

class _MaxCountFormatter extends TextInputFormatter {
  _MaxCountFormatter(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;
    final parsed = int.tryParse(newValue.text);
    if (parsed == null) return oldValue;
    if (parsed > max) {
      final capped = max.toString();
      return TextEditingValue(
        text: capped,
        selection: TextSelection.collapsed(offset: capped.length),
      );
    }
    return newValue;
  }
}
