# Bab 6: Enum dan Tipe Sum

Dua tipe untuk "salah satu dari sekumpulan hal yang tetap". Enum adalah salah satu dari sekumpulan
konstanta bernama yang tetap - sebuah warna, status, arah. Tipe sum adalah salah satu dari
sekumpulan *tipe* yang tetap - bentuk yang berupa lingkaran atau persegi panjang, nilai
yang berupa int atau string. Keduanya bertipe diperiksa, dan keduanya berpasangan
alami dengan `match`, konstruksi pattern matching V.

## Enum

Enum mendeklarasikan sekumpulan varian. Setiap varian punya nilai integer, dan
kompiler memeriksa bahwa nilai bertipe enum itu adalah salah satunya:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.blue
    println(c)
    println(int(c))
    match c {
        .red { println('warm') }
        .green { println('cool') }
        .blue { println('cool') }
    }
}
```
```output
blue
2
cool
```

Di dalam cabang `match`, `.red` adalah singkatan dari `Color.red`. Enum juga bisa
membawa nilai eksplisit (`ok = 200`), memakai basis integer yang lebih sempit
(`enum Code as u8`), berperan sebagai bit flag dengan `@[flag]`, dan dikonversi ke dan dari
`int`. Semua itu ada di [Enum](ch06-01-enums.md).

## Tipe sum

Tipe sum menamai gabungan tipe yang sudah ada:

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
    println(area(Circle{radius: 5.0}))
    println(area(Rectangle{width: 10.0, height: 20.0}))
}
```
```output
78.5
200.0
```

Di dalam cabang `Circle`, kompiler tahu `s` adalah `Circle`, jadi
`s.radius` sah. Penyempitan itulah intinya: match menangani setiap
varian, dan setiap cabang melihat tipe yang tepat. Cerita lengkapnya, termasuk pemeriksaan `is`
dan cast `as`, ada di [Tipe Sum](ch06-02-sum-types.md).

## Pattern matching

`match` membandingkan sebuah nilai dengan cabang-cabang dan menjalankan yang pertama cocok. Ia
juga sebuah ekspresi, jadi bisa menghasilkan nilai:

```v
fn describe(x ?int) string {
    if v := x {
        return 'value: ${v}'
    }
    return 'no value'
}

fn main() {
    println(describe(42))
    println(describe(none))
}
```
```output
value: 42
no value
```

`if v := x` membuka optional hanya ketika ia punya nilai - salah satu dari beberapa
bentuk pola yang dibahas di [Pattern Matching](ch06-03-pattern-matching.md).

## Menyelam lebih dalam: kelengkapan tidak seragam

Match pada tipe sum harus mencakup setiap varian, atau kompiler menolaknya. Match
pada enum *tidak* diperiksa dengan cara yang sama: melewatkan satu varian tetap dikompilasi,
dan nilai yang tidak cocok jatuh ke hasil tak terdefinisi. Selalu daftarkan
setiap varian enum, atau tambahkan `else`. Asimetri ini mudah terlewat dan layak
diingat; ia didemonstrasikan di
[Pattern Matching](ch06-03-pattern-matching.md).

## Di bab ini

| Halaman | Yang dibahas |
|---|---|
| [Enum](ch06-01-enums.md) | Varian, nilai, `from`, flag, tipe dasar |
| [Tipe Sum](ch06-02-sum-types.md) | Gabungan tipe, `is`, `as`, metode, kelengkapan |
| [Pattern Matching](ch06-03-pattern-matching.md) | Bentuk `match`, range, option, guard melalui `match true` |
| [Struct, Enum dan Match](ch06-04-by-example-structs-and-enums.md) | |

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `match` pada enum tanpa `else` dan melewatkan satu varian | Tetap dikompilasi; nilai yang tidak cocok menghasilkan hasil tak terdefinisi | Cakup setiap varian atau tambahkan `else` |
| `match` pada tipe sum tanpa `else` dan melewatkan satu varian | `` match must be exhaustive `` | Tambahkan cabangnya, atau `else` |
| `s.radius` di luar cabang `Circle` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | Sempitkan dulu dengan `match` atau `is` |
| `Color(2)` cast dari int | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | Pakai `Color.from(2)` |
| `match` pada option terhadap sebuah nilai | `` only checks against none `` | Buka dulu: `if v := x { ... }` |

## Latihan

1. Modelkan lampu lalu lintas sebagai enum dengan metode `next()`, dan match padanya.
2. Definisikan `type Expr = int | string` dan tulis `describe(e Expr) string`.
3. Tulis match pada enum yang melewatkan satu varian, lalu tambahkan `else` dan jelaskan bedanya.

## Berikutnya

[Bab 7: Modul dan Paket](ch07-modules-and-packages.md)
