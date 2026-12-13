# Proje Yapısı

Bir V projesi bir dizindir. V içindeki `.v` dosyalarını derler, alt dizinlerinde modülleri bulur ve projenin adını ve bağımlılıklarını bilmesi gerektiğinde kökteki `v.mod` dosyasını okur.

## En küçük proje

```
my_project/
├── v.mod
└── main.v
```

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

`module main` bu dosyanın çalıştırılabilir modülün parçası olduğunu bildirir; `fn main()` giriş noktasıdır. Klasörün içinden `v run .` onu derler ve çalıştırır.

## Modüller dizinlerdir

Bir alt dizin bir modüldür ve `module <name>` dizin adıyla eşleşmelidir:

```
my_project/
├── main.v
├── math/
│   └── vector.v     // module math
└── text/
    └── wrap.v       // module text
```

```v ignore
import math

fn main() {
    println(math.add(2, 3))
}
```

V'nin kendi standart kütüphanesi de aynı kuralı izler: `vlib/os/` bir `module os`'tur. Modül arama yolu önce proje klasörü, sonra `vlib`, sonra global modül klasörleridir - bu yüzden yerel bir modül aynı ada sahip kurulu bir paketi gölgeler.

## v.mod

Kökteki manifest. Tek bir dosya için isteğe bağlıdır; yayımlanan ya da paketlere bağlı olan her şey için faydalıdır - bkz. [v.mod](ch02-02-vmod.md).

## Testler kodun yanında yaşar

`_test.v` ile biten bir dosya aynı modüle aittir ve `v test .` tarafından çalıştırılır:

```
my_project/
├── math/
│   ├── vector.v
│   └── vector_test.v
```

## Proje oluşturma

```bash
v init
```

`v init` geçerli dizinde bir proje iskeleti oluşturur (birkaç soru sorar): Hello World içeren bir `main.v`, klasör adını taşıyan bir `v.mod` ve bir `.gitignore`. `v new my_project` aynısını yeni bir klasörde yapar. Yapay zekâ kodlama ajanları için bir `AGENTS.md` de istiyorsanız `--agents-md` ekleyin.

## Gerçek bir örnek: bu kitap

```
v-book/
├── v.mod                # the project manifest
├── src/                 # the book's Markdown pages
├── site/                # the site generator (V)
├── tools/               # CI gates (V scripts)
├── static/              # CSS, JS, images
└── translations/        # 16 translated editions
```

`v run site`, `site/` içindeki üreticiyi çalıştırır; orası da her çalıştırılabilir proje gibi `main.v` içeren bir klasördür.

## Derinlemesine

- `v run <dir>` bir dizinin `main.v` dosyasını çalıştırır - geçerli dizin için `v run .`.
- Aynı dizindeki dosyalar bir modülü paylaşır; import'lar dizinleri aşar.
- Platforma özgü kod `*_windows.v`, `*_linux.v` dosyalarında yaşar - V doğru olanları otomatik seçer.
- `.vsh` uzantılı script'ler proje modülleri değil, çalıştırılabilir araçlardır - `tools/code_check.vsh` böyle çalışır.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `bar` adlı dizinde `module foo` | Import hiçbir yere çözümlenmez | Dizini ya da modülü yeniden adlandırın |
| Bir modülde iki `main` fonksiyonu | Derleme hatası | Program başına tek giriş noktası |
| Alt dizin içinde `v run` çalıştırmak | O klasörü tek başına derler ve giriş noktası yoksa başarısız olur | Proje kökünden çalıştırın |

## Alıştırmalar

1. `v init` ile bir proje oluşturun, bir `greet/` modülü ekleyin ve `main.v`'den import edin.
2. Kökten `v run .` çalıştırın, sonra `greet/` içinden, ve karşılaştırın.
3. `v test .` testleri nerede arar?

## Sonraki

[v.mod](ch02-02-vmod.md)
