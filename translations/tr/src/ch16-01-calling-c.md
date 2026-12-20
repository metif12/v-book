# C çağırmak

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

İşi üç satır yapar:

- `#include <math.h>` üretilen C'ye yapıştırılır, böylece C derleyicisi gerçek
  bildirimi görür.
- `fn C.sqrt(f64) f64` yalnızca çağırdığınız fonksiyonu V tipleriyle yeniden
  bildirir. V başlığı ayrıştırmaz, yani bu satırı yazana kadar `sqrt` hakkında
  hiçbir şey bilmez. Gövdeye ihtiyacı yoktur - uygulama C kütüphanesinde yaşar.
- `#flag linux -lm` yalnızca Linux'ta `-lm`'yi C bağlayıcısına geçirir, çünkü
  `sqrt` matematik kütüphanesinde yaşar. Windows'ta satır yok sayılır ve program
  yine derlenir.

Parametre adları bir `C.` bildiriminde isteğe bağlıdır; önemli olan yalnızca tiplerdir.

## C string sabitleri

Metin alan C fonksiyonları genellikle bir `char*` alır. V'de bir C string sabitini `c'...'` ile yazın - bu, bir V string'i değil, sıfırla sonlanan bir C string'idir:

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

`byteptr` ham baytlara bir pointer'dır - `puts`'un C string argümanı için kabul ettiği tip. `c'...'` sıradan V string'lerinin aksine enterpolasyon **yapmaz**:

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

`hello ${name}` metnini olduğu gibi yazdırır. Önce string'i V tarafında oluşturun, sonra C gösterimini geçin.

## V string'lerini C'ye geçirme

Bir V string'i sıfırla sonlanır ve `str` alanı alttaki `char*`'tır. Parametreyi `charptr` (ya da `&char`) olarak bildirin ve `s.str` geçin:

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

`uint` dönüş değeri için C'nin `size_t`'iyle eşleşir. C pointer'ı kullandığı sürece V string'i canlı kalmalıdır - bu burada garantidir, çünkü çağrı `s` kapsamdan çıkmadan önce döner.

Diğer yöne gelirken `cstring_to_vstring` bir C string'ini V string'ine kopyalar. Güvensizdir çünkü V pointer'ın geçerli ya da sonlandırılmış olduğunu kontrol edemez:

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

## Variadic C fonksiyonları

`printf` ve ailesi bir format artı değişken sayıda argüman alır. V bunları `...voidptr` olarak ve format parametresini `const_format &char` olarak bildirir, böylece `const` kaybolmaz:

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

Bir V string'i için `name.str`, sayılar için değerin kendisini geçin. C derleyicisi formatı argümanlara karşı kontrol edemez - yanlış bir `%` belirteci V hatası değil, tanımsız davranıştır.
