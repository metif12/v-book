# Writing a Test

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
