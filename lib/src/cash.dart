/// Iraqi banknotes, largest first.
const dinarNotes = [50000, 25000, 10000, 5000, 1000, 500, 250];

/// How [roundToCash] picks between two payable amounts.
enum CashRounding {
  /// The closest one. An amount halfway between goes away from zero.
  nearest,

  /// The higher one.
  up,

  /// The lower one.
  down,
}

/// Rounds [amount] to a multiple of [step], the smallest note by default.
int roundToCash(
  int amount, {
  int step = 250,
  CashRounding rounding = CashRounding.nearest,
}) {
  if (step <= 0) throw ArgumentError.value(step, 'step', 'must be positive');
  final extra = amount % step; // Never negative in Dart.
  if (extra == 0) return amount;
  final lower = amount - extra;
  final goUp = switch (rounding) {
    CashRounding.up => true,
    CashRounding.down => false,
    CashRounding.nearest =>
      extra * 2 > step || (extra * 2 == step && amount > 0),
  };
  return goUp ? lower + step : lower;
}

/// Splits [amount] into the fewest banknotes, as note → count.
///
/// Throws an [ArgumentError] if [amount] is negative or can't be paid with
/// [dinarNotes]. Use [roundToCash] first.
Map<int, int> splitIntoNotes(int amount) {
  if (amount < 0 || amount % dinarNotes.last != 0) {
    throw ArgumentError.value(
      amount,
      'amount',
      'must be a positive multiple of ${dinarNotes.last}',
    );
  }
  final counts = <int, int>{};
  var rest = amount;
  for (final note in dinarNotes) {
    final count = rest ~/ note;
    if (count > 0) counts[note] = count;
    rest %= note;
  }
  return counts;
}

/// Adds up [counts], given as note → count.
int sumNotes(Map<int, int> counts) =>
    counts.entries.fold(0, (sum, e) => sum + e.key * e.value);
