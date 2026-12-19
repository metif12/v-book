# باب ۲۴: رسمی تصدیق اور V

## In this chapter

- [The Idea](ch24-01-the-idea.md)
- [Types and Exhaustiveness](ch24-02-types-and-exhaustiveness.md)
- [Guards and Invariants](ch24-03-guards-and-invariants.md)
- [Designing for Verification](ch24-04-designing-for-verification.md)

## حوالہ

| آپ کو چاہیے | V دیتا ہے |
|---|---|
| enum کی ہر قدر کے لیے کوئی خاصیت | جامع `match` |
| کوئی null کریش نہیں | `?T` |
| سنبھالی گئی خرابیاں | `!T` |
| کمپائل ٹائم پیش شرط | `$if` + `$compile_error` |
| رن ٹائم انویریئنٹ | `assert` |
| جامد طور پر جانچا گیا موو | `-ownership` |
| ٹیسٹنگ کے دوران پکڑی گئی ریس | `-race` |

## مشقیں

1. تین شکلوں کے enum پر `match` لکھیں اور چوتھا ویریئنٹ شامل کریں - کمپائلر کی خرابی پڑھیں۔
2. ایسا جنرک فنکشن لکھیں جس کی `$else` شاخ `$compile_error` بلائے، اور اسے `bool` کے ساتھ instantiate کرنے کی کوشش کریں۔
3. زیادہ سے زیادہ نکالنے والے فنکشن میں `assert` شامل کریں، اور سمجھائیں کون سا ان پٹ اسے توڑے گا۔

## اگلا

[ضمیمہ A: کی ورڈز](appendix-a-keywords.md)
