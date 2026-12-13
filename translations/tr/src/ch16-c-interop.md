# Bölüm 16: C Birlikte Çalışma

V C'ye derlenir ve bu C birlikte çalışmayı olağandışı biçimde doğrudan kılar: bir C başlığı dahil edersiniz, ihtiyacınız olan fonksiyonları V tarafında yeniden bildirirsiniz ve onları çağırırsınız. Aynı kapı iki yöne de açılır - `@[export]` işaretli bir V fonksiyonu C'den bağlanabilir. Bu bölüm C'yi çağırmayı, C'den çağrılmayı ve sınırın güvenli olup olmadığına karar veren tip ve bellek kurallarını kapsar.

Mümkün olduğunda `C.` çağrılarını `foo.c.v` adlı dosyalarda tutun: sonek derleyiciye (ve okuyuculara) dosyanın arka uca özgü olduğunu söyler ve `-Wimpure-v`'nin sıradan koda kaçmış birlikte çalışmayı işaretlemesini sağlar.

## Temeller

### Bir C fonksiyonunu çağırma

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

### C string sabitleri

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

### V string'lerini C'ye geçirme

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

### Variadic C fonksiyonları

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

### Callback'ler

Fonksiyon pointer'ı alan bir C fonksiyonu, imzası uyan bir V fonksiyonunu kabul eder. En küçük örnek `atexit`'tir:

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

Daha ilginç durum, C'nin karşılaştırma fonksiyonunuzu birçok kez çağırdığı `qsort`'tur:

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

Callback tipsiz pointer'lar alır, bu yüzden onları `unsafe` içinde `&int`'e geri dönüştürür. `nums.data` dizinin tamponu, `nums.len` uzunluğu ve `sizeof(int)` öğe boyutudur - üçü de `qsort`'un beklediği şeydir.

### C'den V çağırma

C'nin görmesi gereken fonksiyonları `@[export: 'name']` ile işaretleyin:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

Onu paylaşımlı bir kütüphane olarak derleyin:

```bash
v -shared -o libvmath.so mylib.v
```

C tarafında dışa aktarılan sembol `v_add`'dir:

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

Kütüphanede yalnızca `@[export]` fonksiyonlar görünür - düz bir V fonksiyonu değil. C tarafı daha büyük bir derlemenin parçasıysa V'den C kaynağı isteyip kendiniz derleyebilirsiniz:

```bash
v -o out.c mylib.v
```

## Derinlemesine

### C struct'ları

Bir C struct'ı `struct C.Name` olarak yeniden bildirilir. Yalnızca kullandığınız alanlara ihtiyacınız vardır, ama tipleri ve sıraları C tanımıyla eşleşmelidir. C `int` 32 bittir, yani alan tipi `i32`'dir - V'nin kendi `int`'i 64 bitlik bir hedefte 64 bittir:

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

Epoch sabit bir zaman damgasıdır, bu yüzden çıktı bugünün tarihine bağlı değildir. `C.gmtime` bir pointer döndürür ve V alanları otomatik olarak başvuru çözer.

C tipi anonim bir struct'ın typedef'i olduğunda `@[typedef]` ekleyin. `FILE` gibi opak bir tutamaç yalnızca adı gerektirir - alan yok - çünkü V'nin dokunduğu tek şey pointer'dır:

```v ignore
#include <stdio.h>

@[typedef]
struct C.FILE {}

fn C.fopen(const_filename &char, const_mode &char) &C.FILE
fn C.fclose(stream &C.FILE) int
```

### Direktifler ve bayraklar

| Direktif | Etkisi |
|---|---|
| `#include "file.h"` | Bir başlığı üretilen C'ye yapıştır |
| `#include <file.h>` | Aynısı, sistem başlıkları için |
| `#flag -lm` | C derleyicisine/bağlayıcısına bir bayrak geçir |
| `#flag -I/path` | Bir include dizini ekle |
| `#flag -L/path` | Bir kütüphane dizini ekle |
| `#flag linux -lm` | Bayrağı yalnızca Linux hedeflenirken uygula |

Her bayrak kendi satırına gider. `#include` yalnızca C tarafını etkiler: V çağırdığınız her şey için hâlâ `fn C.` bildirimlerine ihtiyaç duyar.

### Sınırın ötesindeki tipler

| C | V |
|---|---|
| `int` (struct alanı) | `i32` |
| `int` (fonksiyon imzası) | `int` |
| `unsigned` / `size_t` | `uint` |
| `float` / `double` | `f32` / `f64` |
| `char*` | `charptr` ya da `&char` |
| `const char*` | `const_name &char` |
| `void*` | `voidptr` |
| `T*` | `&T` |
| fonksiyon pointer'ı | `fn (...) ...` |

