# Metotlar

Bir metot, alıcısı olan bir fonksiyondur: çağrıldığı değer. Alıcı, adın önünde
parantez içinde yazılır:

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

`str()` özeldir: bir tip onu tanımladığında `println` ve string enterpolasyonu onu
çağırır, struct'ın ham alanları yerine `(10, 20)` olarak yazdırılmasının nedeni budur.

## Değer alıcıları bir kopya üzerinde çalışır

`mut` olmayan bir alıcı, değerin bir kopyasıdır. Metot onu okuyabilir ve onu
değiştirmek yalnızca kopyayı değiştirirdi:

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

`inc`'in bir `mut` alıcısı vardır: orijinali değiştirir ve değişken çağrı yerinde
`mut` bildirilmelidir. `peek` hiçbir şeyi değiştiremez.

## Pointer alıcıları

Alıcı olarak `&T` değer yerine adresi geçirir - yalnızca okumak isteyeceğiniz
büyük struct'lar için kullanışlıdır:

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

## Takma adlar üzerinde metotlar

Bir tip takma adının da metotları olabilir, bir ilkel tipe davranış eklemenin
yolu budur:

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

`f64(c)` dönüşümü gereklidir: bir takma ad ayrı bir tiptir ve V açıkça dönüştürür.

## Zincirleme

Bir değer döndüren metot zincirlenebilir:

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

## Derinlemesine

- Metotlar tipin ad alanında yaşar: `Point.str` ve `Vec.str` çakışmaz, ama aynı
  tip üzerinde bir adı farklı parametre tipleriyle aşırı yükleyemezsiniz.
- `mut` bir alıcı referansla geçirilir - `mut` fonksiyon argümanlarıyla aynı
  kural ([Fonksiyonlar](ch03-03-functions.md)).
- Interface metot kümeleri metotlardan oluşur, bu yüzden bir tip doğru metotlara
  sahip olarak bir interface'i "uygular" (bkz.
  [Gelişmiş Özellikler](ch17-advanced-features.md)).

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `mut` olmayan bir değerde `mut` metot çağırmak | Derleme hatası | Değişkeni `mut` bildirin |
| Değer alıcısının değiştireceğini beklemek | Bir kopyayı değiştirir | `mut` alıcı kullanın |
| Alıcısız `fn str() string` | Düz bir fonksiyondur, metot değil | `(p Point)` ekleyin |
| Alıcı tipini unutmak | Derleme hatası | Alıcıyı açıkça yazın |

## Alıştırmalar

1. Bir `Rectangle` struct'ına `area()` ve `scale(factor int)` metotları verin.
2. Bir `Money` struct'ında `str()` tanımlayın, böylece `12.50 USD` olarak yazdırsın.
3. Bir `Celsius` takma adı ve hem `fahrenheit()` hem `kelvin()` metotları ekleyin.

## Sonraki

[Gömülü Struct'lar](ch05-03-embedded-structs.md)
