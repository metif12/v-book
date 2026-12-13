# Bab 16: Interop C

V dikompilasi ke C, dan itu membuat interop C luar biasa langsung: Anda menyertakan header C, menulis ulang deklarasi fungsi yang Anda butuhkan di sisi V, lalu memanggilnya. Pintu yang sama membuka dua arah - fungsi V yang ditandai `@[export]` bisa ditautkan dari C. Bab ini membahas memanggil C, dipanggil dari C, dan aturan tipe serta memori yang menentukan apakah batasnya aman.

Simpan panggilan `C.` di file bernama `foo.c.v` bila bisa: sufiks itu memberi tahu kompiler (dan pembaca) bahwa file tersebut spesifik backend, dan memungkinkan `-Wimpure-v` menandai interop yang lolos ke kode biasa.

## Dasarnya

### Memanggil fungsi C

```v
#flag linux -lm
#include <math.h>

fn C.sqrt(f64) f64

fn main() {
	println(C.sqrt(16.0))
}
```
```output
4.0
```

Tiga baris yang bekerja:

- `#include <math.h>` ditempelkan ke C yang dihasilkan, jadi kompiler C melihat deklarasi yang sebenarnya.
- `fn C.sqrt(f64) f64` mendeklarasikan ulang hanya fungsi yang Anda panggil, dengan tipe V. V tidak mem-parse header itu, jadi ia tidak tahu apa-apa tentang `sqrt` sampai Anda menulis baris ini. Tidak perlu body - implementasinya ada di library C.
- `#flag linux -lm` meneruskan `-lm` ke linker C hanya di Linux, tempat `sqrt` berada di library math. Di Windows baris itu diabaikan dan program tetap bisa dibangun.

Nama parameter opsional dalam deklarasi `C.`; hanya tipenya yang penting.

### Literal string C

Fungsi C yang menerima teks biasanya menerima `char*`. Di V, tulis literal string C dengan `c'...'` - itu string C ber-terminator nol, bukan string V:

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	C.puts(c'Hello, World!')
}
```
```output
Hello, World!
```

`byteptr` adalah pointer ke byte mentah - tipe yang diterima `puts` untuk argumen string C-nya. `c'...'` **tidak** melakukan interpolasi, berbeda dengan string V biasa:

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	name := 'V'
	println(name)
	C.puts(c'hello ${name}')
}
```
```output
V
hello ${name}
```

Ia mencetak teks literal `hello ${name}`. Bangun stringnya di sisi V dulu, lalu teruskan representasi C-nya.

### Meneruskan string V ke C

String V ber-terminator nol, dan field `str`-nya adalah `char*` di baliknya. Deklarasikan parameternya sebagai `charptr` (atau `&char`) dan teruskan `s.str`:

```v
#include <string.h>

fn C.strlen(charptr) uint

fn main() {
	s := 'hello'
	println(s.len)
	println(C.strlen(charptr(s.str)))
	println(C.strlen(c'world'))
}
```
```output
5
5
5
```

`uint` cocok dengan `size_t` C untuk nilai kembalian. String V harus tetap hidup selama C memakai pointer itu - yang dijamin di sini, karena pemanggilannya kembali sebelum `s` keluar dari scope.

Arah sebaliknya, `cstring_to_vstring` menyalin string C ke string V. Ia unsafe karena V tidak bisa memeriksa bahwa pointer-nya valid atau ber-terminator:

```v
#include <stdlib.h>

fn C.getenv(&char) &char

fn main() {
	p := C.getenv(c'PATH')
	if p == unsafe { nil } {
		println('PATH is not set')
		return
	}
	s := unsafe { cstring_to_vstring(p) }
	println(s.len > 0)
}
```
```output
true
```

### Fungsi C variadic

`printf` dan keluarganya menerima format plus sejumlah argumen yang bervariasi. V mendeklarasikannya sebagai `...voidptr`, dan parameter formatnya sebagai `const_format &char` agar `const` tidak hilang:

```v
#include <stdio.h>

fn C.printf(const_format &char, ...voidptr) int

fn main() {
	name := 'V'
	C.printf(c'hello %s\n', name.str)
	C.printf(c'number %d\n', 42)
}
```
```output
hello V
number 42
```

Teruskan `name.str` untuk string V dan nilainya sendiri untuk angka. Kompiler C tidak bisa memeriksa format terhadap argumennya - spesifier `%` yang salah adalah perilaku tak terdefinisi, bukan error V.

### Callback

Fungsi C yang menerima pointer fungsi menerima fungsi V dengan signature yang cocok. `atexit` adalah contoh terkecil:

```v
#include <stdio.h>
#include <stdlib.h>

fn C.atexit(fn ())

fn goodbye() {
	println('goodbye from V')
}

fn main() {
	C.atexit(goodbye)
	println('main ends')
}
```
```output
main ends
goodbye from V
```

Kasus yang lebih menarik adalah `qsort`, di mana C memanggil fungsi perbandingan Anda berkali-kali:

```v
#include <stdlib.h>

fn C.qsort(base voidptr, nmemb uint, size uint, compar fn (const_a voidptr, const_b voidptr) int)

fn compare(a voidptr, b voidptr) int {
	va := unsafe { &int(a) }
	vb := unsafe { &int(b) }
	return *va - *vb
}

fn main() {
	mut nums := [3, 1, 2]
	C.qsort(nums.data, nums.len, sizeof(int), compare)
	println(nums)
}
```
```output
[1, 2, 3]
```

Callback menerima pointer tanpa tipe, jadi ia meng-cast-nya kembali ke `&int` di dalam `unsafe`. `nums.data` adalah buffer array, `nums.len` panjangnya, dan `sizeof(int)` ukuran elemennya - ketiganya persis yang diharapkan `qsort`.

### Memanggil V dari C

Tandai fungsi yang harus dilihat C dengan `@[export: 'name']`:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

Bangun sebagai shared library:

```bash
v -shared -o libvmath.so mylib.v
```

Di sisi C, simbol yang diekspor adalah `v_add`:

```c
#include <stdio.h>

// V's int is 64-bit on 64-bit targets: match it with long long.
extern long long v_add(long long a, long long b);

int main() {
	printf("%lld\n", v_add(2, 3));
	return 0;
}
```

```bash
gcc main.c libvmath.so -o main
```

Hanya fungsi `@[export]` yang terlihat di library - fungsi V biasa tidak. Jika sisi C adalah bagian dari build yang lebih besar, Anda juga bisa meminta C source ke V lalu mengompilasinya sendiri:

```bash
v -o out.c mylib.v
```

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

## Berikutnya

[Bab 17: Fitur Lanjutan](ch17-advanced-features.md)
