# The Idea

Test, bir özelliğin denediğiniz durumlar için geçerli olduğunu gösterir. Formal doğrulama, programı matematiksel bir nesne olarak ele alarak onun **her** çalıştırma için geçerli olduğunu gösterir. Olağan bileşenler bir şartname (ön koşullar, son koşullar, değişmezler), programın anlambiliminin bir modeli ve şartnamenin sağlandığını kanıtlayan bir araçtır - bir tip denetleyicisi, bir model denetleyicisi, bir SMT çözücüsü ya da bir ispat asistanı.

## V'nin durduğu yer

V'de **formal bir doğrulayıcı yoktur**: `requires`/`ensures` sözleşmeleri, döngü değişmezleri, SMT entegrasyonu, ispat asistanı yoktur. Sahip olduğu şey, derleme zamanında bütün hata sınıflarını ortadan kaldıran bir kontroller kümesidir - bir ispat yazmadan elde ettiğiniz hafif doğrulama:

| Garanti | Mekanizma |
|---|---|
| Her değerin bir tipi vardır | Statik tiplendirme, örtük dönüşüm yok |
| Null başvuru çözme yok | `?T` option'ları |
| Başarısızlıklar ele alınır | `!T` result'ları |
| Kapalı kümeler ele alınır | Toplam tipler ve kapsayıcı `match` |
| Taşıma sonrası kullanım yok (isteğe bağlı) | `-ownership` |
| Tipe özgü kod geçerlidir | `$compile_error` ile `$if` |
| Sınırlarda değişmezler | `assert` ve testler |
