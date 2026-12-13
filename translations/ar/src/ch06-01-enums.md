# Enums

الـ enum نوع له مجموعة ثابتة من القيم المسمّاة. يحوّل مجموعة
ثوابت إلى نوع يستطيع المصرِّف فحصه، فدالة تأخذ `Color`
لا يمكن أن تُعطى يوم أسبوع. لكل متغير قيمة صحيحة في
العمق، وهذا يجعل الـ enums رخيصة وقابلة للتجزئة وسهلة التحويل.

## تعريف enum

```v
enum Direction {
    up
    down
    left
    right
}

fn turn(d Direction) Direction {
    return match d {
        .up { .right }
        .right { .down }
        .down { .left }
        .left { .up }
    }
}

fn main() {
    mut steps := Direction.up
    println(steps)
    steps = turn(steps)
    println(steps)
    println(int(steps))
}
```
```output
up
right
3
```

داخل فرع `match`، `.up` تعني `Direction.up` - فالنوع معروف بالفعل
من القيمة المطابقة. يعمل الاختصار أيضاً في الإسنادات
عندما يكون النوع الهدف معروفاً (`steps = .left`).

## القيم والتحويل

افتراضياً أول متغير `0` وكل تالٍ يزيد واحداً، لذا يتحول
الـ enum إلى `int`:

```v
enum HttpStatus {
    ok        = 200
    not_found = 404
    failure   = 500
}

fn main() {
    println(int(HttpStatus.ok))
    println(HttpStatus.not_found)
    println(int(HttpStatus.not_found))
}
```
```output
200
not_found
404
```

بعد قيمة صريحة، يستمر الترقيم منها:

```v
enum Code {
    a = -1
    b
    c = 10
    d
}

fn main() {
    println('${int(Code.a)} ${int(Code.b)} ${int(Code.c)} ${int(Code.d)}')
}
```
```output
-1 0 10 11
```

`b` هو `0` (واحد بعد `-1`) و`d` هو `11` (واحد بعد `10`).

`E.from(n)` يسير في الاتجاه الآخر ويعيد نتيجة، لأن ليس كل عدد صحيح
متغيراً:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.from(1) or {
        println('bad value')
        return
    }
    println(c)
    fallback := Color.from(9) or { Color.red }
    println(fallback)
}
```
```output
green
red
```

يفشل `from` بـ `invalid value` لعدد خارج النطاق.

## `str()` والأسماء المخصصة

يعيد `str()` معرّف المتغير كنص، ويستخدمه `println`:

```v
enum Theme {
    light
    dark
}

fn main() {
    println(Theme.light)
    println(Theme.dark.str())
}
```
```output
light
dark
```

تعريف دالة `str()` خاصة بك يستبدل ذلك الافتراضي:

```v
enum Color {
    red
    green
    blue
}

fn (c Color) str() string {
    return match c {
        .red { 'RED' }
        .green { 'GREEN' }
        .blue { 'BLUE' }
    }
}

fn main() {
    println(Color.red)
    println('${Color.green}')
}
```
```output
RED
GREEN
```

## أنواع الأعداد الصحيحة الأساس

النوع الأساس افتراضياً `int`. و`as` يختار نوعاً أضيق، مما
يصغّر حجم القيمة:

```v
enum Small as u8 {
    a
    b
    c
}

fn main() {
    println(sizeof(Small))
    println(int(Small.c))
    println(Small.b)
}
```
```output
1
2
b
```

## Enums الأعلام

`@[flag]` يجعل المتغيرات أعلام بت - القيم `1`، و`2`، و`4`، ... - فتُدمج
بـ `|` وتُختبر بـ `&` أو `.has()`:

```v
@[flag]
enum Permission {
    read
    write
    exec
}

