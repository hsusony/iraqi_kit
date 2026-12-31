<div dir="rtl">

# iraqi_kit

[English](README.md)

أدوات صغيرة لتطبيقات Flutter في العراق: مبالغ الدينار وأرقام الموبايل، بدون أي مكتبات إضافية.

![التطبيق التجريبي](https://raw.githubusercontent.com/hsusony/iraqi_kit/main/doc/example.png)

## التثبيت

</div>

```yaml
dependencies:
  iraqi_kit:
    git: https://github.com/hsusony/iraqi_kit.git
```

<div dir="rtl">

## المبالغ

</div>

```dart
formatDinar(1250000);                     // 1,250,000 د.ع
formatDinar(1250000, arabicDigits: true); // ١٬٢٥٠٬٠٠٠ د.ع
parseDinar('١٬٢٥٠٬٠٠٠ د.ع');              // 1250000
```

<div dir="rtl">

إذا كان النص غير واضح، مثل `1.500`، ترجع `parseDinar` القيمة `null` بدل التخمين.

الحقل الجاهز `DinarField` يرتب المبلغ أثناء الكتابة، بالأرقام العربية أو الإنكليزية، ويكتبه بالكلمات تحته:

</div>

```dart
DinarField(onChanged: (amount) => total = amount)
```

<div dir="rtl">

ولاستعمال `TextField` خاص بك:

</div>

```dart
TextField(
  keyboardType: TextInputType.number,
  inputFormatters: [DinarInputFormatter()],
  onChanged: (text) => amount = parseDinar(text),
)
```

<div dir="rtl">

## المبلغ كتابةً

صيغة المعدود تتبع قواعد العدد:

</div>

```dart
dinarInWords(3000);                // ثلاثة آلاف دينار
dinarInWords(2000);                // ألفا دينار
dinarInWords(250);                 // مئتان وخمسون دينارًا
dinarInWords(5000, invoice: true); // فقط خمسة آلاف دينار لا غير
```

<div dir="rtl">

## النقد

</div>

```dart
roundToCash(1300);     // 1250
splitIntoNotes(31250); // {25000: 1, 5000: 1, 1000: 1, 250: 1}
```

<div dir="rtl">

التقريب إلى 250 دينارًا، وهي أصغر ورقة نقدية. يمكن تغييرها عن طريق `step`.

شاشة `CashCounter` لعد الصندوق في نهاية الشفت حسب فئات الأوراق، وتعرض النقص أو الزيادة:

</div>

```dart
CashCounter(
  expected: 500000,
  onChanged: (counts) => counted = sumNotes(counts),
)
```

<div dir="rtl">

## أرقام الموبايل

</div>

```dart
final mobile = IraqiMobile.tryParse('٠٧٧٠ ١٢٣ ٤٥٦٧')!;
mobile.international; // +9647701234567
mobile.formatted;     // 0770 123 4567
mobile.operator;      // IraqiOperator.asiacell
```

<div dir="rtl">

الفحص لشكل الرقم فقط، ولا يؤكد أن الخط موجود. اسم الشركة تقدير من بداية الرقم.

## الحدود

- دنانير صحيحة فقط، بدون فلوس.
- الكتابة بالعربية الفصحى، لغاية 999,999,999,999,999.

## الرخصة

MIT

</div>
