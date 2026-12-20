# الفصل 5: Structs

الـ struct مجموعة مسمّاة من الحقول: نوع جديد واحد مبني من أنواع موجودة. بها
تموذج V نقطة أو مستخدماً أو إعداداً أو عقدة شجرة، وهي الشكل الذي
يأخذه معظم بيانات البرنامج. لا تملك V أصنافاً (classes) - الـ structs تحمل البيانات،
والدوال المرتبطة دوال معلقة على نوع - لذا يغطي هذا الفصل قصة الكائنات كاملة:
تعريف الـ structs، وإعطاؤها دوال مرتبطة، وتركيبها بالتضمين،
والتحكم في ما تستطيع الوحدات الأخرى رؤيته.

## الأساسيات

تعريف struct يسرد الحقول كأزواج `name type`، وحرفي struct يملؤها
بالاسم:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 10, y: 20}
    println('(${p.x}, ${p.y})')
    println(p)
}
```
```output
(10, 20)
Point{
    x: 10
    y: 20
}
```

تُقرأ الحقول بنقطة. يوجد أيضاً شكل موضعي، `Point{10, 20}`،
يتبع ترتيب التعريف - مفيد للأنواع القصيرة، ومحفوف بالمخاطر بمجرد
تغيّر الترتيب.

حقول الـ struct غير قابلة للتغيير افتراضياً، وكذلك المتغير الذي يحمل
الـ struct. تغيير حقل يتطلب `mut` في المكانين:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

`mut:` رأس قسم: كل حقل تحته قابل للتغيير على نسخة
`mut`. و`pub:` و`pub mut:` والأشكال المضمّنة مثل `pub mut d int` تتحكم
في الظهور ومغطاة في [محددات الوصول](ch05-04-access-modifiers.md).

## الدوال المرتبطة (Methods)

الدالة المرتبطة دالة معاملها الأول مستقبلها (receiver):

```v
struct Point {
    x int
    y int
}

fn (p Point) distance_sq() int {
    return p.x * p.x + p.y * p.y
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 3, y: 4}
    println(p.distance_sq())
    println(p)
}
```
```output
25
(3, 4)
```

المستقبل القيمي يعمل على نسخة؛ والمستقبل `mut` يستطيع تغيير الأصل.
`str()` خاصة: يستدعيها `println` واستيفاء النصوص، ولهذا
يُطبع `p` كـ `(3, 4)` بدلاً من تفريغ الحقول الافتراضي. التفاصيل، بما فيها
مستقبلات المؤشر، في [الدوال المرتبطة (Methods)](ch05-02-methods.md).

## Structs المضمنة

التضمين يضع struct داخل آخر دون اسم حقل. تُرفَع حقول النوع الداخلي
ودواله إلى الخارجي:

```v
struct Point {
    x int
    y int
}

struct Circle {
    Point
    radius f64
}

fn main() {
    c := Circle{
        Point: Point{x: 0, y: 0}
        radius: 5.0
    }
    println('(${c.x}, ${c.y}) r=${c.radius}')
}
```
```output
(0, 0) r=5.0
```

هذا تركيب، لا وراثة: لا يوجد إرسال افتراضي (virtual dispatch)، و
`Circle` ليست `Point`. راجع [Structs المضمنة](ch05-03-embedded-structs.md).

## محددات الوصول

الحقول خاصة بوحدتها افتراضياً. `pub` يجعل الحقل مقروءاً
من وحدات أخرى، و`pub mut` يجعله مقروءاً لكنه يبقى قابلاً للكتابة فقط
داخل الوحدة الأم:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com'
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

المصفوفة الكاملة، مع ظهور الدوال المرتبطة والتعريفات، في
[محددات الوصول](ch05-04-access-modifiers.md).

## التعمق أكثر: نسخ الـ struct سطحي

إسناد struct ينسخ حقوله. الحقول العددية تُنسخ نسخاً كاملاً، لكن
حقول المصفوفات والخرائط والنصوص رؤوس تشير إلى بيانات مشتركة، فالنسخة
تشارك تلك البيانات:

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
}
```
```output
1
[99, 2]
```

يبقى `h.inner.n` يساوي `1` (نُسخ الـ struct الداخلي)، بينما يتغير `h.items`
(مخزن المصفوفة مشترك). هذا هو الفرق نفسه بين القيمة والمرجع كما في
المتغيرات العادية، الموصوف في
[المتغيرات والتغيير](ch03-01-variables.md).

تقبل تعريفات الـ struct أيضاً سمات تغيّر كيفية بناء الحرفيات
أو كيفية تخطيط النوع. أكثرها شيوعاً `@[required]` (يجب ضبط حقل
في كل حرفي)، و`@[params]` (يمكن حذف وسيط struct أخير)، و`@[noinit]` (لا يمكن
بناء النوع خارج وحدته) و`@[packed]` (لا حشو بين الحقول، للتفاعل مع C). كل واحدة موضّحة في
[تعريف Structs](ch05-01-defining-structs.md).

## في هذا الفصل

| الصفحة | ما تغطيه |
|---|---|
| [تعريف Structs](ch05-01-defining-structs.md) | التعريفات، والحرفيات، والافتراضيات، وصيغة التحديث، والسمات |
| [الدوال المرتبطة (Methods)](ch05-02-methods.md) | المستقبلات، و`str()`، ومستقبلات المؤشر، والتسلسل |
| [Structs المضمنة](ch05-03-embedded-structs.md) | رفع الحقول والدوال، وتعارض الأسماء |
| [محددات الوصول](ch05-04-access-modifiers.md) | `pub`، و`mut`، و`pub mut`، وحدود الوحدات |
| [Struct Internals](ch05-06-struct-internals.md) | |

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `p.x = 5` على حقل معرّف `x int` | `` field `x` of struct `Point` is immutable `` | عرّف الحقل تحت `mut:` والمتغير `mut` |
| تغيير حقل عبر متغير غير `mut` | المتغير غير قابل للتغيير | اكتب `mut p := ...` |
| افتراض أن نسخ struct ينسخ المصفوفات عميقاً | النسختان تشاركان مخزن المصفوفة | استنسخ الحقل: `h2.items = h.items.clone()` |
| معاملة التضمين كأنه وراثة | لا تُقبل `Circle` حيث يُتوقع `Point` | مرّر `c.Point`، أو استخدم واجهة |
| حرفي موضعي بعد إعادة ترتيب الحقول | القيم تهبط في الحقول الخطأ، أو خطأ نوع | استخدم الحقول المسمّاة: `Point{x: 1, y: 2}` |

## تمارين

1. موذج `Book` بحقل `title` و`author` وحقل `tags []string`، ثم اطبعها بدالة `str()`.
2. أعطِ struct باسم `Counter` دالة `increment()` بمستقبل `mut` واستدعها ثلاث مرات.
3. ضمّن struct باسم `Timestamp` داخل `Note`، ثم استدعِ الدالة المرفوعة عبر `Note`.

## التالي

[الفصل 6: Enums وأنواع الجمع](ch06-enums-and-sum-types.md)
