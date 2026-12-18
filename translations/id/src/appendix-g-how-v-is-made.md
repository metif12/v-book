# Lampiran G: Cara V Dibuat

V ditulis dalam V. Kompiler yang Anda jalankan adalah program V yang mengompilasi dirinya sendiri - sifat yang disebut *self-hosting* - dan seluruh toolchain dikirim sebagai sumber yang bisa Anda baca.

## Pipeline

Kompiler mengubah teks menjadi program lain. V melakukannya bertahap, masing-masing sebuah direktori di bawah `vlib/v/`:

| Tahap | Direktori | Tugas |
|---|---|---|
| Scan | `scanner/`, `token/` | Memecah teks sumber menjadi token |
| Parse | `parser/` | Membangun pohon sintaks |
| Check | `checker/` | Memeriksa tipe dan melaporkan error |
| Transform | `transform/`, `markused/` | Menulis ulang dan memangkas pohon |
| Generate | `gen/` | Menghasilkan bahasa target |

Kompiler yang menjalankan pipeline ini adalah **V3**, yang menjadi default sejak V 0.5.3. Kompiler kompatibilitas yang lebih lama dan flag `-new-compiler`-nya dihapus pada rilis itu.

Outputnya menuju salah satu backend di `gen/`:

- `gen/c/` - backend C utama: sumber V menjadi C, lalu kompiler C membangun binernya.
- `gen/js/` - output JavaScript untuk `-b js`.
- `gen/amd64/`, `gen/arm64/` - backend kode mesin native.
- `gen/wasm/` - WebAssembly.
- `gen/v/` - generator V-ke-V.

Secara default V mengompilasi melalui C memakai TCC bawaan untuk build cepat; `-cc gcc` atau `-cc clang` mengganti kompiler C, dan `-b js` atau `-b native` mengganti backend.

Anda bisa melihat sendiri C yang dihasilkan:

```bash
v -o program.c program.v    # write the C instead of a binary
```

Perintah yang sama yang diarahkan ke sumber kompiler sendiri menghasilkan C kompilernya - begitulah file bootstrap di bawah dibuat.

## Bootstrap dan v self

`vc/v.c` adalah versi C kompiler yang dihasilkan, di-commit ke repositori. Ia ada agar V bisa dibangun oleh kompiler C biasa sebelum ada kompiler V:

1. Kompiler C membangun `vc/v.c` menjadi `v` yang berfungsi.
2. `v` itu mengompilasi sumber V yang sebenarnya.
3. `./v self` membangun ulang kompiler dari sumbernya sendiri.

## Alat command-line

| Direktori | Isinya |
|---|---|
| `cmd/v/` | Front end `v`: parsing argumen dan dispatch |
| `cmd/tools/` | Alat di balik subperintah: `vpm`, `vcreate` (`v new`/`v init`), `vdoc`, dan lainnya |
| `vlib/v/driver/` | Driver kompiler: menjalankan pipeline dan backend-nya |

Alat-alatnya adalah program V biasa: `v install` menjalankan tool `vpm`, persis seperti skrip `tools/` milik buku ini.

## Test suite adalah spesifikasinya

V belum punya spesifikasi bahasa formal. Rujukannya adalah `doc/docs.md` plus test kompiler:

- `vlib/v/tests/` - perilaku bahasa, satu program kecil per fitur.
- `vlib/v/parser/tests/`, `vlib/v/checker/tests/` - diagnostik yang diharapkan.
- `vlib/v/slow_tests/` - kasus yang lebih besar dan lambat.

Ketika dokumentasi dan implementasi berselisih, kompiler dan test-nya adalah sumber kebenarannya - itulah sebabnya setiap klaim di buku ini diperiksa terhadap kompiler.

## Membaca sumbernya

Kompiler cukup kecil untuk dijelajahi:

1. Mulai dari `cmd/v/v.v` - titik masuknya.
2. Ikuti satu perintah, misalnya `v run file.v`, ke `vlib/v/driver/`.
3. Baca `scanner` → `parser` → `checker` → `gen/c` dalam urutan itu.

Setiap modul di bawah `vlib/` mengikuti aturan yang diajarkan buku ini: sebuah direktori adalah modul, dan `module <name>` cocok dengannya.

## Berikutnya

[Lampiran H: Latihan](appendix-h-exercises.md)
