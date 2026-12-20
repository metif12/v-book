# Struct Internals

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

## Next

[Bab 6: Enum dan Tipe Sum](ch06-enums-and-sum-types.md)
