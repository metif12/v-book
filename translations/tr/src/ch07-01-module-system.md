# Modül Sistemi

Bir V programı bir modüller kümesidir. Bir modül, tek bir ad alanını paylaşan
`.v` dosyalarından oluşan bir dizindir: o dizindeki her bildirim, hangi dosyada
yaşadığından bağımsız olarak diğer her birini görür. Import'lar modülleri
bağlar ve modül adı, noktadan önce yazdığınız şeydir.

Bu tasarım, bir V projesinin büyürken okunabilir kalmasının nedenidir. Kodu
sorumluluğa göre klasörlere bölersiniz, her klasör bir ad alanı alır ve bir dosya
başka bir klasöre yalnızca açık bir `import` ile ulaşabilir.

## Temeller

### Bir program bir modüldür

Her `.v` dosyası bir modüle aittir. Giriş noktası `main` modülündeki `fn main()`'dir
ve modül bildirimi olmayan bir dosya `main`'in parçasıdır:

```v
fn main() {
    println('hello from module main')
}
```
```output
hello from module main
```

Bildirimi açıkça yazmak da izinlidir ve bir dosyanın giriş noktası olduğu bariz
değilse kullanışlıdır:

```v
module main

fn main() {
    println('explicit module main')
}
```
```output
explicit module main
```

### Bir modülü import etme

`import` başka bir modülü dosyaya getirir. Sonra onun genel bildirimlerini modül
adı üzerinden çağırırsınız:

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.max(2, 7))
}
```
```output
4.0
7
```

Import proje başına değil dosya başınadır. Aynı modüldeki başka bir dosya da
`math`'i kullanmak istiyorsa kendi `import`'unu yazmalıdır.

### Kendi modülünüz

Bir modül, kodunuzun yanındaki bir dizindir:

```
my_project/
├── v.mod
├── main.v
└── calc/
    ├── calc.v
    └── extra.v
```

`calc/calc.v` modülü bildirir ve dışarının kullanabileceğini `pub` ile işaretler:

```v ignore
module calc

pub const version = '1.0'

pub fn add(a int, b int) int {
    return a + b
}

fn secret() int {
    return 42
}
```

`calc/extra.v` aynı modüldeki ikinci dosyadır. Ad alanını paylaşır, bu yüzden
hiçbir şey import etmeden `add` ve `secret`'i çağırır:

```v ignore
module calc

pub fn double(x int) int {
    return add(x, x)
}

pub fn answer() int {
    return secret()
}
```

`main.v` dizini modül adıyla import eder:

```v ignore
import calc

fn main() {
    println(calc.add(2, 3))
    println(calc.double(4))
    println(calc.answer())
    println(calc.version)
}
```

### Bir projeyi çalıştırma

İki farklı komut vardır ve fark önemlidir:

```bash
v run .          # compile every .v file in the main module directory
v run main.v     # compile just this file
```

`v run .` proje komutudur. `main.v` `util.v` içinde yaşayan bir yardımcıyı
çağırıyorsa onu yalnızca `v run .` görür; `v run main.v` `unknown function:
helper` bildirir. Çok dosyalı bir program geliştirirken `v run .` kullanın.

### Seçmeli import'lar ve takma adlar

Tam import tek biçim değildir. Süslü parantezler belirli adları kapsama getirir ve
`as` modülü yeniden adlandırır:

```v
import math as m

fn main() {
    println(m.abs(-3))
}
```
```output
3
```

```v
import math { max, min }

fn main() {
    println(max(2, 7))
    println(min(2, 7))
}
```
```output
7
2
```

Seçmeli import hâlâ bir modül import'udur - derleyici listelediğiniz her adın var
olduğunu ve genel olduğunu kontrol eder.

### Alt modüller

Bir modül dizininin içindeki dizin bir alt modüldür. Modül adı kendi dizin adıdır
ve import yolu ikisini noktayla birleştirir:

```
shapes/
├── shapes.v          module shapes
└── circle/
    └── circle.v      module circle
```

```v ignore
// shapes/circle/circle.v
module circle

import math

pub fn area(r f64) f64 {
    return math.pi * r * r
}

pub fn name() string {
    return 'circle'
}
```

```v ignore
// main.v
import shapes.circle

fn main() {
    println(circle.area(2))
    println(circle.name())
}
```

Import yolu `shapes.circle`'dır, ama çağırdığınız ad son parçadır:
`shapes.circle.area` değil, `circle.area`.

### v.mod

`v.mod` bir projenin kökünü işaretler ve onu tanımlar:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Düz bir derleme onu gerektirmez - `v run .` bir klasörü onsuz derler - ama VPM,
`v link` ve bağımlılık çözümlemesi onu okur, bu yüzden paylaşılacak ya da
kurulacak her projede olmalıdır. `dependencies` listesi, argümansız `v install`'un
kurduğu şeydir.

### Modül başlatma

Bir modül `fn init()` bildirebilir. Modül import edildiğinde, `main`'den önce bir
kez çalışır:

```v ignore
// db/db.v
module db

