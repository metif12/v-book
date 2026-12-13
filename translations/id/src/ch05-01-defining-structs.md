# Mendefinisikan Struct

Struct mengelompokkan nilai-nilai terkait di bawah satu nama. Itulah cara V membuat
tipe baru yang membawa data, dan itulah bentuk yang diambil sebagian besar data
sebuah program. Halaman ini membahas deklarasinya sendiri: field, literal, default,
sintaks update, dan atribut yang mengubah cara struct dibangun atau ditata.

## Dasarnya

Deklarasi mencantumkan field sebagai `name type`:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

Literal juga bisa posisional - nilainya mengikuti urutan deklarasi - dan
literal kosong mengisi setiap field yang tidak disebut dengan default-nya:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

Literal posisional ringkas, tetapi diam-diam rusak ketika sebuah field
diurutkan ulang atau disisipkan. Gunakan field bernama untuk apa pun yang lebih panjang
dari sepasang.

Field immutable secara default, bahkan melalui variabel `mut`. Untuk mengisi sebuah
field, field itu sendiri harus dideklarasikan di bawah `mut:` (atau dengan inline
`mut`), dan variabelnya harus `mut`:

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

## Nilai default

Default field ditulis dalam deklarasi dan berlaku setiap kali literal
tidak mengisi field itu:

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

Tanpa default, sebuah field mendapat nilai nol tipenya: `0`, `false`, `''`,
`[]int{}` dan seterusnya. Itulah sebabnya `Point{}` bisa dikompilasi meskipun tidak
menyebut field apa pun.

## Field wajib

`@[required]` menghapus kenyamanan itu: field harus diisi di setiap literal.

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## Literal bersarang

Field yang tipenya struct lain diisi dengan literal lain. Nama field dalam
ditulis di kiri, nilainya di kanan:

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt` menyelaraskan nama field sebuah literal, itulah sebabnya contoh-contoh
menampilkan titik dua dalam satu kolom.

## Sintaks update struct

`...u` menyalin setiap field `u` ke literal baru, lalu field yang dicantumkan
setelahnya menimpa apa yang ingin Anda ubah:

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

Ini pengganti V untuk argumen konstruktor opsional: struct sumber
menyediakan field yang membosankan, dan titik pemanggilan hanya menyebut yang berubah.

## Argumen struct di akhir

Struct yang ditandai `@[params]` bisa diberikan sebagai literal di akhir yang nama
dan kurung kurawalnya dihilangkan:

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

Tanpa `@[params]`, pemanggilan terakhir butuh setidaknya satu field:
`make_button(text: '')`. Begitulah V mendapatkan argumen bernama dan opsional
tanpa menambahkannya ke bahasanya.

## Literal referensi dan struct anonim

`&T{...}` membangun nilai struct dan menghasilkan referensi ke sana; akses field
terlihat sama:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

Struct tidak perlu nama ketika dipakai sekali, misalnya sebagai
parameter atau tipe field:

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

Mereka nyaman untuk bentuk sekali pakai; begitu bentuknya dipakai ulang, beri ia
nama.

## Mencetak dan membandingkan

`println` mencetak struct field demi field, dan dua struct bertipe sama
dibandingkan dengan `==`:

```v
struct Point {
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    b := Point{x: 1, y: 2}
    println(a)
    println(a == b)
    println(a == Point{x: 1, y: 3})
}
```
```output
Point{
    x: 1
    y: 2
}
true
false
```

Struct dengan metode `str()` mencetak melaluinya - lihat
[Metode](ch05-02-methods.md).

## Menyelam lebih dalam

### Assignment struct menyalin field-nya, bukan data di baliknya

Struct adalah tipe nilai: `b := a` menyalin setiap field. Untuk field skalar itu
salinan penuh, tetapi field array, map dan string adalah header yang menunjuk
data bersama, jadi salinannya menjadi alias buffer yang sama:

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
    println(h2.inner.n)
    println(h2.items)
}
```
```output
1
[99, 2]
99
[99, 2]
```