fn main() {
    p := Permission.read | Permission.exec
    println(p)
    println(p.has(.read))
    println(p.has(.write))
    println(int(p))
}
```
```output
Permission{.read | .exec}
true
false
5
```

الأعلام مثالية لمجموعات الخيارات التي تنتقل كعدد صحيح واحد.

## Enums كمفاتيح خرائط

الـ enums قابلة للتجزئة، لذا تعمل جيداً كمفاتيح خرائط - جدول حالات، أو
تسمية لكل خيار:

```v
enum Theme {
    light
    dark
}

fn main() {
    labels := {
        Theme.light: 'Light'
        Theme.dark:  'Dark'
    }
    println(labels[Theme.dark])
    println(labels[Theme.light])
}
```
```output
Dark
Light
```

## التعمق أكثر

### القيم يجب أن تكون فريدة

متغيران بالقيمة نفسها خطأ تصريف:

```v ignore
enum Dup {
    x = 1
    y = 1 // error: enum value `1` already exists
}
```

يقترح المصرِّف `@[_allow_multiple_values]` عندما تكون التكرارات
متعمدة - مثلاً أسماء بديلة للحالة نفسها - لكن استخدمه بحذر،
لأن `str()` و `from()` لا يستطيعان تسمية إلا واحداً من المكررين.

### المساواة وحدها معرّفة

`==` و `!=` يعملان على الـ enums؛ أما الترتيب فلا:

```v ignore
enum Color {
    red
    green
}

fn main() {
    println(Color.red < Color.green) // error: only `==` and `!=` are defined on `enum`
}
```

حوّل بـ `int()` عندما تحتاج المقارنة أو الحساب.

### تحويل عدد صحيح إلى enum غير آمن

`E.from(n)` مفحوص؛ أما التحويل الخام فليس كذلك، وV تطلب منك قول ذلك:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := unsafe { Color(2) }
    println(c)
}
```
```output
blue
```

### مطابقات enum لا تُفحص للاكتمال

خلافاً لمطابقة نوع جمع، مطابقة enum لا يجب أن تغطي كل
متغير. إذا لم تصب القيمة أي فرع، فالنتيجة غير معرّفة - غالباً القيمة
الصفرية، وأحياناً أسوأ. غطِّ دائماً كل متغير، أو أضف `else`.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| متغيران بالقيمة نفسها | `` enum value `1` already exists `` | أعطِ كل واحد قيمة فريدة، أو اسمح بـ `@[_allow_multiple_values]` |
| `Color.red < Color.green` | `` only `==` and `!=` are defined on `enum` `` | قارن `int(a) < int(b)` |
| `Color(2)` بلا `unsafe` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | استخدم `Color.from(2)` |
| `match` غير مكتمل على enum | يُصرَّف؛ القيم غير المطابقة تنتج نتيجة غير معرّفة | اسرد كل متغير أو أضف `else` |
| توقع أن `str()` يعيد تسمية مخصصة | يعيد المعرّف ما لم تتجاوزه | عرّف `fn (e E) str() string` |

## مرجع

| الشكل | المعنى |
|---|---|
| `enum E { a b c }` | متغيرات بقيم `0`، و`1`، و`2` |
| `enum E { a = 10 b }` | قيم صريحة ومستمرة |
| `enum E as u8` | نوع صحيح أساس أضيق |
| `@[flag] enum E` | أعلام بت: `1`، و`2`، و`4`، ... |
| `E.a` / `.a` | متغير مؤهّل / اختصار |
| `int(e)` | العدد الصحيح الأساس |
| `e.str()` | اسم المتغير، أو تجاوزك |
| `E.from(n)` | `!E` من عدد صحيح |
| `unsafe { E(n) }` | تحويل غير مفحوص من عدد صحيح |

## تمارين

1. موذج إشارة مرور كـ enum بدالة `next()` تدور عبر red وgreen وyellow.
2. اكتب enum لأيام الأسبوع بدالة `is_weekend() bool`.
3. أعطِ enum `@[flag]` للصلاحيات قيم `read` و `write` و `exec`؛ ادمج اثنين واختبر كل واحد بـ `has()`.

## التالي

[أنواع الجمع](ch06-02-sum-types.md)
