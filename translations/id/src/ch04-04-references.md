# Referensi

Referensi - ditulis `&T` - adalah nilai yang menunjuk nilai lain. Ia punya
dua kegunaan sehari-hari: menghindari penyalinan data besar, dan memungkinkan fungsi
mengubah nilai milik pemanggilnya.

## Alamat dan dereferencing

`&x` adalah alamat `x`; `*p` membaca nilai di alamat `p`:

```v
struct Point {
    x int
    y int
}

fn main() {
    x := 42
    p := &x
    println(*p)      // * reads through the pointer
    pt := Point{x: 1, y: 2}
    q := &pt
    println(q.x)     // fields are dereferenced automatically
    println((*q).y)  // the explicit form
}
```
```output
42
1
2
```

`p` bertipe `&int` dan `q` bertipe `&Point`. Tipe menyatakan apa yang ada di sisi
lainnya.

## Referensi sebagai parameter

Parameter pointer menghindari penyalinan struct besar. Untuk mengubah nilai di
baliknya, parameter dan argumennya sama-sama harus ditandai `mut`:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c &Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut &c)
    println(c.n)
}
```
```output
1
```

Bentuk yang umum adalah gagasan yang sama tanpa menulis `&` di titik pemanggilan:
parameter struct `mut` tetap diteruskan sebagai referensi:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut c)
    println(c.n)
}
```
```output
1
```

`mut` hanya diizinkan untuk array, interface, map, pointer, struct dan
alias-nya. Angka tidak bisa diteruskan secara mutable - kembalikan nilai barunya:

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

## Array sudah mirip referensi

Variabel array menyimpan header yang menunjuk buffer-nya, jadi fungsi dengan
parameter array `mut` mengubah elemen milik pemanggil:

```v
fn modify(mut arr []int) {
    arr << 42
}

fn main() {
    mut data := [1, 2, 3]
    modify(mut data)
    println(data)
}
```
```output
[1, 2, 3, 42]
```

## Metode dengan receiver pointer

Metode adalah fungsi dengan receiver; `mut` pada receiver bekerja dengan cara
yang sama (lihat [Struct](ch05-structs.md)):

```v
struct Counter {
mut:
    n int
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{}
    c.inc()
    println(c.n)
}
```
```output
1
```

## Masa hidup: referensi tidak boleh hidup lebih lama dari nilainya

Referensi hanya valid selama nilai yang ditunjuknya hidup. Mengembalikan alamat
variabel lokal adalah bug - frame-nya sudah hilang saat pemanggil membacanya:

```v ignore
fn bad() &int {
    x := 42
    return &x // the frame dies: this address is stale
}
```

V tidak punya anotasi masa hidup gaya Rust; ia memeriksa apa yang bisa diperiksa
saat kompilasi, dan sisanya adalah tanggung jawab Anda.

## Menyelam lebih dalam

- Alamat variabel lokal adalah alamat stack. `&x` diizinkan di kode aman, tetapi
  menyimpannya melebihi masa hidup variabelnya tidak aman.
- Aritmetika pointer (`p + 1`) hanya tersedia di dalam `unsafe` - lihat
  [Bab 12: Fitur Lanjutan](ch12-advanced-features.md).
- C interop meneruskan pointer mentah (`voidptr`) melintasi batas; aturan untuk
  menjaganya tetap hidup ada di [Interop C](ch15-c-interop.md).

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `fn f(mut x int)` | Compile error: argumen mutable hanya diizinkan untuk array, interface, map, pointer, struct atau alias-nya | Kembalikan nilai barunya |
| `bump(c)` untuk `fn bump(mut c Counter)` | Compile error: argumen tidak mutable | Panggil `bump(mut c)` |
| Membaca melalui pointer usang | Perilaku tak terdefinisi | Jaga pemiliknya tetap hidup |
| Mengira `&` menyalin | Ia menunjuk; ia tidak meng-clone | Pakai `.clone()` untuk salinan |

## Referensi

| Bentuk | Arti |
|---|---|
| `&x` | Alamat `x` |
| `p := &T{}` | Pointer ke nilai struct baru |
| `*p` | Nilai yang ditunjuk `p` |
| `p.field` | Akses field melalui pointer (auto-dereference) |
| `fn f(x &T)` | Baca melalui pointer |
| `fn f(mut x &T)` + `f(mut &x)` | Ubah melalui pointer |
| `fn f(mut x T)` + `f(mut x)` | Cara umum mengubah argumen struct |

## Latihan

1. Tulis `fn swap(mut a int, mut b int)` - lalu jelaskan mengapa ia tidak bisa dikompilasi, dan tulis `swap(a int, b int) (int, int)` sebagai gantinya.
2. Buat struct `Counter` dengan metode `inc()` dan `reset()` lalu panggil keduanya.
3. Tebak apa yang dicetak `println(*q)` untuk `&Point` - lalu periksa.

## Berikutnya

[Memory Internals](ch04-05-memory-internals.md)
