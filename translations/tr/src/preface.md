# Önsöz

Bu kitap, V programlama dilini programlar inşa ederek, her seferinde küçük bir fikirle öğretir. Yaparak öğrenenler için yazılmıştır: her kavram, çalıştırabileceğiniz kodla birlikte gelir.

## Bu kitap kim için

İki tür okur:

- **V'ye yeni** - bölümleri sırayla okuyun, örnekleri karşılaştıkça çalıştırın ve ilk geçişte *Derinlemesine* olarak işaretlenen bölümlerden önce durun.
- **Deneyimli programcı** - her sayfa aynı zamanda bir başvuru kaynağı olarak çalışır. Tablolara, *Derinlemesine* bölümlerine ve eklere atlayın, size yeni olan bölümler için geri dönün.

V bilgisi varsayılmaz. Başka bir dille - özellikle Go, C, Rust veya Python - deneyim ilk bölümleri hızlı hale getirir, ama dil kuralları en baştan açıklanır.

## Bu kitap nasıl düzenlenmiştir

Kitap dört bölümden oluşur:

- **Bölüm I: Başlangıç** - V'yi kurun, ilk programınızı yazın ve bir V projesinin şeklini öğrenin.
- **Bölüm II: Ortak Programlama Kavramları** - değişkenler, tipler, fonksiyonlar, kontrol akışı, bellek, struct'lar, enum'lar, modüller, koleksiyonlar ve hata yönetimi.
- **Bölüm III: Orta Seviye V** - generics, test etme, eşzamanlılık, web geliştirme, C birlikte çalışma, araçlar ve tam projeler.
- **Ekler** - anahtar kelime, operatör ve sözdizimi başvuruları, standart kütüphane haritası, alıştırmalar, V'nin tarihi ve çeviriler.

Her bölüm öncekilerin üzerine kurulur, ancak bir şeye bakmanız gerektiğinde her sayfa tek başına da anlaşılabilir. [V Yol Haritası](roadmap.md) kitabı bir yola dönüştürür: neyin hangi sırayla okunacağını ve yol boyunca inşa edilecek projeleri adlandırır.

## Bir sayfa nasıl okunur

Birkaç gelenek her bölümde tekrar eder:

- **Tablolar** bir sayfanın az önce açıkladığı kuralları özetler.
- **Derinlemesine** bölümleri ilk okumada atlayabileceğiniz ayrıntıları kapsar.
- **Yaygın hatalar** gerçekten olan hataları ve çözümlerini listeler.
- Bir sayfanın sonundaki **Alıştırmalar** isteğe bağlı pratiklerdir.
- **Sonraki** bir sonraki sayfaya bağlantı verir.

## Kod örnekleri

- `v` blokları çalıştırabileceğiniz tam V programlarıdır.
- `v ignore` blokları pseudocode ya da eksik örneklerdir - çalıştırılmak için değildir.
- `v no_run` blokları tamdır ama engeller ya da girdi gerektirir, bu yüzden çalıştırılmadan gösterilir.
- `output` blokları üstteki bloğun tam olarak ne yazdırdığını gösterir.

Kabuk komutları `bash` bloklarında görünür; bunlar sizin terminaliniz içindir. Bir örneği kendiniz çalıştırmak için bir dosyaya koyun ve çalıştırın:

```bash
v run main.v
```

Bu kitap **V 0.5.x** için yazılmıştır (bu revizyonda 0.5.3) ve 0.5 serisinde eklenen özellikler buna göre işaretlenmiştir. V hâlâ 1.0 öncesidir, bu yüzden küçük ayrıntılar değişebilir - makinenizde bir şey farklı göründüğünde doğruluk kaynağı derleyicidir.

## Web sitesini kullanma

Bu kitap aynı zamanda bir web sitesidir. Sol kenar çubuğu içindekilerdir, `Ctrl`/`Cmd`+`K` (ya da `/`) aramayı açar ve tema, siz açık, sepya, loş ya da koyu seçene kadar sisteminizi izler. Dil menüsü, bir çeviri olduğunda sizi aynı sayfada tutar ve site bir kez açtıktan sonra çevrimdışı da çalışır.

## Çeviriler

Bu kitap İngilizce dışında 16 dilde mevcuttur. Liste ve her birinin durumu için [Ek F](appendix-f-translations.md)'e bakın.

## Katkıda Bulunma

Düzeltmeler, yeni alıştırmalar ve çeviri yardımı memnuniyetle karşılanır. Kitabın nasıl inşa edildiği ve kaynağın nerede olduğu için [Ek J](appendix-j-how-this-book-is-made.md)'ye bakın.
