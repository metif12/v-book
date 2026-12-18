# VPM

VPM V'nin paket kayıt defteridir ve onunla konuşan araçlar derleyiciyle birlikte gelir. Kuracak başka bir şey yoktur: `v install`, `v search`, `v update` ve gerisi `v`'nin alt komutlarıdır. Bir paket sadece bir modüldür, yani birini kullanmak tam olarak standart kütüphane modülü import etmeye benzer.

## Temeller

### Kurma

```bash
v install PACKAGE
```

Paket VMODULES'e - global modül klasörüne - indirilir. Tam olarak nerede olduğunu görmek için `v env` çalıştırın; Windows'ta kullanıcı profilinizin altındadır
(`...\.vmodules`) ve `VMODULES` ortam değişkeni onu geçersiz kılar.

Kurduktan sonra modülü adıyla import edin:

```v ignore
import mypackage

fn main() {
    println(mypackage.hello())
}
```

Kaynakta hiçbir yol görünmez. V adı modül arama yolu üzerinden çözer: önce proje klasörü, sonra `vlib`, sonra VMODULES.

### Arama

```bash
v search json
```

`v search` kayıt defterine sorgu yapar ve eşleşen paketleri yazdırır. Katalog sürekli değişir, bu yüzden hatırladığınız bir ad güvenmek yerine kurmadan önce arama yapın.

### Kurulu olanları yönetme

```bash
v list                 # everything installed
v outdated             # installed modules that have newer versions
v show PACKAGE         # details of a package on VPM
v update PACKAGE       # update one
v update               # update all
v upgrade              # upgrade all outdated modules
v remove PACKAGE       # uninstall one
```

`v update` ve `v remove`, bir projenin içinde çalıştırıldıklarında projenin `v.mod.lock` dosyasını da yeniden yazar, böylece kilit dosyası kurulu olanla tutarlı kalır.

### v.mod içindeki bağımlılıklar

Bir proje ihtiyaç duyduklarını `v.mod` içinde kaydeder:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Paketler orada listelenmişse argümansız `v install` hepsini kurar:

```bash
v install
```

Bir bağımlılık dizesi bir sürüm ya da bir aralık olabilir ve manifest neyin kurulacağından fazlasını söyleyebilir:

```v ignore
Module {
    dependencies: ['vsl@^0.1.47', 'nedpals.args@>=0.4.0 <0.6.0']
    dev_dependencies: ['markdown'] // needed by this project, not by its users
    min_v: '0.5.3'                 // refuse to resolve on an older V
}
```

VPM her gereksinimi karşılayan etiketli bir sürüm seçer ve bunlar çakıştığında daha eski sürümlere geri izleme yapar. Kök manifestteki `dependency_overrides` bir paketin sürümünü tüm grafik boyunca zorlayabilir.

Çözümlenen commit'ler `v.mod`'un yanındaki `v.mod.lock` içinde kaydedilir. Projenin her checkout'unun aynı bağımlılık sürümleriyle derlenmesini istiyorsanız kilit dosyasını commit edin.

## Derinlemesine

### Yerel kurulumlar

`v install --local` paketi VMODULES yerine projenin kendi modül klasörüne - `v.mod`'u tutan klasöre - koyar:

```bash
v install --local PACKAGE
```

Bu bir projeyi kendi kendine yeterli tutar ve bağımlılığı checkout'un parçası yapar. `--locked` bir bağımlılığı `v.mod.lock`'tan farklı çözümlemeyi reddeder; CI'ın genellikle istediği budur.

Aralıklı projelerde daha kesin güncellemeler vardır: `v update -p PACKAGE --precise REF` her kısıtı kontrol ederek tek bir tam ref seçer ve `v update --latest` doğrudan gereksinimleri çözümlenebilen en yeni kararlı sürüm için caret aralıklarına genişletir. `v install --frozen` kilit dosyasını yazmadan kullanır. Bir sürümün *neden* seçildiğini görmek için `v why PACKAGE` her ebeveynin kısıtını gösterir ve `v mod graph` bağımlılık kenarlarını sürümleriyle yazdırır.

### Geliştirdiğiniz bir modülü bağlama

Düzenlediğiniz bir modül kurulu değildir - bağlanır. `v link`, `v.mod`'unun `name` alanını kullanarak geçerli projeyi VMODULES'e sembolik bağ olarak ekler:

```bash
cd mymodule
v link
# now other projects can `import mymodule`
v unlink
```

