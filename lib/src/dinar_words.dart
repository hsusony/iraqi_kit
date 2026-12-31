const _units = [
  '', 'واحد', 'اثنان', 'ثلاثة', 'أربعة', 'خمسة', 'ستة', 'سبعة', 'ثمانية', //
  'تسعة', 'عشرة', 'أحد عشر', 'اثنا عشر', 'ثلاثة عشر', 'أربعة عشر', //
  'خمسة عشر', 'ستة عشر', 'سبعة عشر', 'ثمانية عشر', 'تسعة عشر',
];
const _tens = [
  '', '', 'عشرون', 'ثلاثون', 'أربعون', 'خمسون', 'ستون', 'سبعون', //
  'ثمانون', 'تسعون',
];
const _hundreds = [
  '', 'مئة', 'مئتان', 'ثلاثمئة', 'أربعمئة', 'خمسمئة', 'ستمئة', 'سبعمئة', //
  'ثمانمئة', 'تسعمئة',
];

/// The forms a counted noun takes in Arabic.
class _Noun {
  const _Noun(this.one, this.two, this.few, this.many);

  final String one; // ألف
  final String two; // ألفان
  final String few; // آلاف, after 3-10
  final String many; // ألفًا, after 11-99
}

const _dinar = _Noun('دينار', 'ديناران', 'دنانير', 'دينارًا');
const _scales = [
  (1000000000000, _Noun('تريليون', 'تريليونان', 'تريليونات', 'تريليونًا')),
  (1000000000, _Noun('مليار', 'ملياران', 'مليارات', 'مليارًا')),
  (1000000, _Noun('مليون', 'مليونان', 'ملايين', 'مليونًا')),
  (1000, _Noun('ألف', 'ألفان', 'آلاف', 'ألفًا')),
];

/// The largest amount [dinarInWords] accepts, either side of zero.
const maxDinarInWords = 999999999999999;

/// Writes [amount] dinars in formal Arabic words.
///
/// The noun follows the grammar of the number: `ثلاثة دنانير`,
/// `خمسة عشر دينارًا`, `ألفا دينار`.
///
/// Set [invoice] to wrap it as `فقط … لا غير`. Throws a [RangeError] if
/// [amount] is beyond [maxDinarInWords].
String dinarInWords(int amount, {bool invoice = false}) {
  RangeError.checkValueInInterval(
    amount,
    -maxDinarInWords,
    maxDinarInWords,
    'amount',
  );
  var words = amount == 0 ? 'صفر دينار' : _countDinars(amount.abs());
  if (amount < 0) words = 'سالب $words';
  return invoice ? 'فقط $words لا غير' : words;
}

String _countDinars(int amount) {
  if (amount == 1) return 'دينار واحد';
  final parts = <String>[];
  var rest = amount;
  for (final (size, noun) in _scales) {
    final group = rest ~/ size;
    rest %= size;
    // A scale right before the noun "dinar" loses its ending: ألفا دينار.
    if (group > 0) parts.addAll(_count(group, noun, last: rest == 0));
  }
  if (rest == 0) return '${parts.join(' و')} دينار';
  if (rest <= 2 && parts.isNotEmpty) {
    // 1001 is "a thousand dinars and a dinar".
    return '${_countDinars(amount - rest)} و${rest == 1 ? _dinar.one : _dinar.two}';
  }
  return [...parts, ..._count(rest, _dinar, last: false)].join(' و');
}

/// Counts [n] (1-999) of [noun].
List<String> _count(int n, _Noun noun, {required bool last}) {
  final two = last ? _dropNun(noun.two) : noun.two;
  final rest = n % 100;
  final hundred = _hundreds[n ~/ 100];
  if (rest > 2) {
    final form = rest <= 10
        ? noun.few
        : last
            ? noun.one
            : noun.many;
    return [if (hundred.isNotEmpty) hundred, '${_belowHundred(rest)} $form'];
  }
  return [
    if (hundred.isNotEmpty) '${_dropNun(hundred)} ${noun.one}',
    if (rest == 1) noun.one,
    if (rest == 2) two,
  ];
}

String _belowHundred(int n) {
  if (n < 20) return _units[n];
  final unit = n % 10;
  final ten = _tens[n ~/ 10];
  return unit == 0 ? ten : '${_units[unit]} و$ten';
}

/// Drops the final nun of a dual before the noun it counts: مئتان → مئتا.
String _dropNun(String word) =>
    word.endsWith('ان') ? word.substring(0, word.length - 1) : word;
