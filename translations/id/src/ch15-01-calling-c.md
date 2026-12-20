# Memanggil C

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

## Literal string C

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

## Meneruskan string V ke C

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

## Fungsi C variadic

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
