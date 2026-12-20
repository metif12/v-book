# الدوال المرتبطة (Methods)

الدالة المرتبطة دالة لها مستقبل (receiver): القيمة التي تُستدعى عليها.
يُكتب المستقبل بين أقواس قبل الاسم:

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.str())
    println(p)
    println('p = ${p}')
}
```
```output
(10, 20)
(10, 20)
p = (10, 20)
```

`str()` خاصة: يستدعيها `println` واستيفاء النصوص عندما يعرّف نوعها،
ولهذا يُطبع الـ struct كـ `(10, 20)` بدلاً من حقوله
الخام.

## المستقبلات القيمية تعمل على نسخة

المستقبل بلا `mut` نسخة من القيمة. تستطيع الدالة قراءته، و
تغييره سيغيّر النسخة فقط:

```v
struct Counter {
mut:
    n int
}

fn (c Counter) peek() int {
    return c.n
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{n: 1}
    c.inc()
    println(c.peek())
    println(c.n)
}
```
```output
2
2
```

`inc` لها مستقبل `mut`: تغيّر الأصل، ويجب أن يكون المتغير
معلناً `mut` في موقع الاستدعاء. `peek` لا تستطيع تغيير شيء.

## مستقبلات المؤشر

`&T` كمستقبل يمرر العنوان بدلاً من القيمة - مفيد للـ structs الكبيرة
التي تريد قراءتها فقط:

```v
struct Point {
    x int
    y int
}

fn (p &Point) shifted(dx int) Point {
    return Point{x: p.x + dx, y: p.y}
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.shifted(5))
}
```
```output
Point{
    x: 15
    y: 20
}
```

## الدوال المرتبطة على الأسماء المستعارة

يمكن أن يكون للاسم المستعار لنوع دوال مرتبطة أيضاً، وهكذا تضيف سلوكاً إلى
نوع أولي:

```v
type Celsius = f64

fn (c Celsius) fahrenheit() f64 {
    return f64(c) * 9.0 / 5.0 + 32.0
}

fn main() {
    println(Celsius(100).fahrenheit())
}
```
```output
212.0
```

التحويل `f64(c)` ضروري: الاسم المستعار نوع مميز، وV تحوّل
صراحةً.

## التسلسل

الدالة المرتبطة التي تعيد قيمة يمكن تسلسلها:

```v
struct Vec {
    x int
    y int
}

fn (v Vec) add(o Vec) Vec {
    return Vec{x: v.x + o.x, y: v.y + o.y}
}

fn main() {
    a := Vec{x: 1, y: 2}
    b := Vec{x: 3, y: 4}
    println(a.add(b).add(a))
}
```
```output
Vec{
    x: 5
    y: 8
}
```

## التعمق أكثر

- الدوال المرتبطة تعيش في نطاق اسم النوع: `Point.str` و `Vec.str` لا
  تتعارضان، لكن لا يمكنك تحميل اسم واحد على النوع نفسه بأنواع
  معاملات مختلفة.
- المستقبل `mut` يُمرَّر بالمرجع - القاعدة نفسها لوسائط الدوال
  `mut` ([الدوال](ch03-03-functions.md)).
- مجموعات دوال الواجهة مكوّنة من دوال، لذا "ينفّذ" النوع
  واجهة بامتلاكه الدوال الصحيحة (راجع
  [الميزات المتقدمة](ch12-advanced-features.md)).

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| استدعاء دالة `mut` على قيمة غير `mut` | خطأ تصريف | عرّف المتغير `mut` |
| توقع أن المستقبل القيمي يغيّر | إنه يغيّر نسخة | استخدم مستقبلاً `mut` |
| `fn str() string` بلا مستقبل | إنها دالة عادية، ليست دالة مرتبطة | أضف `(p Point)` |
| نسيان نوع المستقبل | خطأ تصريف | اكتب المستقبل صراحةً |

## تمارين

1. أعطِ struct باسم `Rectangle` دالتي `area()` و `scale(factor int)`.
2. عرّف `str()` على struct باسم `Money` بحيث تُطبع كـ `12.50 USD`.
3. أضف اسماً مستعاراً `Celsius` والدالتين `fahrenheit()` و `kelvin()` معاً.

## التالي

[Structs المضمنة](ch05-03-embedded-structs.md)
