# ہیلو، V!

ایک قدرے زیادہ دلچسپ پروگرام:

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

اسے `hello.v` کے نام سے محفوظ کریں اور چلائیں:

```bash
v run hello.v
```

```text
Hello, V!
V is a great language.
```

## اسٹرنگ انٹرپولیشن

سنگل کوٹ والی اسٹرنگ کے اندر `${expr}` اظہار کا جائزہ لیتا ہے اور اس کے
نتیجے کو متن میں بدل دیتا ہے:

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

کوئی بھی اظہار چلتا ہے، صرف نام نہیں: حساب، فنکشن کالز، فیلڈ
رسائی۔

سادہ متغیر کے لیے بریسز چھوڑی جا سکتی ہیں:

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

`$name` دراصل `${name}` کا مخفف ہے؛ اس سے زیادہ پیچیدہ کسی چیز کے لیے بریسز درکار ہوتی ہیں۔

## انٹرپولیشن بدلتی ہے؛ `+` نہیں

`+` چاہتا ہے کہ دونوں اطراف ایک ہی ٹائپ کے ہوں، اس لیے کسی عدد کو اسٹرنگ سے جوڑا نہیں جا سکتا:

```v ignore
fn main() {
    n := 1
    println('n = ' + n) // does not compile: string + int
}
```

انٹرپولیشن اس کا حل ہے — یہ کسی بھی چیز کو بدل دیتی ہے:

```v
fn main() {
    n := 1
    println('n = ${n}')
}
```
```output
n = 1
```

## متغیرات

`:=` ایک متغیر کا اعلان کرتا ہے اور اسے ابتدائی قدر دیتا ہے۔ ٹائپ کا استنتاج ہوتا ہے:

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

متغیرات ڈیفالٹ طور پر غیر تبدیل پذیر ہوتے ہیں — `mut` کے لیے
[متغیرات اور تبدیلی پذیری](ch03-01-variables.md) دیکھیں۔

## انٹرپولیشن `str()` کو کال کرتی ہے

struct کے لیے، `${value}` اس کا `str()` میتھڈ استعمال کرتی ہے جب اس کے پاس ہو:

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

اسی طرح حسبِ منشا ٹائپس خود کو خوبصورتی سے پرنٹ کرتی ہیں — دیکھیں
[میتھڈز](ch05-02-methods.md)۔

## اگلا

[باب ۲: پروجیکٹ بنانا](ch02-building-a-project.md)
