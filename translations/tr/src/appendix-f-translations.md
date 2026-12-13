# Ek F: Çeviriler

Bu kitap 16 dilde mevcuttur. İngilizce kaynak kanoniktir: diğer her dil `src/`'yi aynalayan ve aynı içindekiler tablosundan derlenen bir Markdown ağacıdır.

| Kod | Dil | Yön | Durum |
|------|----------|-----------|-------|
| en | English | LTR | Kanonik |
| de | Deutsch | LTR | İngilizce sürümün gerisinde |
| es | Español | LTR | İngilizce sürümün gerisinde |
| fr | Français | LTR | İngilizce sürümün gerisinde |
| zh | 简体中文 | LTR | İngilizce sürümün gerisinde |
| ru | Русский | LTR | İngilizce sürümün gerisinde |
| ja | 日本語 | LTR | İngilizce sürümün gerisinde |
| ko | 한국어 | LTR | İngilizce sürümün gerisinde |
| pt | Português | LTR | İngilizce sürümün gerisinde |
| it | Italiano | LTR | İngilizce sürümün gerisinde |
| ar | العربية | RTL | İngilizce sürümün gerisinde |
| fa | فارسی | RTL | İngilizce sürümün gerisinde |
| hi | हिन्दी | LTR | İngilizce sürümün gerisinde |
| bn | বাংলা | LTR | İngilizce sürümün gerisinde |
| ur | اردو | RTL | İngilizce sürümün gerisinde |
| id | Bahasa Indonesia | LTR | İngilizce sürümün gerisinde |
| tr | Türkçe | LTR | İngilizce sürümün gerisinde |

Sağdan sola yazılan üç dil, sitenin kabuğunu değiştirirken dikkat edilecek olanlardır: RTL kuralları `book.css` içinde taşınır ve kenar çubuğunu, sayfa gezinmesini ve okuma sütununu değiştiren şey sayfanın `dir` niteliğidir.

## "Gerisinde" ne demek

Her yerelin tüm sayfaları vardır, ama önceki bir sürümden çevrilmişlerdir. Güncel İngilizce kaynakta yaklaşık 430 V kod bloğu vardır; her çeviride yaklaşık 166. Eski bir sürümü anlatan bir çeviri hâlâ faydalıdır, ama metni yanında gösterilen kodla çelişebilir.

İki kural bir güncellemeyi güvenli kılar:

- **Kodu asla çevirmeyin.** Bir V bloğu, çit dili (`v`, `v ignore`, `v no_run`) ve
  altındaki `output` çiti dahil, İngilizceden değiştirilmeden kopyalanır.
- **Yalnızca etrafındaki metni çevirin.** Başlıklar, paragraflar, tablolar ve
  bağlantı metinleri - anlamı kodun kendisi taşır.

## Tek bir dili derleme

Her dil aynı şekle sahip bir dizindir:

```
translations/zh/src/SUMMARY.md
translations/zh/src/ch00-introduction.md
translations/zh/src/ch01-getting-started.md
```

Derlemeyi `SUMMARY.md` yürütür: içinde olmayan bir sayfa o dilin sitesinde yoktur. `tools/validate.vsh` her çevirinin İngilizce kaynağın listelediği her sayfayı listeleyip listelemediğini kontrol eder ve listelemeyenleri bildirir.

```bash
v run tools/validate.vsh             # structure: every translation lists every page
v run tools/code_check.vsh translations/zh/src   # compile every V block in one language
v run site                          # builds every language into dist/
```

## Bir sayfayı güncelleme

1. İngilizce sayfayı ve mevcut çeviriyi yan yana okuyun.
2. Her kod çitini, `output` çitleri dahil, İngilizceden olduğu gibi kopyalayın.
3. Etraflarındaki metni çevirin.
4. Kodun ve gösterilen çıktısının hâlâ uyuştuğunu kanıtlamak için `v run tools/code_check.vsh translations/<code>/src` çalıştırın.
5. `v run site` ile derleyin ve sayfayı kendi dilinizde okuyun.

## Katkıda bulunma

İş akışı ve yeni bir yerelin nasıl ekleneceği için [translations/README.md](https://github.com/metif12/v-book/blob/main/translations/README.md) dosyasına bakın.
