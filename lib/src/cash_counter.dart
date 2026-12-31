// The replacement, material_ui, does not support older Flutter versions.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'cash.dart';
import 'digits.dart';
import 'dinar_format.dart';

/// The words shown by a [CashCounter].
class CashCounterLabels {
  /// Creates a set of labels.
  const CashCounterLabels({
    required this.total,
    required this.expected,
    required this.matches,
    required this.short,
    required this.over,
  });

  /// Arabic labels.
  static const arabic = CashCounterLabels(
    total: 'المجموع',
    expected: 'المتوقع',
    matches: 'مطابق',
    short: 'ناقص',
    over: 'زائد',
  );

  /// English labels.
  static const english = CashCounterLabels(
    total: 'Total',
    expected: 'Expected',
    matches: 'Matches',
    short: 'Short',
    over: 'Over',
  );

  /// Labels the counted total.
  final String total;

  /// Labels the expected total.
  final String expected;

  /// Shown when the count equals the expected total.
  final String matches;

  /// Shown when the drawer has less than expected.
  final String short;

  /// Shown when the drawer has more than expected.
  final String over;
}

/// Counts the cash in a drawer, one row for each banknote.
///
/// Give it the [expected] total to show how much is missing or extra at the
/// end of a shift. It does not scroll by itself.
class CashCounter extends StatefulWidget {
  /// Creates a counter that starts with [initialCounts], or empty.
  const CashCounter({
    super.key,
    this.expected,
    this.initialCounts = const {},
    this.onChanged,
    this.labels = CashCounterLabels.arabic,
    this.symbol = 'د.ع',
  });

  /// The amount that should be in the drawer, if known.
  final int? expected;

  /// The counts shown at first, as note → count. Later changes to it are
  /// ignored; give the counter a new [key] to start over.
  final Map<int, int> initialCounts;

  /// Called on each change with the notes that have a count, as note → count.
  ///
  /// Use [sumNotes] to get the total.
  final ValueChanged<Map<int, int>>? onChanged;

  /// The words to show.
  final CashCounterLabels labels;

  /// The currency shown after each amount.
  final String symbol;

  @override
  State<CashCounter> createState() => _CashCounterState();
}

class _CashCounterState extends State<CashCounter> {
  late final Map<int, TextEditingController> _fields;

  @override
  void initState() {
    super.initState();
    assert(
      widget.initialCounts.keys.every(dinarNotes.contains),
      'initialCounts has a note that is not in dinarNotes',
    );
    _fields = {
      for (final note in dinarNotes)
        note: TextEditingController(
          text: widget.initialCounts[note]?.toString() ?? '',
        ),
    };
  }

  @override
  void dispose() {
    for (final field in _fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  int _count(int note) => int.tryParse(_fields[note]!.text) ?? 0;

  Map<int, int> get _counts => {
        for (final note in dinarNotes)
          if (_count(note) > 0) note: _count(note),
      };

  String _format(int amount) => formatDinar(amount, symbol: widget.symbol);

  @override
  Widget build(BuildContext context) {
    final total = sumNotes(_counts);
    final expected = widget.expected;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final note in dinarNotes) _noteRow(note),
        const Divider(),
        _AmountRow(widget.labels.total, _format(total), strong: true),
        if (expected != null) ...[
          _AmountRow(widget.labels.expected, _format(expected)),
          _difference(context, total - expected),
        ],
      ],
    );
  }

  Widget _noteRow(int note) {
    final name = _format(note);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(name)),
          SizedBox(
            width: 88,
            child: Semantics(
              label: name,
              child: TextField(
                controller: _fields[note],
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                textInputAction: note == dinarNotes.last
                    ? TextInputAction.done
                    : TextInputAction.next,
                inputFormatters: [_CountFormatter()],
                decoration: const InputDecoration(
                  hintText: '0',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) {
                  setState(() {});
                  widget.onChanged?.call(_counts);
                },
              ),
            ),
          ),
          Expanded(
            child: Text(
              _format(note * _count(note)),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _difference(BuildContext context, int difference) {
    final colors = Theme.of(context).colorScheme;
    if (difference == 0) {
      return _AmountRow(widget.labels.matches, '✓', color: colors.primary);
    }
    return _AmountRow(
      difference < 0 ? widget.labels.short : widget.labels.over,
      _format(difference.abs()),
      color: difference < 0 ? colors.error : colors.tertiary,
      strong: true,
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow(this.label, this.amount, {this.color, this.strong = false});

  final String label;
  final String amount;
  final Color? color;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: color,
      fontWeight: strong ? FontWeight.bold : null,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: style),
          const SizedBox(width: 12),
          Expanded(
            child: Text(amount, style: style, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}

/// Keeps up to five digits, shown as 0-9.
class _CountFormatter extends TextInputFormatter {
  static final _count = RegExp(r'^\d{0,5}$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = toLatinDigits(newValue.text);
    return _count.hasMatch(text) ? newValue.copyWith(text: text) : oldValue;
  }
}
