# Menulis tes

Test berada di file yang namanya berakhiran `_test.v`, di fungsi yang namanya
diawali `test_`:

```v ignore
// math_test.v
module main

fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Jalankan file-nya, atau direktorinya:

```bash
v math_test.v
v test .
```

File `_test.v` dikompilasi sebagai program tersendiri, jadi sama sekali tidak
memengaruhi build normal. `v test .` menelusuri pohon direktori dan menjalankan setiap
file `_test.v` di bawahnya.

## Apa yang dicetak assert

`assert` memeriksa bahwa ekspresinya benar, dan ketika gagal program
dibatalkan. Nilai di setiap sisi perbandingan dicetak, jadi nilai yang tak terduga
menyebut dirinya sendiri:

```v
fn parse_size(text string) int {
    assert text.len > 0, 'the size must not be empty'
    return text.int()
}

fn main() {
    println(parse_size('42'))
    println(parse_size('7'))
}
```
```output
42
7
```

Itu lulus. Assert yang gagal melaporkan ekspresinya, kedua nilainya, dan pesan Anda.
Untuk `assert i < 1, 'assertion failed for i: ${i}'` dengan `i = 1`:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

Pesannya adalah ekspresi string apa pun, jadi ia bisa menginterpolasi variabel loop.

## Test pertama Anda

Test berada di file yang namanya berakhiran `_test.v`, di samping kode yang diuji, dan setiap test adalah fungsi yang namanya diawali `test_`:

```v
fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Jalankan dari akar proyek:

```bash
v test .
```


## Menjalankan test

| Perintah | Yang dijalankan |
|---|---|
| `v test .` | Setiap file `_test.v` di bawah direktori saat ini |
| `v test path/` | Setiap test di pohon direktori itu |
| `v path/add_test.v` | Satu file test secara langsung (cara mereproduksi satu kegagalan) |


## Membaca kegagalan

Ketika sebuah assertion gagal, V menunjukkan file, baris, fungsi, ekspresi dan kedua sisinya:

```text
FAIL  [2/2] ... add_test.v
add_test.v:7: fn test_add
   > assert add(-1, 1) == 1
     Left value (len: 1): `0`
    Right value (len: 1): `1`
```

Nilai kiri adalah hasil ekspresi (`0`); nilai kanan adalah yang diharapkan test (`1`). Perbaikannya bisa di kode atau di ekspektasinya - di sini test-nya yang salah: `-1 + 1` adalah `0`.


## Satu run yang lulus

```text
---- Testing... ----------------------------------------------------------------
OK      76.210 ms .../add_test.v
--------------------------------------------------------------------------------
Summary for all V _test.v files: 1 passed, 1 total. Elapsed time: 794 ms, on 1 job.
```

Waktu berubah setiap run; baris ringkasan - `1 passed, 1 total` - adalah yang penting.


## Bagaimana test ditemukan

- File harus berakhiran `_test.v`.
- Fungsi harus diawali `test_` dan tidak mengambil argumen.
- File test termasuk modul yang sama dengan kode di sampingnya, sehingga helper bisa dipanggil langsung, tanpa import.


## Assertion

`assert` adalah jantung sebuah test: ia memeriksa sebuah ekspresi dan menghentikan test dengan laporan ketika ekspresi itu false.

```v
fn test_strings() {
    s := 'V book'
    assert s.contains('book')
    assert s.len == 6
}
```

Apa pun yang bertipe `bool` bisa di-assert: perbandingan, keanggotaan (`x in arr`), pemeriksaan tipe `is`, pemanggilan fungsi yang mengembalikan `bool`.

