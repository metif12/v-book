# الفصل 24: التحقق الشكلي و V

## In this chapter

- [The Idea](ch24-01-the-idea.md)
- [Types and Exhaustiveness](ch24-02-types-and-exhaustiveness.md)
- [Guards and Invariants](ch24-03-guards-and-invariants.md)
- [Designing for Verification](ch24-04-designing-for-verification.md)

## مرجع

| تريد | تمنحك V |
|---|---|
| خاصية لكل قيم enum | `match` مكتمل |
| لا انهيارات null | `?T` |
| أخطاء مُعالجة | `!T` |
| شرط مسبق وقت التصريف | `$if` + `$compile_error` |
| ثابت وقت التشغيل | `assert` |
| نقل مفحوص ساكناً | `-ownership` |
| سباق يُكشف أثناء الاختبار | `-race` |

## تمارين

1. اكتب `match` على enum بثلاثة أشكال وأضف متغيراً رابعاً - اقرأ خطأ المصرِّف.
2. اكتب دالة معممة يستدعي فرعها `$else` الدالة `$compile_error`، وحاول إنشاءها بـ `bool`.
3. أضف `assert` إلى دالة تحسب الحد الأقصى، واشرح أي مدخل سيكسره.

## التالي

[الملحق A: الكلمات المفتاحية](appendix-a-keywords.md)
