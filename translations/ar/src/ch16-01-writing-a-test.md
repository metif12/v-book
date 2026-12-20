# كتابة اختبار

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

## أول اختبار لك

يعيش الاختبار في ملف ينتهي اسمه بـ `_test.v`، بجانب الكود الذي يختبره، وكل اختبار دالة يبدأ اسمها بـ `test_`:

```v
fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

شغّله من جذر المشروع:

```bash
v test .
```


## تشغيل الاختبارات

| الأمر | ما يشغّله |
|---|---|
| `v test .` | كل ملف `_test.v` تحت المجلد الحالي |
| `v test path/` | كل اختبار في شجرة ذلك المجلد |
| `v path/add_test.v` | ملف اختبار واحد مباشرة (كيف تعيد إنتاج فشل واحد) |


## قراءة فشل

عندما يفشل تأكيد، تُظهر V الملف والسطر والدالة والتعبير والطرفين:

```text
FAIL  [2/2] ... add_test.v
add_test.v:7: fn test_add
   > assert add(-1, 1) == 1
     Left value (len: 1): `0`
    Right value (len: 1): `1`
```

القيمة اليسرى هي ما أنتجه التعبير (`0`)؛ واليمنى هي ما توقعه الاختبار (`1`). الإصلاح إما في الكود أو في التوقع - هنا كان الاختبار خاطئاً: `-1 + 1` يساوي `0`.


## تشغيل ناجح

```text
---- Testing... ----------------------------------------------------------------
OK      76.210 ms .../add_test.v
--------------------------------------------------------------------------------
Summary for all V _test.v files: 1 passed, 1 total. Elapsed time: 794 ms, on 1 job.
```

تتغير الأزمنة في كل تشغيل؛ سطر الملخص - `1 passed, 1 total` - هو ما يهم.


## كيف تُوجد الاختبارات

- يجب أن ينتهي الملف بـ `_test.v`.
- يجب أن تبدأ الدالة بـ `test_` وألا تأخذ معاملات.
- ملفات الاختبار تنتمي إلى الوحدة نفسها كالكود المجاور لها، لذا يمكن استدعاء الدوال المساعدة مباشرة، دون استيرادات.


## التأكيدات

`assert` هو قلب الاختبار: يتحقق من تعبير ويوقف الاختبار
بتقرير عندما يكون خاطئاً.

```v
fn test_strings() {
    s := 'V book'
    assert s.contains('book')
    assert s.len == 6
}
```

أي شيء من نوع `bool` يمكن تأكيده: المقارنات، والعضوية (`x in arr`)، وفحوص النوع `is`، واستدعاءات الدوال التي تعيد `bool`.

