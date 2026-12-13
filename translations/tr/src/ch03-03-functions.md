# Fonksiyonlar

Bir fonksiyon adlandırılmış bir iş parçasıdır: ona bir ad, ihtiyaç duyduğu değerleri
(parametreler) ve geri verdiğini (dönüş tipi) verin. V'de düz fonksiyonlar ve
tipler üzerinde metotlar vardır - bu sayfa düz fonksiyonları kapsar; metotlar
[Struct'lar](ch05-structs.md) içinde.

## Bildirme ve çağırma

```v
fn add(a int, b int) int {
    return a + b
}

fn main() {
    result := add(2, 3)
    println(result)
}
```
```output
5
```

İmzayı soldan sağa okumak: `fn`, ad, `ad tip` çiftleri olarak parametreler,
sonra dönüş tipi. `main` özeldir: parametre almaz ve bir şey döndürmez.

## Parametreler değişmezdir

Her değişken gibi bir parametre de aksi bildirilmedikçe salt okunurdur:

```v ignore
fn inc(x int) {
    x++ // error: `x` is immutable
}
```

`mut` yalnızca diziler, interface'ler, map'ler, pointer'lar ve struct'lar için
izinlidir. Bir sayı için bunun yerine yeni değeri döndürün:

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

Argüman bir struct ya da dizi olduğunda `mut`, fonksiyonun çağıranın değerini
değiştirmesine izin verir - bu
[Sahiplik ve Bellek](ch04-ownership-and-memory.md) içinde ele alınır.

## Değer döndürme

Bir fonksiyon hiçbir şey, bir değer ya da birkaç değer döndürebilir:

```v
fn greet(name string) {
    println('Hello, ${name}!')
}

fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    greet('World')
    q, r := divmod(17, 5)
    println('quotient: ${q}, remainder: ${r}')
}
```
```output
Hello, World!
quotient: 3, remainder: 2
```

`(int, int)` dönüş tiplerinin bir demetidir. Çağrı yerinde hepsini açabilir ya da
birini `_` ile atabilirsiniz:

```v
fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    q, _ := divmod(17, 5)
    println(q)
}
```
```output
3
```

`return` ayrıca fonksiyonu erken durdurur, bu da iç içe geçirmekten çok daha
okunaklı olur:

```v
fn sign(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n > 0 {
        return 'positive'
    }
    return 'zero'
}

fn main() {
    println(sign(-5))
    println(sign(0))
    println(sign(3))
}
```
```output
negative
zero
positive
```

## Variadic fonksiyonlar

`...T` olarak yazılan bir parametre, `T` tipinde herhangi sayıda argüman kabul eder
ve bunlar bir dizi olarak bağlanır:

```v
fn sum(nums ...int) int {
    mut total := 0
    for n in nums {
        total += n
    }
    return total
}

fn main() {
    println(sum(1, 2, 3))
    println(sum(10, 20))
}
```
```output
6
30
```

## Fonksiyonlar yukarı taşınır

Bir fonksiyon, onu bildiren satırdan önce çağrılabilir:

```v
fn main() {
    println(add(2, 3))
}

fn add(a int, b int) int {
    return a + b
}
```
```output
5
```

## Değer olarak fonksiyonlar

Bir fonksiyonun tipi `fn (int) int` olarak yazılır - parantez içinde parametreler,
sonra dönüş tipi. Bu, fonksiyonları herhangi bir değer gibi aktarılabilir kılar:

```v
fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn double(x int) int {
    return x * 2
}

fn main() {
    println(apply(double, 21))
    square := fn (x int) int {
        return x * x
    }
    println(apply(square, 7))
}
```
```output
42
49
```

`fn (...) { ... }` ile yazılan anonim fonksiyonlar daha derinlemesine
[Fonksiyonel Özellikler](ch13-functional-features.md) içinde ele alınır.

## Özyineleme

Bir fonksiyon kendini çağırabilir; temel durum onu durdurur:

```v
fn fact(n int) int {
    if n <= 1 {
        return 1
    }
    return n * fact(n - 1)
}

fn main() {
    println(fact(5))
}
```
```output
120
```

## Başarısız olabilen fonksiyonlar

`?T` dönüş tipi "bir değer ya da hiçbir şey" anlamına gelir ve `!T` "bir değer ya da
bir hata" demektir. Çağıran, değeri kullanmadan önce hatayı ele almalıdır:

```v ignore
fn parse_port(s string) !int {
    n := s.int()
    if n < 1 || n > 65535 {
        return error('not a port: ${s}')
    }
    return n
}
```

Bu, [Hata Yönetimi](ch09-error-handling.md)'nin konusudur.

## Derinlemesine

- Fonksiyonların varsayılan parametre değerleri yoktur ve V'de aşırı yükleme yoktur: her
  ad bir kez bildirilir.
- Bir fonksiyonun içinde bildirilen her şey ona özgüdür; dönüş değeri (ya da `mut`
  argüman) dışında hiçbir şey dışarı sızmaz.
- `@[inline]` derleyiciden küçük bir fonksiyonu satır içine almasını ister - sıcak
  yollar için bir ipucu, [Performans](ch22-performance-and-benchmarking.md) içinde ele alınır.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `int` parametrede `mut` | Derleme hatası: değiştirilebilir argümanlar yalnızca diziler, interface'ler, map'ler, pointer'lar, struct'lar ya da bunların takma adları için izinlidir | Yeni değeri döndürün |
| Bir parametreyi değiştirmek | Derleme hatası: değişmezdir | `mut` bildirin (struct'lar/diziler) ya da bir değer döndürün |
| Dönüş tipini unutmak | Fonksiyon bir değer döndüremez | Parametrelerden sonra `int`, `string`, ... ekleyin |
| Aynı adlı iki fonksiyon | Derleme hatası | Birini yeniden adlandırın |

## Alıştırmalar

1. Yerleşik bir fonksiyon kullanmadan `max(a int, b int) int` yazın.
2. `count_vowels(s string) int` yazın, sonra `'naïve'` için yazdırın.
3. Özyinelemeli bir `fib(n int) int` yazın ve `fib(10)`'u yinelemeli bir sürümle karşılaştırın.

## Sonraki

[Yorumlar](ch03-04-comments.md)
