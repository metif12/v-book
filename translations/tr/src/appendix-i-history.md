# Ek I: V'nin Tarihi

Bir dilin nereden geldiğini bildiğinizde ona güvenmek daha kolaydır. Bu ek V'yi 2019'daki bir yan projeden 0.5 serisine kadar izler ve öğrenmekte olduğunuz dili şekillendiren kararları - ve bunların nedenlerini - açıklar.

## V'den Önce: Volt

V, Alexander Medvednikov'un geliştirmekte olduğu, mesajlaşma servisleri için bir masaüstü istemcisi olan [Volt](https://volt-app.com/)'tan doğdu. Onu o zamanlar mevcut olan dillerle yazmak, o dillerin derleme sistemleri, çalışma zamanları ve töreniyle boğuşmak anlamına geliyordu; bu yüzden işe uyan bir dil tasarlamaya başladı: küçük, derlemesi hızlı, varsayılan olarak güvenli ve C ile konuşabilen. V başlangıçta kişisel kullanım için düşünülmüştü; proje herkesin önünde anıldıktan ve ilgi büyüdükten sonra herkese açıldı ([Wikipedia makalesine](https://en.wikipedia.org/wiki/V_(programming_language)) bakın).

Dilin belirtilen esin kaynakları önce Go, sonra Oberon, Swift, Rust, Kotlin ve Python'dur. Go biliyorsanız V'nin çoğu tanıdık gelecektir - web sitesindeki [karşılaştırma](https://vlang.io/compare), V'nin bilerek nerelerde farklılaştığıyla ilgilidir.

## Herkese açık lansman

`vlang/v` deposu **8 February 2019** tarihinde oluşturuldu. İlk herkese açık sürüm **v0.0.12**, **20 June 2019** tarihinde, MIT lisansı altında, kendini zaten derleyebilen bir derleyiciyle geldi.

İlk aylar bugün de geçerli olan deseni kurdu: küçük bir dil, kendi kendini barındıran bir derleyici ve hızlı bir sürüm temposu. Değişiklik günlüğü, **0.1.7** (27 June 2019) itibarıyla derleyicideki ve `vlib` içindeki tüm C kodunun V ile değiştirildiğini, resmi biçimlendirici `vfmt`'in etkinleştirildiğini ve CI'ın V'nin kendini derleyebildiğini ve testlerini geçtiğini kontrol ettiğini kaydeder. **0.1.9** MinGW-w64 üzerinden Windows desteğini getirdi.

## Bir zaman çizelgesi

| Tarih | Kilometre taşı |
|---|---|
| 2019-02-08 | `vlang/v` deposu oluşturuldu |
| 2019-06-20 | ilk herkese açık sürüm (v0.0.12) |
| 2019-06/07 | 0.1.x - self-hosting, `vfmt`, CI, MinGW ile Windows |
| 2020-12-22 | 0.2 |
| 2022-06-30 | 0.3 - generics, GC seçenekleri, string olmayan anahtarlı map'ler, iOS/Android |
| 2023-07-01 | 0.4 - korutinler, birinci sınıf bir tip olarak Option, anonim struct'lar |
| 2024-12-22 | 0.4.9 |
| 2025-12-31 | 0.5 - büyük bir sürüm |
| 2026-03-09 | 0.5.1 |
| 2026-07-12 | 0.5.2 |
| 2026-12-05 | 0.5.3 - V3 derleyicisi varsayılan |

Tarihler GitHub sürümlerinden; özellik notları 0.1.7'ye kadar her sürümü kaydeden V deposunun `CHANGELOG.md` dosyasından gelir.

## Kararlar ve nedenleri

### C'ye derleme

V'nin ana arka ucu okunabilir C üretir ve optimizasyonu sistem C derleyicisine bırakır. Bu tek karar, bir C araç zincirinin desteklediği her platforma taşınabilirliği, onlarca yıllık derleyici çalışmasının yeniden kullanımını, köprü olmadan C birlikte çalışmayı ve kolay hata ayıklamayı kazandırır - üretilen kodu okuyabilirsiniz. Yerel arka uçlar (`-b native`, amd64 ve arm64) ve bir JavaScript/WASM yolu onun yerine değil, yanında büyüdü.

### Null yok, istisna yok

V'de `unsafe` dışında null yoktur ve istisna yoktur. Eksik bir değer `?T` (Option), bir başarısızlık `!T` (Result) olur ve derleyici ikisinin de ele alınmasını zorunlu kılar. Nedeni yerel akıl yürütmedir: bir fonksiyon imzası neyin başarısız olabileceğini söyler ve hiçbir şey arkanızdan yığını geri sarmaz. Bölüm 9 bu modeli öğretir.

### Varsayılan olarak değişmez

Değişkenler, struct'lar ve fonksiyon argümanları `mut` olarak işaretlenmedikçe değişmezdir. Bedeli bir anahtar kelime; faydası, programın çoğunun altınızdan değişememesi - büyük kod tabanlarını bakımı daha kolay kılan ve eşzamanlılığı daha az korkutucu yapan da budur.

### Bir spektrum olarak bellek yönetimi

Tek bir bellek modeli seçmek yerine V, bir spektrum boyunca ilerlemenize izin verir: kolaylık için varsayılan izleme GC'si, derleyicinin serbest bırakmaları eklemesine izin veren `-autofree` (hâlâ deneysel), elle kontrol için `-gc none`, arena'lar için `-prealloc` ve Rust benzeri taşıma denetimi için isteğe bağlı `-ownership` denetimi. Nedeni, bir CLI aracının, bir web sunucusunun ve bir çekirdeğin farklı ihtiyaçları olmasıdır. Bölüm 18 her modu kapsar.

### Tek stilli küçük bir dil

`vfmt` resmi biçimlendiricidir ve tam olarak tek bir stil vardır. Küçük bir dil artı tek bir biçim, yabancıların kodunun tanıdık görünmesi demektir - ana sayfadaki bakımı kolaylık hedefinin bir araç olarak ifadesi.

### V3 derleyicisi

Son dönemdeki en büyük karar, derleyicinin ön yüzünü ve denetleyicisini **V3** olarak yeniden yazmaktı. Motivasyon hız ve bellekti: projenin 2026'daki duyuruları, yaklaşık 15 kat daha az RAM kullanan düz bir AST'yi, ardından kendini, veb'i, grafik kütüphanelerini ve test paketinin büyüyen bir kısmını derleyebilen bir derleyiciyi bildirdi. V3, Ağustos 2026'da Linux ve macOS'ta, Eylül 2026'da ise her işletim sisteminde varsayılan oldu. V 0.5.3 onu tek derleyici olarak yayınladı ve 0.5.2 uyumluluk geri dönüşünü ve `-new-compiler` bayrağını kaldırdı.

### Dilin parçası olarak araçlar

V; biçimlendiricisini, test çalıştırıcısını, dokümantasyon üreticisini, profil çıkarıcısını, paket yöneticisini ve dil sunucusunu (V ile yazılmış VLS) birlikte getirir. 0.5 serisi kodlama ajanları için araçlar ekledi: derleyici Model Context Protocol konuşur (`v mcp`) ve ajan becerileri içerir (`v skills`). Bölüm 19 ikisini de kapsar.

## İnsanlar

V, **Alexander Medvednikov** (`medvednikov` GitHub'da) tarafından yaratıldı ve yönetiliyor. Bu tek kişilik bir proje değil: GitHub, 2026'nın sonunda ana depoya birçok ülkeden **397 katkıda bulunan** sayıyordu. Commit sayısına göre en aktif olanlar `spytheman`, `yuyi98`, `felipensp`, `joe-conigliaro`, `metif12`, `ttytm`, `larpon`, `Delta456` ve `kbkpbot` oldu - derleyicinin, standart kütüphanenin ve araçların bakımcıları.

Deponun çevresinde dokümantasyon yazan, web sitesini ve bu kitabı çeviren, hata bildiren ve soruları yanıtlayan bir topluluk var. Resmi maskot **Veasel** - V şeklinde bir gelincik (adı V + weasel'dan gelir).

## Topluluk

Geliştirme, sorular ve tasarım tartışmaları açıkta olur: GitHub issue'ları ve pull request'leri, GitHub Discussions ve derleyici, sözdizimi, fikirler, web framework'ü ve her arka uç için kanalları olan Discord sunucusu (`discord.gg/vlang`). Konuşmalar ve makaleler V'yi 2019'dan beri konferanslarda ve basılı yayında tanıttı; proje 2025'ten beri TIOBE endeksinde görünüyor.

## Kaynaklar

- Wikipedia'da [V (programlama dili)](https://en.wikipedia.org/wiki/V_(programming_language)) (metin CC BY-SA 4.0 altında; burada alıntılanmadı, yalnızca olgular için kullanıldı)
- [`vlang/v`](https://github.com/vlang/v) deposu: oluşturulma tarihi, sürümler, katkıda bulunanlar ve commit geçmişi
- V deposunun `CHANGELOG.md`, `ROADMAP.md` ve `doc/docs.md` dosyaları
- V Language Discord sunucusu (`discord.gg/vlang`), `#announcements` (Aralık 2026'da okundu; burada kullanıcı adları olmadan özetlendi)
- [vlang.io](https://vlang.io) ve [docs.vlang.io](https://docs.vlang.io)

V'nin ne olduğu konusunda son yetkili derleyicidir; bu ek, onun oraya nasıl geldiğinin hikayesidir.
