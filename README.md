# iraqi_kit

[العربية](README.ar.md)

Small helpers for Flutter apps used in Iraq: dinar amounts and mobile numbers.
No dependencies besides Flutter.

![The example app](https://raw.githubusercontent.com/hsusony/iraqi_kit/main/doc/example.png)

## Install

```yaml
dependencies:
  iraqi_kit:
    git: https://github.com/hsusony/iraqi_kit.git
```

```dart
import 'package:iraqi_kit/iraqi_kit.dart';
```

## Amounts

```dart
formatDinar(1250000);                     // 1,250,000 د.ع
formatDinar(1250000, arabicDigits: true); // ١٬٢٥٠٬٠٠٠ د.ع

parseDinar('١٬٢٥٠٬٠٠٠ د.ع'); // 1250000
parseDinar('1.500');         // null: could be 1.5 or 1500
```

`DinarField` groups the amount while the user types, with Arabic or Latin
digits, and writes it in words underneath:

```dart
DinarField(onChanged: (amount) => total = amount)
```

To use your own `TextField`, add the formatter to it:

```dart
TextField(
  keyboardType: TextInputType.number,
  inputFormatters: [DinarInputFormatter()],
  onChanged: (text) => amount = parseDinar(text),
)
```

## Amounts in words

The noun follows the grammar of the number:

```dart
dinarInWords(3000);                // ثلاثة آلاف دينار
dinarInWords(2000);                // ألفا دينار
dinarInWords(250);                 // مئتان وخمسون دينارًا
dinarInWords(5000, invoice: true); // فقط خمسة آلاف دينار لا غير
```

## Cash

```dart
roundToCash(1300);                           // 1250
roundToCash(1300, rounding: CashRounding.up); // 1500
splitIntoNotes(31250); // {25000: 1, 5000: 1, 1000: 1, 250: 1}
```

`roundToCash` uses 250 dinars, the smallest banknote. Pass `step` to change it.

`CashCounter` counts a drawer at the end of a shift, note by note, and shows how
much is missing or extra:

```dart
CashCounter(
  expected: 500000,
  onChanged: (counts) => counted = sumNotes(counts),
)
```

Pass `labels: CashCounterLabels.english`, or your own, to change the language.

## Mobile numbers

```dart
final mobile = IraqiMobile.tryParse('٠٧٧٠ ١٢٣ ٤٥٦٧')!;
mobile.international; // +9647701234567
mobile.formatted;     // 0770 123 4567
mobile.operator;      // IraqiOperator.asiacell
```

`tryParse` checks the shape of the number, not that the line exists. The
operator is a guess from the prefix, and is null for a prefix the package does
not know.

## Limits

- Whole dinars only, no fils.
- Words are in formal Arabic, up to 999,999,999,999,999.

## License

MIT
