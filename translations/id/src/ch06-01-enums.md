# Enum

Enum adalah tipe dengan sekumpulan nilai bernama yang tetap. Ia mengubah sekumpulan
konstanta menjadi tipe yang bisa diperiksa kompiler, sehingga fungsi yang menerima
`Color` tidak bisa diberi hari kerja. Setiap varian punya nilai integer di balik
layar, yang membuat enum murah, bisa di-hash dan mudah dikonversi.

## Mendeklarasikan enum

```v
enum Direction {
    up
    down
    left
    right
}

fn turn(d Direction) Direction {
    return match d {
        .up { .right }
        .right { .down }
        .down { .left }
        .left { .up }
    }
}

fn main() {
    mut steps := Direction.up
    println(steps)
    steps = turn(steps)
    println(steps)
    println(int(steps))
}
```
```output
up
right
3
```

Di dalam cabang `match`, `.up` berarti `Direction.up` - tipenya sudah
diketahui dari nilai yang di-match. Singkatan itu juga berlaku dalam assignment
ketika tipe target diketahui (`steps = .left`).

## Nilai dan konversi

Secara default varian pertama adalah `0` dan setiap varian berikutnya bertambah satu, jadi
enum bisa dikonversi ke `int`:

```v
enum HttpStatus {
    ok        = 200
    not_found = 404
    failure   = 500
}

fn main() {
    println(int(HttpStatus.ok))
    println(HttpStatus.not_found)
    println(int(HttpStatus.not_found))
}
```
```output
200
not_found
404
```

Setelah nilai eksplisit, penomorannya berlanjut dari sana:

```v
enum Code {
    a = -1
    b
    c = 10
    d
}

fn main() {
    println('${int(Code.a)} ${int(Code.b)} ${int(Code.c)} ${int(Code.d)}')
}
```
```output
-1 0 10 11
```

`b` adalah `0` (satu setelah `-1`) dan `d` adalah `11` (satu setelah `10`).

`E.from(n)` berjalan sebaliknya dan mengembalikan result, karena tidak setiap integer
adalah varian:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.from(1) or {
        println('bad value')
        return
    }
    println(c)
    fallback := Color.from(9) or { Color.red }
    println(fallback)
}
```
```output
green
red
```

`from` gagal dengan `invalid value` untuk angka di luar rentang.

## `str()` dan nama kustom

`str()` mengembalikan identifier varian sebagai string, dan `println` memakainya:

```v
enum Theme {
    light
    dark
}

fn main() {
    println(Theme.light)
    println(Theme.dark.str())
}
```
```output
light
dark
```

Mendefinisikan metode `str()` sendiri menggantikan default itu:

```v
enum Color {
    red
    green
    blue
}

fn (c Color) str() string {
    return match c {
        .red { 'RED' }
        .green { 'GREEN' }
        .blue { 'BLUE' }
    }
}

fn main() {
    println(Color.red)
    println('${Color.green}')
}
```
```output
RED
GREEN
```

## Tipe integer dasar

Secara default tipe dasarnya adalah `int`. `as` memilih yang lebih sempit, yang
memperkecil ukuran nilainya:

```v
enum Small as u8 {
    a
    b
    c
}

fn main() {
    println(sizeof(Small))
    println(int(Small.c))
    println(Small.b)
}
```
```output
1
2
b
```

## Enum flag

`@[flag]` membuat varian menjadi bit flag - nilai `1`, `2`, `4`, ... - sehingga bisa
dikombinasikan dengan `|` dan diuji dengan `&` atau `.has()`:

```v
@[flag]
enum Permission {
    read
    write
    exec
}

fn main() {
    p := Permission.read | Permission.exec
    println(p)
    println(p.has(.read))
    println(p.has(.write))
    println(int(p))
}
```
```output
Permission{.read | .exec}
true
false
5
```

Flag ideal untuk himpunan opsi yang berpindah sebagai satu integer.

## Enum sebagai key map

Enum bisa di-hash, jadi cocok sebagai key map - tabel status, atau label
per opsi:

```v
enum Theme {
    light
    dark
}

fn main() {
    labels := {
        Theme.light: 'Light'
        Theme.dark:  'Dark'
    }
    println(labels[Theme.dark])
    println(labels[Theme.light])
}
```
```output
Dark
Light
```

## Menyelam lebih dalam

### Nilai harus unik

Dua varian dengan nilai yang sama adalah compile error:

```v ignore
enum Dup {
    x = 1
    y = 1 // error: enum value `1` already exists
}
```

Kompiler menyarankan `@[_allow_multiple_values]` ketika duplikat memang
disengaja - misalnya alias untuk status yang sama - tetapi pakailah dengan hemat,
karena `str()` dan `from()` hanya bisa menamai salah satu dari duplikat itu.

### Hanya kesetaraan yang didefinisikan

`==` dan `!=` bekerja pada enum; perbandingan urutan tidak:

```v ignore
enum Color {
    red
    green
}

fn main() {
    println(Color.red < Color.green) // error: only `==` and `!=` are defined on `enum`
}
```

Konversi dengan `int()` ketika Anda perlu membandingkan atau melakukan aritmetika.

### Cast integer ke enum tidak aman

`E.from(n)` diperiksa; cast mentah tidak, dan V meminta Anda menyatakannya:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := unsafe { Color(2) }
    println(c)
}
```
```output
blue
```

### Match pada enum tidak diperiksa kelengkapannya

Berbeda dengan match pada tipe sum, match pada enum tidak harus mencakup setiap
varian. Jika nilainya tidak mengenai cabang mana pun, hasilnya tak terdefinisi - sering
nilai nol, kadang lebih buruk. Selalu cakup setiap varian, atau tambahkan `else`.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Dua varian dengan nilai sama | `` enum value `1` already exists `` | Beri masing-masing nilai unik, atau pilih `@[_allow_multiple_values]` |
| `Color.red < Color.green` | `` only `==` and `!=` are defined on `enum` `` | Bandingkan `int(a) < int(b)` |
| `Color(2)` tanpa `unsafe` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | Pakai `Color.from(2)` |
| `match` non-exhaustive pada enum | Tetap dikompilasi; nilai yang tidak cocok menghasilkan hasil tak terdefinisi | Daftarkan setiap varian atau tambahkan `else` |
| Mengira `str()` mengembalikan label kustom | Ia mengembalikan identifier kecuali Anda menimpanya | Definisikan `fn (e E) str() string` |

## Referensi

| Bentuk | Arti |
|---|---|
| `enum E { a b c }` | Varian dengan nilai `0`, `1`, `2` |
| `enum E { a = 10 b }` | Nilai eksplisit dan lanjutan |
| `enum E as u8` | Tipe integer dasar yang lebih sempit |
| `@[flag] enum E` | Bit flag: `1`, `2`, `4`, ... |
| `E.a` / `.a` | Varian terkualifikasi / singkatan |
| `int(e)` | Integer dasarnya |
| `e.str()` | Nama varian, atau hasil timpaan Anda |
| `E.from(n)` | `!E` dari sebuah integer |
| `unsafe { E(n) }` | Cast tak diperiksa dari integer |

## Latihan

1. Modelkan lampu lalu lintas sebagai enum dengan metode `next()` yang berputar merah, hijau, kuning.
2. Tulis enum untuk hari-hari dalam seminggu dengan metode `is_weekend() bool`.
3. Buat enum `@[flag]` untuk izin `read`, `write`, `exec`; kombinasikan dua dan uji masing-masing dengan `has()`.

## Berikutnya

[Tipe Sum](ch06-02-sum-types.md)
