# VPM

VPM adalah registri paket V, dan alat yang berbicara dengannya sudah menyertai
kompiler. Tidak ada yang perlu dipasang lagi: `v install`, `v search`, `v update`
dan sisanya adalah subperintah `v`. Sebuah paket hanyalah modul, jadi memakainya
terlihat persis seperti meng-import modul standard library.

## Dasarnya

### Memasang

```bash
v install PACKAGE
```

Paket diunduh ke VMODULES - folder modul global. Jalankan
`v env` untuk melihat persis di mana itu; di Windows letaknya di bawah profil pengguna
(`...\.vmodules`), dan variabel lingkungan `VMODULES` menimpanya.

Setelah dipasang, import modulnya dengan nama:

```v ignore
import mypackage

fn main() {
    println(mypackage.hello())
}
```

Tidak ada path yang muncul di sumber. V menyelesaikan nama itu melalui jalur pencarian
modul: folder proyek dulu, lalu `vlib`, lalu VMODULES.

### Mencari

```bash
v search json
```

`v search` menanyakan registri dan mencetak paket yang cocok. Katalognya
terus berubah, jadi cari sebelum memasang alih-alih memercayai nama yang Anda
ingat.

### Mengelola yang sudah terpasang

```bash
v list                 # everything installed
v outdated             # installed modules that have newer versions
v show PACKAGE         # details of a package on VPM
v update PACKAGE       # update one
v update               # update all
v upgrade              # upgrade all outdated modules
v remove PACKAGE       # uninstall one
```

`v update` dan `v remove` juga menulis ulang `v.mod.lock` proyek ketika dijalankan
di dalam proyek, sehingga lock file tetap konsisten dengan yang terpasang.

### Dependensi di v.mod

Proyek mencatat kebutuhannya di `v.mod`:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Dengan paket terdaftar di sana, `v install` tanpa argumen memasang semuanya:

```bash
v install
```

String dependensi bisa berupa versi atau rentang, dan manifest bisa menyatakan lebih dari sekadar apa yang dipasang:

```v ignore
Module {
    dependencies: ['vsl@^0.1.47', 'nedpals.args@>=0.4.0 <0.6.0']
    dev_dependencies: ['markdown'] // needed by this project, not by its users
    min_v: '0.5.3'                 // refuse to resolve on an older V
}
```

VPM memilih rilis bertag yang memenuhi setiap persyaratan, dan melakukan backtracking ke rilis lama ketika terjadi konflik. `dependency_overrides` di manifest root bisa memaksa versi satu paket di seluruh graf.

Commit yang sudah diresolusi dicatat di `v.mod.lock`, di samping `v.mod`. Commit lock file
ketika Anda ingin setiap checkout proyek dibangun dengan versi dependensi
yang sama.

## Menyelam lebih dalam

### Instalasi lokal

`v install --local` menaruh paket ke folder modul proyek itu sendiri - folder
yang menyimpan `v.mod` - alih-alih VMODULES:

```bash
v install --local PACKAGE
```

Itu membuat proyek mandiri dan menjadikan dependensi bagian dari
checkout. `--locked` menolak me-resolusi dependensi secara berbeda dari
`v.mod.lock`, yang biasanya diinginkan CI.

Proyek dengan rentang punya update yang lebih presisi: `v update -p PACKAGE --precise REF` memilih satu ref persis sambil memeriksa setiap constraint, dan `v update --latest` melebarkan persyaratan langsung menjadi rentang caret untuk rilis stabil terbaru yang bisa diresolusi. `v install --frozen` memakai lock file tanpa menulisnya. Untuk melihat *mengapa* sebuah versi dipilih, `v why PACKAGE` menampilkan constraint setiap induknya dan `v mod graph` mencetak sisi dependensi beserta versinya.

### Menautkan modul yang sedang Anda kembangkan

Modul yang sedang Anda edit tidak dipasang - ia ditautkan. `v link` membuat symlink
proyek saat ini ke VMODULES, memakai field `name` dari `v.mod`-nya:

```bash
cd mymodule
v link
# now other projects can `import mymodule`
v unlink
```

