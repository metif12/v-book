# v.mod

Her V projesi kökünde bir `v.mod` taşıyabilir: projeyi adlandıran ve neye
bağlı olduğunu kaydeden bir manifest. Derleyici ve VPM onu okur - onu siz
yazarsınız.

## Asgari bir dosya

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Sıradan V sözdizimidir - tek tırnaklı string'lerle bir `Module` struct sabiti.

## Alanlar

| Alan | Anlamı |
|---|---|
| `name` | Projenin modül adı, ör. `v_book` |
| `description` | Proje hakkında tek satır |
| `version` | Projenizin semantik sürümü |
| `license` | Lisans tanımlayıcısı |
| `dependencies` | Bu projenin import ettiği VPM paketleri |

Ad, projenin kendi kimliğidir: klasör adıyla tam olarak eşleşmek zorunda
değildir (bu kitap `v-book/` içinde yaşar ve adı `v_book`'tur).

## Bağımlılıklar

Bağımlılıklar `dependencies` içinde elle listelenir. Derlerken V, import'ları
şu üç yere göre sırayla çözer: proje klasörü, `vlib` ve global modül klasörleri.
Hiçbir şey bir derlemenin bunlardan hangisini gerçekten kullandığını kaydetmez,
bu yüzden bir bağımlılık, kod onu import etmeyi bıraktıktan çok sonra da
`v.mod` içinde kalabilir.

VPM kurulu modülleri yönetir:

| Komut | Ne yapar |
|---|---|
| `v install <pkg>` | VPM'den bir modül kurar |
| `v remove <pkg>` | Kurulu bir modülü kaldırır |
| `v search <term>` | VPM'de arama yapar |
| `v update <pkg>` | Kurulu bir modülü günceller |
| `v list` | Kurulu modülleri listeler |

Projenin kendi bağımlılık soruları şunlarla yanıtlanır:

| Komut | Ne yapar |
|---|---|
| `v mod why <module>` | Bir modülü derlemeye getiren import zincirini yazdırır |
| `v mod graph` | Bağımlılık grafiğini gösterir |

## Gerekli mi?

Tek dosyalı bir program (`v run main.v`) hiçbirine ihtiyaç duymaz. Import'ları ve
harici paketleri olan bir proje bundan fayda görür: VPM ve araçlar, projenizin ne
olduğunu ve neye ihtiyaç duyduğunu bilmek için onu kullanır.

## Derinlemesine

- `v.mod` V kodudur, bu yüzden içindeki bir sözdizimi hatası bir programdaki sözdizimi hatası gibi okunur.
- Derleyici önce proje klasöründe arar - yerel bir modül, aynı ada sahip kurulu bir paketi gölgeler.
- `dependencies` listesini dürüst tutun: kullanılmadığını düşündüğünüz bir girdiyi silmeden önce `v mod why` çalıştırın.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| Bir bağımlılığı unutmak | Derlerken import hatası | `dependencies`'e ekleyin ve kurun |
| Eskimiş bir bağımlılığı bırakmak | `v mod why` hiçbir şeyin onu kullanmadığını gösterir | Girdiyi kaldırın |
| Dosyada çift tırnak | Bu V sözdizimidir - stil tek tırnaktır | `'name'` kullanın |

## Alıştırmalar

1. `v search` ile bulduğunuz bir paketi bir deneme projesine ekleyin ve sonucu `v mod graph` ile inceleyin.
2. Bu kitabın import ettiği bir modül için `v mod why` çalıştırın ve zinciri okuyun.

## Sonraki

[v fmt ile Biçimlendirme](ch02-03-formatting.md)
