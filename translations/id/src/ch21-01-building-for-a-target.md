# Building for a Target

Tanpa flag, `v file.v` menulis executable di samping sumbernya, dan `-o` menentukan di mana:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app` membuat `build/` bukan tebakan: V membuat path output.

## Memilih target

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
