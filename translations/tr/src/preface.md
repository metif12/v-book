# Önsöz

Bu kitap, V programlama dilini programlar inşa ederek, her seferinde küçük bir fikirle öğretir. Yaparak öğrenenler için yazılmıştır: her kavram, çalıştırabileceğiniz kodla birlikte gelir ve bu kitaptaki kodlar V derleyicisinin kendisi tarafından test edilir.

## Bu kitap kim için

İki tür okur:

- **V'ye yeni** - bölümleri sırayla okuyun, örnekleri karşılaştıkça çalıştırın ve ilk geçişte *Derinlemesine* olarak işaretlenen bölümlerden önce durun.
- **Deneyimli programcı** - her sayfa aynı zamanda bir başvuru kaynağı olarak çalışır. Tablolara, *Derinlemesine* bölümlerine ve eklere atlayın, size yeni olan bölümler için geri dönün.

V bilgisi varsayılmaz. Başka bir dille - özellikle Go, C, Rust veya Python - deneyim ilk bölümleri hızlı hale getirir, ama dil kuralları en baştan açıklanır.

## Bu kitap nasıl okunur

Kitap dört bölümden oluşur:

- **Bölüm I: Başlangıç** - V'yi kurun, ilk programınızı yazın ve bir V projesinin şeklini öğrenin.
- **Bölüm II: Ortak Programlama Kavramları** - değişkenler, tipler, fonksiyonlar, kontrol akışı, bellek, struct'lar, enum'lar, modüller, koleksiyonlar ve hata yönetimi.
- **Bölüm III: Orta Seviye V** - generics, test etme, eşzamanlılık, web geliştirme, C birlikte çalışma, araçlar ve tam projeler.
- **Ekler** - anahtar kelime, operatör ve sözdizimi başvuruları, standart kütüphane haritası, alıştırmalar ve çeviriler.

Her bölüm öncekilerin üzerine kurulur, ancak bir şeye bakmanız gerektiğinde her sayfa tek başına da anlaşılabilir. [V Yol Haritası](roadmap.md) kitabı bir yola dönüştürür: neyin hangi sırayla okunacağını ve yol boyunca inşa edilecek projeleri adlandırır.

Birkaç gelenek her bölümde tekrar eder:

- **Tablolar** bir sayfanın az önce açıkladığı kuralları özetler.
- **Derinlemesine** bölümleri ilk okumada atlayabileceğiniz ayrıntıları kapsar.
- **Yaygın hatalar** gerçekten olan hataları ve çözümlerini listeler.
- Bir sayfanın sonundaki **Alıştırmalar** isteğe bağlı pratiklerdir.
- **Sonraki** bir sonraki sayfaya bağlantı verir.

## Kod örnekleri

Bu kitaptaki her V kod bloğu CI'da otomatik olarak derlenir ve çalıştırılır:

- `v` blokları derlenir ve çalıştırılır.
- `v ignore` blokları derlenmez (pseudocode veya eksik örnekler).
- `v no_run` blokları derlenir ama çalıştırılmaz (engelleyecek veya girdi gerektirecek örnekler).
- `output` blokları üstteki bloğun tam olarak ne yazdırdığını gösterir - ve program ile gösterilen çıktı birbirini tutmazsa CI başarısız olur.

Kabuk komutları `bash` bloklarında görünür; bunlar test aracı için değil, sizin terminaliniz içindir. Bir örneği kendiniz çalıştırmak için bir dosyaya koyun ve çalıştırın:

```bash
v run main.v
```

## Web sitesi

Kitap aynı zamanda bir web sitesidir, bu aynı Markdown'dan V ile yazılmış bir program tarafından üretilir. Sol kenar çubuğu içindekilerdir, `Ctrl`/`Cmd`+`K` (ya da `/`) aramayı açar ve tema siz açık ya da koyu seçene kadar sisteminizi izler. Dil menüsü, bir çeviri olduğunda sizi aynı sayfada tutar ve site bir kez açtıktan sonra çevrimdışı da çalışır.

## Sürümler ve doğruluk

Bu kitap **V 0.5.x** için yazılmıştır (bu revizyonda 0.5.3). 0.5 serisinde eklenen özellikler buna göre işaretlenmiştir. V hâlâ 1.0 öncesidir, bu yüzden küçük ayrıntılar değişebilir - buradaki her iddia derleyiciye karşı kontrol edilmiştir ve makinenizde bir şey farklı görünüyorsa doğruluk kaynağı derleyicidir.

## Çeviriler

Bu kitap İngilizce dışında 16 dilde mevcuttur. Liste ve her birinin durumu için [Ek F](appendix-f-translations.md)'e bakın.

## Katkıda Bulunma

Bu kitap bir topluluk projesidir. Kaynak, sorun takipçisi ve çeviri kılavuzu [GitHub deposunda](https://github.com/metif12/v-book) bulunur. Düzeltmeler, yeni alıştırmalar ve çeviri yardımı memnuniyetle karşılanır.
