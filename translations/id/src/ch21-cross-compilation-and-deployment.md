# Kompilasi Silang dan Deployment

Bahasa terkompilasi membuktikan nilainya di ujung pipeline: satu perintah menghasilkan biner tanpa runtime yang perlu dipasang. Bab ini membahas menargetkan sistem operasi lain, membangun biner rilis, dan mengemas hasilnya.

Satu gagasan di balik semua ini: V menghasilkan C untuk *target*, dan toolchain C menautkannya. `-os` dan `-arch` memilih target; apakah Anda mendapat executable bergantung pada apakah linker yang cocok tersedia.

## Dasarnya

### Membangun untuk host

Tanpa flag, `v file.v` menulis executable di samping sumbernya, dan `-o` menentukan di mana:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app` membuat `build/` bukan tebakan: V membuat path output.

### Memilih target

`-os` memilih sistem operasi dan `-arch` arsitektur CPU:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

Target yang diuji terus-menerus adalah `windows`, `linux` dan `macos`. `v help build-c` mencantumkan sisanya - `freebsd`, `openbsd`, `android`, `ios`, `haiku`, `wasm32` dan lainnya - tetapi dukungannya berubah seiring waktu, jadi output help dari `v` Anda sendiri adalah otoritasnya.

Rilis V sendiri menyertakan biner native Windows ARM64, jadi kompilernya juga berjalan native di platform itu. Kompilasi silang *ke* sebuah arsitektur tetap tunduk pada aturan toolchain host di bawah.

Apa yang sebenarnya terjadi bergantung pada host. Program yang hanya memakai V murni tidak butuh library target untuk *menghasilkan* kode, tetapi link akhirnya tetap menjalankan kompiler C untuk target. Di host Windows dengan kompiler default, target Linux berhenti di tahap link:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

Pesannya adalah instruksinya. Hasilkan C lalu serahkan ke toolchain yang tahu targetnya:

```bash
v -os linux -o app.c main.v
```

Di host dengan cross compiler yang cocok terpasang, perintah yang sama bisa langsung menautkan; `-cc` memilih kompiler C, dan variabel lingkungan `VCROSS_COMPILER_NAME` menimpa cross compiler default untuk satu sesi (help menyebut `x86_64-w64-mingw32-gcc` untuk target Windows dan `clang` untuk target Linux).

### Pseudo-target `cross`

`-os cross` meminta C portabel alih-alih biner:

```bash
v -os cross -o app.c main.v
```

Teks help-nya presisi soal ini: V tidak me-resolusi `$if` yang bergantung target saat menghasilkan kode; ia mempertahankan setiap cabang dan mengeluarkan kondisinya sebagai guard preprocessor C. Anda bisa melihat efeknya di file yang dihasilkan - build `-os linux` hanya berisi literal cabang Linux, sementara build `-os cross` berisi semuanya. Guard-nya berbentuk seperti ini:

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

Begitulah `vc/v.c` bootstrap dihasilkan: satu file C yang bisa diselesaikan kompiler platform mana pun.

### Kode khusus platform

`$if` berlaku saat kompilasi: hanya cabang yang cocok yang dihasilkan untuk target.

```v no_run
fn data_dir() string {
	$if windows {
		return 'C:/ProgramData/app'
	} $else $if macos {
		return '/Library/Application Support/app'
	} $else {
		return '/var/lib/app'
	}
}

