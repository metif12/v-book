# الفصل 11: الاختبار

إطار اختبار V مدمج: ملف `_test.v`، ودوال تبدأ بـ
`test_`، وأمر واحد. لا مشغّل اختبارات يُثبَّت، ولا مكتبة تأكيدات تختارها،
ولا بدائل اختبار توصّلها.

## شكل الاختبار

يعيش الاختبار في ملف ينتهي اسمه بـ `_test.v`، في دالة اسمها
يبدأ بـ `test_`:

```v ignore
// math_test.v
module main

fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

شغّل الملف، أو المجلد:

```bash
v math_test.v
v test .
```

ملف `_test.v` يُصرَّف كبرنامج بذاته، فلا يؤثر في البناء العادي أبداً.
`v test .` يمشي في شجرة المجلد ويشغّل كل
ملف `_test.v` تحتها.

## ماذا تطبع assert

`assert` يتحقق من أن تعبيره صحيح، وعندما يفشل يتوقف البرنامج. وتُطبع القيم على كل طرف من المقارنة، فتسمّي القيمة غير المتوقعة نفسها:

```v
fn parse_size(text string) int {
    assert text.len > 0, 'the size must not be empty'
    return text.int()
}

fn main() {
    println(parse_size('42'))
    println(parse_size('7'))
}
```
```output
42
7
```

هذا ينجح. تأكيد فاشل يبلّغ عن التعبير والقيمتين ورسالتك. بالنسبة لـ `assert i < 1, 'assertion failed for i: ${i}'` مع `i = 1`:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

الرسالة أي تعبير نصي، فيمكنها استيفاء متغير الحلقة.

## ملفات الاختبار بالتفصيل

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

## التعمق أكثر

**التأكيدات يمكن أن تستمر.** أثناء النماذج الأولية، تأكيد يتوقف يخفي
كل شيء بعد أول فشل. علّم الدالة بـ
`@[assert_continues]` فيطبع كل تأكيد فاشل وتستمر
الدالة:

```v
@[assert_continues]
fn check(values []int) {
    assert values.len > 2
    assert values[0] == 1
}

fn main() {
    check([1, 2, 3])
    println('all checks done')
}
```
```output
all checks done
```

التشغيل الفاشل يبلّغ عن كل تأكيد بدلاً من التوقف عند الأول:

```console
FAIL: fn main.check: assert values.len > 2
   left value: values.len = 2
  right value: 2
FAIL: fn main.check: assert values[0] == 0
   left value: values[0] = 1
  right value: 0
```

السمة تعمل في دوال الاختبار أيضاً: اختبار فاشل معها يبلّغ عن
كل تأكيد فاشل، لا الأول فقط.

**التأكيدات تختفي من بناءات الإنتاج.** كل `assert` يُزال عندما
يُصرَّف البرنامج بـ `-prod`. التأكيدات توثّق ثابتاً أثناء
التطوير؛ وهي ليست طبقة تحقق. البرنامج الذي يعتمد على
تأكيد لرفض مدخلات سيئة لا يملك ذلك الفحص في الإنتاج.

**`-stats` يعدّ التأكيدات لكل اختبار.** العدد في التقرير هو عدد
التأكيدات التي عملت في تلك الدالة، وهي طريقة سريعة لكشف اختبار
يعود مبكراً.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| الملف ليس باسم `_test.v` | يتجاهله `v test` | أعد تسميته إلى `name_test.v` |
| الدالة ليست باسم `test_` | لا تُشغَّل | أضف إليها البادئة `test_` |
| `v -assert continues` | خيار غير معروف | استخدم `@[assert_continues]` |
| الاعتماد على assert في الإنتاج | `-prod` يزيله | تحقق صراحةً |
| اختبار يعيد خطأً بالخطأ | يفشل الاختبار بـ "failed propagation" | عالجه، أو أكّد عليه |
| تأكيد بلا رسالة | يعرض التقرير التعبير فقط | أضف `, 'context ${x}'` |

## مرجع

| الشكل | المعنى |
|---|---|
| `_test.v` | اللاحقة التي تعلّم ملف اختبار |
| `fn test_name()` | دالة اختبار |
| `assert cond, 'message'` | افحص، أجهض عند الفشل |
| `@[assert_continues]` | أبلغ عن كل فشل واستمر |
| `testsuite_begin` / `testsuite_end` | تعمل قبل/بعد المجموعة |
| `testdata/` | مجلد تهيئات يتجاهله المشغّل |
| `@VEXE` | مسار مصرِّف V |
| `v test .` | شغّل كل اختبار تحت مجلد |
| `v test file_test.v` | شغّل ملف اختبار واحداً |
| `v -stats test .` | توقيت وعدد تأكيدات لكل اختبار |
| `v test . -run-only PAT` | شغّل الاختبارات المطابقة فقط |
| `-prod` | يزيل كل التأكيدات |

## تمارين

1. اكتب ملف `_test.v` لدالة كتبتها سابقاً، فيه اختبار
   لمسار النجاح واختبار لمسار الفشل.
2. علّم دالة اختبار بـ `@[assert_continues]`، أعطها ثلاثة تأكيدات كلها
   تفشل، واقرأ التقرير كله.
3. ابنِ برنامجاً بـ `-prod` يحتوي `assert` وتأكد أن التأكيد اختفى من الملف التنفيذي.
4. أضف مجلد `testdata/` بملف تهيئة، واقرأه من اختبار.
