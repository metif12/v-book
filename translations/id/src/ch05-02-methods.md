# Metode

Metode adalah fungsi dengan receiver: nilai yang dipanggil olehnya. Receiver
ditulis dalam kurung sebelum nama:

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

`str()` istimewa: `println` dan interpolasi string memanggilnya ketika sebuah tipe
mendefinisikannya, itulah sebabnya struct tercetak sebagai `(10, 20)` alih-alih
field mentahnya.

## Receiver nilai bekerja pada salinan

Receiver tanpa `mut` adalah salinan nilainya. Metode bisa membacanya, dan
mengubahnya hanya akan mengubah salinannya:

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

`inc` punya receiver `mut`: ia mengubah nilai aslinya, dan variabelnya harus
dideklarasikan `mut` di titik pemanggilan. `peek` tidak bisa mengubah apa pun.

## Receiver pointer

`&T` sebagai receiver meneruskan alamat alih-alih nilainya - berguna untuk struct
besar yang hanya ingin Anda baca:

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

## Metode pada alias

Alias tipe juga bisa punya metode, begitulah cara Anda menambahkan perilaku pada
tipe primitif:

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

Cast `f64(c)` diperlukan: alias adalah tipe yang berbeda, dan V mengonversi
secara eksplisit.

## Chaining

Metode yang mengembalikan nilai bisa dirantai:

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

## Menyelam lebih dalam

- Metode hidup di namespace tipenya: `Point.str` dan `Vec.str` tidak
  bentrok, tetapi Anda tidak bisa meng-overload satu nama pada tipe yang sama dengan
  tipe parameter berbeda.
- Receiver `mut` diteruskan sebagai referensi - aturan yang sama dengan argumen
  fungsi `mut` ([Fungsi](ch03-03-functions.md)).
- Himpunan metode interface terdiri dari metode, jadi sebuah tipe
  "mengimplementasikan" interface dengan memiliki metode yang tepat (lihat
  [Fitur Lanjutan](ch17-advanced-features.md)).

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Memanggil metode `mut` pada nilai non-`mut` | Compile error | Deklarasikan variabelnya `mut` |
| Mengharapkan receiver nilai bisa memutasi | Ia mengubah salinan | Pakai receiver `mut` |
| `fn str() string` tanpa receiver | Itu fungsi biasa, bukan metode | Tambahkan `(p Point)` |
| Lupa tipe receiver | Compile error | Tulis receiver-nya secara eksplisit |

## Latihan

1. Beri struct `Rectangle` metode `area()` dan `scale(factor int)`.
2. Definisikan `str()` pada struct `Money` agar tercetak sebagai `12.50 USD`.
3. Tambahkan alias `Celsius` dan kedua metode `fahrenheit()` dan `kelvin()`.

## Berikutnya

[Struct Tersemat](ch05-03-embedded-structs.md)
