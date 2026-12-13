# Değişkenler ve Değişkenlik

Bir değişken bir değerin adıdır. V size varsayılan olarak tek tür değişken verir:
değişmez olan. Bir ad sonradan yeni bir değeri gösterecekse bunu `mut` ile
söylersiniz. Bu tek kural - işaretlenmedikçe değişmez - dilin istediği
alışkanlıktır ve derleyici onu zorunlu kılar.

## Temeller

`:=` bir değişken bildirir ve ona ilk değerini verir. Tip o değerden çıkarılır:

```v
fn main() {
    name := 'V'
    println(name)
}
```
```output
V
```

`name` bir `string`'dir, çünkü `'V'` bir string sabitidir.

## Varsayılan olarak değişmez

Onu değiştirmeye çalışmak bir derleme hatasıdır:

```v ignore
fn main() {
    name := 'V'
    name = 'Go' // error: `name` is immutable, declare it with `mut` to make it mutable
}
```

Mesaj değişkeni ve düzeltmeyi adlandırır. `mut` ekleyin, atama izinli olur:

```v
fn main() {
    mut name := 'V'
    name = 'Go'
    println(name)
}
```
```output
Go
```

`mut` bir tip değildir - `name` hâlâ bir `string`'dir. Derleme zamanında denetlenen
bir izindir ve çalışma zamanında hiçbir maliyeti yoktur.

## Sayaçlar ve bileşik atama

```v
fn main() {
    mut count := 0
    count = count + 1
    count++        // the same as count += 1
    count += 10
    println(count)
}
```
```output
12
```

## Bildirim ve atama farklıdır

`:=` bir ad bildirir; `=` zaten var olan bir ada yeni bir değer atar.
Aynı adı iki kez bildirmek hatadır ve V iç bir bloğun dış bir adı
gölgelemesine de izin vermez:

```v ignore
fn main() {
    x := 1
    x := 2 // error: redefinition of `x`
}
```

```v ignore
fn main() {
    x := 1
    if x > 0 {
        x := 2 // error: redefinition of `x`
    }
}
```

Farklı bir ad kullanın ya da `=` ile atayın:

```v
fn main() {
    x := 1
    if x > 0 {
        y := 2
        println(y)
    }
    println(x)
}
```
```output
2
1
```

## Aynı anda birkaç değişken

`:=` ve `=` birden fazla ad üzerinde çalışır, bu da bir takası tek satıra indirir.
Değişecek her adın kendi `mut`'una ihtiyacı vardır:

```v
fn main() {
    mut a, mut b := 1, 2
    println('${a} ${b}')
    a, b = b, a
    println('${a} ${b}')
}
```
```output
1 2
2 1
```

## Bir değeri atma

`_` boş tanımlayıcıdır: ihtiyaç duymadığınız bir değeri kabul eder, çoğunlukla
birkaç dönüş değerinden birini.

```v
fn min_max(a int, b int) (int, int) {
    if a < b {
        return a, b
    }
    return b, a
}

fn main() {
    _, high := min_max(3, 7)
    println(high)
}
```
```output
7
```

## Çıkarım ve açık dönüşüm

Sabitlerin varsayılan bir tipi vardır: `42` bir `int`, `3.14` bir `f64`, `'hi'` bir
`string`, `true` bir `bool`'dur. V aralarında asla örtük dönüşüm yapmaz - başka
bir tipe ihtiyacınız olduğunda açıkça dönüştürün:

```v
fn main() {
    a := 42        // int
    b := f64(a)    // explicit conversion
    c := int(3.9)  // 3: conversion truncates
    println('${a} ${b} ${c}')
}
```
```output
42 42.0 3
```

`int` makine sözcüğüdür: 64 bitlik bir derlemede 8 bayt, 32 bitlikte 4. Her ilkel
tip için [Veri Tipleri](ch03-02-data-types.md)'ne bakın.

## Sabitler

`const` derleme zamanında sabitlenmiş bir değeri adlandırır. Sabitler fonksiyonların
dışında bildirilir ve asla değişmez:

```v
const max_players = 8
const greeting = 'hello'

fn main() {
    println('${greeting}, up to ${max_players} players')
}
```
```output
hello, up to 8 players
```

## Derinlemesine: bir değişken ne tutar

Atama iki tip grubu için farklı davranır:

- **Değer tipleri** - `int`, `f64`, `bool`, `rune`, struct'lar, sabit boyutlu diziler:
  `b := a` değeri kopyalar. `b`'yi değiştirmek `a`'yı değiştiremez.
- **Referans benzeri tipler** - `string`, diziler, map'ler, kanallar: değişken,
  paylaşılan veriyi işaret eden küçük bir başlıktır. `b := a` veriyi değil başlığı
  kopyalar, bu yüzden iki ad da aynı tamponu görür. Bağımsız bir kopya için
  `.clone()` kullanın.

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a          // the same buffer
    b[0] = 99
    println(a)          // [99, 2, 3]
    mut c := a.clone()  // an independent copy
    c[1] = 7
    println(a)          // [99, 2, 3]
    println(c)          // [99, 7, 3]
}
```
```output
[99, 2, 3]
[99, 2, 3]
[99, 7, 3]
```

Bu, bir dizi bir fonksiyona verildiğinde ya da bir struct içinde saklandığında
önemlidir. V'nin ne zaman kopyaladığı ve ne zaman paylaştığı dahil tam resim
[Bölüm 4: Sahiplik ve Bellek](ch04-ownership-and-memory.md) içinde.

Kullanılmayan bir değişken yalnızca bir uyarıdır, ama uyarı düzeltmeye değer -
genellikle bir yazım hatası anlamına gelir:

```v
fn main() {
    unused := 1
}
```

Başka dillerden gelenleri şaşırtan bir şey daha: tamsayı taşması panik yapmak
yerine sessizce sarmalar. `i64`'ün maksimumu artı bir, `i64`'ün minimumudur.

## Yaygın hatalar

| Hata | Derleyici ne der | Çözüm |
|---|---|---|
| `mut` olmayan bir değişkene atama | `` `x` is immutable, declare it with `mut` to make it mutable `` | `mut x := ...` yazın |
| Bir adı iki kez bildirmek | `` redefinition of `x` `` | `=` ile atayın ya da yeni bir ad seçin |
| `int` ve `f64`'ü karıştırmak | Uyuşmayan tipler hatası | Açıkça dönüştürün: `f64(n)` |
| `:=`'nin yeniden atama yapmasını beklemek | `` redefinition of `x` `` | `=` kullanın |

## Alıştırmalar

1. `mut score := 10` bildirin, 5 ekleyin, ikiye katlayın, sonra yazdırın.
2. Üçüncü bir değişken olmadan iki sayıyı tek ifadede takas edin.
3. `println(int(2.9))`'un ne yazdıracağını tahmin edin, sonra kontrol edin.

## Sonraki

[Veri Tipleri](ch03-02-data-types.md)
