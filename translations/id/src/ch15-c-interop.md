# Bab 15: Interop C

V dikompilasi ke C, dan itu membuat interop C luar biasa langsung: Anda menyertakan header C, menulis ulang deklarasi fungsi yang Anda butuhkan di sisi V, lalu memanggilnya. Pintu yang sama membuka dua arah - fungsi V yang ditandai `@[export]` bisa ditautkan dari C. Bab ini membahas memanggil C, dipanggil dari C, dan aturan tipe serta memori yang menentukan apakah batasnya aman.

Simpan panggilan `C.` di file bernama `foo.c.v` bila bisa: sufiks itu memberi tahu kompiler (dan pembaca) bahwa file tersebut spesifik backend, dan memungkinkan `-Wimpure-v` menandai interop yang lolos ke kode biasa.


## Di bab ini

- [Memanggil C](ch15-01-calling-c.md)
- [Callback](ch15-02-callbacks.md)
- [Memanggil V dari C](ch15-03-calling-v-from-c.md)
- [Assembly inline](ch15-04-inline-assembly.md)

## Menyelam lebih dalam

### Struct C

Struct C dideklarasikan ulang sebagai `struct C.Name`. Anda hanya perlu field yang dipakai, tetapi tipe dan urutannya harus cocok dengan definisi C. `int` C adalah 32 bit, jadi tipe field-nya `i32` - `int` milik V sendiri 64 bit pada target 64-bit:

```v
#include <time.h>

struct C.tm {
	tm_sec  i32
	tm_min  i32
	tm_hour i32
	tm_mday i32
	tm_mon  i32
	tm_year i32
}

fn C.gmtime(&i64) &C.tm

fn main() {
	t := i64(0)
	tm := C.gmtime(&t)
	println('${tm.tm_year + 1900}-${tm.tm_mon + 1}-${tm.tm_mday}')
}
```
```output
1970-1-1
```

Epoch adalah timestamp tetap, jadi outputnya tidak bergantung pada tanggal hari ini. `C.gmtime` mengembalikan pointer, dan V melakukan dereference field-nya otomatis.

Ketika tipe C adalah typedef dari struct anonim, tambahkan `@[typedef]`. Handle opaque seperti `FILE` hanya butuh namanya - tanpa field - karena pointer-nya saja yang pernah disentuh V:

```v ignore
#include <stdio.h>

@[typedef]
struct C.FILE {}

fn C.fopen(const_filename &char, const_mode &char) &C.FILE
fn C.fclose(stream &C.FILE) int
```

### Direktif dan flag

| Direktif | Efek |
|---|---|
| `#include "file.h"` | Tempel header ke C yang dihasilkan |
| `#include <file.h>` | Sama, untuk header sistem |
| `#flag -lm` | Teruskan flag ke kompiler/linker C |
| `#flag -I/path` | Tambahkan direktori include |
| `#flag -L/path` | Tambahkan direktori library |
| `#flag linux -lm` | Terapkan flag hanya saat menargetkan Linux |

Setiap flag di barisnya sendiri. `#include` hanya memengaruhi sisi C: V tetap butuh deklarasi `fn C.` untuk semua yang Anda panggil.

### Tipe lintas batas

| C | V |
|---|---|
| `int` (field struct) | `i32` |
| `int` (signature fungsi) | `int` |
| `unsigned` / `size_t` | `uint` |
| `float` / `double` | `f32` / `f64` |
| `char*` | `charptr` atau `&char` |
| `const char*` | `const_name &char` |
| `void*` | `voidptr` |
| `T*` | `&T` |
| function pointer | `fn (...) ...` |

`C.int` bukan tipe yang bisa dipakai di ekspresi V - `C.int(42)` adalah error tentang fungsi C yang tidak dikenal. Pakai tipe V sendiri; pemetaan di atas adalah yang akan dilihat sisi C.

### `unsafe` dan memori

Cast pointer dan membaca melalui pointer C membutuhkan `unsafe`:

```v ignore
raw := voidptr(0)
ip := unsafe { &int(raw) }   // treat a voidptr as &int
val := unsafe { *ip }        // read through it
```

Aturan yang menjaganya tetap sehat:

- Pointer yang diteruskan ke C harus tetap valid selama C memakainya. Jangan biarkan nilai V pemiliknya keluar dari scope, dan jangan biarkan GC memindahkannya.
- Pointer C yang disimpan di V tidak boleh hidup lebih lama dari objek C yang ditunjuknya.
- Jaga setiap blok `unsafe` tetap kecil dan komentari mengapa cast-nya valid.

### Menerjemahkan C ke V

`v translate` mengonversi sumber C ke V:

```bash
v translate myheader.h
```

