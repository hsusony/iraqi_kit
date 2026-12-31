import 'package:flutter/services.dart';

import 'digits.dart';
import 'dinar_format.dart';

/// Groups an amount while the user types it: `1250000` becomes `1,250,000`.
///
/// Arabic and Persian digits are accepted and shown as 0-9. Read the value
/// with [parseDinar].
class DinarInputFormatter extends TextInputFormatter {
  /// Creates a formatter that keeps at most [maxDigits] digits.
  DinarInputFormatter({this.maxDigits = 12})
      : assert(maxDigits > 0 && maxDigits <= 15);

  /// The most digits the field accepts. An edit that goes over is ignored.
  final int maxDigits;

  static final _notDigit = RegExp('[^0-9]');

  static String _digits(String text) =>
      toLatinDigits(text).replaceAll(_notDigit, '');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final all = _digits(newValue.text);
    final digits = all.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (digits.length > maxDigits) return oldValue;

    final cursor = newValue.selection.isValid
        ? newValue.selection.extentOffset
        : newValue.text.length;
    final digitsAfterCursor = _digits(newValue.text.substring(cursor)).length;

    final text = groupThousands(digits);
    var offset = text.length;
    for (var left = digitsAfterCursor; left > 0 && offset > 0;) {
      offset--;
      if (text[offset] != ',') left--;
    }
    // Stay before a comma, so backspace removes a digit and not the comma.
    // The delete key works the other way: step over the comma it tried to
    // remove.
    if (offset > 0 && text[offset - 1] == ',') offset--;
    final deletedComma = text == oldValue.text &&
        newValue.text.length < oldValue.text.length &&
        cursor == oldValue.selection.extentOffset;
    if (deletedComma && offset < text.length) offset++;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
