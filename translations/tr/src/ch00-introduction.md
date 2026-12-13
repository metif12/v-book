# Giriş

*V Programlama Dili Kitabı*, [V programlama dili](https://vlang.io) için kapsamlı bir rehberdir — bakımı yapılabilir yazılımlar oluşturmak için basit, hızlı, güvenli, derlenmiş bir dil.

## V nedir

V, C üzerinden yerel ikili dosyalara (ve bir bayrakla JavaScript'e veya yerel makine koduna) derlenen küçük, statik tipli bir dildir. Bir hafta sonunda öğrenilecek şekilde tasarlanmıştır ve yine de gerçek sistemlerde kullanılır: web sunucuları, komut satırı araçları, derleyiciler.

- **Basit** - çoğu şeyi yazmanın tek yolu, kalıtım yok, asgari tören.
- **Hızlı** - derleyici hızlıdır ve programlar C'leri kadar hızlı çalışır.
- **Güvenli** - varsayılan olarak null yok (yerine `?T` ve `!T`), varsayılan olarak değişmez değişkenler, sınırları denetlenen diziler.
- **Bakımı kolay** - zengin bir standart kütüphaneye sahip küçük bir dil.

## Bu kitap kim için

Her iki tür okur için:

- **Programlamaya veya V'ye yeni** - bölümleri sırayla okuyun ve *Derinlemesine* bölümlerinden önce durun.
- **Deneyimli programcı** - her sayfa aynı zamanda bir başvuru kaynağıdır: tablolara, *Derinlemesine* bölümlerine ve eklere atlayın.

V bilgisi varsayılmaz. Başka bir dille deneyim, ilk bölümleri hızlı hale getirir.

## Bu kitap nasıl kullanılır

Kitap bölümlere ayrılmıştır:

- **Bölüm I: Başlangıç** - V'yi kurun, ilk programınızı yazın, proje yapısını anlayın.
- **Bölüm II: Ortak Programlama Kavramları** - değişkenler, tipler, fonksiyonlar, kontrol akışı, bellek, struct'lar, enum'lar, modüller, koleksiyonlar, hata yönetimi.
- **Bölüm III: Orta Seviye V** - generics, test etme, eşzamanlılık, web geliştirme, C birlikte çalışma, gelişmiş özellikler, araçlar ve tam projeler.
- **Ekler** - anahtar kelime, operatör ve sözdizimi başvuruları, standart kütüphane haritası, alıştırmalar ve çeviriler.

Her bölüm öncekilerin üzerine kurulur, ancak bir şeye bakmanız gerektiğinde her sayfa tek başına da anlaşılabilir.

## Kod örnekleri

Bu kitaptaki her V kod bloğu CI'da otomatik olarak derlenir ve çalıştırılır:

- `v` blokları derlenir ve çalıştırılır.
- `v ignore` blokları derlenmez (pseudocode veya eksik örnekler).
- `v no_run` blokları derlenir ama çalıştırılmaz (engelleyecek veya girdi gerektirecek örnekler).
- `output` blokları üstteki bloğun tam olarak ne yazdırdığını gösterir - ve program ile gösterilen çıktı birbirini tutmazsa CI başarısız olur.

## Sürümler ve doğruluk

Bu kitap **V 0.5.x** için yazılmıştır (bu revizyonda 0.5.3). 0.5 serisinde eklenen özellikler buna göre işaretlenmiştir. V hâlâ 1.0 öncesidir, bu yüzden küçük ayrıntılar değişebilir - buradaki her iddia derleyiciye karşı kontrol edilmiştir ve makinenizde bir şey farklı görünüyorsa doğruluk kaynağı derleyicidir.

## Çeviriler

Bu kitap 16 dilde mevcuttur. Tam liste için [Ek F](appendix-f-translations.md)'e bakın.

## Katkıda Bulunma

Bu kitap bir topluluk projesidir. Nasıl katkıda bulunacağınızı öğrenmek için [GitHub deposuna](https://github.com/metif12/v-book) bakın.
