# Bab 19: Tooling

Perintah `v` adalah toolchain, bukan sekadar kompiler. Bab ini membahas perintah yang benar-benar akan Anda pakai, apa yang dilakukan masing-masing, dan apa yang dicetaknya.

## Dasarnya

### v fmt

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

### v vet

Melaporkan konstruksi kode yang mencurigakan. Ia berfokus pada kebenaran dan bentuk, bukan kompilasi, jadi jalankan sebelum `v test`:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

Ia juga menandai kekeliruan gaya seperti indentasi spasi, yang menjadikannya sepasang mata tambahan yang murah pada file yang belum melewati `v fmt`.

### v test

Menjalankan file `_test.v` sebuah direktori atau file:

```bash
v test .
v test mymodule/mymodule_test.v
```

Fungsi `test_` dipanggil otomatis, dan `assert` di dalamnya mencatat kegagalan beserta lokasinya.

#### Menjalankan test tertentu

`-run-only` menerima pola glob, dan hanya fungsi `test_` yang cocok yang dijalankan. File tanpa fungsi yang cocok dilewati:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Glob mendukung `*` dan `?` - bukan regular expression. Salah ketik di pola tidak mencocokkan apa pun, dan V tetap melaporkan sukses, jadi periksa totalnya.

#### Opsi test lainnya

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

### v doc

Menghasilkan dokumentasi sebuah modul dari komentar dokumentasinya. Modul disebut namanya, bukan ditunjuk path-nya:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` merender dokumentasi setiap modul standard library sekaligus. `-all` menyertakan deklarasi privat, `-os cross` mendokumentasikan simbol setiap platform, dan `-check-examples` mengompilasi contoh di komentar dokumentasi tanpa menjalankannya.

## Menyelam lebih dalam

### Membaca kode melalui kompiler

Tiga perintah menjawab pertanyaan tentang basis kode tanpa membaca setiap file:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` tanpa `-p` menulis `site/main.json` alih-alih mencetaknya. `v where` menerima jenis (`fn`, `struct`, `method`, `enum`, `const`, ...) dan sebuah nama, dan mencari di vlib juga kecuali `-mod main` membatasinya ke proyek. `v mod why` mencetak satu modul per baris, dari proyek turun ke modul yang Anda tanyakan; untuk modul yang tidak di-import apa pun ia mengatakannya, dan itulah kasus yang layak ditindaklanjuti.

### Coverage

Coverage adalah proses dua langkah: kompilasi dengan `-coverage`, jalankan, lalu baca penghitungnya.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

Hapus direktori coverage antar run: penghitungnya ditambahkan, jadi yang usang melaporkan coverage yang sudah tidak ada. `-no-skip-unused` kadang diperlukan agar fungsi yang hanya bisa dijangkau lewat refleksi ikut dikompilasi dan dihitung.

### Memperkecil error kompiler

`v reduce` meminimalkan program yang gagal menjadi sumber terkecil yang masih mereproduksi error:

```bash
v reduce -m 'unknown function' bad.v
```

Tanpa `-m`, ia hanya mencari error kompilasi C, jadi error dari checker perlu teksnya diberikan. Hasilnya muncul di `rpdc_<file>.v` di folder saat ini. Pasangkan dengan `v bug`, yang membuka issue terisi otomatis di GitHub, sehingga laporannya membawa reproducer minimal alih-alih file yang kebetulan sedang Anda edit.

### Higiene proyek

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` keluar non-nol ketika dokumentasi hilang, itulah bentuk CI-nya. `v check-md` mengompilasi contoh V dalam file markdown - gagasan yang sama dengan `tools/code_check.vsh` milik buku ini - dan melaporkan blok yang rusak atau tidak terformat. `v bump` menemukan baris pertama yang terlihat seperti versi di `v.mod` (atau di file yang Anda sebutkan) lalu menaikkannya.

### Menyematkan file

`v bin2v` mengubah file apa pun menjadi konstanta V, sehingga program bisa membawa gambar dan font-nya alih-alih membacanya dari disk:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

File yang dihasilkan berisi `logo_png` dan `logo_png_len` (konstanta privat, jadi hasilkan ke modul yang memakainya). Tanpa `-w` sumbernya pergi ke stdout. Untuk satu file, `$embed_file('logo.png')` melakukan hal yang sama saat kompilasi.

### Mengukur waktu dan mengulang

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` adalah jawabannya ketika Anda penasaran perintah mana dari dua yang sebenarnya lebih murah. `v repeat` menjalankan perintah beberapa kali dan melaporkan rata-rata dan sebarannya, dengan `-w` untuk run pemanasan, `-s` untuk seri dan `-m`/`-f` untuk batas regresi di CI. `v retry` untuk panggilan jaringan yang flaky atau port yang sibuk; `-r` dan `-t` mengubah batasnya, dan `--` sebelum perintah menjaga flag-nya sendiri dari parser V.

