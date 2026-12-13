# أنواع الجمع

نوع الجمع نوع يحمل واحداً بالضبط من مجموعة ثابتة من الأنواع الأخرى. إنه
إجابة V عن "هذه القيمة إما دائرة أو مستطيل" دون اللجوء
إلى واجهة أو كتلة بلا نوع: يعرف المصرِّف كل
متغير ممكن، ويستطيع `match` معالجة كل واحد بالحقول الصحيحة.

## الأساسيات

عرّف نوع جمع بـ `type Name = A | B | C`:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    c := Circle{radius: 5.0}
    r := Rectangle{width: 10.0, height: 20.0}
    println(area(c))
    println(area(r))
}
```
```output
78.5
200.0
```

تمرير `Circle` حيث يُتوقع `Shape` يحوّل ضمنياً. داخل فرع
`Circle` يضيّق المصرِّف `s` إلى `Circle`، فيصبح `s.radius` قانونياً.
يمكن أن يكون التحويل صريحاً أيضاً: `Shape(c)`.

## `is` و `as`

`is` يختبر المتغير، وداخل `if` يضيّق النوع:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn describe(s Shape) string {
    if s is Circle {
        return 'circle with radius ${s.radius}'
    }
    return 'rectangle'
}

fn main() {
    println(describe(Circle{radius: 2.0}))
    println(describe(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
circle with radius 2.0
rectangle
```

`as` يحوّل قيمة جمع إلى متغير عندما تعرف أي متغير هو بالفعل:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    s := Shape(Circle{radius: 2.0})
    if s is Circle {
        c := s as Circle
        println(c.radius)
    }
}
```
```output
2.0
```

تحويل `as` على المتغير الخطأ توقف وقت التشغيل (panic)، لا خطأ تصريف.
يقرأ التوقف `as cast: cannot cast main.Rectangle to main.Circle`. فضّل
`match` أو فحص `is`.

## عدة متغيرات في فرع واحد

يمكن للفرع أن يسرد أكثر من نوع عندما تُعالج بالطريقة نفسها:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn kind(s Shape) string {
    return match s {
        Circle, Rectangle { 'shape' }
    }
}

fn main() {
    println(kind(Circle{radius: 1.0}))
    println(kind(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
shape
shape
```

الفرع لا يضيّق إلى متغير واحد، لذا لا يمكنك قراءة
حقول خاصة بمتغير داخله.

## الدوال المرتبطة على نوع جمع

تُعلق الدوال المرتبطة بنوع الجمع كأي نوع آخر، وكل واحدة تعمل match على
`self`:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn (s Shape) area() f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn (s Shape) str() string {
    return match s {
        Circle { 'circle(${s.radius})' }
        Rectangle { 'rect(${s.width}x${s.height})' }
    }
}

fn main() {
    shapes := [Shape(Circle{radius: 1.0}), Shape(Rectangle{width: 2.0, height: 3.0})]
    for s in shapes {
        println('${s} area=${s.area()}')
    }
}
```
```output
circle(1.0) area=3.14
rect(2.0x3.0) area=6.0
```

## الأنواع الأولية والمصفوفات كمتغيرات

لا يجب أن تكون المتغيرات structs - أي نوع يعمل، بما فيه الأنواع الأولية
والمصفوفات والمراجع:

```v
type Value = int | string | []int

fn show(v Value) string {
    return match v {
        int { 'int ${v}' }
        string { 'string ${v}' }
        []int { 'ints ${v}' }
    }
}

fn main() {
    println(show(1))
    println(show('hi'))
    println(show([1, 2]))
}
```
```output
int 1
string hi
ints [1, 2]
```

## التعمق أكثر

### المطابقات يجب أن تكون مكتملة

يجب أن يظهر كل متغير نوع جمع في `match`، وإلا رفضه المصرِّف:

```v ignore
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { s.radius } // error: match must be exhaustive (add `Rectangle` or `else`)
    }
}
```

بمجرد تغطية كل متغير، تصبح إضافة `else` خطأً بحد ذاتها: يقول المصرِّف
إن المطابقة مكتملة و`else` غير ضروري. استخدم `else` فقط ما دام
بعض المتغيرات غير معالجة فعلاً.

### المساواة والطباعة

تُقارن قيم الجمع بـ `==` و `!=` عندما تستطيع حمولاتها ذلك، وتُطبع كنوع
الجمع ملفوفاً حول المتغير:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    a := Shape(Circle{radius: 1.0})
    b := Shape(Circle{radius: 1.0})
    c := Shape(Rectangle{width: 1.0, height: 2.0})
    println(a == b)
    println(a == c)
    println(a)
}
```
```output
true
false
Shape(Circle{
    radius: 1.0
})
```

### تعريف `type` بنوع واحد هو نوع مميز

`type One = Circle` ليس اسماً مستعاراً: إنه نوع جديد مسمّى متغيره الوحيد
`Circle`، ويُطبع كـ `One(Circle{...})`.

### أنواع الجمع يمكن أن تحمل مراجع

يمكن أن يكون المتغير مرجعاً، وهذا يمنع بنية ذاتية من نسخ
أبنائها:

```v
type Node = &Leaf | &Branch

struct Leaf {
    value int
}

struct Branch {
    left  int
    right int
}

fn main() {
    l := &Leaf{value: 1}
    n := Node(l)
    println(n is &Leaf)
    println(match n {
        &Leaf { n.value }
        &Branch { n.left + n.right }
    })
}
```
```output
true
1
```

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| نسيان متغير في `match` | `` match must be exhaustive `` | أضف الفرع أو `else` |
| `else` مع تغطية كل المتغيرات | `` match expression is exhaustive, `else` is unnecessary `` | أزل `else` |
| `s.radius` دون تضييق | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | استخدم فرع `Circle` أو `if s is Circle` |
| `s as Circle` على `Rectangle` | توقف وقت التشغيل: `as cast: cannot cast ...` | افحص بـ `is` أولاً، أو استخدم `match` |
| إضافة `none` كمتغير | `` named sum type cannot have none as its variant `` | استخدم `?Shape` لنوع جمع اختياري |
| توقع الإرسال الديناميكي للواجهة | نوع الجمع مجموعة مغلقة من أنواع ملموسة | استخدم واجهة لتعدد أشكال مفتوح |

## مرجع

| الشكل | المعنى |
|---|---|
| `type S = A ...` | عرّف نوع جمع؛ المتغيرات مفصولة بـ `|` |
| `S(a)` | حوّل متغيراً إلى نوع الجمع |
| `match s { A { ... } B { ... } }` | عالج كل متغير، مضيّقاً |
| `s is A` | اختبر المتغير؛ يضيّق داخل `if` |
| `s as A` | حوّل إلى متغير؛ يتوقف عند الخطأ |

## تمارين

1. عرّف `type Expr = int | string`، ثم اكتب `describe(e Expr) string` بـ `match`.
2. أضف متغير `Square` إلى `Shape` ودالة `perimeter()` تعالج كل متغير.
3. استدعِ `as` على المتغير الخطأ مرة، اقرأ التوقف، ثم أعد كتابته بـ `is`.

## التالي

[مطابقة الأنماط](ch06-03-pattern-matching.md)
