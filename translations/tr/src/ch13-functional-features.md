# Bölüm 13: Fonksiyonel Özellikler

V fonksiyonel bir dil değildir, ama kodu kısaltan parçaları ödünç alır: fonksiyonlar değerdir, başka fonksiyonlara geçirilebilir ve yazıldıkları kapsamdaki değişkenleri taşıyabilirler.

## Fonksiyonlar değerdir

Bir fonksiyon tipi imzası gibi yazılır - `fn (int) int`, "bir `int` alıp bir `int` döndüren fonksiyon" demektir:

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## Anonim fonksiyonlar

Bir fonksiyon sabitinin adı yoktur:

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```

## Closure'lar kopyaları yakalar

Bir closure, dışarıdaki değişkenleri kullanan bir fonksiyondur. V bunların `fn`'den sonra köşeli parantez içinde listelenmesini ister:

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

Yakalama bir **kopyadır**. `inc` kendi `count`'una sahiptir ve onu artırır, 1 ve 2 yazdırmasının nedeni budur - `main` içindeki `count` ise hâlâ 0'dır. Yakalamak durumu geri paylaşmaz.

Döndürülen bir closure yakaladığı kopyayı canlı tutar:

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```

## Dizi metotları

Diziler fonksiyon kabul eder, bu da normalde bir döngü olarak yazacağınız şeylerin çoğunu kapsar:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    doubled := nums.map(fn (x int) int {
        return x * 2
    })
    println(doubled)
    evens := nums.filter(fn (x int) bool {
        return x % 2 == 0
    })
    println(evens)
    println(nums.any(fn (x int) bool {
        return x > 4
    }))
    println(nums.all(fn (x int) bool {
        return x > 0
    }))
}
```
```output
[2, 4, 6, 8, 10]
[2, 4]
true
true
```

## Bir karşılaştırıcıyla sıralama

`sort()` karşılaştırılabilir öğeleri sıralar; `sort_with_compare` kararı size bırakır. Karşılaştırıcı pointer'lar alır ve negatif, sıfır ya da pozitif döndürür:

```v
fn main() {
    mut nums := [3, 1, 2]
    nums.sort()
    println(nums)
    nums.sort_with_compare(fn (a &int, b &int) int {
        return *b - *a
    })
    println(nums)
}
```
```output
[1, 2, 3]
[3, 2, 1]
```

## Derinlemesine

- Dizilerde `reduce` yoktur - bir döngü ya da kendi yardımcınızı kullanın.
- Yakalama listesi zorunludur: bir dış değişkeni listelemeden kullanmak derleme hatasıdır.
- Yakalamalar kopyadır, bu yüzden durumu paylaşmak için referans benzeri bir şey (bir dizi ya da bir map) yakalayın ya da metotlu bir struct kullanın.
- Fonksiyon tipleri parametre, struct alanı ve dönüş tipi olarak çalışır - callback'ler böyle kurulur.
- Bir closure'ın yakaladığı değerler, onu oluşturan fonksiyon döndükten sonra bile closure'ın kendisi kadar yaşar.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| Bir dış değişkeni listelemeden kullanmak | Derleme hatası: must be explicitly listed as inherited variable | `fn [x] () { ... }` yazın |
| Bir yakalamanın geri yazmasını beklemek | Dış değişken değişmez | Değeri döndürün ya da paylaşılan bir kap yakalayın |
| `nums.reduce(...)` çağırmak | Bilinmeyen fonksiyon | Bir döngü kullanın |
| Karşılaştırıcının `&int` yerine `int` alması | Tip uyuşmazlığı | `fn (a &int, b &int) int` kullanın |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `fn (int) int` | Bir fonksiyon tipi |
| `fn (x int) int { ... }` | Anonim bir fonksiyon |
| `fn [x, mut y] () { ... }` | Yakalamalı bir closure |
| `arr.map(fn (x T) U { ... })` | Her öğeyi dönüştür |
| `arr.filter(fn (x T) bool { ... })` | Eşleşen öğeleri tut |
| `arr.any(...)` / `arr.all(...)` | Biri / hepsi eşleşiyor mu |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | Özel sıralama |

## Alıştırmalar

1. `f`'yi dizi üzerinde uygulayan `fn apply_all(xs []int, f fn (int) int) []int` yazın.
2. Bir sayaç closure'ı oluşturun ve dış değişkenin neden değişmediğini açıklayın.
3. Bir string dizisini `sort_with_compare` ile uzunluğa göre sıralayın.

## Sonraki

[Bölüm 14: Eşzamanlılık](ch14-concurrency.md)
