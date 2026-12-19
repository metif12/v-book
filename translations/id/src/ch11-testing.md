# Bab 11: Testing

Framework test V sudah bawaan: file `_test.v`, fungsi yang diawali
`test_`, dan satu perintah. Tidak ada test runner yang perlu dipasang, tidak ada
library assertion yang perlu dipilih, dan tidak ada test double yang perlu dirangkai.

## In this chapter

- [Writing a Test](ch11-01-writing-a-test.md)
- [Test Files and Running Tests](ch11-02-test-files-and-running-tests.md)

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
