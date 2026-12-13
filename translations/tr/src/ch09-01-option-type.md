# Option Tipi

Bir option, eksik olabilecek bir değerdir: `?T` ya bir `T`'dir ya da `none`. V'de `null` yoktur, yani "burada hiçbir şey yok" derleyicinin ele almanızı zorunlu kıldığı bir tiptir. Kaçıran bir map araması ya da hiçbir şey bulmayan bir arama bir option döndürür.

## Temeller

`?T` döndüren bir fonksiyon ya bir değer ya da `none` döndürür:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { -1 })
    println(half(7) or { -1 })
    println(half(10))
}
```
```output
5
-1
Option(5)
```

`or` bloğu yalnızca sonuç `none` olduğunda çalışır ve son ifadesi yedek değerdir. Bir option'ı doğrudan yazdırmak sarmalayıcısını gösterir: `Option(5)`.

## Bir option oluşturma

Herhangi bir ifade bir dönüşümle option'a çevrilebilir ve birkaç standart işlem zaten bir option döndürür - örneğin bir map araması:

```v
fn main() {
    a := ?int(42)
    b := ?int(none)
    println(a or { 0 })
    println(b or { 8080 })
    m := {
        'v': 1
    }
    println(m['v'] or { 0 })
    println(m['missing'] or { 0 })
}
```
```output
42
8080
1
0
```

Bir struct alanı da option olabilir, bir yapılandırmanın "ayarlanmadı" demesinin yolu budur:

```v
struct Config {
mut:
    port ?int
}

fn main() {
    mut c := Config{}
    println(c.port or { 80 })
    c.port = 8080
    println(c.port or { 80 })
    c.port = none
    println(c.port or { 80 })
}
```
```output
80
8080
80
```

## Açma

Dört biçim kodun çoğunu kapsar. Birincisi bir varsayılandır:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { 0 })
    println(half(8) or { panic('no half') })
}
```
```output
5
4
```

İkincisi fonksiyondan çıkar - `main` içinde `or { return }`, başka bir option fonksiyonunda `or { return none }`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn quarter(n int) ?int {
    h := half(n) or { return none }
    return h / 2
}

fn main() {
    println(quarter(8) or { -1 })
    println(quarter(7) or { -1 })
}
```
```output
2
-1
```

Üçüncüsü, yalnızca başarı dalında açan `if` korumasıdır:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    if x := half(10) {
        println('half is ${x}')
    } else {
        println('no half')
    }
    if x := half(7) {
        println('half is ${x}')
    } else {
        println('no half')
    }
}
```
```output
half is 5
no half
```

Dördüncüsü `?` ile `none`'ı çağırana yayar:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

`?` yalnızca kendisi de bir option döndüren bir fonksiyonda izinlidir.

## Derinlemesine

**`or` ya değer tipini üretmeli ya da çıkmalıdır.** `x or { none }` bir derleme hatasıdır: blok `none` değil bir `int` sağlamalıdır. Yaymak istediğinizde `or { return none }` yazın.

**Bir option boolean değildir.** `x` bir `?int` iken `if x` şu hatayla başarısız olur: "non-bool type `?int` used as if condition". `if x != none`, bir `if` koruması ya da `or` kullanın.

**`if x != none` yalnızca dalın içinde açar.** Dışarıda `x` yine bir option'dır:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    if x != none {
        println(x + 1)
    }
    println(x)
}
```
```output
6
Option(5)
```

İlk satır `6` yazdırır; ikincisi `Option(5)` yazdırır, çünkü kontrol değişkeni değiştirmedi.

**`match` de açmaz.** Bir `none` dalı çalışır, ama `else` dalı yine option'ı alır:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    match x {
        none { println('none') }
        else { println('some ${x}') }
    }
}
```
```output
some Option(5)
```

`some Option(5)` yazdırır. Açılmış değeri istediğinizde `or` ya da `if` korumasını tercih edin.

**Option'lar değere göre karşılaştırılır.** `==` ve `!=` aynı tipteki iki option arasında ve `none` ile çalışır:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    a := half(10)
    b := half(10)
    c := half(8)
    println(a == b)
    println(a == c)
    println(a == none)
}
```
```output
true
false
false
```

**`?` ve `!` birbirinin yerine geçmez.** `?` yalnızca bir option'ı yayar; bir
result çağrısında kullanımı kullanımdan kaldırılmıştır ("propagating a Result like
an Option is deprecated, use `r(n)!`"). Bir option çağrısında `!` bir derleme hatasıdır.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `f` `?T` döndürürken `x := f()` | Derleme hatası: çağrının `or` bloğu ya da `?` olmalı | `or { ... }` ekleyin ya da yayın |
| `x` bir `?int` iken `if x` | Derleme hatası: non-bool type | `if x != none` ya da bir `if` koruması |
| `or { none }` | Derleme hatası: blok bir `T` sağlamalı | `or { return none }` |
| Option fonksiyonunda `f()!` | Derleme hatası: `!` Result'ları yayar | `f()?` ya da `or` |
| Result fonksiyonunda `r()?` | Kullanımdan kaldırma hatası | `r()!` |
| `if x != none` sonrası `x`'i `int` olarak kullanmak | Hâlâ bir option'dır | Kullanımı dalın içinde tutun |
| `match` `else`'inin açtığını varsaymak | Hâlâ option'ı tutar | `or` ya da bir koruma kullanın |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `?T` | Bir `T` ya da `none` |
| `none` | Eksik değer |
| `?int(x)` | Açık bir option değeri |
| `x or { fallback }` | Aç, ya da yedeği kullan |
| `x or { return none }` | Aç, ya da yay |
| `x or { panic('message') }` | Aç, ya da iptal et |
| `x?` | `none`'ı yay (çağıran `?T` döndürür) |
| `if x := f() { } else { }` | Başarı dalında aç |
| `if x != none { }` | Kontrol et, dal içinde açılmış |
| `m[key]` | Bir map araması, zaten bir option |
| `x == y`, `x == none` | Option eşitliği |

## Alıştırmalar

1. İlk çift sayıyı ya da `none` döndüren `first_even(items []int) ?int` yazın.
   Bir kez varsayılanla, bir kez de `?` yayılımıyla çağırın.
2. Bir struct'a option alan verin. `or` ile okuyun, `none` atayın, tekrar okuyun
   ve iki çıktıyı açıklayın.
3. Bir `!int` fonksiyonunun içinden bir `?int` fonksiyonu çağırın. Hatayı okuyun,
   sonra bir hata döndüren `or` bloğuyla düzeltin.

## Sonraki

[Result Tipi](ch09-02-result-type.md)
