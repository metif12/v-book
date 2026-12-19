# الفصل 13: الميزات الوظيفية

V ليست لغة وظيفية، لكنها تستعير الأجزاء التي تجعل الكود
أقصر: الدوال قيم، ويمكن تمريرها إلى دوال أخرى، ويمكنها
حمل متغيرات من النطاق الذي كُتبت فيه.

## In this chapter

- [Functions as Values](ch13-01-functions-as-values.md)
- [Closures](ch13-02-closures.md)
- [Array Methods and Sorting](ch13-03-array-methods-and-sorting.md)
- [Function Types](ch13-04-function-types.md)

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| استخدام متغير خارجي دون سرده | خطأ تصريف: must be explicitly listed as inherited variable | اكتب `fn [x] () { ... }` |
| توقع أن يكتب الالتقاط عائداً | المتغير الخارجي لا يتغير | أعِد القيمة، أو التقط حاوية مشتركة |
| استدعاء `nums.reduce(...)` | دالة غير معروفة | استخدم حلقة |
| المقارن يأخذ `int` بدلاً من `&int` | عدم تطابق نوع | استخدم `fn (a &int, b &int) int` |

## مرجع

| الشكل | المعنى |
|---|---|
| `fn (int) int` | نوع دالة |
| `fn (x int) int { ... }` | دالة مجهولة |
| `fn [x, mut y] () { ... }` | إغلاق مع التقاطات |
| `arr.map(fn (x T) U { ... })` | حوّل كل عنصر |
| `arr.filter(fn (x T) bool { ... })` | أبقِ العناصر المطابقة |
| `arr.any(...)` / `arr.all(...)` | هل يطابق واحد / كلها |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | ترتيب مخصص |

## تمارين

1. اكتب `fn apply_all(xs []int, f fn (int) int) []int` تطبّق `f` على المصفوفة.
2. ابنِ إغلاق عدّاد واشرح لماذا لا يتغير المتغير الخارجي.
3. رتّب مصفوفة نصوص حسب الطول بـ `sort_with_compare`.

## التالي

[الفصل 14: التزامن](ch14-concurrency.md)
