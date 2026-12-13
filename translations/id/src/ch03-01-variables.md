# Variabel dan Mutabilitas

Variabel adalah nama untuk sebuah nilai. V memberi Anda satu jenis variabel secara default: variabel immutable. Jika sebuah nama nanti harus menunjuk nilai baru, Anda menyatakannya dengan `mut`. Aturan tunggal itu - immutable kecuali ditandai - adalah kebiasaan yang diminta bahasa ini, dan kompiler menegakkannya.

## Dasarnya

`:=` mendeklarasikan variabel dan memberinya nilai pertama. Tipenya disimpulkan dari nilai itu:

```v
fn main() {
    name := 'V'
    println(name)
}
```
```output
V
```

`name` bertipe `string`, karena `'V'` adalah literal string.

## Immutable secara default

Mencoba mengubahnya adalah compile error:

```v ignore
fn main() {
    name := 'V'
    name = 'Go' // error: `name` is immutable, declare it with `mut` to make it mutable
}
```

Pesannya menyebut variabel dan perbaikannya. Tambahkan `mut` dan assignment diizinkan:

```v
fn main() {
    mut name := 'V'
    name = 'Go'
    println(name)
}
```
```output
Go
```

`mut` bukan tipe - `name` tetap `string`. Ia adalah izin yang diperiksa saat kompilasi, dan tidak memakan biaya saat runtime.

## Penghitung dan compound assignment

```v
fn main() {
    mut count := 0
    count = count + 1
    count++        // the same as count += 1
    count += 10
    println(count)
}
```
```output
12
```

## Deklarasi dan assignment berbeda

`:=` mendeklarasikan nama; `=` memberi nilai baru pada nama yang sudah ada. Mendeklarasikan nama yang sama dua kali adalah error, dan V juga tidak membiarkan blok dalam menutupi nama luar:

```v ignore
fn main() {
    x := 1
    x := 2 // error: redefinition of `x`
}
```

```v ignore
fn main() {
    x := 1
    if x > 0 {
        x := 2 // error: redefinition of `x`
    }
}
```

Gunakan nama lain, atau assign dengan `=`:

```v
fn main() {
    x := 1
    if x > 0 {
        y := 2
        println(y)
    }
    println(x)
}
```
```output
2
1
```

## Beberapa variabel sekaligus

`:=` dan `=` sama-sama bekerja pada beberapa nama, yang membuat pertukaran nilai cukup satu baris. Setiap nama yang akan berubah perlu `mut` sendiri:

```v
fn main() {
    mut a, mut b := 1, 2
    println('${a} ${b}')
    a, b = b, a
    println('${a} ${b}')
}
```
```output
1 2
2 1
```

## Membuang nilai

`_` adalah blank identifier: ia menerima nilai yang tidak Anda butuhkan, paling sering salah satu dari beberapa nilai kembalian.

```v
fn min_max(a int, b int) (int, int) {
    if a < b {
        return a, b
    }
    return b, a
}

fn main() {
    _, high := min_max(3, 7)
    println(high)
}
```
```output
7
```

## Inferensi dan konversi eksplisit

Literal punya tipe default: `42` adalah `int`, `3.14` adalah `f64`, `'hi'` adalah `string`, `true` adalah `bool`. V tidak pernah mengonversi antar tipe secara implisit - ketika Anda butuh tipe lain, konversi secara eksplisit:

```v
fn main() {
    a := 42        // int
    b := f64(a)    // explicit conversion
    c := int(3.9)  // 3: conversion truncates
    println('${a} ${b} ${c}')
}
```
```output
42 42.0 3
```

`int` adalah ukuran kata mesin: 8 byte pada build 64-bit, 4 byte pada build 32-bit. Lihat [Tipe Data](ch03-02-data-types.md) untuk semua tipe primitif.

## Konstanta

`const` menamai nilai yang tetap pada saat kompilasi. Konstanta dideklarasikan di luar fungsi dan tidak pernah mutable:

```v
const max_players = 8
const greeting = 'hello'

fn main() {
    println('${greeting}, up to ${max_players} players')
}
```
```output
hello, up to 8 players
```

## Menyelam lebih dalam: apa yang disimpan sebuah variabel

Assignment berperilaku berbeda untuk dua kelompok tipe:

- **Tipe nilai** - `int`, `f64`, `bool`, `rune`, struct, array berukuran tetap:
  `b := a` menyalin nilainya. Mengubah `b` tidak bisa mengubah `a`.
- **Tipe mirip referensi** - `string`, array, map, channel: variabelnya adalah
  header kecil yang menunjuk data bersama. `b := a` menyalin header, bukan
  datanya, jadi kedua nama melihat buffer yang sama. Gunakan `.clone()` untuk
  salinan yang independen.

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a          // the same buffer
    b[0] = 99
    println(a)          // [99, 2, 3]
    mut c := a.clone()  // an independent copy
    c[1] = 7
    println(a)          // [99, 2, 3]
    println(c)          // [99, 7, 3]
}
```
```output
[99, 2, 3]
[99, 2, 3]
[99, 7, 3]
```

Ini penting ketika array diberikan ke fungsi atau disimpan dalam struct. Gambaran lengkapnya, termasuk kapan V menyalin dan kapan berbagi, ada di [Bab 4: Kepemilikan dan Memori](ch04-ownership-and-memory.md).

Variabel yang tidak terpakai hanya memicu peringatan, tapi peringatan itu layak diperbaiki - biasanya ia berarti salah ketik:

```v
fn main() {
    unused := 1
}
```

Satu hal lagi yang mengejutkan orang dari bahasa lain: integer overflow membungkus diam-diam alih-alih panic. Nilai maksimum `i64` ditambah satu adalah nilai minimum `i64`.

## Kesalahan umum

| Kesalahan | Kata kompiler | Perbaikan |
|---|---|---|
| Assignment ke variabel non-`mut` | `` `x` is immutable, declare it with `mut` to make it mutable `` | Tulis `mut x := ...` |
| Mendeklarasikan nama dua kali | `` redefinition of `x` `` | Assign dengan `=`, atau pilih nama baru |
| Mencampur `int` dan `f64` | Error tipe tidak cocok | Konversi eksplisit: `f64(n)` |
| Mengira `:=` akan menetapkan ulang | `` redefinition of `x` `` | Gunakan `=` |

## Latihan

1. Deklarasikan `mut score := 10`, tambahkan 5, kalikan dua, lalu cetak.
2. Tukar dua angka dalam satu statement tanpa variabel ketiga.
3. Tebak apa yang dicetak `println(int(2.9))`, lalu periksa.

## Berikutnya

[Tipe Data](ch03-02-data-types.md)
