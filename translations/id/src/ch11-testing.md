# Bab 11: Testing

Framework test V sudah bawaan: file `_test.v`, fungsi yang diawali
`test_`, dan satu perintah. Tidak ada test runner yang perlu dipasang, tidak ada
library assertion yang perlu dipilih, dan tidak ada test double yang perlu dirangkai.

## Bentuk sebuah test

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

## File test secara detail

File test biasanya mendeklarasikan modul yang sama dengan kode yang diujinya, sehingga bisa
memanggil fungsi privat:

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

Dua fungsi berjalan di sekitar seluruh suite: `testsuite_begin` sebelum test
pertama dan `testsuite_end` setelah yang terakhir - tempat membuka fixture bersama
lalu menutupnya lagi.

Fungsi test boleh mengembalikan error. Jika error itu keluar dari
fungsi, test-nya gagal, yang memungkinkan pengujian jalur kegagalan
tanpa meng-assert tipe error-nya:

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

Folder bernama `testdata` di samping file `_test.v` Anda diabaikan test
runner, jadi ia bisa menyimpan fixture: file teks untuk di-parse, sumber V yang
sengaja rusak, dan apa pun yang perlu dibaca sebuah test. `@VEXE` menyimpan
path ke kompiler, sehingga test bisa menemukan toolchain tempat ia berjalan:

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## Menjalankan sebagian

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only` menerima daftar pola glob yang dipisahkan koma. Tanpa wildcard,
pola mencocokkan nama test secara persis; `test_add*` mencocokkan `test_add` dan
`test_add_negative`. File `_test.v` tanpa fungsi yang cocok dilewati
sepenuhnya.

`-stats` melaporkan setiap test berdasarkan nama, waktunya, dan berapa banyak assertion yang dibuatnya:

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```

## Menyelam lebih dalam

**Assert bisa terus berjalan.** Saat prototipe, assert yang membatalkan menyembunyikan
semua setelah kegagalan pertama. Tandai fungsinya dengan
`@[assert_continues]` dan setiap assert yang gagal tercetak sementara fungsinya
terus berjalan:

```v
@[assert_continues]
fn check(values []int) {
    assert values.len > 2
    assert values[0] == 1
}

fn main() {
    check([1, 2, 3])
    println('all checks done')
}
```
```output
all checks done
```

Run yang gagal melaporkan setiap assert alih-alih berhenti di yang pertama:

```console
FAIL: fn main.check: assert values.len > 2
   left value: values.len = 2
  right value: 2
FAIL: fn main.check: assert values[0] == 0
   left value: values[0] = 1
  right value: 0
```

Atribut itu juga bekerja di fungsi test: test yang gagal dengannya melaporkan
setiap assert yang gagal, bukan hanya yang pertama.

**Assert hilang dari build produksi.** Setiap `assert` dihapus ketika
program dikompilasi dengan `-prod`. Assert mendokumentasikan invarian selama
pengembangan; mereka bukan lapisan validasi. Program yang mengandalkan
assert untuk menolak input buruk tidak punya pemeriksaan semacam itu di produksi.

**`-stats` menghitung assertion per test.** Angka dalam laporan adalah jumlah
assert yang berjalan di fungsi itu, cara cepat menemukan test yang
return lebih awal.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| File tidak bernama `_test.v` | `v test` mengabaikannya | Ganti nama menjadi `name_test.v` |
| Fungsi tidak bernama `test_` | Ia tidak dijalankan | Awali dengan `test_` |
| `v -assert continues` | Opsi tidak dikenal | Pakai `@[assert_continues]` |
| Mengandalkan assert di produksi | `-prod` menghapusnya | Validasi secara eksplisit |
| Test mengembalikan error tanpa sengaja | Test gagal dengan "failed propagation" | Tangani, atau assert padanya |
| Assert tanpa pesan | Laporan hanya menampilkan ekspresinya | Tambahkan `, 'context ${x}'` |

## Referensi

| Bentuk | Arti |
|---|---|
| `_test.v` | Akhiran yang menandai file test |
| `fn test_name()` | Fungsi test |
| `assert cond, 'message'` | Periksa, batalkan jika gagal |
| `@[assert_continues]` | Laporkan setiap kegagalan dan lanjutkan |
| `testsuite_begin` / `testsuite_end` | Berjalan sebelum/sesudah suite |
| `testdata/` | Folder fixture yang diabaikan runner |
| `@VEXE` | Path ke kompiler V |
| `v test .` | Jalankan semua test di bawah sebuah direktori |
| `v test file_test.v` | Jalankan satu file test |
| `v -stats test .` | Waktu dan jumlah assertion per test |
| `v test . -run-only PAT` | Hanya jalankan test yang cocok |
| `-prod` | Menghapus semua assert |

## Latihan

1. Tulis file `_test.v` untuk fungsi yang Anda tulis sebelumnya, dengan satu test untuk
   jalur sukses dan satu untuk jalur gagal.
2. Tandai fungsi test `@[assert_continues]`, beri tiga assert yang semuanya
   gagal, dan baca seluruh laporannya.
3. Tambahkan folder `testdata/` dengan file fixture, dan baca dari sebuah test.
