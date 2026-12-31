import 'package:flutter_test/flutter_test.dart';
import 'package:iraqi_kit/iraqi_kit.dart';

void main() {
  test('reads every common way to write a number', () {
    for (final text in [
      '07701234567', '7701234567', '+9647701234567', '009647701234567', //
      '9647701234567', '+964 (0)770 123 4567', '0770-123-4567', '٠٧٧٠١٢٣٤٥٦٧',
    ]) {
      expect(
        IraqiMobile.tryParse(text)?.international,
        '+9647701234567',
        reason: text,
      );
    }
  });

  test('refuses other numbers', () {
    for (final text in [
      '', '0770123456', '077012345678', '06701234567', '+9627701234567', //
      '0770123456a',
    ]) {
      expect(IraqiMobile.tryParse(text), isNull, reason: text);
    }
  });

  test('formats and compares', () {
    final mobile = IraqiMobile.tryParse('+9647701234567')!;
    expect(mobile.local, '07701234567');
    expect(mobile.formatted, '0770 123 4567');
    expect(mobile, IraqiMobile.tryParse('07701234567'));
    expect({mobile, IraqiMobile.tryParse('07701234567')}, hasLength(1));
  });

  test('names the operator of a known prefix', () {
    IraqiOperator? of(String text) => IraqiMobile.tryParse(text)!.operator;
    expect(of('07701234567'), IraqiOperator.asiacell);
    expect(of('07801234567'), IraqiOperator.zain);
    expect(of('07901234567'), IraqiOperator.zain);
    expect(of('07501234567'), IraqiOperator.korek);
    expect(of('07301234567'), isNull);
  });
}