fn main() {
	println(data_dir())
}
```

Blok ini `v no_run` karena outputnya berbeda per platform, tetapi itulah tepatnya intinya: cabang untuk platform yang salah tidak pernah dihasilkan, jadi cross build tidak pernah harus mengompilasi panggilan registry di Linux atau panggilan `epoll` di Windows.

## Menyelam lebih dalam

### Build produksi

`-prod` mengaktifkan optimasi V dan mengubah sebagian besar peringatan menjadi error:

```bash
v -prod -o app main.v
```

Bagian kedua itu yang berguna dalam praktik: variabel tak terpakai yang hanya peringatan di build normal menghentikan build produksi, jadi `-prod` sekaligus menjadi gerbang kualitas. Perbaiki peringatannya alih-alih membungkamnya.

Yang perlu diketahui sebelum Anda mengandalkannya:

- Waktu kompilasi naik.
- `-prod` adalah flag build, bukan mode run: bangun dulu, lalu jalankan binernya.
- TinyCC bukan kompiler `-prod`; V berhenti dengan `tcc is not allowed with -prod`.
- C yang teroptimasi tetap melewati kompiler C Anda. Jika toolchain-nya sendiri salah konfigurasi, error-nya error C, bukan error V.

### Konfigurasi saat build

`-d flag=value` mendefinisikan flag saat kompilasi, dibaca dengan `$d('flag', default)`:

```v
fn version() string {
	return $d('version', 'dev')
}

fn main() {
	println('app ${version()}')
}
```
```output
app dev
```

```bash
v -d version=1.4.2 -o app main.v
```

Mekanisme yang sama menggerakkan `$if`, termasuk flag yang hanya ada di sebagian build. Sufiks `?` berarti "mungkin tidak terdefinisi":

```v
fn main() {
	$if trace ? {
		println('trace on')
	} $else {
		println('trace off')
	}
}
```
```output
trace off
```

Jalankan biasa dan ia mencetak `trace off`; `v -d trace run trace.v` mencetak `trace on`. Dua flag yang sudah ditentukan datang dari mode build: `$if prod` bernilai true di build `-prod`, dan `$if debug` bernilai true di build `-g`.

### Build debug dan profil

`-g` menyimpan informasi debug dan mengatur `$if debug`, tempat untuk pemeriksaan yang mahal:

```v
fn main() {
	$if debug {
		println('checks enabled')
	} $else {
		println('checks disabled')
	}
}
```
```output
checks disabled
```

`v -g` mencetak `checks enabled`; build biasa mencetak `checks disabled`. Pemisahan yang sama dengan `-profile file.txt` mencatat waktu per fungsi - lihat [Bab 22](ch22-performance-and-benchmarking.md).

### Backend

Backend default adalah `c`. `v help build` mencantumkan yang lain, dan kematangannya berbeda-beda:

- `-b native` mengompilasi ke kode mesin tanpa C. Di host amd64 ia terbatas pada Linux/amd64: di Windows ia berhenti dengan `the amd64 backend currently supports only linux/amd64`.
- `-b js` menghasilkan JavaScript untuk runtime JS seperti Node. Periksa `v help build-js` untuk apa yang didukung build Anda - backend ini eksperimental dan tidak setiap konstruk V selamat dalam perjalanannya.

Untuk deployment, default yang aman tetap backend C: ia menjangkau setiap platform yang didukung V, dan binernya adalah executable native biasa.

### Mengirim biner

Pipeline rilis untuk CLI kecil:

```bash
set -e
v fmt -verify .
v vet .
v -prod -o dist/app-linux-amd64 -os linux -arch amd64 main.v
v -prod -o dist/app-windows-amd64.exe -os windows -arch amd64 main.v
```

`v fmt -verify` gagal ketika file perlu diformat, dan `v vet` melaporkan konstruksi mencurigakan - keduanya gerbang yang baik. Arsipkan setiap biner dengan checksum dan beri nama file yang bisa dipasang pengguna tanpa README.

Biner V produksi membawa runtime V di dalamnya; yang masih ditautkannya adalah library C sistem operasi. Static linking menghapus bahkan ketergantungan itu dan merupakan pekerjaan toolchain C, yang diteruskan V:

```bash
v -cflags "-static" -o app main.v
```

`-cflags` dan `-ldflags` diteruskan ke kompiler C apa adanya. Di Linux berbasis musl Anda juga bisa mematok libc dengan `-musl`, yang diperiksa cabang `$if musl ?` di kode library.

### Image container

Karena biner rilis sudah mandiri, tahap runtime-nya sepele. Build multi-stage menjauhkan kompiler dari image akhir:

```dockerfile ignore
FROM vlang/v:latest AS build
WORKDIR /src
COPY . .
RUN v -prod -o /out/server main.v