fn init() {
    println('db ready')
}

pub fn connect() string {
    return 'connected'
}
```

`init`'i küçük tutun. Bir import'un yan etkisi olarak çalışır, bu da onu çağıranın
beklemeyebileceği işler için kötü bir yer yapar.

## Derinlemesine

- **Modül başına bir ad alanı.** Bir dizindeki tüm dosyalar onu paylaşır. Dosya
  sırası önemli değildir ve `calc.v` içindeki özel bir yardımcı `extra.v`'den
  çağrılabilir.
- **Modül adı dizin adıyla eşleşmelidir.** Dosyası `module maths` diyen `calc`
  dizini şu hatayla başarısız olur: `bad module definition: main.v imports
  module "calc" but calc/calc.v is defined as module 'maths'`.
- **Arama yolu** proje klasörü, `vlib` (standart kütüphane) ve global modül
  klasörleridir (VMODULES). `import math`'in standart kütüphaneyi, `import calc`'ın
  sizin klasörünüzü bulmasının nedeni budur.
- **Derleme zamanı konum sabitleri.** `@MOD` geçerli modül adı, `@FILE` geçerli
  dosya yoludur:

  ```v
  fn main() {
      println(@MOD)
  }
  ```
```output
main
```

  Bir kütüphane modülünde `@MOD` o modülün adını yazdırır; bir programda `main`
  yazdırır.
- **Dokümantasyon görünürlüğü izler.** `v doc calc` modülün genel API'sini -
  `pub` olan sabitler, fonksiyonlar, tipler ve metotlar - yazdırır, bu da onu bir
  modülün gerçekte neyi açığa çıkardığını gözden geçirmenin hızlı yolu yapar.
- **Bir standart kütüphane adını yeniden kullanmayın.** `math` adlı yerel bir
  modül C düzeyinde `vlib/math` ile çakışır (`conflicting types for 'math__abs'`).
  Projeye özgü bir ad seçin.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `calc` adlı dizinde `module maths` | `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'` | Modül adını dizin adına eşitleyin |
| Yardımcı `util.v`'deyken `v run main.v` | `unknown function: helper` | `v run .` kullanın |
| Bir modülü import edip hiç kullanmamak | Uyarı: `module 'os' is imported but never used` | Import'u kaldırın ya da `import os as _` yazın |
| Bir modülü standart kütüphanedekine benzer adlandırmak | Derleme zamanında C düzeyinde tip çakışması | Benzersiz bir modül adı seçin |
| `import shapes.circle` için `shapes.circle.area()` çağırmak | `shapes` üzerinde `unknown function` | `circle.area()` çağırın |
| Import ettiğiniz fonksiyonda `pub`'ı unutmak | `function ... is private` | Bildirimi `pub` işaretleyin |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `module name` | Bu dosyanın modülünü bildirir (`main` için isteğe bağlı) |
| `import m` | `m` modülünü import eder, `m.fn()` olarak çağırın |
| `import m { a, b }` | `m` modülünü import eder, `a` ve `b`'yi kapsama getirir |
| `import m as x` | `m` modülünü import eder, `x.fn()` olarak çağırın |
| `import parent.child` | Bir alt modülü import eder, `child.fn()` olarak çağırın |
| `pub fn f()` | Bir fonksiyonu diğer modüllere aktarır |
| `pub const c = 1` | Bir sabiti aktarır |
| `pub struct S {}` | Bir tipi aktarır |
| `fn init()` | Modül import edildiğinde bir kez çalışır |
| `@MOD` / `@FILE` | Geçerli modül adı / dosya yolu |
| `v run .` | Geçerli dizindeki main modülünü derler ve çalıştırır |
| `v run file.v` | Tek bir dosyayı derler ve çalıştırır |
| `v doc m` | `m` modülünün genel API'sini yazdırır |

## Alıştırmalar

1. `pub fn hello(name string) string` içeren bir `greet` modülü oluşturun, onu
   `main.v`'den import edin ve projeyi `v run .` ile çalıştırın.
2. Bir programı aynı modülde iki dosyaya bölün: `main.v` tarafından kullanılan
   `util.v` içinde özel bir yardımcı. `v run main.v`'nin başarısız, `v run .`'nin
   başarılı olduğunu doğrulayın.
3. Bir `shapes/circle` alt modülü ekleyin ve onu `shapes.circle` olarak import edin.
   Çağrının neden `shapes.circle.area(2)` değil `circle.area(2)` olduğunu açıklayın.

## Sonraki

[Görünürlük](ch07-02-visibility.md)
