# ملفات الاختبار وتشغيل الاختبارات

ملف الاختبار يعلن عادةً الوحدة نفسها كالكود الذي يختبره، فيستطيع
استدعاء الدوال الخاصة:

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

دالتان تعملان حول المجموعة كلها: `testsuite_begin` قبل أول
اختبار و`testsuite_end` بعد الأخير - المكان المناسب لفتح تهيئة مشتركة وإغلاقها مجدداً.

يمكن لدالة اختبار أن تعيد خطأً. إذا انتشر الخطأ خارج
الدالة، يفشل الاختبار، وهذا يمكّن من اختبار مسار الفشل
دون التأكيد على نوع الخطأ:

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

مجلد باسم `testdata` بجانب ملفات `_test.v` يتجاهله مشغّل
الاختبارات، فيمكنه حمل التهيئات: ملفات نصية تُحلَّل، ومصادر V معطوبة عمداً، وأي شيء آخر يحتاج الاختبار قراءته. `@VEXE` يحمل
مسار المصرِّف، فيستطيع الاختبار تحديد سلسلة الأدوات التي يعمل تحتها:

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## تشغيل مجموعة فرعية

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only` يأخذ قائمة مفصولة بفواصل من أنماط glob. بدون حرف بدل
يطابق النمط اسم اختبار تماماً؛ و`test_add*` يطابق `test_add` و
`test_add_negative`. وملف `_test.v` بلا دالة مطابقة يُتخطى
بالكامل.

`-stats` يبلّغ عن كل اختبار باسمه ووقته وعدد التأكيدات التي أجراها:

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```