FROM alpine:3.20
COPY --from=build /out/server /usr/local/bin/server
CMD ["server"]
```

### Menyematkan aset

Server yang butuh file CSS dan favicon lebih mudah dikirim ketika keduanya hidup di dalam biner. `v bin2v` mengubah file menjadi sumber V:

```bash
v bin2v -m main -w assets.v static/style.css static/logo.png
```

File yang dihasilkan menyimpan setiap file sebagai konstanta:

```v ignore
const style_css = [u8(104), 101, ...]!

fn main() {
	println(style_css.bytestr()) // the original bytes as a string
}
```

`bytestr()` mengubah array byte kembali menjadi `string`. Konstanta yang dihasilkan bersifat privat bagi modulnya, jadi hasilkan ke modul yang memakainya - biasanya `main`, seperti di atas. Binernya lalu tidak punya kejutan working directory: asetnya selalu ada.

### Memperbarui toolchain

`v up` memperbarui kompiler ke versi terbaru dari repositori V, dan sekaligus memeriksa TinyCC yang dibundel:

```bash
v up
```

Jalankan di antara rilis, bukan di tengahnya - kompiler baru bisa menambah peringatan yang diubah build `-prod` menjadi error.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Cross-link ke OS lain tanpa toolchain target | `linking target linux/amd64 from host windows/amd64 is not supported by the default C compiler` | `-o app.c` lalu build dengan toolchain target, atau build di target |
| `-os linux -arch arm64` dari host Windows | Sysroot bawaan hanya berisi file runtime x86_64 | Build untuk arm64 di target atau di CI |
| Mengira `-os` menjalankan binernya | Cross build menghasilkan file yang tidak bisa dijalankan di host | Jalankan di target (atau emulator) |
| `-prod` dengan TinyCC default | `tcc is not allowed with -prod` | Pakai gcc atau clang |
| Output bergantung platform di test | Output yang diharapkan berbeda per OS | Uji cabang per platform dengan `$if` dan assert per cabang |
| Commit sebelum memformat | `v fmt -verify` menggagalkan pipeline | Jalankan `v fmt -w .` |

## Referensi

| Flag / perintah | Arti |
|---|---|
| `-o path` | Path output; direktori induknya dibuat |
| `-os <os>` | Sistem operasi target |
| `-os cross` | C portabel, semua cabang `$if` dipertahankan sebagai guard |
| `-arch <arch>` | Arsitektur CPU target |
| `-cc <compiler>` | Kompiler C yang dipakai |
| `-prod` | Build teroptimasi; sebagian besar peringatan menjadi error |
| `-g` | Build debug; mengatur `$if debug` |
| `-d flag[=value]` | Define saat kompilasi, dibaca dengan `$d` |
| `-gc <mode>` | Pilihan garbage collector; `-gc none` menonaktifkannya |
| `-cflags <flag>` | Teruskan flag ke kompiler C |
| `-ldflags <flag>` | Teruskan flag ke linker |
| `-musl` / `-glibc` | Patok libc target |
| `-b <backend>` | `c` (default), `native`, `js`, ... |
| `v bin2v` | Sematkan file sebagai sumber V |
| `v up` | Perbarui kompiler V |
| `v fmt -verify .` / `v vet .` | Gerbang format dan lint |

## Latihan

1. Cross-compile "hello, world" untuk Windows dari mesin Anda, dan periksa tipe binernya dengan `file app.exe`.
2. Tambahkan define `-d version=` ke sebuah program dan cetak dari `$d`.
3. Tulis program yang mencetak OS untuk mana ia *dikompilasi*, build untuk dua target ke output `.c`, dan temukan cabang yang terpilih di setiap file yang dihasilkan.
