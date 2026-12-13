# نوع الخيار (Option)

الـ option قيمة قد تكون غائبة: `?T` إما `T` أو `none`. لا تملك V
`null`، لذا "لا يوجد شيء هنا" نوع يجبرك المصرِّف على معالجته.
البحث في خريطة لا يجد، أو بحث لا يجد شيئاً، يعيدان option.

## الأساسيات

دالة تعيد `?T` تعيد قيمة أو `none`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { -1 })
    println(half(7) or { -1 })
    println(half(10))
}
```
```output
5
-1
Option(5)
```

بلوك `or` يعمل فقط عندما تكون النتيجة `none`، وتعبيره الأخير هو
البديل. طباعة option مباشرة تُظهر غلافها: `Option(5)`.

## صنع option

أي تعبير يمكن تحويله إلى option بتحويل نوع، وعمليات قياسية عدة
تعيد واحدة بالفعل - البحث في خريطة، مثلاً:

```v
fn main() {
    a := ?int(42)
    b := ?int(none)
    println(a or { 0 })
    println(b or { 8080 })
    m := {
        'v': 1
    }
    println(m['v'] or { 0 })
    println(m['missing'] or { 0 })
}
```
```output
42
8080
1
0
```

يمكن أن يكون حقل struct اختيارياً أيضاً، وهكذا يعبّر إعداد عن "غير مضبوط":

```v
struct Config {
mut:
    port ?int
}

fn main() {
    mut c := Config{}
    println(c.port or { 80 })
    c.port = 8080
    println(c.port or { 80 })
    c.port = none
    println(c.port or { 80 })
}
```
```output
80
8080
80
```

## فك التغليف

أربعة أشكال تغطي معظم الكود. الأول بديل افتراضي:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { 0 })
    println(half(8) or { panic('no half') })
}
```
```output
5
4
```

الثاني يغادر الدالة - `or { return }` في `main`، و`or { return none }`
في دالة option أخرى:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn quarter(n int) ?int {
    h := half(n) or { return none }
    return h / 2
}

fn main() {
    println(quarter(8) or { -1 })
    println(quarter(7) or { -1 })
}
```
```output
2
-1
```

الثالث حارس `if`، الذي يفكّ فقط في فرع النجاح:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    if x := half(10) {
        println('half is ${x}')
    } else {
        println('no half')
    }
    if x := half(7) {
        println('half is ${x}')
    } else {
        println('no half')
    }
}
```
```output
half is 5
no half
```

الرابع يمرر `none` إلى المستدعي بـ `?`:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

`?` مسموح فقط في دالة تعيد option هي نفسها.

## التعمق أكثر

**`or` يجب أن ينتج نوع القيمة، أو يغادر.** `x or { none }` خطأ
تصريف: يجب أن يقدم البلوك `int`، لا `none`. اكتب `or { return none }`
عندما تريد التمرير.

**الـ option ليست قيمة منطقية.** `if x` حيث `x` من نوع `?int` يفشل بـ "non-bool
type `?int` used as if condition". استخدم `if x != none`، أو حارس `if`، أو `or`.

**`if x != none` يفكّ فقط داخل الفرع.** خارجه، يعود `x` option:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    if x != none {
        println(x + 1)
    }
    println(x)
}
```
```output
6
Option(5)
```

السطر الأول يطبع `6`؛ والثاني يطبع `Option(5)`، لأن الفحص لم
يغيّر المتغير.

**`match` لا يفكّ أيضاً.** فرع `none` يعمل، لكن فرع `else`
ما زال يستقبل option:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    match x {
        none { println('none') }
        else { println('some ${x}') }
    }
}
```
```output
some Option(5)
```

يطبع `some Option(5)`. فضّل `or` أو حارس `if` عندما تريد
القيمة المفكوكة.

**الـ Options تُقارن بالقيمة.** `==` و `!=` يعملان بين optionين من
النوع نفسه، ومقابل `none`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    a := half(10)
    b := half(10)
    c := half(8)
    println(a == b)
    println(a == c)
    println(a == none)
}
```
```output
true
false
false
```

**`?` و `!` غير قابلين للتبادل.** `?` يمرر option فقط؛ وعلى استدعاء
result يكون مهمَلاً ("propagating a Result like an Option is
deprecated, use `r(n)!`"). و`!` على استدعاء option خطأ تصريف.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `x := f()` عندما تعيد `f` النوع `?T` | خطأ تصريف: يجب أن يكون للاستدعاء بلوك `or` أو `?` | أضف `or { ... }` أو مرّره |
| `if x` حيث `x` من نوع `?int` | خطأ تصريف: نوع غير منطقي | `if x != none` أو حارس `if` |
| `or { none }` | خطأ تصريف: يجب أن يقدم البلوك `T` | `or { return none }` |
| `f()!` على دالة option | خطأ تصريف: `!` يمرر Results | `f()?` أو `or` |
| `r()?` على دالة result | خطأ إهمال | `r()!` |
| استخدام `x` كـ `int` بعد `if x != none` | ما زالت option | أبقِ الاستخدام داخل الفرع |
| افتراض أن `else` في `match` يفكّ | ما زال يحمل option | استخدم `or` أو حارساً |

## مرجع

| الشكل | المعنى |
|---|---|
| `?T` | `T` أو `none` |
| `none` | القيمة الغائبة |
| `?int(x)` | قيمة option صريحة |
| `x or { fallback }` | فُكّها، أو استخدم البديل |
| `x or { return none }` | فُكّها، أو مرّرها |
| `x or { panic('message') }` | فُكّها، أو أجهض |
| `x?` | مرّر `none` (المستدعي يعيد `?T`) |
| `if x := f() { } else { }` | فُكّها في فرع النجاح |
| `if x != none { }` | افحص، مفكوكة داخل الفرع |
| `m[key]` | بحث في خريطة، هو option بالفعل |
| `x == y`, `x == none` | مساواة options |

## تمارين

1. اكتب `first_even(items []int) ?int` تعيد أول عدد زوجي، أو
   `none`. استدعها ببديل افتراضي وبتمرير `?`.
2. أعطِ struct حقلاً اختيارياً. اقرأه بـ `or`، وأسند `none`، واقرأه
   مرة أخرى، واشرح المخرجين.
3. استدعِ دالة `?int` من داخل دالة `!int`. اقرأ الخطأ، ثم
   أصلحه ببلوك `or` يعيد خطأً.

## التالي

[نوع النتيجة (Result)](ch09-02-result-type.md)
