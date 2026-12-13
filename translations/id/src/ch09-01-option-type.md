# Tipe Option

Option adalah nilai yang mungkin tidak ada: `?T` adalah `T` atau `none`. V tidak punya
`null`, jadi "tidak ada apa-apa di sini" adalah tipe yang wajib ditangani oleh kompiler.
Pencarian map yang meleset atau pencarian yang tidak menemukan apa pun mengembalikan option.

## Dasarnya

Fungsi yang mengembalikan `?T` mengembalikan nilai atau `none`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { -1 })
    println(half(7) or { -1 })
    println(half(10))
}
```
```output
5
-1
Option(5)
```

Blok `or` berjalan hanya ketika hasilnya `none`, dan ekspresi terakhirnya adalah
cadangannya. Mencetak option secara langsung menampilkan pembungkusnya: `Option(5)`.

## Membuat option

Ekspresi apa pun bisa diubah menjadi option dengan cast, dan beberapa operasi
standar sudah mengembalikannya - misalnya pencarian map:

```v
fn main() {
    a := ?int(42)
    b := ?int(none)
    println(a or { 0 })
    println(b or { 8080 })
    m := {
        'v': 1
    }
    println(m['v'] or { 0 })
    println(m['missing'] or { 0 })
}
```
```output
42
8080
1
0
```

Field struct juga bisa opsional, begitulah config menyatakan "belum diisi":

```v
struct Config {
mut:
    port ?int
}

fn main() {
    mut c := Config{}
    println(c.port or { 80 })
    c.port = 8080
    println(c.port or { 80 })
    c.port = none
    println(c.port or { 80 })
}
```
```output
80
8080
80
```

## Membuka nilai

Empat bentuk mencakup sebagian besar kode. Yang pertama adalah default:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { 0 })
    println(half(8) or { panic('no half') })
}
```
```output
5
4
```

Yang kedua meninggalkan fungsi - `or { return }` di `main`, `or { return none }`
di fungsi option lain:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn quarter(n int) ?int {
    h := half(n) or { return none }
    return h / 2
}

fn main() {
    println(quarter(8) or { -1 })
    println(quarter(7) or { -1 })
}
```
```output
2
-1
```

Yang ketiga adalah guard `if`, yang membuka nilai hanya di cabang suksesnya:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    if x := half(10) {
        println('half is ${x}')
    } else {
        println('no half')
    }
    if x := half(7) {
        println('half is ${x}')
    } else {
        println('no half')
    }
}
```
```output
half is 5
no half
```

Yang keempat meneruskan `none` ke pemanggil dengan `?`:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

`?` hanya diizinkan di fungsi yang sendiri mengembalikan option.

## Menyelam lebih dalam

**`or` harus menghasilkan tipe nilainya, atau keluar.** `x or { none }` adalah compile
error: bloknya harus menyediakan `int`, bukan `none`. Tulis `or { return none }`
ketika Anda ingin meneruskannya.

**Option bukan boolean.** `if x` di mana `x` adalah `?int` gagal dengan "non-bool
type `?int` used as if condition". Pakai `if x != none`, guard `if`, atau `or`.

**`if x != none` hanya membuka di dalam cabang.** Di luar, `x` kembali menjadi option:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    if x != none {
        println(x + 1)
    }
    println(x)
}
```
```output
6
Option(5)
```

Baris pertama mencetak `6`; baris kedua mencetak `Option(5)`, karena pemeriksaan itu
tidak mengubah variabelnya.

**`match` juga tidak membuka nilai.** Cabang `none` bekerja, tetapi cabang `else`
tetap menerima option-nya:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    match x {
        none { println('none') }
        else { println('some ${x}') }
    }
}
```
```output
some Option(5)
```

Ia mencetak `some Option(5)`. Utamakan `or` atau guard `if` ketika Anda ingin
nilai yang sudah dibuka.

**Option dibandingkan berdasarkan nilai.** `==` dan `!=` bekerja antara dua option bertipe
sama, dan terhadap `none`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    a := half(10)
    b := half(10)
    c := half(8)
    println(a == b)
    println(a == c)
    println(a == none)
}
```
```output
true
false
false
```

**`?` dan `!` tidak bisa saling ditukar.** `?` hanya meneruskan option; pada
pemanggilan result ia deprecated ("propagating a Result like an Option is
deprecated, use `r(n)!`"). `!` pada pemanggilan option adalah compile error.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `x := f()` padahal `f` mengembalikan `?T` | Compile error: pemanggilan harus punya blok `or` atau `?` | Tambahkan `or { ... }` atau teruskan |
| `if x` di mana `x` adalah `?int` | Compile error: tipe non-bool | `if x != none` atau guard `if` |
| `or { none }` | Compile error: bloknya harus menyediakan `T` | `or { return none }` |
| `f()!` pada fungsi option | Compile error: `!` meneruskan Result | `f()?` atau `or` |
| `r()?` pada fungsi result | Deprecation error | `r()!` |
| Memakai `x` sebagai `int` setelah `if x != none` | Ia tetap option | Jaga pemakaian di dalam cabang |
| Mengira `else` pada `match` membuka nilai | Ia tetap berisi option | Pakai `or` atau guard |

## Referensi

| Bentuk | Arti |
|---|---|
| `?T` | `T` atau `none` |
| `none` | Nilai yang tidak ada |
| `?int(x)` | Nilai option eksplisit |
| `x or { fallback }` | Buka, atau pakai cadangannya |
| `x or { return none }` | Buka, atau teruskan |
| `x or { panic('message') }` | Buka, atau batalkan |
| `x?` | Teruskan `none` (pemanggil mengembalikan `?T`) |
| `if x := f() { } else { }` | Buka di cabang sukses |
| `if x != none { }` | Periksa, terbuka di dalam cabang |
| `m[key]` | Pencarian map, sudah berupa option |
| `x == y`, `x == none` | Kesetaraan option |

## Latihan

1. Tulis `first_even(items []int) ?int` yang mengembalikan angka genap pertama, atau
   `none`. Panggil dengan default dan dengan penerusan `?`.
2. Beri struct sebuah field opsional. Baca dengan `or`, isi `none`, baca
   lagi, dan jelaskan kedua outputnya.
3. Panggil fungsi `?int` dari dalam fungsi `!int`. Baca error-nya, lalu
   perbaiki dengan blok `or` yang mengembalikan error.

## Berikutnya

[Tipe Result](ch09-02-result-type.md)
