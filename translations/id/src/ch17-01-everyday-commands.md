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

#### Mengikuti perkembangan: v up dan v clean

`v up` memperbarui kompiler V dari GitHub, lalu memeriksa pembaruan TinyCC yang dibundel dan membersihkan cache usang ketika ada yang berubah:

```bash
v up
v up -prod      # build the updated compiler with optimizations
```

Sebuah build meninggalkan executable-nya di samping sumbernya, dinamai sesuai sumbernya. `v clean` menghapus persis nama itu, dan tidak yang lain:

```bash
v clean .                # remove the binary a `v .` build would write
v clean -n .             # show what it would do
```

Build di-cache per modul secara default: modul yang tidak berubah memakai ulang deklarasi dan objek native hasil parse-nya, itulah sebabnya build kedua sebuah proyek jauh lebih cepat. `-nocache` menonaktifkannya untuk satu build, dan `v wipe-cache` menghapus cache ketika Anda curiga cache-nya usang. (Flag lama `-usecache` sudah hilang: caching kini sekadar aktif.)

## v doc

Menghasilkan dokumentasi sebuah modul dari komentar dokumentasinya. Modul disebut namanya, bukan ditunjuk path-nya:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` merender dokumentasi setiap modul standard library sekaligus. `-all` menyertakan deklarasi privat, `-os cross` mendokumentasikan simbol setiap platform, dan `-check-examples` mengompilasi contoh di komentar dokumentasi tanpa menjalankannya.
## Membaca kode melalui kompiler

Tiga perintah menjawab pertanyaan tentang basis kode tanpa membaca setiap file:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` tanpa `-p` menulis `site/main.json` alih-alih mencetaknya. `v where` menerima jenis (`fn`, `struct`, `method`, `enum`, `const`, ...) dan sebuah nama, dan mencari di vlib juga kecuali `-mod main` membatasinya ke proyek. `v mod why` mencetak satu modul per baris, dari proyek turun ke modul yang Anda tanyakan; untuk modul yang tidak di-import apa pun ia mengatakannya, dan itulah kasus yang layak ditindaklanjuti.

## Higiene proyek

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` keluar non-nol ketika dokumentasi hilang, itulah bentuk CI-nya. `v check-md` mengompilasi contoh V dalam file markdown - gagasan yang sama dengan `tools/code_check.vsh` milik buku ini - dan melaporkan blok yang rusak atau tidak terformat. `v bump` menemukan baris pertama yang terlihat seperti versi di `v.mod` (atau di file yang Anda sebutkan) lalu menaikkannya.

## Menyematkan file

`v bin2v` mengubah file apa pun menjadi konstanta V, sehingga program bisa membawa gambar dan font-nya alih-alih membacanya dari disk:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

File yang dihasilkan berisi `logo_png` dan `logo_png_len` (konstanta privat, jadi hasilkan ke modul yang memakainya). Tanpa `-w` sumbernya pergi ke stdout. Untuk satu file, `$embed_file('logo.png')` melakukan hal yang sama saat kompilasi.

## Memeriksa build

`-check` adalah flag build: ia memindai, mem-parse dan memeriksa setiap fungsi tanpa menghasilkan biner.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

Ia jawaban cepat untuk "apakah ini masih bisa dikompilasi", dan itulah yang dijalankan editor saat menyimpan. Ia tidak menangkap error yang hanya muncul saat kompilasi C atau linking - untuk itu Anda perlu build sungguhan.

## Cross-compilation

V bisa mengompilasi kode untuk sistem operasi dan arsitektur lain dari satu mesin:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Cross-Compilation and Deployment](ch18-cross-compilation-and-deployment.md) membahas build produksi dan pipeline rilis.

