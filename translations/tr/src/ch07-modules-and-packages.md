# Bölüm 7: Modüller ve Paketler

Programlar bölünerek büyür. V bunu modüllerle yapar: bir modül, tek bir paylaşılan
ad alanına sahip `.v` dosyalarından oluşan bir dizindir ve bir modülün diğerine
ulaşmasının tek yolu `import`'tur. Bu bölüm yerleşim kurallarını, bir modülün
içe aktaranlara ne sunduğunu ve paketlerin VPM ile makineler arasında nasıl
dolaştığını kapsar.

## Temeller

Bir modül bir klasördür. Proje kökündeki `main.v` `main` modülüdür ve her alt
klasör kendi başına bir modül olabilir:

```
my_project/
├── v.mod
├── main.v
└── math/
    └── math.v
```

```v ignore
// math/math.v
module math

pub fn add(a int, b int) int {
    return a + b
}
```

```v ignore
// main.v
import math

fn main() {
    println(math.add(2, 3))
}
```

İçe aktarma adı klasör adıdır ve `add`'i dışarıdan çağrılabilir kılan şey
`pub`'dır. `pub` olmayan her şey modülün içinde kalır.

Aynı mekanizma standart kütüphaneye ulaşır:

```v
import math

fn main() {
    println(math.sqrt(144))
    println(math.min(3, 5))
}
```
```output
12.0
3
```

Modüller V'nin paket kayıt defteri olan VPM'den de gelebilir. `v install` bir
paketi global modül klasörüne koyar ve import aynı görünür:

```bash
v install PACKAGE
```

## Üç parça

| Sayfa | Yanıtladığı soru |
|---|---|
| [Modül Sistemi](ch07-01-module-system.md) | Dosyalar ve klasörler modüllere nasıl düzenlenir ve `import` nasıl çözümlenir? |
| [Görünürlük](ch07-02-visibility.md) | Başka bir modül neyi görebilir ve kullanabilir? |
| [VPM](ch07-03-vpm.md) | Paketler nasıl kurulur, bağlanır, güncellenir ve kaldırılır? |

## Derinlemesine

- **Bir modül bir ad alanıdır, bir dosya değil.** Bir dizindeki her `.v` dosyası
  ad alanını paylaşır, yani bir modülü birkaç dosyaya bölmek içe aktaranlar için
  hiçbir şeyi değiştirmez.
- **Import dosya başınadır.** Aynı modüldeki iki dosyanın, başka bir modülü
  kullanabilmeleri için her birinin kendi `import`'una ihtiyacı vardır.
- **Varsayılan özeldir.** Fonksiyonlar, sabitler, tipler ve alanlar `pub`
  işaretlenene kadar gizlidir ve bir struct'ın alanlarının kendi görünürlüğü
  struct'ınkinden ayrıdır.
- **Paketler modüldür.** VPM ikinci bir bağımlılık türü getirmez; yalnızca
  modülleri import arama yolunun bulabileceği yerlere koyar.
- **`v.mod` projeyi tanımlar.** Projeyi adlandırır ve bağımlılıklarını listeler;
  `v.mod.lock` çözümlenmiş tam sürümleri kaydeder.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| Klasör ve `module` bildirimi uyuşmuyor | `bad module definition` | Adları eşleştirin |
| Yardımcılar başka dosyadayken `v run main.v` | `unknown function` | `v run .` |
| `pub`'ı unutmak | `function ... is private` | Dışa aktarın |
| Kurulu olmayan bir paketi import etmek | `cannot import module ... (not found)` | `v install PACKAGE` |
| Bir standart kütüphane modül adını yeniden kullanmak | C düzeyinde bir tip çakışması | Benzersiz bir ad seçin |

## Başvuru

| Komut | Amacı |
|---|---|
| `v run .` | Geçerli modülü derler ve çalıştırır |
| `v run file.v` | Tek bir dosyayı derler ve çalıştırır |
| `v doc MODULE` | Bir modülün genel API'sini yazdırır |
| `v install PACKAGE` | Bir paket kurar |
| `v search TERM` | VPM'de arama yapar |
| `v mod why MODULE` | Bir modül için import zincirini gösterir |

## Alıştırmalar

1. Küçük bir programı `main.v` artı bir genel fonksiyon ve bir özel yardımcı
   içeren `tools/` modülüne bölün.
2. Bir struct'ı `pub` işaretleyin ama alanlarını özel bırakın. Başka bir modülden
   bir alanı okumayı deneyin, sonra bunu sizin için yapan genel bir metot ekleyin.
3. VPM'den bir paket kurun ve import edin. Sonra `v list` ve `v why` çalıştırın,
   projenin ondan nasıl haberdar olduğunu görün.

## Sonraki

[Bölüm 8: Koleksiyonlar](ch08-collections.md)