`h.inner.n` tetap `1`, tetapi `h.items` juga berubah. Clone field array ketika
salinannya harus independen: `h2.items = h.items.clone()`.

### Tata letak dan atribut

Field struct diberi padding untuk penyelarasan, yang biasanya memang Anda inginkan dan
kadang justru harus dihindari ketika struct menyeberang ke C:

```v
@[packed]
struct Packed {
    a u8
    b u32
}

struct Unpacked {
    a u8
    b u32
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Unpacked))
}
```
```output
5
8
```

`@[packed]` menghapus padding (`5` byte alih-alih `8` di sini). Pakai untuk
format biner dan C interop, di mana tata letak adalah bagian dari kontrak.

Field satu byte ditulis `u8`: `byte` bukan tipe di V saat ini, jadi
`b byte` gagal dengan error tipe tak dikenal.

Nama field boleh berupa kata kunci seperti `type` - ia diterima pada posisi
field:

```v
struct Employee {
    type string
    name string
}

fn main() {
    e := Employee{
        type: 'FTE'
        name: 'John'
    }
    println(e.type)
}
```
```output
FTE
```

### `@[noinit]`

`@[noinit]` pada struct memblokir setiap literal dari luar modulnya, jadi
satu-satunya cara mendapat nilai adalah fungsi factory. Begitulah sebuah library
menegakkan invarian selama konstruksi:

```v ignore
// in module sample
@[noinit]
pub struct Info {
pub:
    data string
}

pub fn new_info(data string) Info {
    return Info{data: data}
}

// in another module
import sample

fn main() {
    // info := sample.Info{data: 'x'} // error: declared with @[noinit]
    info := sample.new_info('x')
    println(info.data)
}
```

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `p.x = 5` pada field yang dideklarasikan `x int` | `` field `x` of struct `Point` is immutable `` | Deklarasikan field di bawah `mut:` dan variabelnya `mut` |
| Melewatkan field bertanda `@[required]` | `` field `Request.id` must be initialized `` | Isi di literal |
| Literal posisional setelah field diurutkan ulang | Nilai masuk ke field yang salah, atau type error | Pakai field bernama |
| Mengira salinan struct menyalin array secara dalam | Kedua salinan berbagi buffer array | Clone field-nya secara eksplisit |
| Memanggil fungsi `@[params]` tanpa field | Hanya berfungsi dengan `@[params]`; jika tidak `` expected 1 argument, but got 0 `` | Tambahkan atributnya atau berikan satu field |
| Menganggap `@[packed]` gratis | Tata letaknya persis ukuran field, tanpa padding penyelarasan | Pakai hanya untuk data yang sensitif tata letak |

## Referensi

| Bentuk | Arti |
|---|---|
| `T{field: value}` | Literal bernama |
| `T{value1, value2}` | Literal posisional, urutan deklarasi |
| `T{}` | Setiap field diisi default atau nilai nolnya |
| `&T{...}` | Referensi ke nilai struct; ekspresinya bertipe `&T` |
| `...other` | Salin setiap field `other`, lalu timpa |
| `@[required]` | Field harus diisi di setiap literal |
| `@[params]` | Argumen struct di akhir boleh dihilangkan |
| `@[noinit]` | Tidak ada literal di luar modul tempat ia dideklarasikan |
| `@[packed]` | Tanpa padding antar field |
| `struct { ... }` | Tipe struct anonim |

## Latihan

1. Modelkan persegi panjang dengan `width` dan `height`, beri default `1`, dan cetak dua instance yang berbeda di satu field.
2. Tulis `fn birthday(u User) User` memakai sintaks update, lalu cetak pengguna lama dan baru.
3. Tandai sebuah field `@[required]`, pastikan literal kosong gagal, lalu bangun yang valid.

## Berikutnya

[Metode](ch05-02-methods.md)
