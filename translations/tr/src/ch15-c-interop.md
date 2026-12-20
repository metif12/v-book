# Bölüm 15: C Birlikte Çalışma

V C'ye derlenir ve bu C birlikte çalışmayı olağandışı biçimde doğrudan kılar: bir C başlığı dahil edersiniz, ihtiyacınız olan fonksiyonları V tarafında yeniden bildirirsiniz ve onları çağırırsınız. Aynı kapı iki yöne de açılır - `@[export]` işaretli bir V fonksiyonu C'den bağlanabilir. Bu bölüm C'yi çağırmayı, C'den çağrılmayı ve sınırın güvenli olup olmadığına karar veren tip ve bellek kurallarını kapsar.

Mümkün olduğunda `C.` çağrılarını `foo.c.v` adlı dosyalarda tutun: sonek derleyiciye (ve okuyuculara) dosyanın arka uca özgü olduğunu söyler ve `-Wimpure-v`'nin sıradan koda kaçmış birlikte çalışmayı işaretlemesini sağlar.


## Bu bölümde

- [C çağırmak](ch15-01-calling-c.md)
- [Callback'ler](ch15-02-callbacks.md)
- [C'den V çağırmak](ch15-03-calling-v-from-c.md)
- [Satır içi assembly](ch15-04-inline-assembly.md)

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

## Başlıkları dahil etme ve bayrak geçirme

```v ignore
#include "myheader.h"
#flag -lm
#flag -I/path/to/include
#flag -L/path/to/lib
```

`#include` C başlığını üretilen C'ye yapıştırır. `#flag` bu modül için C derleyicisine bir bayrak geçirir - kütüphaneler (`-l`), include yolları (`-I`) ve kütüphane yolları (`-L`).

## C fonksiyonlarını bildirme

Bir C fonksiyonu, bir V fonksiyonu gibi ama adında `C.` ile ve gövdesiz bildirilir:

```v ignore
fn C.my_c_function(int) int
fn C.sqrt(f64) f64
```

İşte çalışan bir tane:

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

## Sınırın ötesindeki tipler

| C | V |
|---|---|
| `int` | `int` |
| `float` | `f32` |
| `double` | `f64` |
| `void*` | `voidptr` |
| `T*` | `&T` |

C string sabitleri `c'text'` olarak yazılır.

## V fonksiyonlarını C'ye aktarma

```v ignore
@[export: 'my_v_function']
fn my_v_function(x int) int {
	return x * 2
}
```

C tarafı `my_v_function` adlı bir fonksiyon görür.

## Bellek kuralları

- C'ye verilen bir V pointer'ı, C onu tuttuğu sürece serbest bırakılmamalı ya da taşınmamalıdır.
- V nesnesi kapsamdan çıktıktan sonra C pointer'ı tutmamalıdır.
- Her `unsafe` bloğunu mümkün olduğunca küçük tutun ve neden sağlam olduğunu söyleyen bir yorum ekleyin.

## Derleme

```bash
v main.v                      # default C backend
v -cc gcc main.v              # choose the C compiler
v -cflags "-O2" main.v        # extra C compiler flags
v -shared -o libmylib.so mylib.v   # build a shared library
```

## Başvuru

| Biçim | Anlamı |
|---|---|
| `#include "x.h"` | Bir C başlığı dahil et |
| `#flag -lm` | C derleyicisine bir bayrak geçir |
| `fn C.f(int) int` | Bir C fonksiyonu bildir |
| `c'text'` | C string sabiti |
| `@[export: 'name']` | Bir V fonksiyonunu C adı altında dışa aktar |
| `voidptr` | Tipsiz C pointer'ı |
| `unsafe { ... }` | Derleyicinin kontrol edemeyeceği pointer işi |

## Sonraki

[Bölüm 16: Test Etme](ch16-testing.md)
