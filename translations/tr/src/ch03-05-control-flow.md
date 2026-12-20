# Kontrol Akışı

Programlar karar verir ve tekrar eder. V'nin bunun için üç aracı vardır: `if`, `for`
ve `match` (ki kendine ait sayfası
[Enum'lar ve Toplam Tipler](ch06-enums-and-sum-types.md) içinde).

## If

Koşul bir `bool` olmalıdır, süslü parantezler her zaman zorunludur ve C benzeri
dillerin parantezleri isteğe bağlıdır:

```v
fn main() {
    age := 25
    if age >= 18 {
        println('Adult')
    } else if age >= 13 {
        println('Teenager')
    } else {
        println('Minor')
    }
}
```
```output
Adult
```

Truthiness yoktur: `if 1 {` ya da `if 'text' {` derlenmez. Açıkça karşılaştırın -
`if items.len {` yerine `if items.len > 0 {`.

## İfade olarak if

Bir `if` bir değer üretir, böylece bir değişkeni başlatabilir ya da başka bir
ifadenin içinde durabilir:

```v
fn main() {
    age := 25
    category := if age >= 18 { 'adult' } else { 'minor' }
    println(category)
    println(if age % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
adult
odd
```

İki dal da aynı tipi üretmelidir.

## For

V'nin tek döngü anahtar sözcüğü `for`'dur ve birkaç biçimi vardır:

| Biçim | Neyi dolaşır |
|---|---|
| `for {}` | sonsuza kadar - `break` ile çıkın |
| `for i := 0; i < n; i++ {}` | C tarzı sayaç |
| `for i in 0 .. n {}` | bir aralık, `n` hariç |
| `for x in arr {}` | dizi değerleri |
| `for i, x in arr {}` | dizi indeksi ve değeri |
| `for k, v in m {}` | map anahtarı ve değeri |

```v
fn main() {
    for i in 0 .. 3 {
        println(i)
    }
    fruits := ['apple', 'banana']
    for i, fruit in fruits {
        println('${i}: ${fruit}')
    }
    m := {'a': 1}
    for k, v in m {
        println('${k}=${v}')
    }
}
```
```output
0
1
2
0: apple
1: banana
a=1
```

`0 .. 3` şudur `0, 1, 2`: üst sınır dahil değildir.

C tarzı biçim, kendinizi kontrol ettiğiniz bir sayaca ihtiyaç duyduğunuzda oradadır:

```v
fn main() {
    for i := 0; i < 3; i++ {
        println(i)
    }
}
```
```output
0
1
2
```

## Break ve continue

`break` döngüden çıkar, `continue` sonraki yinelemeye atlar:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    mut total := 0
    for n in nums {
        if n == 4 {
            break
        }
        if n % 2 == 0 {
            continue
        }
        total += n
    }
    println(total)
}
```
```output
4
```

Bu 1 ve 3'ü ekler, sonra 4'te durur: toplam 4'tür.

`break` içeren sonsuz bir döngü, "şu olana kadar tekrarla" yazmanın normal yoludur:

```v
fn main() {
    mut guard := 0
    for {
        guard++
        if guard == 2 {
            break
        }
    }
    println(guard)
}
```
```output
2
```

## Match

Bir `match` bir dalı değere göre seçer ve enum'lar üzerinde kapsayıcılık için denetlenir:

```v
fn main() {
    color := 'blue'
    match color {
        'red' { println('Red!') }
        'blue' { println('Blue!') }
        else { println('Other color') }
    }
}
```
```output
Blue!
```

Desenlerde aralıklar, tipler ve toplam tipler için
[Desen Eşleştirme](ch06-03-pattern-matching.md) sayfasına bakın.

## `in` operatörü

`in` bir dizide üyeliği ya da bir map anahtarını test eder:

```v
fn main() {
    x := 3
    println(x in [1, 2, 3])
    ages := {'ada': 36}
    println('ada' in ages)
    println('bob' in ages)
}
```
```output
true
true
false
```

## Derinlemesine

- `a > b` olan bir `a .. b` aralığı sıfır kez çalışır, bu da `for i in 0 .. n`
  döngüsünü `n == 0` için güvenli kılar.
- Map yineleme sırası garanti edilmez. Sıra önemliyse anahtarları sıralayın.
- `for x in arr` her öğeyi `x`'e kopyalar. Dizinin kendisini değiştirmek için
  indeksleyin (`for i in 0 .. arr.len { ... arr[i] ... }`) ya da `mut` öğe
  biçimini kullanın - ayrıntılar [Koleksiyonlar](ch08-collections.md) içinde.

## Yaygın hatalar

| Hata | Neden | Çözüm |
|---|---|---|
| Bir sayıyla `if x {` | V'de truthiness yoktur | `if x != 0 {` |
| `if x = 1 {` | `=` atar; koşul bir bool ister | `if x == 1 {` |
| `0 .. 5`'in 5'i içermesini beklemek | Son hariçtir | `0 .. 6` kullanın |
| Map sırasına güvenmek | Yineleme sırası değişebilir | Anahtarları sıralayın |

## Alıştırmalar

1. 0'dan 20'ye kadar çift sayıları bir aralık döngüsüyle yazdırın.
2. Bir dizide 7'ye bölünebilen ilk sayıyı `break` kullanarak bulun.
3. C tarzı bir döngüyü aralık döngüsü olarak yeniden yazın ve C tarzı biçimin hâlâ ne zaman gerekli olduğunu açıklayın.

## Sonraki

[Değişkenler ve Tipler](ch03-06-by-example-variables-and-types.md)