### Berbicara dengan agen coding: v mcp

V menyertakan server Model Context Protocol yang mengekspos kompiler itu sendiri sebagai tools:

```bash
v mcp tools                     # what it offers, and exit
v mcp serve                     # serve over stdio
v mcp install opencode          # write the client configuration
```

Tools-nya menjawab pertanyaan yang hanya bisa dijawab kompiler: apa yang dideklarasikan sebuah file (`v_symbols`), di mana sebuah simbol dipakai (`v_references`), apakah kode lolos type-check (`v_check`), apa signature sebuah fungsi stdlib (`v_stdlib_doc`), plus tool formatter, rename dan guarded-edit. `v mcp serve --read-only` tidak mendaftarkan tool penulis mana pun, dan `v mcp install --print` menampilkan entri tanpa menulisnya. Klien yang dikenal: opencode, claude-code, cursor, vscode, zed dan gemini.

### Skill yang dibundel dengan kompiler

Kompiler juga membawa skill agen - kumpulan instruksi pendek untuk tugas umum:

```bash
v skills list              # what is bundled and what is installed
v skills add v-tools       # install one for this project
v skills update            # refresh installed skills
v skills remove v-tools    # uninstall one
```

### Memeriksa build

`-check` adalah flag build: ia memindai, mem-parse dan memeriksa setiap fungsi tanpa menghasilkan biner.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

Ia jawaban cepat untuk "apakah ini masih bisa dikompilasi", dan itulah yang dijalankan editor saat menyimpan. Ia tidak menangkap error yang hanya muncul saat kompilasi C atau linking - untuk itu Anda perlu build sungguhan.

### Cross-compilation

V bisa mengompilasi kode untuk sistem operasi dan arsitektur lain dari satu mesin:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Cross-Compilation and Deployment](ch21-cross-compilation-and-deployment.md) membahas build produksi dan pipeline rilis.

### Profiling

Profiling adalah flag build, bukan perintah. `-profile` menginstrumentasi program, menulis profil saat keluar, dan `-prof` adalah ejaan yang lebih pendek:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

Laporannya punya lima kolom: jumlah panggilan, waktu total, waktu eksklusif, waktu rata-rata, dan nama fungsi. Kolom waktu eksklusif yang menunjukkan di mana program benar-benar menghabiskan waktunya, dan itulah yang perlu diurutkan:

```bash
sort -n -k3 profile.txt | tail
```

Pendamping yang berguna:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

Untuk pengukuran cepat, stopwatch di dalam program sering sudah cukup - [Performance and Benchmarking](ch22-performance-and-benchmarking.md) punya polanya.

### Mendiagnosis: v doctor dan v env

`v doctor` mencetak detail yang dibutuhkan laporan bug: versi kompiler, status git, environment, dan C toolchain yang ditemukannya. Ia juga menandai `vlib` yang bukan milik executable `v`, atau checkout yang tidak berada di commit asal V dibangun.

```bash
v doctor
```

`v env` mencetak pengaturan yang dipakai kompiler, satu per baris, dengan nilai yang akan dipakai V ketika sebuah variabel tidak diatur - `VEXE`, `VROOT`, `VOS`, `VARCH`, `VMODULES`, `VTMP`. Satu nama hanya memberi nilainya, yang dibutuhkan substitusi shell, dan `-json` memberi semuanya sebagai satu objek:

```bash
v env
v env VMODULES
v env -json
```

### Mengikuti perkembangan: v up dan v clean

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

## Paket dan tool

