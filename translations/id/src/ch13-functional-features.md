# Bab 13: Fitur Fungsional

V bukan bahasa fungsional, tetapi ia meminjam bagian-bagian yang membuat kode lebih pendek: fungsi adalah nilai, bisa diteruskan ke fungsi lain, dan bisa membawa variabel dari scope tempat ia ditulis.

## Fungsi adalah nilai

Tipe fungsi ditulis seperti signature-nya - `fn (int) int` adalah "fungsi yang menerima `int` dan mengembalikan `int`":

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## Fungsi anonim

Literal fungsi tidak punya nama:

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```

## Closure menangkap salinan

Closure adalah fungsi yang memakai variabel dari luar. V mengharuskan variabel itu didaftarkan di kurung siku setelah `fn`:

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

Tangkapan itu adalah **salinan**. `inc` memiliki `count`-nya sendiri dan menambahkannya, itulah sebabnya ia mencetak 1 dan 2 - sementara `count` di `main` tetap 0. Menangkap tidak membagikan state kembali.

Closure yang dikembalikan menjaga salinan tangkapannya tetap hidup:

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```

## Metode array

Array menerima fungsi, yang mencakup sebagian besar hal yang biasanya Anda tulis sebagai loop:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    doubled := nums.map(fn (x int) int {
        return x * 2
    })
    println(doubled)
    evens := nums.filter(fn (x int) bool {
        return x % 2 == 0
    })
    println(evens)
    println(nums.any(fn (x int) bool {
        return x > 4
    }))
    println(nums.all(fn (x int) bool {
        return x > 0
    }))
}
```
```output
[2, 4, 6, 8, 10]
[2, 4]
true
true
```

## Mengurutkan dengan komparator

`sort()` mengurutkan elemen yang bisa dibandingkan; `sort_with_compare` membiarkan Anda memutuskan. Komparator menerima pointer dan mengembalikan negatif, nol atau positif:

```v
fn main() {
    mut nums := [3, 1, 2]
    nums.sort()
    println(nums)
    nums.sort_with_compare(fn (a &int, b &int) int {
        return *b - *a
    })
    println(nums)
}
```
```output
[1, 2, 3]
[3, 2, 1]
```

## Menyelam lebih dalam

- Tidak ada `reduce` pada array - pakai loop atau helper Anda sendiri.
- Daftar tangkapan wajib: memakai variabel luar tanpa mendaftarkannya adalah compile error.
- Tangkapan adalah salinan, jadi untuk berbagi state tangkaplah sesuatu yang mirip referensi (array atau map) atau pakai struct dengan metode.
- Tipe fungsi berlaku sebagai parameter, field struct dan tipe kembalian - begitulah callback dibangun.
- Nilai tangkapan closure hidup selama closure-nya, bahkan setelah fungsi yang membuatnya return.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Memakai variabel luar tanpa mendaftarkannya | Compile error: must be explicitly listed as inherited variable | Tulis `fn [x] () { ... }` |
| Mengharapkan tangkapan menulis balik | Variabel luarnya tidak berubah | Kembalikan nilainya, atau tangkap container bersama |
| Memanggil `nums.reduce(...)` | Fungsi tidak dikenal | Pakai loop |
| Komparator memakai `int` alih-alih `&int` | Type mismatch | Pakai `fn (a &int, b &int) int` |

## Referensi

| Bentuk | Arti |
|---|---|
| `fn (int) int` | Tipe fungsi |
| `fn (x int) int { ... }` | Fungsi anonim |
| `fn [x, mut y] () { ... }` | Closure dengan tangkapan |
| `arr.map(fn (x T) U { ... })` | Transformasi setiap elemen |
| `arr.filter(fn (x T) bool { ... })` | Pertahankan elemen yang cocok |
| `arr.any(...)` / `arr.all(...)` | Apakah satu / semua cocok |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | Urutan kustom |

## Latihan

1. Tulis `fn apply_all(xs []int, f fn (int) int) []int` yang memetakan `f` ke seluruh array.
2. Bangun closure penghitung dan jelaskan mengapa variabel luarnya tidak berubah.
3. Urutkan array string berdasarkan panjangnya dengan `sort_with_compare`.

## Berikutnya

[Bab 14: Konkurensi](ch14-concurrency.md)
