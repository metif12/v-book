# Ek A: Anahtar Kelimeler

Bu 48 kelime V derleyicisi tarafından ayrılmıştır - onları değişken, fonksiyon ya da tip adı olarak kullanamazsınız. Geri kalan her şey, `string` ve `map` gibi kelimeler dahil, sıradan bir tanımlayıcı ya da yerleşik bir tip adıdır.

| Anahtar Kelime | Anlamı |
|---|---|
| `as` | Import takma adı: `import os as system` |
| `asm` | Satır içi assembly |
| `assert` | Bir koşulu çalışma zamanında kontrol et |
| `atomic` | Eşzamanlı erişim için atomik bir değişken bildir |
| `break` | Bir döngüden ya da `match`'ten çık |
| `const` | Derleme zamanı sabiti |
| `continue` | Sonraki döngü yinelemesine geç |
| `defer` | Fonksiyon döndüğünde çalıştır |
| `dump` | Bir ifadeyi değeriyle birlikte yazdır (hata ayıklama) |
| `else` | Alternatif dal |
| `enum` | Enum bildirimi |
| `false` | Boolean false |
| `fn` | Fonksiyon ya da metot bildirimi |
| `for` | Döngü |
| `global` | `__global` alan bölümü / global erişim |
| `go` | Bir fonksiyonu yeni bir goroutine'de başlat |
| `goto` | Bir etikete atla |
| `if` | Koşul |
| `import` | Bir modülü dosyaya getir |
| `in` | Üyelik testi |
| `interface` | Interface bildirimi |
| `is` | Tip testi: `x is Type` |
| `isreftype` | Derleme zamanı `$isreftype(...)` kontrolü |
| `likely` | Dal ipucu: genellikle doğru |
| `lock` | `shared` bir nesneyi yazma için kilitle |
| `match` | Desen eşleştirme |
| `module` | Modül bildirimi |
| `mut` | Değişikliğe izin ver |
| `nil` | Null pointer |
| `none` | Eksik option değeri |
| `offsetof` | Derleme zamanı `__offsetof(Struct, field)` |
| `or` | Bir option ya da result başarısızlığını ele al |
| `pub` | Modülden dışa aktar |
| `return` | Fonksiyondan çık, isteğe bağlı olarak bir değerle |
| `rlock` | `shared` bir nesneyi okuma için kilitle |
| `select` | Birkaç kanal işlemini bekle |
| `shared` | Goroutine'ler arasında paylaşılan veri |
| `sizeof` | Bir tipin bayt cinsinden boyutu |
| `spawn` | Eşzamanlı iş başlat (eski biçim; güncel olan `go`) |
| `static` | Statik değişken - yalnızca çevrilmiş ya da `unsafe` kodda |
| `struct` | Struct bildirimi |
| `true` | Boolean true |
| `type` | Tip bildirimi ya da takma ad |
| `typeof` | `typeof(x)` - derleme zamanında bir değerin tipi |
| `union` | Union bildirimi |
| `unlikely` | Dal ipucu: nadiren doğru |
| `unsafe` | Güvenlik kontrollerinden vazgeç |
| `volatile` | Donanımın ya da başka kodun değiştirebileceği bellek |

## Bilmeye değer gruplar

- **Değişkenlik ve görünürlük:** `mut`, `pub`, `const`.
- **Kontrol akışı:** `if`, `else`, `for`, `match`, `break`, `continue`, `return`, `goto`, `defer`.
- **Eşzamanlılık:** `go`, `spawn`, `shared`, `atomic`, `lock`, `rlock`, `select`.
- **Tipler:** `struct`, `enum`, `union`, `interface`, `type`, `fn`, `module`, `import`, `pub`.
- **Düşük seviye kaçış kapıları:** `unsafe`, `asm`, `volatile`, `static`, `global`.
- **Derleme zamanı:** `sizeof`, `typeof`, `offsetof`, `isreftype`, `likely`, `unlikely`.

## Anahtar kelime değil: `$` biçimleri

Comptime yapıları `$` ile başlar ve ayrılmış kelimeler değildir: `$if`, `$else`, `$for`, `$d`, `$embed_file`, `$env`, `$tmpl`, `$isreftype`, `$offsetof`. [Bölüm 17: Gelişmiş Özellikler](ch17-advanced-features.md) içinde belgelenmiştir.

## Sonraki

[Ek B: Operatörler](appendix-b-operators.md)