Modul dipasang dari [VPM](https://vpm.url4e.com) ke `~/.vmodules`:

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

Dependensi yang diresolusi untuk sebuah proyek dicatat di `v.mod.lock`, dan `v install --locked` menolak me-resolusinya secara berbeda.

`v link` membuat symlink proyek saat ini ke `~/.vmodules`, begitulah Anda mengembangkan modul dan memakainya sekaligus. `v unlink` membatalkannya.

`v tool NAME` membangun dan menjalankan modul tool berdasarkan nama, seperti import menyelesaikannya - tanpa path yang perlu diingat:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Menjalankan `v fmt` dan mengharapkan file berubah | Sumber yang terformat dicetak | Pakai `v fmt -w` |
| Memakai `v fmt -c` sebagai satu-satunya gerbang CI | Lebih cepat tetapi kurang presisi dari `-verify` | Pakai `-verify` di CI |
| Salah ketik di `-run-only` | Tidak ada yang cocok, dan V melaporkan sukses dengan 0 test | Periksa pola dan totalnya |
| Mengira `v -check` menangkap error C | Hanya kode V yang di-parse dan diperiksa | Lakukan build sungguhan juga |
| `v up` di dalam pipeline CI | Mengubah kompiler di bawah build | Pin sebuah versi |
| Menganggap `v doctor` opsional di laporan bug | Ia membawa peringatan ketidakcocokan vlib/compiler | Tempel utuh |
| Menjalankan `v watch` di skrip | Ia terus berjalan dan menjalankan ulang setiap perubahan | Jalankan di terminal |
| Memakai ulang direktori coverage | Penghitungnya ditambahkan, jadi laporannya usang | Hapus antar run |

## Referensi

| Perintah | Pertanyaan yang dijawabnya |
|---|---|
| `v fmt` | Apakah sumbernya terformat? (`-w`, `-diff`, `-l`, `-verify`, `-c`) |
| `v vet` | Apakah ada yang terlihat mencurigakan? (`-W`, `-F`, `-I`, `-r`, `-p`) |
| `v test` | Apakah test-nya lulus? (`-run-only`, `-stats`, `VTEST_ONLY`) |
| `v doc` | Apa yang didokumentasikan modul ini? (`-all`, `-f`, `-o`, `-os cross`) |
| `v ast` | Bagaimana bentuk file ini? (`-p` untuk JSON di stdout) |
| `v where` | Di mana simbol ini dideklarasikan? (`-mod`, `-dir`, `-vis`) |
| `v mod why` | Apa yang meng-import modul ini? |
| `v reduce` | Apa sumber terkecil yang masih gagal? |
| `v cover` | Apa yang dieksekusi test run? (`-H`, `--uncovered`, `--lcov`) |
| `v missdoc` | Fungsi publik mana yang tidak punya komentar dokumentasi? (`-p`, `--verify`) |
| `v check-md` | Apakah blok V di Markdown ini bisa dikompilasi? |
| `v bump` | Majukan versi di `v.mod` (`--patch`, `--minor`, `--major`) |
| `v bin2v` | Sematkan file-file ini sebagai konstanta V |
| `v time`, `v repeat`, `v retry` | Berapa lama, dan apakah flaky? |
| `v mcp` | Bagaimana agen coding berbicara dengan kompiler ini? (`serve`, `tools`, `install`) |
| `v skills` | Skill agen apa yang dikirim kompiler ini? (`list`, `add`, `update`) |
| `v -check` | Apakah kode V masih bisa dikompilasi? |
| `v -profile` | Di mana program menghabiskan waktunya? |
| `v doctor`, `v env` | Apa yang sedang dilakukan instalasi ini? |
| `v up`, `v clean` | Perbarui kompiler, hapus sisa build |
| `v install`, `v list`, `v outdated`, `v update`, `v upgrade`, `v remove` | Manajemen paket |
| `v link`, `v unlink` | Pakai checkout lokal sebagai modul terpasang |
| `v tool` | Jalankan modul tool berdasarkan nama |

## Latihan

1. Jalankan `v fmt -l .` di sebuah proyek, format satu file yang terdaftar dengan `-w`, dan pastikan ia hilang dari daftar.
2. Tambahkan dua fungsi `test_`, buat satu gagal, dan jalankan hanya yang lain dengan `-run-only`.
3. Kompilasi program kecil dengan `-profile profile.txt`, lalu urutkan laporannya berdasarkan waktu eksklusif dan sebutkan fungsi terlambatnya.

## Berikutnya

[Bab 20: Proyek Akhir: Aplikasi Web](ch20-final-project.md)
