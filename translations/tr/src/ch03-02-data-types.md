# Veri Tipleri

V statik tiplidir: her değerin, program çalışmadan önce derleyicinin bildiği bir
tipi vardır. Tipler bir değişkene neyin sığdığına, bir işlemin ne anlama geldiğine
ve hangi hataların üretimde değil derleme zamanında yakalandığına karar verir.

## İlkel tipler

| Tip | Boyut (bayt) | Aralık ya da anlam |
|---|---|---|
| `i8` | 1 | -128 ile 127 arası |
| `i16` | 2 | -32.768 ile 32.767 arası |
| `i32` | 4 | -2^31 ile 2^31-1 arası |
| `i64` | 8 | -2^63 ile 2^63-1 arası |
| `int` | platform sözcüğü | 64 bitte 8 bayt, 32 bitte 4 |
| `u8` | 1 | 0 ile 255 arası |
| `u16` | 2 | 0 ile 65.535 arası |
| `u32` | 4 | 0 ile 2^32-1 arası |
| `u64` | 8 | 0 ile 2^64-1 arası |
| `f32` | 4 | 32-bit kayan nokta |
| `f64` | 8 | 64-bit kayan nokta |
| `bool` | 1 | `true` ya da `false` |
| `rune` | 4 | bir Unicode kod noktası (`u32`) |
| `string` | başlık | UTF-8 metin |

`i128` ve `u128` de 128 bitlik tamsayılar için vardır.

Eski V kodu `byte` kullanır; o kaldırıldı. `u8` yazın.

`isize` ve `usize`, `int` ve `uint` için eski adlardır; güncel V bunları kullanımdan kaldırır. `int`'in hedefin pointer genişliği olduğunu unutmayın - boyut hedefe bağlı olmamalıysa `i64`/`i32` (ya da `u64`/`u32`) kullanın.

## Tamsayılar

```v
fn main() {
    small := i8(127)
    big := i64(9000000000)
    unsigned := u8(255)
    println('${small} ${big} ${unsigned}')
}
```
```output
127 9000000000 255
```

Tek başına bir sabit bir `int`'tir. Başka bir genişliğe ihtiyacınız olduğunda
`T(value)` ile dönüştürün:

```v
fn main() {
    n := 42
    wide := i64(n)
    narrow := u8(255)
    println('${n} ${wide} ${narrow}')
}
```
```output
42 42 255
```

## Tamsayı aritmetiği

Tamsayılar arasındaki `/` kalanı atar; `%` onu geri verir:

```v
fn main() {
    println(7 / 2)
    println(7 % 2)
}
```
```output
3
1
```

Taşma sessizce sarmalar - panik yoktur:

```v
fn main() {
    x := i64(9223372036854775807)
    println(x + 1)
}
```
```output
-9223372036854775808
```

Bu `i64`'ün minimumudur. Büyüyebilen değerler üzerinde aritmetik yapmadan önce
aralıklarınızı kontrol edin.

## Ondalık sayılar

`f64` varsayılan kayan nokta tipidir; `f32` daha az kesinlik için belleği yarıya indirir.

```v
fn main() {
    pi := 3.14159
    radius := 2.0
    println(pi * radius * radius)
    println(f64(1) / 3)
}
```
```output
12.56636
0.3333333333333333
```

Kayan nokta bir yaklaşımdır - iki ondalığı asla `==` ile karşılaştırmayın.

## Boolean'lar

```v
fn main() {
    ready := true
    println(!ready)
    println(ready && false)
    println(ready || false)
}
```
```output
false
false
true
```

`&&` ve `||` kısa devre yapar: sol taraf sonucu zaten belirlediğinde sağ taraf
değerlendirilmez.

## String'ler

Bir `string` bir UTF-8 bayt dizisidir. Değişmezdir ve kendi uzunluğunu bilir:

```v
fn main() {
    s := 'héllo'
    println(s.len)      // bytes, not characters
    println(s[0])       // 104: indexing gives a byte (u8)
    println(s.runes())  // the code points
}
```
```output
6
104
[`h`, `é`, `l`, `l`, `o`]
```

`é` tek karakterdir ama iki bayttır, `len`'in 6 ve `runes()`'in 5 girdisi
olmasının nedeni budur. Karakterler önemliyse `.runes()` kullanın.

String'leri `+` ile oluşturun, değişken `mut` ise `+=` ile ekleyin:

```v
fn main() {
    name := 'V'
    mut s := 'hello, ' + name
    s += '!'
    println(s)
    println('1 + 1 = ${1 + 1}')
}
```
```output
hello, V!
1 + 1 = 2
```

`${...}` enterpolasyonu tek tırnaklı string'lerde çalışır ve herhangi bir ifadeyi
çalıştırır.

## Rune'lar

Bir `rune` tek bir Unicode kod noktasıdır, ters tırnakla yazılır:

```v
fn main() {
    r := `A`
    println(r)
    println(int(r))
}
```
```output
A
65
```

## Dönüşüm her zaman açıktır

V tipleri asla arkanızdan dönüştürmez:

```v ignore
fn main() {
    a := 1
    b := 2.0
    println(a + b) // does not compile: int and f64 do not mix
}
```

Kastettiğiniz dönüşümü yazın:

```v
fn main() {
    println(int(3.9))   // 3: truncates
    println(f64(7) / 2) // 3.5
    println(u8(200))
}
```
```output
3
3.5
200
```

## Bileşik tipler

İlkel tipler yapraklardır; ilerideki bölümler kapları ekler:
[diziler, map'ler ve string'ler](ch08-collections.md), [struct'lar](ch05-structs.md),
[enum'lar ve toplam tipler](ch06-enums-and-sum-types.md).

```v
fn main() {
    numbers := [1, 2, 3]
    println(numbers)
}
```
```output
[1, 2, 3]
```

## Derinlemesine: boyutlar

`sizeof(T)` derleme zamanı sabitidir. Bir tipin boyutu bellek için önemliyse ya da
C ile konuşurken faydalıdır:

```v
fn main() {
    println(sizeof(int))
    println(sizeof(i64))
    println(sizeof(bool))
    println(sizeof(rune))
}
```
```output
8
8
1
4
```

`int` platform sözcüğünü izler, yani burada 8 ve 32 bitlik bir derlemede 4'tür -
asla 4 varsaymayın. `bool` bir bayttır ve `rune` 4'tür çünkü bir `u32`'dir.

## Yaygın hatalar

| Hata | Neden | Çözüm |
|---|---|---|
| `int`'i 32 bit varsaymak | Platform sözcüğüdür | Tam 4 bayt gerektiğinde `i32` kullanın |
| `'é'.len`'i 1 saymak | `len` baytları sayar | Karakterler için `.runes()` kullanın |
| `1 + 2.0` | Örtük dönüşüm yok | `f64(1) + 2.0` |
| Ondalıkları `==` ile karşılaştırmak | Değerler yaklaşımdır | Bir toleransla karşılaştırın |

## Alıştırmalar

1. Her tamsayı tipinin boyutunu `sizeof` ile yazdırın.
2. `2.99`'u `int`'e dönüştürün ve sonucu açıklayın.
3. `'naïve'`'ün bayt uzunluğunu ve rune sayısını yazdırın.

## Sonraki

[Fonksiyonlar](ch03-03-functions.md)
