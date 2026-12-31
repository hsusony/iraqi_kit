const _arabicZero = 0x0660;
const _persianZero = 0x06F0;

/// Replaces Arabic (٠-٩) and Persian (۰-۹) digits with 0-9.
///
/// Every other character is kept.
String toLatinDigits(String text) => String.fromCharCodes(
      text.runes.map((c) {
        if (c >= _arabicZero && c <= _arabicZero + 9) {
          return c - _arabicZero + 0x30;
        }
        if (c >= _persianZero && c <= _persianZero + 9) {
          return c - _persianZero + 0x30;
        }
        return c;
      }),
    );

/// Replaces the digits 0-9 with Arabic digits (٠-٩).
///
/// Every other character is kept.
String toArabicDigits(String text) => String.fromCharCodes(
      text.runes.map(
        (c) => c >= 0x30 && c <= 0x39 ? c - 0x30 + _arabicZero : c,
      ),
    );
