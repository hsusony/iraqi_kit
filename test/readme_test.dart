import 'package:flutter_test/flutter_test.dart';
import 'package:iraqi_kit/iraqi_kit.dart';

// Keeps the results shown in the README true.
void main() {
  test('README examples', () {
    expect(formatDinar(1250000), '1,250,000 د.ع');
    expect(parseDinar('١٬٢٥٠٬٠٠٠ د.ع'), 1250000);
    expect(parseDinar('1.500'), isNull);
    expect(dinarInWords(3000), 'ثلاثة آلاف دينار');
    expect(roundToCash(1300), 1250);
    expect(roundToCash(1300, rounding: CashRounding.up), 1500);
    expect(splitIntoNotes(31250), {25000: 1, 5000: 1, 1000: 1, 250: 1});
    final mobile = IraqiMobile.tryParse('٠٧٧٠ ١٢٣ ٤٥٦٧')!;
    expect(mobile.formatted, '0770 123 4567');
    expect(mobile.operator, IraqiOperator.asiacell);
  });
}
