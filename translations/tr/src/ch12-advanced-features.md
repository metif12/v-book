# Bölüm 12: Gelişmiş Özellikler

V'nin çoğu sıradan koddur: değerler, fonksiyonlar, kontrol akışı. Bu bölüm onun üstündeki katmanla ilgilidir - program hâlâ derlenirken çalışan dil parçaları. Nitelikler derleyiciye bir bildirim hakkında bir şey söyler, `$if` ve `$for` programın neyi içereceğine karar verir ve operatör aşırı yükleme ile derleme zamanı reflection bir tipin kendini tanımlamasına izin verir. İyi kullanıldığında tekrarı kaldırırlar ve çalışma zamanında hiçbir maliyeti yoktur.


## Bu bölümde

- [Attribute'lar](ch12-01-attributes.md)
- [Derleme zamanı koşulları](ch12-02-compile-time-conditions.md)
- [Derleme zamanı döngüleri](ch12-03-compile-time-loops.md)
- [Operator Overloading](ch12-04-operator-overloading.md)

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| Değer döndüren bir fonksiyonda `@[if debug]` | Derleme hatası: only functions that do NOT return values can have `@[if debug]` tags | Bir parametre üzerinden döndürün ya da `$if`'i gövdeye taşıyın |
| `$for x in some_array` | Gövde sessizce hiç çalışmaz - `$for` bir çalışma zamanı döngüsü değildir | Diziler için normal bir `for` kullanın |
| `println('${u.$(field.name)}')` | Ayrıştırma hatası: unexpected token `${`, expecting name | Bir yerele okuyun: `value := u.$(field.name)` |
| `>` ya da `!=` tanımlamak | Derleme hatası: they are auto generated from `==` and `<` | Bunun yerine `==` ve `<` tanımlayın |
| `@[unsafe]` fonksiyonu `unsafe` dışında çağırmak | Uyarı: must be called from an `unsafe` block | Çağrıyı `unsafe { }` içine alın |
| `$if sizeof(int) == 1` | Derleme hatası: cannot evaluate the condition at compile time | Bir çalışma zamanı `if` ya da desteklenen bir `$if` içinde `$compile_error` kullanın |

## Başvuru

### Nitelikler

| Nitelik | Etkisi |
|---|---|
| `@[deprecated]` | Bildirimin kullanıldığı yerde uyar |
| `@[deprecated: 'reason']` | Aynısı, uyarıda nedenle |
| `@[inline]` / `@[noinline]` | C derleyicisinden bir fonksiyonu satır içine almasını (ya da almamasını) iste |
| `@[unsafe]` | Bir fonksiyonu güvensiz işaretle; çağıranlar `unsafe` dışında uyarılır |
| `@[if flag]` | Bildirimi yalnızca `flag` sağlandığında derle; fonksiyonlar hiçbir şey döndürmemeli |
| `@[direct_array_access]` | Fonksiyondaki dizi indekslerine güven, sınır kontrollerini atla |
| `@[heap]` | Struct'ı her zaman heap'te ayır (bkz. [Bölüm 4](ch04-ownership-and-memory.md)) |
| `@[packed]` | Struct alanlarını dolgusuz paketle (bkz. [Bölüm 4](ch04-ownership-and-memory.md)) |

### Derleme zamanı biçimleri

| Biçim | Anlamı |
|---|---|
| `$if cond { } $else { }` | Yalnızca eşleşen dalı derle |
| `$if flag ? { }` | Bir `-d flag` üzerinde dallan |
| `$if cond { a } $else { b }` | Aynısı, ifade olarak |
| `$for field in T.fields` | Struct alanları üzerinde aç |
| `$for e in T.values` | Enum değerleri üzerinde aç |
| `$for v in T.variants` | Toplam tip varyantları üzerinde aç |
| `$for m in T.methods` | Metotlar üzerinde aç |
| `$for a in T.attributes` | Bildirim nitelikleri üzerinde aç |
| `$for part in 'a/b'.split('/')` | Derleme zamanı bir string bölmesi üzerinde aç |
| `$d('name', default)` | `-d name=value` değerini oku |
| `$(field.name)` | Bir alana yansıtılmış adıyla eriş |
| `$method(args)` | Bir metodu yansıtılmış adıyla çağır |
| `$embed_file(path)` | Derleme zamanında bir dosyayı çalıştırılabilire göm |
| `$compile_error('msg')` / `$compile_warn('msg')` | Derlemeyi durdur / uyar |

### `$if` koşulları

| Koşul | Şu durumda doğru |
|---|---|
| `windows`, `linux`, `macos` | O işletim sistemi için derleniyorsa |
| `x64` | 64 bitlik bir hedef için derleniyorsa |
| `debug` | `-g` ile derlendiyse |
| `test` | `v test` ile derlendiyse |
| `prealloc` | `-prealloc` ile derlendiyse |
| `autofree` | `-autofree` ile derlendiyse |
| `ownership` | `-ownership` ile derlendiyse |
| `gcboehm` | Boehm toplayıcısı kullanılıyorsa |
| `vgc` | V'nin kendi toplayıcısı kullanılıyorsa |
| `myflag ?` | `-d myflag` ile derlendiyse |

### Aşırı yükleyebileceğiniz operatörler

| Operatör | Metot biçimi | Notlar |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | Bileşik atama üretilir |
| `< ==` | `fn (a T) < (b T) bool` | `> <= >=` ve `!=` üretir |
| `[]` | `fn (a T) [] (i int) E` | İndeks okuma |
| `[]=` | `fn (mut a T) []= (i int, v E)` | İndeks yazma |

## Alıştırmalar

1. Bir fonksiyonun etrafına `@[deprecated: 'use area2']` sarmalayıcı yazın, onu çağırın ve uyarıyı okuyun.
2. `$if T is int { ... } $else $if T is f64 { ... }` kullanarak yalnızca sayısal `T` için derlenen `fn sum[T](values []T) T` yazın.
3. `$for field in Config.fields` kullanarak boş string'leri reddeden bir `validate` metodu ve döngünün yazdırdığı bir alana `@[json: 'name']` niteliği ekleyin.

## Sonraki

[Bölüm 13: Formal Doğrulama ve V](ch13-formal-verification.md)
