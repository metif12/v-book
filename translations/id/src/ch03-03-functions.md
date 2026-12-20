# Fungsi

Fungsi adalah sepotong pekerjaan yang bernama: beri ia nama, nilai yang dibutuhkannya
(parameter), dan apa yang dikembalikannya (tipe kembalian). V punya fungsi biasa
dan metode pada tipe - halaman ini membahas fungsi biasa; metode ada di
[Struct](ch05-structs.md).

## Mendeklarasikan dan memanggil

```v
fn add(a int, b int) int {
    return a + b
}

fn main() {
    result := add(2, 3)
    println(result)
}
```
```output
5
```

Membaca signature dari kiri ke kanan: `fn`, namanya, parameter sebagai pasangan
`name type`, lalu tipe kembalian. `main` istimewa: ia tidak mengambil parameter
dan tidak mengembalikan apa pun.

## Parameter bersifat immutable

Seperti setiap variabel, parameter bersifat read-only kecuali dinyatakan lain:

```v ignore
fn inc(x int) {
    x++ // error: `x` is immutable
}
```

`mut` hanya diizinkan untuk array, interface, map, pointer dan struct.
Untuk angka, kembalikan nilai barunya:

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

Ketika argumennya struct atau array, `mut` memungkinkan fungsi mengubah nilai
milik pemanggil - itu dibahas di
[Kepemilikan dan Memori](ch04-ownership-and-memory.md).

## Mengembalikan nilai

Fungsi bisa mengembalikan tidak ada apa-apa, satu nilai, atau beberapa:

```v
fn greet(name string) {
    println('Hello, ${name}!')
}

fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    greet('World')
    q, r := divmod(17, 5)
    println('quotient: ${q}, remainder: ${r}')
}
```
```output
Hello, World!
quotient: 3, remainder: 2
```

`(int, int)` adalah tuple tipe kembalian. Di titik pemanggilan Anda bisa membuka
semuanya, atau membuang salah satu dengan `_`:

```v
fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    q, _ := divmod(17, 5)
    println(q)
}
```
```output
3
```

`return` juga menghentikan fungsi lebih awal, yang sering lebih jelas daripada
bersarang:

```v
fn sign(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n > 0 {
        return 'positive'
    }
    return 'zero'
}

fn main() {
    println(sign(-5))
    println(sign(0))
    println(sign(3))
}
```
```output
negative
zero
positive
```

## Fungsi variadic

Parameter yang ditulis `...T` menerima berapa pun argumen bertipe `T`, diikat
sebagai array:

```v
fn sum(nums ...int) int {
    mut total := 0
    for n in nums {
        total += n
    }
    return total
}

fn main() {
    println(sum(1, 2, 3))
    println(sum(10, 20))
}
```
```output
6
30
```

## Fungsi di-hoist

Fungsi bisa dipanggil sebelum baris yang mendeklarasikannya:

```v
fn main() {
    println(add(2, 3))
}

fn add(a int, b int) int {
    return a + b
}
```
```output
5
```

## Fungsi sebagai nilai

Tipe sebuah fungsi ditulis `fn (int) int` - parameter dalam kurung, lalu tipe
kembalian. Itu membuat fungsi bisa dilewatkan seperti nilai lain:

```v
fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn double(x int) int {
    return x * 2
}

fn main() {
    println(apply(double, 21))
    square := fn (x int) int {
        return x * x
    }
    println(apply(square, 7))
}
```
```output
42
49
```

Fungsi anonim yang ditulis dengan `fn (...) { ... }` dibahas lebih dalam
di [Fitur Fungsional](ch11-functional-features.md).

## Rekursi

Fungsi boleh memanggil dirinya sendiri; kasus dasar menghentikannya:

```v
fn fact(n int) int {
    if n <= 1 {
        return 1
    }
    return n * fact(n - 1)
}

fn main() {
    println(fact(5))
}
```
```output
120
```

## Fungsi yang bisa gagal

Tipe kembalian `?T` berarti "sebuah nilai atau tidak ada", dan `!T` berarti "sebuah
nilai atau error". Pemanggil harus menangani kegagalan sebelum memakai nilainya:

```v ignore
fn parse_port(s string) !int {
    n := s.int()
    if n < 1 || n > 65535 {
        return error('not a port: ${s}')
    }
    return n
}
```

Itu adalah topik [Penanganan Error](ch09-error-handling.md).

## Menyelam lebih dalam

- Fungsi tidak punya nilai parameter default dan V tidak punya overloading: setiap
  nama dideklarasikan sekali.
- Semua yang dideklarasikan di dalam fungsi bersifat lokal baginya; tidak ada yang
  bocor keluar kecuali melalui nilai kembalian (atau argumen `mut`).
- `@[inline]` meminta kompiler meng-inline fungsi kecil - petunjuk untuk
  hot path, dibahas di [Performance](ch19-performance-and-benchmarking.md).

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `mut` pada parameter `int` | Compile error: argumen mutable hanya diizinkan untuk array, interface, map, pointer, struct atau alias-nya | Kembalikan nilai barunya |
| Mengubah parameter | Compile error: ia immutable | Deklarasikan `mut` (struct/array) atau kembalikan nilai |
| Lupa tipe kembalian | Fungsi tidak bisa mengembalikan nilai | Tambahkan `int`, `string`, ... setelah parameter |
| Dua fungsi dengan nama sama | Compile error | Ganti nama salah satunya |

## Latihan

1. Tulis `max(a int, b int) int` tanpa memakai builtin.
2. Tulis `count_vowels(s string) int`, lalu cetak untuk `'naïve'`.
3. Tulis `fib(n int) int` rekursif dan bandingkan `fib(10)` dengan versi iteratif.

## Berikutnya

[Komentar](ch03-04-comments.md)
