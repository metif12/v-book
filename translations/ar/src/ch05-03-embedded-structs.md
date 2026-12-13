# Structs المضمنة

التضمين يضع struct داخل آخر دون اسم حقل. تُرفَع حقول الـ struct الداخلي
ودواله إلى الخارجي، وهكذا تعبّر V عن علاقات "يملك" (has a)
دون وراثة: `Circle` تملك `Point`
ونصف قطر، وتستطيع استخدام حقول النقطة مباشرة.

## تضمين قيمة

اكتب اسم النوع وحده في سطر داخل الـ struct الخارجي:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        Name: Name{
            first: 'Ada'
            last:  'Lovelace'
        }
        age:   36
    }
    // Promoted fields: they are read as if they were declared on Person.
    println('${p.first} ${p.last}, ${p.age}')
    println(p.Name.first)
}
```
```output
Ada Lovelace, 36
Ada
```

يحتفظ الحقل المضمّن باسم نوعه، لذا `p.Name.first` متاح دائماً
كالصيغة الصريحة. الرفع هو ما يسمح لك بكتابة `p.first`.

## تهيئة الحقول المرفوعة

يمكن للحرفي ضبط الأسماء المرفوعة مباشرة بدلاً من بناء الـ struct الداخلي
يدوياً:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        first: 'Ada'
        last:  'Lovelace'
        age:   36
    }
    println(p)
}
```
```output
Person{
    Name: Name{
        first: 'Ada'
        last: 'Lovelace'
    }
    age: 36
}
```

الأسلوبان صالحان؛ الصيغة الصريحة `Name: Name{...}` أوضح عندما
تتشارك عدة structs مضمّنة أسماء الحقول.

## التضمين من أجل الدوال المرتبطة

السبب الشائع للتضمين هو رفع الدوال. نوع صغير قابل لإعادة الاستخدام يأتي
بسلوكه معه:

```v
struct Timestamp {
    created_at i64
}

fn (t Timestamp) age_seconds(now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(note.age_seconds(160))
    println(note.text)
}
```
```output
60
buy milk
```

`Note` لها `text` الخاصة بها و`age_seconds` من `Timestamp`، دون
تعريف أي شيء.

## حل تعارض الأسماء

عندما يعرض نوعان مضمّنان الاسم نفسه، يصبح المرجع غامضاً و
يرفضه المصرِّف:

```v ignore
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.value) // error: ambiguous field `value`
}
```

الإصلاح هو أن تكون صريحاً عند الاستخدام:

```v
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.Alpha.value)
    println(o.Beta.value)
}
```
```output
from Alpha
from Beta
```

الحقل المعرّف على الـ struct الخارجي نفسه يفوز على حقل مضمّن واحد
بالاسم نفسه:

```v
struct Base {
    value string = 'base'
}

struct Outer {
    Base
    value string = 'outer'
}

fn main() {
    o := Outer{}
    println(o.value)
    println(o.Base.value)
}
```
```output
outer
base
```

## التعمق أكثر

### دالة خارجية تتجاوز دالة مرفوعة

إذا عرّف النوع الخارجي دالة بالاسم نفسه كدالة نوع مضمّن،
تفوز الخارجية للاستدعاءات المباشرة. وتبقى الدالة المضمّنة
قابلة للوصول عبر اسم الحقل:

```v
struct Base {
mut:
    n int
}

fn (mut b Base) bump() {
    b.n++
}

fn (b Base) describe() string {
    return 'Base(${b.n})'
}

struct Child {
    Base
    name string
}

fn (c Child) describe() string {
    return 'Child ${c.name} / ${c.Base.describe()}'
}

fn main() {
    mut c := Child{
        Base: Base{n: 1}
        name: 'x'
    }
    c.bump()
    println(c.n)
    println(c.describe())
    println(c.Base.describe())
}
```
```output
2
Child x / Base(2)
Base(2)
```

`c.bump()` هي الدالة المرفوعة، و`c.describe()` هي دالة `Child`، و
`c.Base.describe()` هي المضمّنة.

### عبر الوحدات، تُرفع الأعضاء المصدَّرة

تضمين struct `pub` من وحدة أخرى يرفع حقوله `pub`
ودواله `pub`، فيستطيع النوع الخارجي استخدامها كأنها خاصة به:

```v ignore
// in module geo
pub struct Name {
pub:
    first string
}

pub fn (n Name) full() string {
    return n.first
}

// in main
import geo

struct Person {
    geo.Name
    age int
}

fn main() {
    p := Person{
        Name: geo.Name{first: 'Ada'}
        age:  36
    }
    println(p.first)    // promoted pub field
    println(p.full())   // promoted pub method
}
```

### التضمين ليس وراثة

الـ struct المضمّن قيمة داخل struct، لا صنف أساس. لا يوجد
إرسال افتراضي (virtual dispatch): استدعاء دالة على قيمة مضمّنة يشغّل دالة
تلك القيمة الخاصة. ولا يمكن تمرير `Note` حيث يُتوقع `Timestamp` - مرّر
`note.Timestamp` بدلاً من ذلك:

```v
struct Timestamp {
    created_at i64
}

fn age(t Timestamp, now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(age(note.Timestamp, 160))
}
```
```output
60
```

إذا احتجت تعدد الأشكال (polymorphism) - دالة واحدة تقبل عدة أنواع - استخدم
واجهة أو نوع جمع بدلاً من ذلك؛ راجع
[الفصل 6](ch06-enums-and-sum-types.md).

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `o.value` مع حقلين مضمّنين باسم `value` | `` ambiguous field `value` `` | حدّد: `o.Alpha.value` |
| توقع أن الحقول المرفوعة نوع فرعي | `Note` ليست `Timestamp` | مرّر `note.Timestamp` |
| نسيان تهيئة الـ struct المضمّن | يأخذ قيمته الصفرية | اضبط `Name: Name{...}` أو الحقول المرفوعة |
| افتراض أن الدالة الخارجية تتجاوز افتراضياً | الدالة الخارجية تفوز بالاسم ببساطة | استدعِ `c.Base.describe()` للداخلية |

## مرجع

| الشكل | المعنى |
|---|---|
| `struct Outer { Inner }` | ضمّن `Inner` كقيمة |
| `Outer{Inner: Inner{...}}` | هيّئ القيمة المضمّنة صراحةً |
| `Outer{field: ...}` | هيّئ الحقول المرفوعة مباشرة |
| `o.field` | الوصول إلى حقل مرفوع |
| `o.Inner.field` | الوصول الصريح إلى حقل |
| `o.method()` | استدعاء دالة مرفوعة أو متجاوزة |
| `o.Inner.method()` | استدعاء دالة النوع المضمّن صراحةً |

## تمارين

1. ضمّن `Rect` داخل `Frame` وأظهر دالة مرفوعة على `Frame`.
2. اكتب structين يضمّنان `Timestamp` كليهما، واستدعِ `age_seconds` على كل واحد.
3. أنشئ تعارض أسماء متعمداً وأصلحه بأن تكون صريحاً في موقع الاستدعاء.

## التالي

[محددات الوصول](ch05-04-access-modifiers.md)