Bu, bir kütüphane ve bir tüketiciyi aynı anda geliştirmenin iş akışıdır: kütüphaneyi düzenleyin, tüketiciyi çalıştırın, değişikliği hemen görün.

### Bu modül neden burada?

İki komut benzer soruları farklı kaynaklardan yanıtlar:

```bash
v mod why mymodule    # the import chain that brings it into the build
v mod graph           # dependency edges declared in v.mod
v why                 # the v.mod dependency graph
```

`v mod why` gerçek `import` ifadelerini okur, yani derlemeyi açıklar.
`v why` `v.mod` manifestlerini okur, ağa asla dokunmaz ve bildirilen bağımlılıkları açıklar - artık hiçbir şeyin import etmediği olanlar dahil.

### Sürüm aralıkları ve diğer kaynaklar

```bash
v install vsl@^0.1.47            # a version range
v install --git https://example.com/foo.git
v install --once PACKAGE        # only if not already installed
```

Aralıklar her gereksinimi karşılayan etiketleri seçer, gerektiğinde sürümler arasında geri izleme yapar. Başarısız bir çözümleme, kurulu hiçbir şeyi değiştirmeden önce gereksinim zincirlerini yazdırır.

### Araçları çalıştırma

Bir paket bir kütüphane değil bir program olabilir:

```bash
v tool            # list the tool modules that can be seen
v tool greet      # build and run the module named greet
```

`v tool NAME` adı bir import'un çözeceği gibi çözer, yani aynı arama kuralları geçerlidir. Kodları modül arama yolundan derler ve çalıştırır - bir paketi kurarken zaten verdiğiniz aynı güven.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| Kurulu olmayan bir modülü import etmek | `cannot import module "nosuchmodule" (not found)` | `v install PACKAGE` |
| VMODULES içindeki dosyaları doğrudan düzenlemek | Değişiklikleriniz sonraki güncellemede kaybolur ve sürüm kontrolünde değildir | Bir klasörde geliştirin ve `v link` yapın |
| `v.mod` içinde bir bağımlılığı listelemeyi unutmak | Başka bir makine derlemeyi yeniden üretemez | `dependencies`'e ekleyin ve `v.mod.lock`'u commit edin |
| `v why`'nin import'ları okuyacağını beklemek | Yalnızca `v.mod` manifestlerini okur | `v mod why` kullanın |
| Bir projenin içinde `v update` çalıştırıp kilit farkını görmezden gelmek | `v.mod.lock` güncellemeyle değişir | Kilit değişikliğini gözden geçirin ve commit edin |
| Bir paket adının boş olduğunu varsaymak | Kayıt defteri değişir; bir ad alınmış olabilir | Önce `v search` |

## Başvuru

| Komut | Amacı |
|---|---|
| `v install PACKAGE` | Bir paketi VMODULES'e kurar |
| `v install` | `v.mod` içindeki her şeyi kurar |
| `v install --local PACKAGE` | Proje klasörüne kurar |
| `v search TERM` | VPM'de arama yapar |
| `v list` | Kurulu paketleri listeler |
| `v outdated` | Güncellemesi olan paketleri listeler |
| `v show PACKAGE` | Bir paketin ayrıntılarını gösterir |
| `v update [PACKAGE]` | Birini ya da hepsini günceller |
| `v upgrade` | Tüm eski modülleri yükseltir |
| `v remove [PACKAGE]` | Birini ya da hepsini kaldırır |
| `v link` / `v unlink` | Geçerli projeyi VMODULES'e ekler / kaldırır |
| `v mod why MODULE` | Bir modül için import zincirini gösterir |
| `v why` | `v.mod` bağımlılık grafiğini gösterir |
| `v tool [NAME]` | Araç modüllerini listeler ya da çalıştırır |
| `v env` | VMODULES, VROOT ve ilgili yolları yazdırır |

## Alıştırmalar

1. Önem verdiğiniz bir konu için `v search` çalıştırın, bir paket kurun ve onu
   bir deneme projesinde import edin.
2. `v.mod`'a bir bağımlılık ekleyin, sonra çıplak `v install` çalıştırın ve
   `v.mod.lock`'un oluştuğunu kontrol edin.
3. Küçük bir modül oluşturun, onu `v link` ile VMODULES'e bağlayın, ikinci bir
   projeden kullanın, sonra `v unlink` yapın ve import'un başarısız olduğunu gözlemleyin.

## Sonraki

[Bölüm 8: Koleksiyonlar](ch08-collections.md)