`C.int` V ifadelerinde kullanabileceğiniz bir tip değildir - `C.int(42)` bilinmeyen bir C fonksiyonu hakkında bir hatadır. V'nin kendi tiplerini kullanın; yukarıdaki eşleme C tarafının göreceği şeydir.

### `unsafe` ve bellek

Pointer dönüşümleri ve bir C pointer'ı üzerinden okumak `unsafe` gerektirir:

```v ignore
raw := voidptr(0)
ip := unsafe { &int(raw) }   // treat a voidptr as &int
val := unsafe { *ip }        // read through it
```

Bunu sağlam tutan kurallar:

- C'ye geçirilen bir pointer, C onu kullandığı sürece geçerli kalmalıdır. Sahip
  V değerinin kapsamdan çıkmasına izin vermeyin ve GC'nin onu taşımasına izin
  vermeyin.
- V'de saklanan bir C pointer'ı, işaret ettiği C nesnesinden daha uzun
  yaşamamalıdır.
- Her `unsafe` bloğunu küçük tutun ve dönüşümün neden geçerli olduğunu yorumla
  açıklayın.

### C'yi V'ye çevirme

`v translate` C kaynağını V'ye çevirir:

```bash
v translate myheader.h
```

Harici C2V aracına dayanır ve V onu ilk kullanımda `~/.vmodules/c2v` içine indirir. Sonuç bir başlangıç noktasıdır: çevrilen kod çoğunlukla temizlenmeye ihtiyaç duyar ve V'ye özgü tipler (`char*` yerine `string`) elle benimsenmelidir.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `C.int(42)` | Derleme hatası: unknown C function | `i32(42)` ya da `int(42)` kullanın |
| `c'hello ${name}'` | Metin olduğu gibi alınır | Bir V string oluşturun, `.str` geçin |
| `fn C.` bildirimi yok | Derleme hatası: unknown function | C fonksiyonunu V tipleriyle bildirin |
| Eksik `#include` | V hatası değil, C derleyici hatası | Başlığı ekleyin |
| Linux'ta eksik `-lm` | `sqrt`, `sin`, ... için bağlayıcı hatası | `#flag linux -lm` |
| Yeniden bildirilen C struct'ında `int` alan | 64 bitte yanlış boyut ve yerleşim | `i32` kullanın |
| Sahibi öldükten sonra bir C pointer'ını okumak | Tanımsız davranış | Sahibi canlı tutun |
| `unsafe` dışında `cstring_to_vstring(p)` | Güvensiz çağrı hakkında derleyici uyarısı | `unsafe { }` içine alın |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `#include <x.h>` | Bir C başlığı dahil et |
| `#flag -lm` | Bir derleyici/bağlayıcı bayrağı geçir |
| `fn C.name(args) ret` | Bir C fonksiyonu bildir |
| `c'text'` | C string sabiti (enterpolasyon yok) |
| `s.str` | Bir V string'in arkasındaki `char*` |
| `unsafe { cstring_to_vstring(p) }` | Bir C string'ini V string'ine kopyala |
| `struct C.Name { ... }` | Bir C struct'ını yeniden bildir |
| `@[typedef] struct C.Name {}` | Typedef'lenmiş bir C struct'ını yeniden bildir |
| `@[export: 'name']` | Bir V fonksiyonunu C'ye aktar |
| `voidptr` / `byteptr` / `charptr` | Tipsiz / bayt / metin pointer'ları |
| `v -shared -o lib.so file.v` | Paylaşımlı bir kütüphane derle |
| `v -o out.c file.v` | Derlemek yerine C üret |
| `v translate file.c` | C'yi V'ye çevir (C2V gerekir) |

## Alıştırmalar

1. Bir `int` için `<stdlib.h>`'den C'nin `abs`'ını, sonra bir `f64` için `<math.h>`'den C'nin `fabs`'ını bildirin ve çağırın.
2. `fn clamp(x int, lo int, hi int) int` V fonksiyonunu yazın, onu `v_clamp` olarak dışa aktarın ve paylaşımlı bir kütüphane olarak derleyin. Sembolü `objdump -p lib.dll | findstr v_clamp` ile kontrol edin (Unix'te `nm`).
3. Bir string dizisini C'de `qsort` ve bir V callback'iyle sıralayın. İpucu: öğeler `&char` pointer'larıdır ve callback iki `&&char` değerini `C.strcmp` ile karşılaştırır.

## Sonraki

[Bölüm 17: Gelişmiş Özellikler](ch17-advanced-features.md)
