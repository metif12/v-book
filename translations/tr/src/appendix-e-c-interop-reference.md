# Ek E: V ve C Birlikte Çalışma Başvurusu

V C üzerinden derlenir, yani C ile konuşmak doğrudandır: başlığı dahil edin, fonksiyonu bildirin ve V çağrıyı üretir. Bu ek hızlı başvurudur; rehberli tur [Bölüm 16: C Birlikte Çalışma](ch16-c-interop.md) içinde.

İlk günden izlemeye değer bir kural: `C.` çağrılarını `foo.c.v` adlı dosyalarda (ve `JS.` çağrılarını `foo.js.v` dosyalarında) tutun. O zaman derleyici hangi kodun arka uca özgü olduğunu bilir ve `-Wimpure-v` sıradan koda kaçmış bir birlikte çalışma çağrısını işaretleyebilir.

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

[Ek F: Çeviriler](appendix-f-translations.md)
