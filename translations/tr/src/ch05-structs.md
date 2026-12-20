# Bölüm 5: Struct'lar

Bir struct, alanların adlandırılmış bir grubudur: var olanlardan inşa edilmiş yeni
bir tip. V'nin bir noktayı, bir kullanıcıyı, bir yapılandırmayı ya da bir ağaç
düğümünü modelleme biçimidir ve bir programın verisinin çoğunun aldığı şekildir.
V'de sınıf yoktur - veriyi struct'lar tutar ve metotlar bir tipe bağlı
fonksiyonlardır - bu yüzden bu bölüm nesne hikâyesinin tamamını kapsar: struct
tanımlamak, onlara metot vermek, gömme ile birleştirmek ve diğer modüllerin neyi
görebileceğini kontrol etmek.

## Temeller

Bir struct bildirimi alanları `ad tip` olarak listeler ve bir struct sabiti
onları adlarıyla doldurur:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 10, y: 20}
    println('(${p.x}, ${p.y})')
    println(p)
}
```
```output
(10, 20)
Point{
    x: 10
    y: 20
}
```

Alanlar noktayla okunur. Bir de konumsal biçim vardır, `Point{10, 20}`,
bildirim sırasını izler - kısa tipler için kullanışlı, sıra değişince riskli.

Struct alanları varsayılan olarak değişmezdir ve struct'ı tutan değişken de
öyle. Bir alanı değiştirmek iki yerde de `mut` gerektirir:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

`mut:` bir bölüm başlığıdır: altındaki her alan `mut` bir örnek üzerinde
değiştirilebilir. `pub:`, `pub mut:` ve `pub mut d int` gibi satır içi biçimler
görünürlüğü kontrol eder ve [Erişim Belirleyiciler](ch05-04-access-modifiers.md)
içinde ele alınır.

## Metotlar

Bir metot, ilk parametresi alıcısı olan bir fonksiyondur:

```v
struct Point {
    x int
    y int
}

fn (p Point) distance_sq() int {
    return p.x * p.x + p.y * p.y
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 3, y: 4}
    println(p.distance_sq())
    println(p)
}
```
```output
25
(3, 4)
```

Bir değer alıcısı bir kopya üzerinde çalışır; `mut` bir alıcı orijinali
değiştirebilir. `str()` özeldir: `println` ve string enterpolasyonu onu çağırır,
`p`'nin varsayılan alan dökümü yerine `(3, 4)` olarak yazdırılmasının nedeni budur.
Pointer alıcıları dahil ayrıntılar [Metotlar](ch05-02-methods.md) içinde.

## Gömülü struct'lar

Gömme, bir struct'ı alan adı olmadan başka birinin içine koyar. İç tipin alanları
ve metotları dıştakine yükseltilir:

```v
struct Point {
    x int
    y int
}

struct Circle {
    Point
    radius f64
}

fn main() {
    c := Circle{
        Point: Point{x: 0, y: 0}
        radius: 5.0
    }
    println('(${c.x}, ${c.y}) r=${c.radius}')
}
```
```output
(0, 0) r=5.0
```

Bu bileşimdir, kalıtım değil: sanal gönderim yoktur ve bir `Circle` bir `Point`
değildir. Bkz. [Gömülü Struct'lar](ch05-03-embedded-structs.md).

## Erişim belirleyiciler

Alanlar varsayılan olarak modüllerine özeldir. `pub` bir alanı diğer
modüllerden okunabilir kılar ve `pub mut` onu okunabilir yapar ama yalnızca
ana modülün içinde yazılabilir tutar:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com'
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

Tam matris, artı metotların ve bildirimlerin görünürlüğü,
[Erişim Belirleyiciler](ch05-04-access-modifiers.md) içinde.

## Derinlemesine: bir struct kopyası sığdır

Bir struct atamak alanlarını kopyalar. Skaler alanlar tamamen kopyalanır, ama
dizi, map ve string alanları paylaşılan veriyi işaret eden başlıklardır, bu yüzden
kopya o veriyi paylaşır:

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
}
```
```output
1
[99, 2]
```

`h.inner.n` `1` kalır (iç struct kopyalandı), `h.items` ise değişir
(dizi tamponu paylaşılır). Bu, düz değişkenlerdeki aynı değer-referans
ayrımıdır, [Değişkenler ve Değişkenlik](ch03-01-variables.md) içinde anlatılır.

Struct bildirimleri ayrıca sabitlerin nasıl kurulduğunu ya da tipin nasıl
yerleştirildiğini değiştiren nitelikler kabul eder. En yaygınları `@[required]`
(her sabitte bir alan ayarlanmalıdır), `@[params]` (sondaki bir struct argümanı
atlanabilir), `@[noinit]` (tip modülünün dışında kurulamaz) ve `@[packed]`
(alanlar arasında dolgu yok, C birlikte çalışma için). Her biri
[Struct Tanımlama](ch05-01-defining-structs.md) üzerinde gösterilir.

## Bu bölümde

| Sayfa | Neyi kapsar |
|---|---|
| [Struct Tanımlama](ch05-01-defining-structs.md) | Bildirimler, sabitler, varsayılanlar, güncelleme sözdizimi, nitelikler |
| [Metotlar](ch05-02-methods.md) | Alıcılar, `str()`, pointer alıcıları, zincirleme |
| [Gömülü Struct'lar](ch05-03-embedded-structs.md) | Alan ve metot yükseltme, ad çakışmaları |
| [Erişim Belirleyiciler](ch05-04-access-modifiers.md) | `pub`, `mut`, `pub mut`, modül sınırları |
| [Struct Internals](ch05-06-struct-internals.md) | |

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `x int` bildirilmiş bir alanda `p.x = 5` | `` field `x` of struct `Point` is immutable `` | Alanı `mut:` altında ve değişkeni `mut` bildirin |
| `mut` olmayan bir değişken üzerinden alanı değiştirmek | Değişken değişmezdir | `mut p := ...` yazın |
| Bir struct kopyasının dizileri derin kopyaladığını varsaymak | İki kopya da dizi tamponunu paylaşır | Alanı klonlayın: `h2.items = h.items.clone()` |
| Gömmeyi kalıtım sanmak | `Point` beklenen yerde bir `Circle` kabul edilmez | `c.Point` geçin ya da bir interface kullanın |
| Alanlar yeniden sıralandıktan sonra konumsal sabit | Değerler yanlış alanlara düşer ya da tip hatası | Adlandırılmış alanlar kullanın: `Point{x: 1, y: 2}` |

## Alıştırmalar

1. `title`, `author` ve bir `tags []string` alanıyla bir `Book` modelleyin, sonra bir `str()` metoduyla yazdırın.
2. Bir `Counter` struct'ına `mut` alıcılı bir `increment()` metodu verin ve üç kez çağırın.
3. Bir `Timestamp` struct'ını bir `Note` içine gömün, sonra yükseltilmiş metodu `Note` üzerinden çağırın.

## Sonraki

[Bölüm 6: Enum'lar ve Toplam Tipler](ch06-enums-and-sum-types.md)
