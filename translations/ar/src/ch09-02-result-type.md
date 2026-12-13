# نوع النتيجة (Result)

الـ result قيمة قد تحمل فشلاً: `!T` إما `T` أو خطأ.
وخلافاً للاستثناء، الخطأ قيمة عادية تعود إلى المستدعي، فلا
شيء يفكّ المكدس ولا شيء يُرمى عبر كودك. المصرِّف يجعلك تنظر إليه.

## الأساسيات

دالة تعيد `!T` تعيد قيمة أو خطأ:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

بلوك `or` يعمل عند الفشل. هنا فرع الفشل يطبع ويعود، فيمكن
لمسار النجاح استخدام `n` مباشرة.

## قيمة الخطأ

داخل بلوك `or` يكون الفشل متاحاً كـ `err`، وهو `IError` برسالة
ورمز رقمي:

```v
fn fail() !int {
    return error_with_code('quota exceeded', 429)
}

fn main() {
    fail() or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
429: quota exceeded
```

`error('message')` ينشئ خطأً برمز 0؛ و`error_with_code` يضبط الاثنين.
الأخطاء القادمة من المكتبة القياسية تحمل رمزاً غالباً أيضاً - خطأ `os`
لملف غائب رمزه 2.

مسار فشل واقعي، بالرسالة التي أنتجها المحلل:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('4x') or {
        println('Failed to parse: ${err.msg()}')
        -1
    }
    println(n)
}
```
```output
Failed to parse: strconv.atoi: parsing "4x": invalid radix 10 character
-1
```

## معالجة فشل

يمكن لبلوك `or` إنتاج القيمة البديلة:

```v
import strconv

fn parse(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    println(parse('7') or { 0 })
    println(parse('x') or { -1 })
    x := parse('8') or { panic(err) }
    println(x)
}
```
```output
7
-1
8
```

يمكنه أيضاً مغادرة الدالة: `or { return err }` يمرر الفشل دون تغيير،
و`or { panic(err) }` يجهض.

حارس `if` يفكّ عند النجاح، وفرعه `else` يملك `err`:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn main() {
    if age := check_age(30) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
    if age := check_age(-1) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 30
bad: age cannot be negative
```

## التمرير

`!` بعد استدعاء يعيد الخطأ إلى مستدعيك:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age)!
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    println(enter(-1) or { 'denied' })
}
```
```output
welcome, 30
denied
```

`or { return err }` يفعل الشيء نفسه صراحةً، وهو الاصطلاح عندما
تحتاج تشغيل كود في المنتصف:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age) or { return err }
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    enter(-1) or { println('top: ${err.msg()}') }
}
```
```output
welcome, 30
top: age cannot be negative
```

## التعمق أكثر

**الـ result قد لا تحمل قيمة.** `!` وحدها تعني "قد يفشل، لا شيء عند
النجاح" - شكل التحقق أو الكتابة:

```v
fn check(ok bool) ! {
    if !ok {
        return error('check failed')
    }
}

fn main() {
    check(true) or { println('unreachable') }
    check(false) or { println('caught ${err.msg()}') }
}
```
```output
caught check failed
```

**الـ result قد تحمل عدة قيم.** `!(int, int)` زوج أو خطأ،
و`or` يقدم زوجاً:

```v
fn pair(s string) !(int, int) {
    parts := s.split('-')
    if parts.len != 2 {
        return error('need two parts')
    }
    return parts[0].int(), parts[1].int()
}

fn main() {
    a, b := pair('3-4') or { 0, 0 }
    println('${a} ${b}')
    c, d := pair('bad') or { -1, -1 }
    println('${c} ${d}')
}
```
```output
3 4
-1 -1
```

**`main` لا تستطيع إعادة result.** `fn main() !` خطأ تصريف: `main`
cannot return values. عالج الفشل داخل `main`.

**`?` و `!` غير قابلين للتبادل.** استخدام `?` على استدعاء result
مهمَل - يقول المصرِّف "propagating a Result like an Option is
deprecated, use `r(n)!`". واستخدام `!` على استدعاء option خطأ تصريف ("to
propagate a Result, the call must also return a Result type").

**القنوات يمكن أن تبلّغ عن فشل عند الإغلاق.** `ch.close(error('...'))` يخزّن
خطأً في القناة؛ وبعد استنزاف المخزن، قراءتها تشغّل بلوك `or`
بذلك الخطأ في `err`:

```v
fn main() {
    ch := chan int{cap: 1}
    ch <- 7
    ch.close(error('producer stopped'))
    println(<-ch or { -1 })
    x := <-ch or {
        println('err: ${err.msg()}')
        -2
    }
    println(x)
}
```
```output
7
err: producer stopped
-2
```

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `x := f()` عندما تعيد `f` النوع `!T` | خطأ تصريف: يجب أن يكون للاستدعاء بلوك `or` أو `!` | أضف `or { ... }` أو `!` |
| إسقاط نتيجة كعبارة | تحذير: يجب أن يكون لها بلوك `or` أو `!` | عالجها |
| `r()?` على Result | خطأ إهمال | `r()!` |
| `o()!` على Option | خطأ تصريف: يجب أن يعيد الاستدعاء Result | `o()?` أو `or` |
| `fn main() !` | خطأ تصريف: `main` cannot return values | عالج الخطأ في `main` |
| استخدام `err` خارج `or`/`else` | اسم غير معرّف | انقل الكود إلى البلوك |
| بلوك `or` بلا قيمة لاستدعاء `!T` | خطأ تصريف: يجب أن يقدم البلوك `T` | أعِد قيمة، أو `return`/`panic` |

## مرجع

| الشكل | المعنى |
|---|---|
| `!T` | `T` أو `IError` |
| `!` | قد يفشل، بلا قيمة نجاح |
| `error('message')` | خطأ برمز 0 |
| `error_with_code('message', code)` | خطأ برمز |
| `x or { fallback }` | فُكّها، أو استخدم البديل |
| `x or { return err }` | فُكّها، أو مرّرها |
| `x or { panic(err) }` | فُكّها، أو أجهض |
| `x!` | مرّر الخطأ (المستدعي يعيد `!T`) |
| `if x := f() { } else { }` | فُكّها؛ `err` متاحة في `else` |
| `err.msg()`, `err.code()` | رسالة الخطأ ورمزه |
| `!(A, B)` | result بعدة قيم |

## تمارين

1. اكتب `safe_div(a int, b int) !int` تعيد
   `error('division by zero')` عندما `b == 0`. عالجها مرة ببديل
   افتراضي ومرة بـ `return err`.
2. اكتب دالة `!(int, int)` وفكّكها في بلوك `or`.
3. افتح قناة، أغلقها بـ `error('stopped')`، واطبع الرسالة
   من بلوك `or` لاستقبال.

## التالي

[أخطاء مخصصة](ch09-03-custom-errors.md)
