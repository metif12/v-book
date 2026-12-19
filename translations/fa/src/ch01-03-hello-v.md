# سلام، V!

یک برنامه کمی جالب‌تر:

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

آن را به عنوان `hello.v` ذخیره کنید و اجرا کنید:

```bash
v run hello.v
```

```text
Hello, V!
V is a great language.
```

## درون‌یابی رشته

`${expr}` داخل یک رشته با نقل‌قول تکی، عبارت را ارزیابی و نتیجه‌اش را به متن تبدیل می‌کند:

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

هر عبارتی کار می‌کند، نه فقط یک نام: حساب، فراخوانی تابع، دسترسی به فیلد.

برای یک متغیر ساده آکولادها را می‌توان حذف کرد:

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

`$name` کوتاه‌نوشت `${name}` است؛ هر چیز پیچیده‌تر به آکولاد نیاز دارد.

## درون‌یابی تبدیل می‌کند؛ `+` نه

`+` نیاز دارد هر دو طرف از یک نوع باشند، بنابراین یک عدد را نمی‌توان به یک رشته چسباند:

```v ignore
fn main() {
    n := 1
    println('n = ' + n) // does not compile: string + int
}
```

درون‌یابی راه‌حل است - هر چیزی را تبدیل می‌کند:

```v
fn main() {
    n := 1
    println('n = ${n}')
}
```
```output
n = 1
```

## متغیرها

`:=` یک متغیر تعریف و مقداردهی اولیه می‌کند. نوع استنتاج می‌شود:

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

متغیرها به‌طور پیش‌فرض غیرقابل تغییرند - برای `mut` به [متغیرها و تغییرپذیری](ch03-01-variables.md) مراجعه کنید.

## درون‌یابی `str()` را فراخوانی می‌کند

برای یک struct، `${value}` وقتی متد `str()` داشته باشد از آن استفاده می‌کند:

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

به این شکل انواع سفارشی خود را زیبا چاپ می‌کنند - به [متدها](ch05-02-methods.md) مراجعه کنید.

## بعدی

[فصل ۲: ساخت یک پروژه](ch02-building-a-project.md)