Ini alur kerja untuk mengembangkan library dan pemakainya sekaligus:
edit library, jalankan pemakainya, lihat perubahannya seketika.

### Mengapa modul ini ada?

Dua perintah menjawab pertanyaan serupa dari sumber berbeda:

```bash
v mod why mymodule    # the import chain that brings it into the build
v mod graph           # dependency edges declared in v.mod
v why                 # the v.mod dependency graph
```

`v mod why` membaca statement `import` yang sebenarnya, jadi ia menjelaskan build-nya.
`v why` membaca manifest `v.mod`, tidak pernah menyentuh jaringan, dan menjelaskan
dependensi yang dideklarasikan - termasuk yang sudah tidak di-import apa pun.

### Rentang versi dan sumber lain

```bash
v install vsl@^0.1.47            # a version range
v install --git https://example.com/foo.git
v install --once PACKAGE        # only if not already installed
```

Rentang memilih tag yang memenuhi setiap persyaratan, melakukan backtracking antar rilis
bila perlu. Resolusi yang gagal mencetak rantai persyaratan sebelum mengubah
apa pun yang terpasang.

### Menjalankan tool

Sebuah paket bisa berupa program, bukan library:

```bash
v tool            # list the tool modules that can be seen
v tool greet      # build and run the module named greet
```

`v tool NAME` menyelesaikan nama itu seperti import, jadi aturan pencarian yang sama
berlaku. Ia membangun dan menjalankan kode dari jalur pencarian modul - kepercayaan yang sama
yang sudah Anda berikan pada sebuah paket ketika memasangnya.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Meng-import modul yang belum dipasang | `cannot import module "nosuchmodule" (not found)` | `v install PACKAGE` |
| Mengedit file di VMODULES langsung | Perubahan Anda hilang pada update berikutnya dan tidak ada di version control | Kembangkan di folder lalu `v link` |
| Lupa mendaftarkan dependensi di `v.mod` | Mesin lain tidak bisa mereproduksi build-nya | Tambahkan ke `dependencies` dan commit `v.mod.lock` |
| Mengharapkan `v why` membaca import | Ia hanya membaca manifest `v.mod` | Pakai `v mod why` |
| Menjalankan `v update` di proyek dan mengabaikan diff lock | `v.mod.lock` berubah bersama update | Tinjau dan commit perubahan lock |
| Mengira nama paket masih kosong | Registrinya berubah; sebuah nama bisa sudah dipakai | `v search` dulu |

## Referensi

| Perintah | Tujuan |
|---|---|
| `v install PACKAGE` | Pasang satu paket ke VMODULES |
| `v install` | Pasang semua yang ada di `v.mod` |
| `v install --local PACKAGE` | Pasang ke folder proyek |
| `v search TERM` | Cari di VPM |
| `v list` | Daftar paket terpasang |
| `v outdated` | Daftar paket yang punya update |
| `v show PACKAGE` | Tampilkan detail sebuah paket |
| `v update [PACKAGE]` | Perbarui satu atau semua |
| `v upgrade` | Upgrade semua modul yang usang |
| `v remove [PACKAGE]` | Hapus satu atau semua |
| `v link` / `v unlink` | Tambah / hapus proyek saat ini di VMODULES |
| `v mod why MODULE` | Tunjukkan rantai import sebuah modul |
| `v why` | Tunjukkan graf dependensi `v.mod` |
| `v tool [NAME]` | Daftar atau jalankan modul tool |
| `v env` | Cetak VMODULES, VROOT dan path terkait |

## Latihan

1. Jalankan `v search` untuk topik yang Anda minati, pasang sebuah paket, dan import
   di proyek sementara.
2. Tambahkan dependensi ke `v.mod`, lalu jalankan `v install` tanpa argumen dan periksa bahwa
   `v.mod.lock` muncul.
3. Buat modul kecil, `v link` ke VMODULES, pakai dari proyek kedua, lalu `v unlink` dan
   amati import-nya gagal.

## Berikutnya

[Bab 8: Koleksi](ch08-collections.md)
