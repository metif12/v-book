# الدوال

الدالة قطعة عمل مسمّاة: أعطها اسماً، والقيم التي تحتاجها
(المعاملات)، وما تعيده (نوع الإرجاع). لدى V دوال عادية
ودوال مرتبطة بالأنواع (methods) - تغطي هذه الصفحة الدوال العادية؛ أما الدوال المرتبطة فهي في
[Structs](ch05-structs.md).

## التعريف والاستدعاء

```v
fn add(a int, b int) int {
    return a + b
}

fn main() {
    result := add(2, 3)
    println(result)
}
```
```output
5
```

بقراءة التوقيع من اليسار إلى اليمين: `fn`، ثم الاسم، ثم المعاملات
كأزواج `name type`، ثم نوع الإرجاع. `main` خاصة: لا تأخذ
معاملات ولا تعيد شيئاً.

## المعاملات غير قابلة للتغيير

كأي متغير، المعامل للقراءة فقط ما لم يُعلن خلاف ذلك:

```v ignore
fn inc(x int) {
    x++ // error: `x` is immutable
}
```

`mut` مسموح فقط للمصفوفات والواجهات والخرائط والمؤشرات والـ structs.
بالنسبة لرقم، أعِد القيمة الجديدة بدلاً من ذلك:

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

عندما يكون الوسيط struct أو مصفوفة، يسمح `mut` للدالة بتغيير
قيمة المستدعي - وهذا مغطى في
[الملكية والذاكرة](ch04-ownership-and-memory.md).

## إرجاع القيم

يمكن للدالة ألا تعيد شيئاً، أو أن تعيد قيمة واحدة، أو عدة قيم:

```v
fn greet(name string) {
    println('Hello, ${name}!')
}

fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    greet('World')
    q, r := divmod(17, 5)
    println('quotient: ${q}, remainder: ${r}')
}
```
```output
Hello, World!
quotient: 3, remainder: 2
```

`(int, int)` زوج (tuple) من أنواع الإرجاع. في موقع الاستدعاء يمكنك فكّها كلها،
أو إسقاط واحدة بـ `_`:

```v
fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    q, _ := divmod(17, 5)
    println(q)
}
```
```output
3
```

`return` يوقف الدالة مبكراً أيضاً، وهذا غالباً أوضح من التداخل:

```v
fn sign(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n > 0 {
        return 'positive'
    }
    return 'zero'
}

fn main() {
    println(sign(-5))
    println(sign(0))
    println(sign(3))
}
```
```output
negative
zero
positive
```

## الدوال المتغيرة العدد (Variadic)

المعامل المكتوب `...T` يقبل أي عدد من الوسائط من النوع `T`، مربوطة
كمصفوفة:

```v
fn sum(nums ...int) int {
    mut total := 0
    for n in nums {
        total += n
    }
    return total
}

fn main() {
    println(sum(1, 2, 3))
    println(sum(10, 20))
}
```
```output
6
30
```

## الدوال مرفوعة

يمكن استدعاء دالة قبل السطر الذي تعرّفها فيه:

```v
fn main() {
    println(add(2, 3))
}

fn add(a int, b int) int {
    return a + b
}
```
```output
5
```

## الدوال كقيم

يُكتب نوع الدالة `fn (int) int` - المعاملات بين أقواس، ثم
نوع الإرجاع. هذا يجعل الدوال قابلة للتمرير كأي قيمة أخرى:

```v
fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn double(x int) int {
    return x * 2
}

fn main() {
    println(apply(double, 21))
    square := fn (x int) int {
        return x * x
    }
    println(apply(square, 7))
}
```
```output
42
49
```

الدوال المجهولة المكتوبة `fn (...) { ... }` مغطاة بعمق أكبر
في [الميزات الوظيفية](ch13-functional-features.md).

## الاستدعاء الذاتي (Recursion)

يمكن للدالة أن تستدعي نفسها؛ والحالة الأساسية توقفها:

```v
fn fact(n int) int {
    if n <= 1 {
        return 1
    }
    return n * fact(n - 1)
}

fn main() {
    println(fact(5))
}
```
```output
120
```

## دوال يمكن أن تفشل

نوع الإرجاع `?T` يعني "قيمة أو لا شيء"، و`!T` يعني "قيمة أو
خطأ". على المستدعي معالجة الفشل قبل استخدام القيمة:

```v ignore
fn parse_port(s string) !int {
    n := s.int()
    if n < 1 || n > 65535 {
        return error('not a port: ${s}')
    }
    return n
}
```

هذا موضوع [معالجة الأخطاء](ch09-error-handling.md).

## التعمق أكثر

- ليس للدوال قيم معاملات افتراضية، ولا يوجد في V تحميل زائد (overloading): كل
  اسم يُعرَّف مرة واحدة.
- كل ما يُعرَّف داخل دالة محلي عليها؛ ولا شيء يتسرب للخارج
  إلا عبر قيمة الإرجاع (أو معامل `mut`).
- `@[inline]` يطلب من المصرِّف تضمين دالة صغيرة - تلميح للمسارات
  الساخنة، مغطى في [الأداء](ch22-performance-and-benchmarking.md).

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `mut` على معامل `int` | خطأ تصريف: الوسائط القابلة للتغيير مسموحة فقط للمصفوفات والواجهات والخرائط والمؤشرات والـ structs أو أسمائها المستعارة | أعِد القيمة الجديدة |
| تغيير معامل | خطأ تصريف: إنه غير قابل للتغيير | عرّفه `mut` (structs/المصفوفات) أو أعِد قيمة |
| نسيان نوع الإرجاع | لا تستطيع الدالة إرجاع قيمة | أضف `int`، `string`، ... بعد المعاملات |
| دالتان بالاسم نفسه | خطأ تصريف | أعد تسمية واحدة |

## تمارين

1. اكتب `max(a int, b int) int` دون استخدام دالة مدمجة.
2. اكتب `count_vowels(s string) int`، ثم اطبعها لـ `'naïve'`.
3. اكتب `fib(n int) int` ذاتياً وقارن `fib(10)` بنسخة تكرارية.

## التالي

[التعليقات](ch03-04-comments.md)
