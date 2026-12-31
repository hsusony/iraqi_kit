import 'digits.dart';

/// Formats [amount] in whole dinars, for example `1,250,000 د.ع`.
///
/// Set [arabicDigits] to get `١٬٢٥٠٬٠٠٠ د.ع`. Pass an empty [symbol] to get
/// the number alone.
String formatDinar(
  int amount, {
  bool arabicDigits = false,
  String symbol = 'د.ع',
}) {
  var number = groupThousands(amount.abs().toString());
  if (arabicDigits) {
    number = toArabicDigits(number).replaceAll(',', '٬');
  }
  final sign = amount < 0 ? '-' : '';
  return symbol.isEmpty ? '$sign$number' : '$sign$number $symbol';
}

/// Puts a comma between each group of three digits.
String groupThousands(String digits) =>
    digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');

final _marks = RegExp('[\u200e\u200f\u061c\u202a-\u202e\u2066-\u2069]');
final _currency = RegExp(r'د\.?\s?ع\.?|دينار|IQD', caseSensitive: false);
final _plain = RegExp(r'^\d+$');
final _grouped = RegExp(r'^\d{1,3}(?:([,٬، ])\d{3})(?:\1\d{3})*$');

/// Reads an amount in whole dinars, or returns null if [text] is not one.
///
/// Accepts Arabic, Persian and Latin digits, thousands separators, and the
/// currency written as `د.ع`, `دينار` or `IQD`. A zero fraction such as
/// `250.00` is accepted. Anything unclear, such as `1.500` or `1,25`, returns
/// null instead of a guess.
int? parseDinar(String text) {
  var value = toLatinDigits(text)
      .replaceAll(_marks, '')
      .replaceAll(RegExp('[\u00a0\u202f]'), ' ')
      .replaceFirst(_currency, '')
      .trim();
  final negative = value.startsWith('-');
  if (negative) value = value.substring(1).trim();
  value = value.replaceFirst(RegExp(r'[.٫]0{1,2}$'), '');
  if (!_plain.hasMatch(value) && !_grouped.hasMatch(value)) return null;
  final digits = value.replaceAll(RegExp('[^0-9]'), '');
  // 15 digits stay exact on the web, where numbers are doubles.
  if (digits.replaceFirst(RegExp('^0+'), '').length > 15) return null;
  final amount = int.parse(digits);
  return negative && amount != 0 ? -amount : amount;
}
