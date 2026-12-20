# مرحباً، V!

برنامج أكثر إثارة للاهتمام قليلاً:

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
    println('${name} is a great language.')
}
```
```output
Hello, V!
V is a great language.
```

احفظه باسم `hello.v` وشغّله:

```bash
v run hello.v
```

```text
Hello, V!
V is a great language.
```

## استيفاء النصوص

`${expr}` داخل نص بعلامات اقتباس مفردة يقيّم التعبير ويحوّل
نتيجته إلى نص:

```v
fn main() {
    a := 42
    b := 3.14
    println('a = ${a}, b = ${b}')
    println('a + 10 = ${a + 10}')
}
```
```output
a = 42, b = 3.14
a + 10 = 52
```

أي تعبير يعمل، وليس الاسم فقط: الحساب، واستدعاء الدوال، والوصول إلى الحقول.

لمتغير عادي يمكن ترك الأقواس المعقوفة:

```v
fn main() {
    name := 'V'
    println('Hello, $name!')
    println('Hello, ${name.to_upper()}!')
}
```
```output
Hello, $name!
Hello, V!
```

`$name` اختصار لـ `${name}`؛ أي شيء أكثر تعقيداً يحتاج الأقواس.

## الاستيفاء يحوّل؛ `+` لا يحوّل

يشترط `+` أن يكون الطرفان من النوع نفسه، لذا لا يمكن لصق رقم بنص:

```v ignore
fn main() {
    n := 1
    println('n = ' + n) // does not compile: string + int
}
```

الاستيفاء هو الحل - فهو يحوّل أي شيء:

```v
fn main() {
    n := 1
    println('n = ${n}')
}
```
```output
n = 1
```

## المتغيرات

`:=` يعرّف متغيراً ويهيّئه. يُستنتج النوع:

```v
fn main() {
    name := 'V'
    version := 0.5
    is_awesome := true
    println('${name} v${version} is awesome: ${is_awesome}')
}
```
```output
V v0.5 is awesome: true
```

المتغيرات غير قابلة للتغيير افتراضياً - راجع
[المتغيرات والتغيير](ch03-01-variables.md) لمعرفة `mut`.

## الاستيفاء يستدعي `str()`

بالنسبة لـ struct، يستخدم `${value}` دالة `str()` الخاصة به إن وُجدت:

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 1, y: 2}
    println('point: ${p}')
}
```
```output
point: (1, 2)
```

هكذا تطبع الأنواع المخصصة نفسها بشكل جميل - راجع
[الدوال المرتبطة (Methods)](ch05-02-methods.md).

## التالي

[مرحباً، عالم!](ch01-04-by-example-hello-world.md)
