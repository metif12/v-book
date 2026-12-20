# Perintah sehari-hari

Memformat kode sumber V. `v fmt` menulis sumber yang telah diformat ke standard output, jadi `-w` yang mengubah file:

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify` dan `-c` sama-sama memeriksa, `-c` lebih cepat dan `-verify` lebih presisi. `-w` adalah yang Anda inginkan saat menyimpan. Untuk membiarkan seblok kode persis seperti ditulis, bungkus dengan `// vfmt off` dan `// vfmt on`.

Secara default `v fmt` juga memigrasi modul `json` yang sudah dihapus ke `json2`; berikan `-no-migrate-json2` untuk membiarkan import apa adanya.

## v vet

Melaporkan konstruksi kode yang mencurigakan. Ia berfokus pada kebenaran dan bentuk, bukan kompilasi, jadi jalankan sebelum `v test`:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

Ia juga menandai kekeliruan gaya seperti indentasi spasi, yang menjadikannya sepasang mata tambahan yang murah pada file yang belum melewati `v fmt`.

## v test

Menjalankan file `_test.v` sebuah direktori atau file:

```bash
v test .
v test mymodule/mymodule_test.v
```

Fungsi `test_` dipanggil otomatis, dan `assert` di dalamnya mencatat kegagalan beserta lokasinya.

### Menjalankan test tertentu

`-run-only` menerima pola glob, dan hanya fungsi `test_` yang cocok yang dijalankan. File tanpa fungsi yang cocok dilewati:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Glob mendukung `*` dan `?` - bukan regular expression. Salah ketik di pola tidak mencocokkan apa pun, dan V tetap melaporkan sukses, jadi periksa totalnya.

### Opsi test lainnya

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

## v doc

Menghasilkan dokumentasi sebuah modul dari komentar dokumentasinya. Modul disebut namanya, bukan ditunjuk path-nya:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` merender dokumentasi setiap modul standard library sekaligus. `-all` menyertakan deklarasi privat, `-os cross` mendokumentasikan simbol setiap platform, dan `-check-examples` mengompilasi contoh di komentar dokumentasi tanpa menjalankannya.
