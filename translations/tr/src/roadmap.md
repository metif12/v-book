# V Yol Haritası

Bu kitap boyunca bir yol: ilk `println`'den, başkasının önüne koyacağınız bir programa. Her adım, onu öğreten bölümü adlandırır; böylece yol haritası ve kitap birlikte okunabilir.

## Bir V geliştiricisi ne inşa eder

V, standart kütüphanesi bir programın ihtiyaç duyduğu şeylerin çoğunu kapsayan, bakımı yapılabilir yazılımlar için statik tipli, derlenmiş bir dildir. C'ye derlenir, bu yüzden ikili dosyalar C kadar hızlıdır ve kurulacak bir çalışma zamanı yoktur. Geliştiriciler onu komut satırı araçları, web servisleri, platformlar arası yardımcı programlar ve C ile konuşması gereken yazılımlar için kullanır — sürücüler, çekirdekler, grafikler, gömülü sistemler.

Rol çoğunlukla herhangi bir derlenmiş dilin işidir: kodu yaz, yapıyı basit tut, test et, profil çıkar, tek bir ikili dosya gönder. V'de değişen şey, niyet ile makine kodu arasında ne kadar az şeyin durduğudur.

## Yol

Aşamaları sırayla tamamlayın. Her biri çalıştırabileceğiniz bir şeyle biter.


```roadmap
Stage 1 — The language
  Install V and run your first program | ch01-01-installation
  Read a program out loud | ch01-02-hello-world
  Set up the workflow: v fmt and v test | ch02-building-a-project
  Learn the core concepts | ch03-common-concepts
  Model data with structs, enums and match | ch05-structs
  Split a program into modules | ch07-modules-and-packages
Stage 2 — Data and errors
  Arrays, maps and the methods that replace loops | ch08-collections
  ?T for a value that may not exist, !T for one that can fail | ch09-error-handling
  Stack, heap and the GC modes | ch04-ownership-and-memory
Stage 3 — Build something a stranger can use
  Tests first: _test.v and assert | ch11-testing
  Ship a command-line tool | ch12-io-project
  Closures, map, filter and sort with a comparator | ch13-functional-features
  Goroutines, channels and shared state | ch14-concurrency
  Routes, JSON, templates, middleware, static files | ch15-veb-web-framework
  Call C, and let C call you | ch16-c-interop
  Store data in SQL with the ORM | ch23-orm
Stage 4 — Go deeper
  Generics and comptime | ch17-advanced-features
  What the compiler checks, and what it cannot prove | ch24-formal-verification
  GC modes, autofree and what a profile says | ch18-memory-management
  Measure: stopwatches and v -profile | ch22-performance-and-benchmarking
  The toolchain: v -check, v clean, v doctor | ch19-tooling
  Cross-compile and ship one binary | ch21-cross-compilation-and-deployment
  A whole application | ch20-final-project
```


## Bir izlek seçin

Yukarıdaki aşamalar her V programında ortaktır. Sonra ne inşa edeceğiniz V'yi ne için kullanmak istediğinize bağlıdır ve her izlek kitabın farklı bölümlerini yeniden kullanır.

| İzlek | Neye ihtiyaç duyar | Bu kitapta nerede |
|-------|---------------|--------------------|
| Komut satırı araçları | `os` modülü, argümanlar, çıkış kodları, testler | [I/O Projesi](ch12-io-project.md), [Test Etme](ch11-testing.md) |
| Web servisleri | veb, JSON, SQL | [Veb](ch15-veb-web-framework.md), [ORM](ch23-orm.md) |
| Sistemler ve alt seviye | bellek, unsafe, C birlikte çalışma | [C Birlikte Çalışma](ch16-c-interop.md), [Bellek Yönetimi](ch18-memory-management.md) |
| Grafikler ve oyunlar | `gg`, `sokol`, UI modülü | [Gelişmiş Özellikler](ch17-advanced-features.md) |
| Script'ler ve otomasyon | `.vsh`, `os.exec`, `os.system` | [Araçlar](ch19-tooling.md) |
| Derleyiciler ve üst programlama | comptime `$for`, `$if`, reflection | [Gelişmiş Özellikler](ch17-advanced-features.md), [Generics](ch10-generics.md) |

## Projeler, zorluk sırasına göre

1. **Bir kelime sayacı** — bir dosya girer, bir tablo çıkar. Aşama 3.
2. **veb ve SQLite ile bir JSON API** — rotalar, kalıcılık, hata yönetimi.
   Aşama 3.
3. **Bir statik site üreticisi** — Markdown girer, HTML çıkar, etrafında bir CLI.
   Bu kitap bunlardan biridir.
4. **Bir sohbet sunucusu** — goroutine'ler, kanallar, tek port.
5. **Bir benchmark düzeneği** — kronometreler, `v -profile` ve birine
   göstereceğiniz bir rapor. Aşama 4.

## Sıkça sorulan sorular

**V üretimde kullanılıyor mu?** V 1.0 öncesidir ve dil kararlıdır, ancak 1.0
donmasından önce hâlâ kırıcı değişiklikler olur ve standart kütüphane sonrasında
kırmadan büyür. Bir sürüme bağlıysanız sürümü sabitleyin ve bir değişiklik
günlüğü okumayı bekleyin.

**V aslında neyi iyi yapar?** Küçük ikili dosyalarla hızlı programları, okunabilir
kalan kodu ve C'yi çağırmayı. Bir proje bir komut satırı aracı, bir servis ya da
mevcut bir C kütüphanesiyle konuşması gereken bir makine parçasıysa V en iyi
oradadır.

**V'yi <thing> için kullanabilir miyim?** V ile yazılmış veb uygulamaları, terminal
UI'ları, grafik programları ve işletim sistemi bileşenleri var. Henüz olmayan şey
derin bir paket ekosistemidir: standart kütüphane çok şeyi kapsar ve VPM küçüktür,
bu yüzden normalde kuracağınız kod için zaman ayırın.

**Bu kitap ne kadar sürer?** V'nin dokümantasyonu bir hafta sonunda okunacak
şekilde tasarlanmıştır; bu kitap daha ileri gider: daha çok örnek ve arkalarındaki
gerekçelerle. Her bölümü okuyup çalıştırmak birkaç saat değil, birkaç akşam
sürer.
