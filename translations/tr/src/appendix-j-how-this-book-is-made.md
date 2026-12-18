# Ek J: Bu Kitap Nasıl Yapılıyor

Bu ek, kitabın arkasında ne olduğunu bilmek isteyen okurlar içindir - okuduğunuz sayfaların nasıl inşa edildiğini, test edildiğini ve çevrildiğini. V öğrenmek için buna ihtiyacınız yok.

## Kaynak

Kitap, tek bir depoda tutulan Markdown'dır, [`metif12/v-book`](https://github.com/metif12/v-book):

| Dizin | Neler var |
|---|---|
| `src/` | İngilizce kitap: sayfa başına bir Markdown dosyası, artı `SUMMARY.md` |
| `listings/` | Bölüme göre düzenlenmiş daha uzun V örnekleri |
| `translations/<code>/src/` | Dil başına aynalanmış bir ağaç |
| `site/` | V ile yazılmış site üreticisi |
| `static/` | CSS, JavaScript, fontlar, ikonlar ve çevrimdışı kabuk |
| `tools/` | Kod test aracı ve yapı doğrulayıcısı |

`SUMMARY.md` hem içindekiler *hem de* derleme girdisidir: orada listelenmeyen bir sayfa yayımlanmaz. Her çevirinin kendi `SUMMARY.md`'si vardır, bu yüzden bir dil İngilizcenin gerisinde sayfa sayfa kalabilir.

## Site üreticisi

Site V'nin kendisi tarafından üretilir - `site/`, `veb` web framework'ünü kullanan bir V programıdır; araç zincirinde mdBook, Rust ya da Node yoktur. Markdown'ı HTML'e dönüştürür, sol kenar çubuğunu ve tarayıcı içi arama dizinini kurar, site haritasını, 404 sayfasını ve web uygulaması bildirim dosyasını yazar ve `static/` içeriğini çıktıya kopyalar. İngilizce kökte, her çeviri ise kendi dil dizini altında yayımlanır.

Üretici **V 0.5.3+** gerektirir, çünkü güncel `$tmpl('file.html', data)` API'sini ve veb'in statik sıkıştırmasını kullanır. Tüm kitabı şununla derleyin:

```bash
v run site                  # write dist/
v run site serve            # build, then preview at localhost:8090/v-book/
```

Site, `.github/workflows/` içindeki iş akışıyla [metif12.github.io/v-book](https://metif12.github.io/v-book/) adresinde GitHub Pages'e dağıtılır.

## Test edilen kod

Kitaptaki her `v` kod bloğu bir programdır ve CI ona öyle davranır:

- `tools/code_check.vsh` her bloğu çıkarır, kendi geçici `main.v` dosyasına yazar ve `v run` ile çalıştırır. Başarısız olan bir blok derlemeyi başarısız kılar.
- `v no_run` blokları `v -check` ile derlenir ama çalıştırılmaz.
- `v ignore` blokları atlanır.
- Bir bloğu bir `output` bloğu izlediğinde, yazdırılan metin onunla tam olarak eşleşmelidir. `tools/show_outputs.v` bu blokları yazar ve çıktıyı yalnızca bir blok aynı şeyi iki kez yazdırdığında saklar; böylece zaman, map sırası ve adresler asla kitaba girmez.
- `tools/validate.vsh` yapıyı kontrol eder: her SUMMARY bağlantısı vardır, her sayfaya ulaşılabilir ve her çeviri İngilizceyle aynı sayfalara sahiptir.

GitHub Actions iş akışı kod test aracını çalıştırır, site üreticisini `v -check site` ile kontrol eder, siteyi derler ve doğrulayıcıyı çalıştırır.

## Çeviriler

İngilizce kaynak asıldır; `translations/<code>/src/` her dil için onu aynalar ve düzyazı çevrilirken her kod bloğu İngilizcedekiyle tamamen aynı kalır - test aracı her dilde aynı programları çalıştırır. `ar`, `fa` ve `ur` ağaçları sağdan sola yazılır; site kabuğu bunu `dir` ve `book.css` içindeki RTL kurallarıyla ele alır.

Bir çeviriye nasıl katkıda bulunulacağı için [`translations/README.md`](https://github.com/metif12/v-book/blob/main/translations/README.md) dosyasına bakın.

## Katkıda Bulunma

Issue'lar, düzeltmeler ve pull request'ler [`metif12/v-book`](https://github.com/metif12/v-book) adresinde memnuniyetle karşılanır. Bir örnekte hata bulursanız, son yetkili derleyicidir - örneği çalıştırın ve karşılaştırın.