Ia bergantung pada alat C2V eksternal, yang diunduh V ke `~/.vmodules/c2v` saat pertama dipakai. Hasilnya adalah titik awal: kode terjemahan sering perlu dirapikan, dan tipe khas V (`string` alih-alih `char*`) harus diadopsi secara manual.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `C.int(42)` | Compile error: unknown C function | Pakai `i32(42)` atau `int(42)` |
| `c'hello ${name}'` | Teksnya diambil apa adanya | Bangun string V, teruskan `.str` |
| Tidak ada deklarasi `fn C.` | Compile error: unknown function | Deklarasikan fungsi C dengan tipe V |
| `#include` tidak ada | Error kompiler C, bukan error V | Tambahkan header-nya |
| `-lm` tidak ada di Linux | Linker error untuk `sqrt`, `sin`, ... | `#flag linux -lm` |
| Field `int` di struct C yang dideklarasikan ulang | Ukuran dan tata letak salah pada 64-bit | Pakai `i32` |
| Membaca pointer C setelah pemiliknya mati | Perilaku tak terdefinisi | Jaga pemiliknya tetap hidup |
| `cstring_to_vstring(p)` di luar `unsafe` | Peringatan kompiler tentang panggilan unsafe | Bungkus dengan `unsafe { }` |

## Referensi

| Bentuk | Arti |
|---|---|
| `#include <x.h>` | Sertakan header C |
| `#flag -lm` | Teruskan flag kompiler/linker |
| `fn C.name(args) ret` | Deklarasikan fungsi C |
| `c'text'` | Literal string C (tanpa interpolasi) |
| `s.str` | `char*` di balik string V |
| `unsafe { cstring_to_vstring(p) }` | Salin string C ke string V |
| `struct C.Name { ... }` | Deklarasikan ulang struct C |
| `@[typedef] struct C.Name {}` | Deklarasikan ulang struct C yang di-typedef |
| `@[export: 'name']` | Ekspor fungsi V ke C |
| `voidptr` / `byteptr` / `charptr` | Pointer tanpa tipe / byte / teks |
| `v -shared -o lib.so file.v` | Bangun shared library |
| `v -o out.c file.v` | Hasilkan C alih-alih mengompilasi |
| `v translate file.c` | Terjemahkan C ke V (butuh C2V) |

## Latihan

1. Deklarasikan dan panggil `abs` C dari `<stdlib.h>` untuk `int`, lalu `fabs` C dari `<math.h>` untuk `f64`.
2. Tulis fungsi V `fn clamp(x int, lo int, hi int) int`, ekspor sebagai `v_clamp`, dan bangun sebagai shared library. Periksa simbolnya dengan `objdump -p lib.dll | findstr v_clamp` (atau `nm` di Unix).
3. Urutkan array string di C dengan `qsort` dan callback V. Petunjuk: elemennya adalah pointer `&char`, dan callback membandingkan dua nilai `&&char` dengan `C.strcmp`.

## Menyertakan header dan meneruskan flag

```v ignore
#include "myheader.h"
#flag -lm
#flag -I/path/to/include
#flag -L/path/to/lib
```

`#include` menempelkan header C ke C yang dihasilkan. `#flag` meneruskan satu flag ke kompiler C untuk modul ini - library (`-l`), path include (`-I`) dan path library (`-L`).

## Mendeklarasikan fungsi C

Fungsi C dideklarasikan seperti fungsi V dengan `C.` di namanya dan tanpa body:

```v ignore
fn C.my_c_function(int) int
fn C.sqrt(f64) f64
```

Berikut satu yang berjalan:

```v
#flag -lm
#include "math.h"

fn C.sqrt(f64) f64

fn main() {
    println(C.sqrt(16.0))
}
```
```output
4.0
```

## Tipe lintas batas

| C | V |
|---|---|
| `int` | `int` |
| `float` | `f32` |
| `double` | `f64` |
| `void*` | `voidptr` |
| `T*` | `&T` |

Literal string C ditulis `c'text'`.

## Mengekspor fungsi V ke C

```v ignore
@[export: 'my_v_function']
fn my_v_function(x int) int {
	return x * 2
}
```

Sisi C melihat fungsi bernama `my_v_function`.

## Aturan memori

- Pointer V yang diserahkan ke C tidak boleh dibebaskan atau dipindahkan selama C memegangnya.
- C tidak boleh menyimpan pointer itu setelah objek V keluar dari scope.
- Jaga setiap blok `unsafe` sekecil mungkin, dengan komentar yang menjelaskan mengapa ia
  sound.

## Membangun

```bash
v main.v                      # default C backend
v -cc gcc main.v              # choose the C compiler
v -cflags "-O2" main.v        # extra C compiler flags
v -shared -o libmylib.so mylib.v   # build a shared library
```

## Referensi

| Bentuk | Arti |
|---|---|
| `#include "x.h"` | Sertakan header C |
| `#flag -lm` | Teruskan flag ke kompiler C |
| `fn C.f(int) int` | Deklarasikan fungsi C |
| `c'text'` | Literal string C |
| `@[export: 'name']` | Ekspor fungsi V dengan nama C |
| `voidptr` | Pointer C tanpa tipe |
| `unsafe { ... }` | Pekerjaan pointer yang tidak bisa diperiksa kompiler |

## Berikutnya

[Bab 16: Testing](ch16-testing.md)
