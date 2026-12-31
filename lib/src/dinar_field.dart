// The replacement, material_ui, does not support older Flutter versions.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import 'dinar_format.dart';
import 'dinar_input_formatter.dart';
import 'dinar_words.dart';

/// A text field for an amount in dinars.
///
/// It groups the digits while the user types, accepts Arabic digits, and
/// writes the amount in words underneath.
class DinarField extends StatefulWidget {
  /// Creates a field that starts with [initialAmount], or empty.
  const DinarField({
    super.key,
    this.initialAmount,
    this.onChanged,
    this.label = 'المبلغ',
    this.symbol = 'د.ع',
    this.showWords = true,
    this.errorText,
    this.enabled = true,
    this.autofocus = false,
  });

  /// The amount shown at first. Later changes to it are ignored; give the
  /// field a new [key] to start over.
  final int? initialAmount;

  /// Called with the amount on each change, or null when the field is empty.
  final ValueChanged<int?>? onChanged;

  /// The label of the field.
  final String label;

  /// The currency shown at the end of the field.
  final String symbol;

  /// Whether to write the amount in words under the field.
  final bool showWords;

  /// An error to show instead of the words.
  final String? errorText;

  /// Whether the amount can be edited.
  final bool enabled;

  /// Whether to focus the field when it first appears.
  final bool autofocus;

  @override
  State<DinarField> createState() => _DinarFieldState();
}

class _DinarFieldState extends State<DinarField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final amount = widget.initialAmount;
    assert(amount == null || amount >= 0, 'initialAmount must not be negative');
    _controller = TextEditingController(
      text: amount == null ? '' : formatDinar(amount, symbol: ''),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amount = parseDinar(_controller.text);
    return TextField(
      controller: _controller,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      keyboardType: TextInputType.number,
      inputFormatters: [DinarInputFormatter()],
      decoration: InputDecoration(
        labelText: widget.label,
        suffixText: widget.symbol,
        helperText:
            widget.showWords && amount != null ? dinarInWords(amount) : null,
        helperMaxLines: 3,
        errorText: widget.errorText,
        border: const OutlineInputBorder(),
      ),
      onChanged: (text) {
        setState(() {});
        widget.onChanged?.call(parseDinar(text));
      },
    );
  }
}
