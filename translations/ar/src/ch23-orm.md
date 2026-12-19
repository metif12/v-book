# الفصل 23: ORM وقواعد البيانات

معظم البرامج تخزّن شيئاً في النهاية: مستخدماً، أو طلباً، أو ملاحظة. الجواب المعتاد
قاعدة بيانات علائقية، وتأتي V مع ORM (object-relational
mapping) يتيح كتابة الاستعلامات بـ V نفسها.

الـ ORM في **حالة alpha**: يعمل، لكن توقّع أن يتغير.

## In this chapter

- [Getting Started](ch23-01-getting-started.md)
- [Models and a Complete Example](ch23-02-models-and-a-complete-example.md)
- [Reading Results and Queries](ch23-03-reading-results-and-queries.md)

## التعمق أكثر

- يحوّل الـ ORM بلوكك إلى SQL وقت التصريف: اسم حقل غير
  موجود على الـ struct خطأ تصريف، لا خطأ وقت تشغيل.
- واجهة استدعاء الدوال القديمة (`orm.new_query`، `QueryBuilder`) مهملة و
  ستُزال بعد 2027-08-17؛ استخدم صيغة `sql db { ... }` للكود الجديد.
- المرجع وقائمة السائقين في `vlib/orm/` و `vlib/db/`.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `insert Customer{...} into Customer` | خطأ تصريف: ORM insert requires a variable | أسند الـ struct إلى متغير أولاً |
| لا حقل `id` أولاً | الجدول بلا مفتاح أساسي يمكن للـ ORM استخدامه | ابدأ بـ `id int @[primary; serial]` |
| نسيان `!` أو `or` | خطأ تصريف: الاستعلام يعيد نتيجة | أضف `!` أو `or { ... }` |
| معاملة `?string` كـ `string` | إنه option | فُكّها بـ `or { '' }` أو match |

## تمارين

1. موذج `Book` بعنوان ومؤلف وسنة، أدرج كتابين واختر الذين بعد 2000.
2. أضف حقلاً `?string` واطبع الصفوف التي تكون فيه `none`.
3. حدّث صفاً وأظهر التغيير باستعلام جديد.

## التالي

[الفصل 24: التحقق الشكلي و V](ch24-formal-verification.md)
