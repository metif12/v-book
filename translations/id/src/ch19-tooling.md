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

V menyertakan server Model Context Protocol (MCP) yang mengekspos kompiler itu sendiri sebagai tool. MCP adalah protokol yang dipakai agen coding dan editor; server inilah cara agen bertanya kepada V alih-alih menebak.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

Tool-nya menjawab pertanyaan yang hanya bisa dijawab kompiler: proyek apa ini (`v_project_info`), apa yang dideklarasikan sebuah file (`v_symbols`), apa yang ada di sebuah posisi (`v_symbol_at`), di mana sebuah simbol dipakai (`v_references`), signature stdlib (`v_stdlib_doc`), apakah kode lolos type-check (`v_check`), apakah test-nya lulus (`v_test_run`), route aplikasi veb (`v_veb_routes`), plus tool formatter, rename dan guarded-edit (`v_format`, `v_rename_symbol`, `v_edit_replace`). Parser dan formatter berjalan dalam proses, jadi mereka menjawab dengan benar tentang kode yang belum bisa dikompilasi; `v_check` menjalankan kompiler, jadi jawabannya sama dengan yang diberikan sebuah build.

Daftarkan server ke klien alih-alih mengedit JSON-nya secara manual:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

Klien yang dikenal:

| Klien | File pengguna | File proyek | Key |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | `settings.json` milik Zed | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

Entri opencode, seperti yang ditulis `v mcp install`, terlihat seperti ini:

```json
{
  "mcp": {
    "v": {
      "command": ["C:\\Users\\you\\v\\v.exe", "mcp", "serve"],
      "type": "local",
      "enabled": true
    }
  }
}
```

Klien lain menerima string `command` plus array `args`, bukan satu array `command`. Entri itu menyebut kompiler yang menjalankan installer, dengan path lengkapnya, sehingga tetap bekerja ketika `PATH` berubah. Installer mengedit file secara tekstual: komentar di sekitar entri tetap ada, pengaturan lain tidak tersentuh, dan JSON yang tidak valid dilaporkan, bukan ditulis ulang. Ia tidak menulis token atau kredensial - tidak ada yang perlu diautentikasi.

Alur yang berguna setelah server terhubung:

1. `v_project_info` sekali, untuk mengetahui modul, kompiler dan root.
2. `v_symbols` sebelum membaca file; ia membawa komentar dokumentasinya.
3. `v_check` setelah setiap perubahan; ia mengembalikan file, baris dan kolom.
4. `v_test_run` untuk perilaku - `v_check` tidak bisa menangkap hasil yang salah.

Server juga menerbitkan resource: setiap teks help yang terpasang bisa dibaca sebagai `v://help/<topic>`, dan skill yang dibundel bisa dibaca sebagai `skill://<name>/<path>`.

### Skill agen: v skills

Kompiler juga membawa skill agen - kumpulan instruksi pendek yang dimuat agen ketika sebuah tugas cocok dengannya. Sebuah skill adalah direktori dengan titik masuk `SKILL.md`, tata letak yang sudah dibaca agen coding.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

Skill proyek tinggal di `.agents/skills/<name>/` dan yang global di `~/.agents/skills/<name>/`. Pasang hanya yang dibutuhkan pekerjaan: agen bisa membawa nama dan deskripsinya di konteksnya dan memuat skill lengkap sesuai kebutuhan. Instalasi mencatat apa yang ditulisnya di `origin.json` di samping direktori skill, yang dengannya `update` membedakan salinan lama yang tidak berubah (`stale`) dari yang diedit lokal (`edited or unrecorded`). `--force` menimpa editan lokal, `--dry-run` menampilkan pratinjau, dan `v up -skills` menyegarkan skill global saat memperbarui V.

### Output kompiler yang ramah agen

Agen yang membaca output kompiler menginginkan struktur, bukan potongan sumber. Tiga flag mengatur itu:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` mencetak setiap error, peringatan dan notice sebagai satu objek JSON per baris ke stderr, dengan `file`, `line`, `col`, `end_line`, `end_col`, `severity` dan `message`. Baris dan kolom mulai dari 1 dan kolom dihitung per byte.

`-agent-errors` menyiratkan `-json-errors` dan menambahkan `error_code` (kode stabil seperti `E_CHECK_UNDEFINED_VAR`), `context_snippet` (baris sumber yang bermasalah), `explanation`, `suggested_fix`, `doc_url` dan `location`. Kode-kodenya didokumentasikan di `SKILL.md` di akar repositori V. `-ai-diagnostics` dan `-agent-diagnostics` diterima sebagai alias. `v mcp` meminta bentuk ini untuk `v_check` dan `v_test_run` secara otomatis, jadi agen yang memakai server MCP mendapatkannya tanpa memberikan flag.

Untuk file yang berisi `x := y + 1` di mana `y` tidak terdefinisi, `-agent-errors` mencetak ini (dirapikan di sini; kompiler mencetaknya dalam satu baris):

```json
{
  "file": "main.v",
  "line": 2,
  "col": 7,
  "end_line": 2,
  "end_col": 8,
  "severity": "error",
  "message": "undefined variable: `y`",
  "error_code": "E_CHECK_UNDEFINED_VAR",
  "context_snippet": "\tx := y + 1",
  "explanation": "V requires every variable to be declared before it is used. An identifier that resolves to no declaration in scope is an error.",
  "suggested_fix": "Declare the variable before use, for example `name := value`, or fix the typo in its name.",
  "doc_url": "https://github.com/vlang/v/blob/master/SKILL.md#E_CHECK_UNDEFINED_VAR",
  "location": { "file": "main.v", "line": 2, "column": 7 }
}
```

`-color` dan `-nocolor` memaksa pewarnaan ANSI menyala atau mati; file log atau pipe menginginkan `-nocolor`. `-W` mengubah peringatan menjadi error, yang diinginkan sebuah job CI. Diagnostik menuju stderr, jadi stdout tetap bersih untuk output program itu sendiri.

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

Build di-cache per modul secara default: modul yang tidak berubah memakai ulang deklarasi dan objek native hasil parse-nya, itulah sebabnya build kedua sebuah proyek jauh lebih cepat. `-nocache` menonaktifkannya untuk satu build, dan `v wipe-cache` menghapus cache ketika Anda curiga cache-nya usang. (Flag lama `-usecache` sudah hilang: caching kini sekadar aktif.)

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
| Mem-parsing diagnostik berwarna di skrip | Escape ANSI mengotori teksnya | `-nocolor`, atau `-json-errors` untuk struktur |
| Mengira `v mcp install` butuh token | Entri itu hanya menyebut kompiler | Tidak ada yang perlu dikonfigurasi |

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
| `v skills` | Skill agen apa yang dikirim kompiler ini? (`list`, `add`, `update`, `remove`, `path`) |
| `v -check` | Apakah kode V masih bisa dikompilasi? |
| `v -json-errors`, `v -agent-errors` | Bisakah tool membaca diagnostik sebagai JSON? (bentuk agen menyiratkan bentuk JSON) |
| `v -color`, `v -nocolor` | Haruskah diagnostik menyimpan warna ANSI? |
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
