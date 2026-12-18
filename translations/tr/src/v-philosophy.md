# V'nin Felsefesi ve Hedefleri

V kendini tek bir cümleyle tanımlar: *basit, hızlı, güvenli, derlenmiş - bakımı yapılabilir yazılımlar geliştirmek için*. Bu cümle bir tasarım özetidir ve dilin kurallarının çoğu ondan çıkar. Bu özeti bilmek V'yi öğrenmeyi kolaylaştırır: bir kural sıra dışı göründüğünde, genellikle adlandırabileceğiniz bir nedeni vardır.

## Basit

V, bir hafta sonunda öğrenip kafanızda tutabileceğiniz küçük bir dil olmayı hedefler. Çoğu durumda bir şeyi yapmanın tek yolu vardır, bu yüzden yabancıların yazdığı kod tanıdık görünür:

- Kalıtım yok, istisna yok, null yok (`unsafe` dışında), tanımsız değer yok.
- `v fmt` tarafından zorunlu kılınan tek bir resmi stil - tartışacak bir şey yok.
- Küçük bir anahtar kelime ve operatör kümesi ([Ek A](appendix-a-keywords.md) ve [Ek B](appendix-b-operators.md)'ye bakın).
- Generics, toplam tipler ve derleme zamanı kodu vardır, ama sade yazılır.

Amaç kendi başına minimalizm değildir. Daha küçük bir dil okunması, öğretilmesi ve kararlı tutulması daha kolay bir dildir.

## Hızlı

Hızlı V'de iki anlama gelir:

- **Hızlı derleme.** Derleyici V ile yazılmıştır ve kendini ve sıradan projeleri hızlı derlemek üzere inşa edilmiştir. Düzenle-çalıştır döngüsünün anlık hissettirmesinin ve bu kitap boyunca `v run` kullanılmasının nedeni budur.
- **Hızlı programlar.** V varsayılan olarak okunabilir C'ye derler, yani ağır optimizasyonu C araç zinciri yapar ve bir V programı eşdeğer C'siyle aynı performansı alır. Kurulacak bir çalışma zamanı yoktur: bir web sunucusu tek küçük bir ikili dosyadır.

## Güvenli

V'de güvenlik çoğunlukla varsayılanlarla ilgilidir:

- Değişkenler ve struct'lar siz onları `mut` olarak işaretlemedikçe değişmezdir.
- Fonksiyon argümanları çağıran `mut` yazmadıkça değişmezdir.
- Diziler ve string'lerin sınırları denetlenir.
- Null yoktur. Eksik olabilecek bir değer `?T`, başarısız olabilecek bir değer `!T`'dir - ve derleyici ikisini de ele almanızı zorunlu kılar.
- Toplam tipler artı `match`, "bu şekillerden biri"ni açık hale getirir.

Bu seçimler biraz fazladan yazı maliyeti getirir ve bir hata sınıfını önler. Bölüm 9 hata modelini, Bölüm 4 bellek ve sahipliği kapsar.

## Bakımı Kolay

Bakımı kolaylık, diğer üçünün hizmet ettiği hedeftir: yıllar sonra değiştirmesi kolay kod. V bunu standart bir biçim, kompakt bir dil, yerleşik testler (`assert` içeren `_test.v` dosyaları), doc yorumlarından üretilen dokümantasyon ve günlük işleri kapsayan bir standart kütüphaneyle kovalar. Bir proje bir `v.mod` ve bir `.v` dosyaları ağacıdır - yeniden kurulacak bir derleme sistemi yoktur.

## Ödünleşimler

Bir felsefe aynı zamanda bir dilin yapmayı reddettikleridir. V'nin seçimleri saflıktan çok pragmatiktir:

- **Bellek yönetimi bir seçimdir.** Varsayılan bir izleme GC'sidir, ama `-autofree`, `-gc none`, `-prealloc` ve isteğe bağlı `-ownership` denetimi kolaylıktan kontrole doğru spektrumda ilerlemenizi sağlar (Bölüm 18).
- **C bir özelliktir.** V C'ye derler ve C ile törensiz konuşur, böylece onlarca yıllık araç zincirlerini ve kütüphaneleri saklamak yerine yeniden kullanır.
- **Saflıktan çok pragmatizm.** Özellikler hazır olduklarında gelir ve proje bunu aksini iddia etmek yerine söyler. V 1.0 öncesidir: dil hâlâ değişir ve son yetkili her zaman derleyicidir.
- **Amacı olan uyumluluk.** V 0.5 serisi, V3 derleyicisi varsayılan olurken eski programları mümkün olduğunca çalışır tuttu ve eski yazımları yalnızca bir yerine geçen yerleştiğinde kaldırdı.

## Hedefler

Projenin belirtilen hedefleri, kısaca:

- **Bakımı yapılabilir yazılım** için, aynı zamanda yazması keyifli bir dil.
- Ağır bir çalışma zamanı olmadan **hızlı derleme** ve **hızlı programlar**.
- **Varsayılan olarak güvenlik**, makine gerektirdiğinde bir kaçış kapısıyla (`unsafe`).
- **C birlikte çalışma** ve **çapraz derleme** birinci sınıf özellikler olarak, böylece tek bir kod tabanı her yere gönderilebilir.
- **Araçlar dahil**: biçimlendirici, test çalıştırıcı, dokümantasyon, profil çıkarıcı, paket yöneticisi ve artık [Bölüm 19](ch19-tooling.md)'daki ajan araçları.

Proje 1.0'dan önce kalanları [yol haritasında](https://github.com/vlang/v/blob/master/ROADMAP.md) takip eder ve sürüm notları [vlang.io](https://vlang.io) adresindedir.

## Bu kitapta nasıl görünür

Felsefeyle somut kurallar olarak karşılaşacaksınız. Bir bölüm V'nin bir şeyi neden belirli bir şekilde yaptığını açıkladığında - hatalar neden değerdir, `mut` neden açıktır, bellek modelinin neden birkaç modu vardır - genellikle bu dört sütundan biri kendini gösterir.

Bu özet yerine resmi ifadeyi istiyorsanız, [docs.vlang.io](https://docs.vlang.io) adresindeki V dokümantasyonunu ve dilin ana sayfası [vlang.io](https://vlang.io)'yu okuyun.
