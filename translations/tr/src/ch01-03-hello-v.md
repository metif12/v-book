# Merhaba, V!

Biraz daha ilginç bir program:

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

`hello.v` olarak kaydedin ve çalıştırın:

```bash
v run hello.v
```

```text
Hello, V!
V is a great language.
```

## String enterpolasyonu

Tek tırnaklı bir string içindeki `${expr}` ifadeyi değerlendirir ve
sonucunu metne dönüştürür:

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

Sadece bir ad değil, herhangi bir ifade çalışır: aritmetik, fonksiyon çağrıları, alan
erişimi.

Düz bir değişken için süslü parantezler atlanabilir:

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

`$name`, `${name}`'in kısa yoludur; daha karmaşık her şey süslü parantezleri gerektirir.

## Enterpolasyon dönüştürür; `+` dönüştürmez

`+` iki tarafın da aynı tipte olmasını gerektirir, bu yüzden bir sayı bir
string'e yapıştırılamaz:

```v ignore
fn main() {
    n := 1
    println('n = ' + n) // does not compile: string + int
}
```

Enterpolasyon çözümdür - her şeyi dönüştürür:

```v
fn main() {
    n := 1
    println('n = ${n}')
}
```
```output
n = 1
```

## Değişkenler

`:=` bir değişken bildirir ve başlatır. Tip çıkarılır:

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

Değişkenler varsayılan olarak değişmezdir - `mut` için
[Değişkenler ve Değişkenlik](ch03-01-variables.md)'e bakın.

## Enterpolasyon `str()` çağırır

Bir struct için `${value}`, varsa `str()` metodunu kullanır:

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

Özel tiplerin kendilerini güzelce yazdırmasının yolu budur - bkz.
[Metotlar](ch05-02-methods.md).

## Sonraki

[Bölüm 2: Proje Oluşturma](ch02-building-a-project.md)
