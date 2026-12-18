# Tipe Data

V bertipe statis: setiap nilai punya tipe yang diketahui kompiler sebelum program
berjalan. Tipe menentukan apa yang muat dalam sebuah variabel, apa arti sebuah
operasi, dan kesalahan mana yang tertangkap saat kompilasi alih-alih di produksi.

## Tipe primitif

| Tipe | Ukuran (byte) | Rentang atau arti |
|---|---|---|
| `i8` | 1 | -128 to 127 |
| `i16` | 2 | -32,768 to 32,767 |
| `i32` | 4 | -2^31 to 2^31-1 |
| `i64` | 8 | -2^63 to 2^63-1 |
| `int` | kata platform | 8 byte pada 64-bit, 4 pada 32-bit |
| `u8` | 1 | 0 to 255 |
| `u16` | 2 | 0 to 65,535 |
| `u32` | 4 | 0 to 2^32-1 |
| `u64` | 8 | 0 to 2^64-1 |
| `f32` | 4 | floating point 32-bit |
| `f64` | 8 | floating point 64-bit |
| `bool` | 1 | `true` atau `false` |
| `rune` | 4 | satu code point Unicode (`u32`) |
| `string` | header | teks UTF-8 |

`i128` dan `u128` juga ada untuk integer 128-bit.

Kode V lama memakai `byte`; tipe itu sudah dihapus. Tulis `u8`.

`isize` dan `usize` adalah nama lama untuk `int` dan `uint`; V saat ini
mendeprekasinya. Ingat bahwa `int` mengikuti lebar pointer target - gunakan
`i64`/`i32` (atau `u64`/`u32`) ketika ukurannya tidak boleh bergantung pada target.

## Integer

```v
fn main() {
    small := i8(127)
    big := i64(9000000000)
    unsigned := u8(255)
    println('${small} ${big} ${unsigned}')
}
```
```output
127 9000000000 255
```

Literal sendirian bertipe `int`. Konversi dengan `T(value)` ketika Anda butuh
lebar lain:

```v
fn main() {
    n := 42
    wide := i64(n)
    narrow := u8(255)
    println('${n} ${wide} ${narrow}')
}
```
```output
42 42 255
```

## Aritmetika integer

`/` antar integer membuang sisanya; `%` mengembalikannya:

```v
fn main() {
    println(7 / 2)
    println(7 % 2)
}
```
```output
3
1
```

Overflow membungkus diam-diam - tidak ada panic:

```v
fn main() {
    x := i64(9223372036854775807)
    println(x + 1)
}
```
```output
-9223372036854775808
```

Itu adalah nilai minimum `i64`. Periksa rentang Anda sebelum melakukan aritmetika
pada nilai yang bisa bertumbuh.

## Float

`f64` adalah tipe floating default; `f32` memangkas separuh memori dengan presisi
yang lebih rendah.

```v
fn main() {
    pi := 3.14159
    radius := 2.0
    println(pi * radius * radius)
    println(f64(1) / 3)
}
```
```output
12.56636
0.3333333333333333
```

Floating point adalah aproksimasi - jangan pernah membandingkan dua float dengan `==`.

## Boolean

```v
fn main() {
    ready := true
    println(!ready)
    println(ready && false)
    println(ready || false)
}
```
```output
false
false
true
```

`&&` dan `||` melakukan short-circuit: sisi kanan tidak dievaluasi ketika sisi
kiri sudah menentukan hasilnya.

## String

`string` adalah urutan byte UTF-8. Ia immutable, dan mengetahui panjangnya
sendiri:

```v
fn main() {
    s := 'héllo'
    println(s.len)      // bytes, not characters
    println(s[0])       // 104: indexing gives a byte (u8)
    println(s.runes())  // the code points
}
```
```output
6
104
[`h`, `é`, `l`, `l`, `o`]
```

`é` adalah satu karakter tetapi dua byte, itulah sebabnya `len` bernilai 6 dan
`runes()` punya 5 entri. Gunakan `.runes()` ketika Anda peduli pada karakter.

Bangun string dengan `+`, dan tambahkan dengan `+=` ketika variabelnya `mut`:

```v
fn main() {
    name := 'V'
    mut s := 'hello, ' + name
    s += '!'
    println(s)
    println('1 + 1 = ${1 + 1}')
}
```
```output
hello, V!
1 + 1 = 2
```

Interpolasi `${...}` bekerja di dalam string berkutip tunggal dan menjalankan
ekspresi apa pun.

## Rune

`rune` adalah satu code point Unicode, ditulis dengan backtick:

```v
fn main() {
    r := `A`
    println(r)
    println(int(r))
}
```
```output
A
65
```

## Konversi selalu eksplisit

V tidak pernah mengonversi tipe di belakang layar:

```v ignore
fn main() {
    a := 1
    b := 2.0
    println(a + b) // does not compile: int and f64 do not mix
}
```

Tulis konversi yang Anda maksud:

```v
fn main() {
    println(int(3.9))   // 3: truncates
    println(f64(7) / 2) // 3.5
    println(u8(200))
}
```
```output
3
3.5
200
```

## Tipe komposit

Tipe primitif adalah daunnya; bab-bab berikutnya menambahkan wadahnya:
[array, map dan string](ch08-collections.md), [struct](ch05-structs.md),
[enum dan tipe sum](ch06-enums-and-sum-types.md).

```v
fn main() {
    numbers := [1, 2, 3]
    println(numbers)
}
```
```output
[1, 2, 3]
```

## Menyelam lebih dalam: ukuran

`sizeof(T)` adalah konstanta saat kompilasi. Ia berguna ketika ukuran sebuah tipe
penting untuk memori atau saat berbicara dengan C:

```v
fn main() {
    println(sizeof(int))
    println(sizeof(i64))
    println(sizeof(bool))
    println(sizeof(rune))
}
```
```output
8
8
1
4
```

`int` mengikuti ukuran kata platform, jadi 8 di sini dan 4 pada build 32-bit -
jangan pernah mengasumsikan 4. `bool` satu byte, dan `rune` 4 karena ia adalah `u32`.

## Kesalahan umum

| Kesalahan | Mengapa | Perbaikan |
|---|---|---|
| Mengasumsikan `int` 32-bit | Ia mengikuti kata platform | Pakai `i32` bila butuh tepat 4 byte |
| Menghitung `'é'.len` sebagai 1 | `len` menghitung byte | Pakai `.runes()` untuk karakter |
| `1 + 2.0` | Tidak ada konversi implisit | `f64(1) + 2.0` |
| Membandingkan float dengan `==` | Nilainya aproksimasi | Bandingkan dengan toleransi |

## Latihan

1. Cetak ukuran setiap tipe integer dengan `sizeof`.
2. Konversi `2.99` ke `int` dan jelaskan hasilnya.
3. Cetak panjang byte dan jumlah rune dari `'naïve'`.

## Berikutnya

[Fungsi](ch03-03-functions.md)
