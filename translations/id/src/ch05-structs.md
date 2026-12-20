# Bab 5: Struct

Struct adalah kelompok field yang bernama: satu tipe baru yang dibangun dari tipe yang sudah ada. Itulah cara V memodelkan sebuah titik, pengguna, konfigurasi atau simpul pohon, dan itulah bentuk yang diambil sebagian besar data sebuah program. V tidak punya class - struct menyimpan datanya, dan metode adalah fungsi yang dilekatkan pada sebuah tipe - jadi bab ini mencakup seluruh cerita objek: mendefinisikan struct, memberinya metode, menyusunnya dengan embedding, dan mengendalikan apa yang bisa dilihat modul lain.

## Dasarnya

Deklarasi struct mencantumkan field sebagai `name type`, dan literal struct mengisinya berdasarkan nama:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 10, y: 20}
    println('(${p.x}, ${p.y})')
    println(p)
}
```
```output
(10, 20)
Point{
    x: 10
    y: 20
}
```

Field dibaca dengan titik. Ada juga bentuk posisional, `Point{10, 20}`,
yang mengikuti urutan deklarasi - berguna untuk tipe pendek, berisiko begitu
urutannya berubah.

Field struct immutable secara default, begitu pula variabel yang menyimpan
struct-nya. Mengubah sebuah field membutuhkan `mut` di kedua tempat:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

`mut:` adalah header bagian: setiap field di bawahnya mutable pada instance
`mut`. `pub:`, `pub mut:` dan bentuk inline seperti `pub mut d int` mengendalikan
visibilitas dan dibahas di [Modifier Akses](ch05-04-access-modifiers.md).

## Metode

Metode adalah fungsi yang parameter pertamanya adalah receiver-nya:

```v
struct Point {
    x int
    y int
}

fn (p Point) distance_sq() int {
    return p.x * p.x + p.y * p.y
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 3, y: 4}
    println(p.distance_sq())
    println(p)
}
```
```output
25
(3, 4)
```

Receiver nilai bekerja pada salinan; receiver `mut` bisa mengubah aslinya.
`str()` istimewa: `println` dan interpolasi string memanggilnya, itulah sebabnya
`p` tercetak sebagai `(3, 4)` alih-alih dump field default. Detailnya, termasuk
receiver pointer, ada di [Metode](ch05-02-methods.md).

## Struct tersemat

Embedding menaruh sebuah struct di dalam struct lain tanpa nama field. Field dan
metode tipe dalamnya dipromosikan ke tipe luarnya:

```v
struct Point {
    x int
    y int
}

struct Circle {
    Point
    radius f64
}

fn main() {
    c := Circle{
        Point: Point{x: 0, y: 0}
        radius: 5.0
    }
    println('(${c.x}, ${c.y}) r=${c.radius}')
}
```
```output
(0, 0) r=5.0
```

Ini komposisi, bukan inheritance: tidak ada virtual dispatch, dan `Circle`
bukanlah `Point`. Lihat [Struct Tersemat](ch05-03-embedded-structs.md).

## Modifier akses

Field bersifat privat bagi modulnya secara default. `pub` membuat field bisa
dibaca dari modul lain, dan `pub mut` membuatnya bisa dibaca tetapi tetap hanya
bisa ditulis di dalam modul induknya:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com'
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

Matriks lengkapnya, ditambah visibilitas metode dan deklarasi, ada di
[Modifier Akses](ch05-04-access-modifiers.md).

## Menyelam lebih dalam: salinan struct bersifat dangkal

Assignment struct menyalin field-fieldnya. Field skalar disalin sepenuhnya, tetapi
field array, map dan string adalah header yang menunjuk data bersama, jadi salinannya
berbagi data itu:

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
}
```
```output
1
[99, 2]
```

`h.inner.n` tetap `1` (struct dalamnya disalin), sementara `h.items` berubah
(buffer array dibagi). Ini adalah pemisahan nilai-versus-referensi yang sama seperti
pada variabel biasa, dijelaskan di
[Variabel dan Mutabilitas](ch03-01-variables.md).

Deklarasi struct juga menerima atribut yang mengubah cara literal dibangun
atau cara tipe ditata. Yang paling umum adalah `@[required]` (field
harus diisi di setiap literal), `@[params]` (argumen struct di akhir boleh
dihilangkan), `@[noinit]` (tipe tidak bisa dikonstruksi di luar modulnya) dan
`@[packed]` (tanpa padding antar field, untuk C interop). Masing-masing
didemonstrasikan di [Mendefinisikan Struct](ch05-01-defining-structs.md).

## Di bab ini

| Halaman | Yang dibahas |
|---|---|
| [Mendefinisikan Struct](ch05-01-defining-structs.md) | Deklarasi, literal, default, sintaks update, atribut |
| [Metode](ch05-02-methods.md) | Receiver, `str()`, receiver pointer, chaining |
| [Struct Tersemat](ch05-03-embedded-structs.md) | Promosi field dan metode, benturan nama |
| [Modifier Akses](ch05-04-access-modifiers.md) | `pub`, `mut`, `pub mut`, batas modul |
| [Struct Internals](ch05-06-struct-internals.md) | |

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `p.x = 5` pada field yang dideklarasikan `x int` | `` field `x` of struct `Point` is immutable `` | Deklarasikan field di bawah `mut:` dan variabelnya `mut` |
| Mengubah field melalui variabel non-`mut` | Variabelnya immutable | Tulis `mut p := ...` |
| Mengira salinan struct menyalin array secara dalam | Kedua salinan berbagi buffer array | Clone field-nya: `h2.items = h.items.clone()` |
| Menganggap embedding sebagai inheritance | `Circle` tidak diterima di tempat `Point` diharapkan | Berikan `c.Point`, atau pakai interface |
| Literal posisional setelah field diurutkan ulang | Nilai masuk ke field yang salah, atau type error | Pakai field bernama: `Point{x: 1, y: 2}` |

## Latihan

1. Modelkan `Book` dengan `title`, `author` dan field `tags []string`, lalu cetak dengan metode `str()`.
2. Beri struct `Counter` metode `increment()` dengan receiver `mut` dan panggil tiga kali.
3. Sematkan struct `Timestamp` ke dalam `Note`, lalu panggil metode yang dipromosikan melalui `Note`.

## Berikutnya

[Bab 6: Enum dan Tipe Sum](ch06-enums-and-sum-types.md)
