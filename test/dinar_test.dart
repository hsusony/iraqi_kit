import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iraqi_kit/iraqi_kit.dart';

void main() {
  group('dinarInWords', () {
    const cases = {
      0: 'صفر دينار',
      1: 'دينار واحد',
      2: 'ديناران',
      3: 'ثلاثة دنانير',
      10: 'عشرة دنانير',
      11: 'أحد عشر دينارًا',
      12: 'اثنا عشر دينارًا',
      21: 'واحد وعشرون دينارًا',
      99: 'تسعة وتسعون دينارًا',
      100: 'مئة دينار',
      101: 'مئة دينار ودينار',
      102: 'مئة دينار وديناران',
      103: 'مئة وثلاثة دنانير',
      200: 'مئتا دينار',
      250: 'مئتان وخمسون دينارًا',
      1000: 'ألف دينار',
      1001: 'ألف دينار ودينار',
      1200: 'ألف ومئتا دينار',
      2000: 'ألفا دينار',
      2002: 'ألفا دينار وديناران',
      2500: 'ألفان وخمسمئة دينار',
      3000: 'ثلاثة آلاف دينار',
      11000: 'أحد عشر ألف دينار',
      25250: 'خمسة وعشرون ألفًا ومئتان وخمسون دينارًا',
      100000: 'مئة ألف دينار',
      101000: 'مئة ألف وألف دينار',
      102000: 'مئة ألف وألفا دينار',
      200000: 'مئتا ألف دينار',
      1000000: 'مليون دينار',
      1250000: 'مليون ومئتان وخمسون ألف دينار',
      2000000: 'مليونا دينار',
      3000003: 'ثلاثة ملايين وثلاثة دنانير',
      5000000000: 'خمسة مليارات دينار',
      2000000000000: 'تريليونا دينار',
      -500: 'سالب خمسمئة دينار',
    };
    cases.forEach((amount, words) {
      test('$amount', () => expect(dinarInWords(amount), words));
    });

    test('invoice', () {
      expect(
        dinarInWords(5000, invoice: true),
        'فقط خمسة آلاف دينار لا غير',
      );
    });

    test('limits', () {
      expect(dinarInWords(maxDinarInWords), startsWith('تسعمئة وتسعة'));
      expect(() => dinarInWords(maxDinarInWords + 1), throwsRangeError);
    });

    test('different amounts never read the same', () {
      final seen = <String>{};
      for (var n = 0; n < 20000; n++) {
        expect(seen.add(dinarInWords(n)), isTrue, reason: '$n');
      }
      for (var n = 20; n < 2000; n++) {
        expect(seen.add(dinarInWords(n * 1000)), isTrue, reason: '${n}000');
      }
    });
  });

  group('formatDinar and parseDinar', () {
    test('formats', () {
      expect(formatDinar(0), '0 د.ع');
      expect(formatDinar(999), '999 د.ع');
      expect(formatDinar(1250000), '1,250,000 د.ع');
      expect(formatDinar(-5000, symbol: ''), '-5,000');
      expect(formatDinar(1250000, arabicDigits: true), '١٬٢٥٠٬٠٠٠ د.ع');
    });

    test('reads what formatDinar writes', () {
      for (final n in [0, 5, 250, 1000, 25250, 1250000, -7500]) {
        expect(parseDinar(formatDinar(n)), n);
        expect(parseDinar(formatDinar(n, arabicDigits: true)), n);
      }
    });

    test('reads other spellings', () {
      expect(parseDinar('١٢٣٤'), 1234);
      expect(parseDinar('۱۲۳۴'), 1234);
      expect(parseDinar('IQD 25,000'), 25000);
      expect(parseDinar('25 000 دينار'), 25000);
      expect(parseDinar('25،000 د.ع.'), 25000);
      expect(parseDinar('250.00'), 250);
      expect(parseDinar('\u200f5,000\u200f'), 5000);
    });

    test('refuses unclear text', () {
      for (final text in [
        '', 'abc', '1,25', '1.500', '12.5', '1,000 000', '1000,000', //
        '5 دولار', '--5', '1234567890123456',
      ]) {
        expect(parseDinar(text), isNull, reason: text);
      }
    });
  });

  group('cash', () {
    test('rounds', () {
      expect(roundToCash(1000), 1000);
      expect(roundToCash(1124), 1000);
      expect(roundToCash(1125), 1250);
      expect(roundToCash(-1125), -1250);
      expect(roundToCash(1001, rounding: CashRounding.up), 1250);
      expect(roundToCash(1249, rounding: CashRounding.down), 1000);
      expect(roundToCash(-1001, rounding: CashRounding.up), -1000);
      expect(roundToCash(1600, step: 1000), 2000);
      expect(() => roundToCash(5, step: 0), throwsArgumentError);
    });

    test('splits into notes', () {
      expect(splitIntoNotes(0), isEmpty);
      expect(splitIntoNotes(91750), {
        50000: 1, 25000: 1, 10000: 1, 5000: 1, 1000: 1, 500: 1, 250: 1, //
      });
      for (var n = 0; n <= 200000; n += 250) {
        final total = splitIntoNotes(n)
            .entries
            .fold(0, (sum, e) => sum + e.key * e.value);
        expect(total, n);
      }
      expect(() => splitIntoNotes(100), throwsArgumentError);
      expect(() => splitIntoNotes(-250), throwsArgumentError);
    });
  });

  group('DinarInputFormatter', () {
    TextEditingValue edit(String before, String after, [int? cursor]) =>
        DinarInputFormatter(maxDigits: 9).formatEditUpdate(
          TextEditingValue(text: before),
          TextEditingValue(
            text: after,
            selection: TextSelection.collapsed(offset: cursor ?? after.length),
          ),
        );

    test('groups and converts digits', () {
      expect(edit('125', '1250').text, '1,250');
      expect(edit('', '١٢٥٠٠٠').text, '125,000');
      expect(edit('0', '05').text, '5');
      expect(edit('5', '').text, '');
      expect(edit('5', '5a').text, '5');
    });

    test('keeps the cursor beside the same digit', () {
      // 9 typed after the 1 in 1,250.
      final value = edit('1,250', '19,250', 2);
      expect(value.text, '19,250');
      expect(value.selection.extentOffset, 2);
      expect(edit('125', '1250').selection.extentOffset, 5);
    });

    test('backspace and delete get past a comma', () {
      TextEditingValue press(String text, int before, int from) =>
          DinarInputFormatter().formatEditUpdate(
            TextEditingValue(
              text: text,
              selection: TextSelection.collapsed(offset: before),
            ),
            TextEditingValue(
              text: text.replaceRange(from, from + 1, ''),
              selection: TextSelection.collapsed(offset: from),
            ),
          );
      // Backspace just after the comma, then again.
      expect(press('19,250', 3, 2).selection.extentOffset, 2);
      expect(press('19,250', 2, 1).text, '1,250');
      // Delete just before the comma, then again.
      expect(press('19,250', 2, 2).selection.extentOffset, 3);
      expect(press('19,250', 3, 3).text, '1,950');
    });

    test('ignores an edit that is too long', () {
      expect(edit('123,456,789', '123,456,7890').text, '123,456,789');
    });
  });
}
