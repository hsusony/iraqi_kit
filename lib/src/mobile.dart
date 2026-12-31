import 'digits.dart';

/// The operator a prefix was assigned to.
enum IraqiOperator {
  /// 077x.
  asiacell,

  /// 078x and 0790.
  zain,

  /// 0750 and 0751.
  korek,
}

/// An Iraqi mobile number.
class IraqiMobile {
  const IraqiMobile._(this._number);

  // Ten digits, starting with 7.
  final String _number;

  static final _spacing = RegExp('[\\s()\\-\u200e\u200f\u202a-\u202e'
      '\u2066-\u2069]');
  static final _pattern = RegExp(r'^(?:\+964|00964|964)?0?(7\d{9})$');

  /// Reads a mobile number, or returns null if [text] is not one.
  ///
  /// Accepts Arabic digits, spaces, dashes, and the prefixes `0`, `964`,
  /// `+964` and `00964`. This checks the shape only, not that the line exists.
  static IraqiMobile? tryParse(String text) {
    final cleaned = toLatinDigits(text).replaceAll(_spacing, '');
    final match = _pattern.firstMatch(cleaned);
    return match == null ? null : IraqiMobile._(match[1]!);
  }

  /// The number to store or call, such as `+9647701234567`.
  String get international => '+964$_number';

  /// The number as dialled in Iraq, such as `07701234567`.
  String get local => '0$_number';

  /// The local number with spaces, such as `0770 123 4567`.
  String get formatted => '0${_number.substring(0, 3)} '
      '${_number.substring(3, 6)} ${_number.substring(6)}';

  /// The operator this prefix was assigned to, or null if it is not known.
  ///
  /// This is a guess from the prefix, not a lookup of the line.
  IraqiOperator? get operator {
    if (_number.startsWith('77')) return IraqiOperator.asiacell;
    if (_number.startsWith('78') || _number.startsWith('790')) {
      return IraqiOperator.zain;
    }
    if (_number.startsWith('750') || _number.startsWith('751')) {
      return IraqiOperator.korek;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is IraqiMobile && other._number == _number;

  @override
  int get hashCode => _number.hashCode;

  @override
  String toString() => international;
}
