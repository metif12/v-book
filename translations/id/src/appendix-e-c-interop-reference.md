# Lampiran E: Referensi Interop V dan C

V dikompilasi melalui C, jadi berbicara dengan C itu langsung: sertakan header, deklarasikan fungsinya, dan V menghasilkan pemanggilannya. Lampiran ini referensi cepatnya; tur berpemandunya adalah [Bab 16: Interop C](ch16-c-interop.md).

Konvensi yang layak diikuti sejak hari pertama: simpan panggilan `C.` di file bernama `foo.c.v` (dan panggilan `JS.` di `foo.js.v`). Dengan begitu kompiler tahu kode mana yang spesifik backend, dan `-Wimpure-v` bisa menandai panggilan interop yang lolos ke kode biasa.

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

[Lampiran F: Terjemahan](appendix-f-translations.md)
