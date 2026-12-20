# File tes dan menjalankan tes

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
