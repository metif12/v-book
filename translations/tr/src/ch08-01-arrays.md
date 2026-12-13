# Diziler

Diziler V'nin iş atı koleksiyonudur. Bir dizi, tek bir tipteki değerlerin bitişik, büyüyebilen bir dizisidir, `[]T` olarak yazılır - ve bir programdaki neredeyse her liste için kullanacağınız tip budur. Bu sayfa dinamik diziyi, sabit boyutlu diziyi, dilimleri ve onlarla çalışmayı keyifli kılan metotları kapsar.

## Temeller

Bir dizi sabiti öğelerini köşeli parantez içinde listeler. `<<` sona ekler, `.len`
sayar ve `[i]` bir öğeyi okur:

```v
fn main() {
    mut names := []string{}
    names << 'Ada'
    names << 'Grace'
    println(names)
    println(names.len)
    println(names[0])
}
```
```output
['Ada', 'Grace']
2
Ada
```

Tip her zaman açıkça yazılabilir: `[]int`, `[]string`, `[][]f64` (dizilerin
dizisi). Öğe tipi sabitten ya da eklediğiniz değerlerden çıkarılır.

### Boyutla oluşturma

`[]T{len: n}` `n` tane sıfır değeri oluşturur, `init:` onları doldurur ve `cap:`
uzunluğu değiştirmeden yer ayırır:

```v
fn main() {
    zeros := []int{len: 3}
    sevens := []int{len: 3, init: 7}
    roomy := []int{cap: 10}
    println(zeros)
    println(sevens)
    println(roomy.len)
    println(roomy.cap)
}
```
```output
[0, 0, 0]
[7, 7, 7]
0
10
```

### Sınır denetimi

İndeksleme denetlenir. Sonun ötesini okumak ya da yazmak, bellekte ne varsa ona dokunmak yerine panikler:

```v ignore
fn main() {
    a := [1, 2, 3]
    println(a[3]) // V panic: array.get: index out of range (i,a.len):3, 3
}
```

Bu panik meselenin kendisidir: aralık dışı bir indeks sessiz değil, gürültülü bir hatadır.

### Yineleme

`for v in a` değerleri verir, `for i, v in a` indeksi de verir ve
`for mut v in a` her öğeye değiştirilebilir bir referans verir:

```v
fn main() {
    mut nums := [10, 20, 30]
    for n in nums {
        println(n)
    }
    for i, n in nums {
        println('${i}: ${n}')
    }
    for mut n in nums {
        n *= 2
    }
    println(nums)
}
```
```output
10
20
30
0: 10
1: 20
2: 30
[20, 40, 60]
```

## Dilimler

Bir dilim, bir dizinin öğelerine bir bakıştır, bir aralıkla yazılır:

```v
fn main() {
    data := [1, 2, 3, 4, 5]
    println(data[1..4])
    println(data[..2])
    println(data[3..])
    println(data[..])
}
```
```output
[2, 3, 4]
[1, 2]
[4, 5]
[1, 2, 3, 4, 5]
```

Başlangıç dahil, son hariçtir, yani `data[1..4]` 1, 2 ve 3 öğelerini tutar.
`a[n]` ilk `n`'i atar ve `..n` `n`'de durur.

### Negatif indeksler ve `#` kapısı

Düz indeksleme negatif sayıları reddeder (`error: negative index -1`). Dizi ile
köşeli parantez arasındaki bir `#` sondan başlayan biçimi etkinleştirir:

```v
fn main() {
    a := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
    println(a#[-1])
    println(a#[-3..])
    println(a#[..-3])
    println(a#[20..30])
}
```
```output
9
[7, 8, 9]
[0, 1, 2, 3, 4, 5, 6]
[]
```

`a#[-1]` son öğedir, `a#[-3..]` son üçtür ve `a#[..-3]` son üçü atar. Bir dilim
üzerinde `#` biçimi ayrıca sınırlar: 10 öğeli bir dizide `a#[20..30]` panik değil,
boş bir dizidir.

### Dilimler belleği paylaşır

Bir dilim ebeveynin tamponunu işaret eder. Üzerinden yazmak ebeveyne yazar:

```v
fn main() {
    mut a := [1, 2, 3, 4, 5]
    mut s := unsafe { a[1..4] }
    s[0] = 99
    println(a)
    s << 6
    println(a)
    println(s)
}
```
```output
[1, 99, 3, 4, 5]
[1, 99, 3, 4, 5]
[99, 3, 4, 6]
```

`s[0] = 99` `a[1]`'i değiştirdi. Ekleme farklıdır: `s << 6` dilimi büyütür, bu da önce arka deposunu klonlar, yani `a` dokunulmaz. `unsafe` bloğu yalnızca örneği sessiz tutmak için oradadır - V, değiştirilebilir bir diziden (ya da değiştirilebilir bir değişkene) dilim alındığında bir uyarı yazdırır, çünkü sonraki bir ekleme klonlayacaktır. Baştan itibaren bağımsız bir kopya istediğinizde `.clone()` kullanın:

```v
fn main() {
    a := [1, 2, 3]
    b := a.clone()
    println(b)
}
```
```output
[1, 2, 3]
```

## Sabit boyutlu diziler

`[N]T`, uzunluğu tipinin parçası olan bir dizidir. Büyümez ve bir değerdir: onu atamak her şeyi kopyalar.

```v
fn main() {
    mut f := [3]int{init: 1}
    mut g := f
    g[0] = 9
    println(f)
    println(g)
}
```
```output
[1, 1, 1]
[9, 1, 1]
```

`f` `[1, 1, 1]` kalırken `g` `[9, 1, 1]` oldu. Boyutu şartnamenin parçası olan bir tampon için sabit dizi kullanın - 4 baytlık bir başlık, bir renk üçlüsü - ve büyüyen her şey için `[]T`.

İki ayrıntıya takılmak kolaydır: sabit bir dizi `{}` ya da `{init: value}` ile başlatılır, bir listeyle değil (`[3]int{1, 2, 3}` bir hatadır:
`array initializer elements must use square brackets`) ve onu dilimlemek normal bir dinamik dizi verir: `f[1..]` bir `[]int`'tir.

## Ezberlemeye değer metotlar

Dizi metotları bir programın bir listeye yaptığı şeylerin çoğunu kapsar:

```v
fn main() {
    mut nums := [5, 3, 9, 1]
    nums.sort()
    println(nums)
    nums.sort(a > b)
    println(nums)
    println(nums.index(9))
    println(nums.index(42))
    println(nums.contains(3))
    println(nums.filter(it % 2 == 0))
    println(nums.map(it * 2))
    println(nums.any(it == 3))
    println(nums.all(it > 0))
    println(nums.count(it > 3))
    println(['a', 'b'].join('-'))
}
```
```output
[1, 3, 5, 9]
[9, 5, 3, 1]
0
-1
true
[]
[18, 10, 6, 2]
true
true
2
a-b
```

`it`, `filter`, `map`, `any`, `all` ve `count` içindeki geçerli öğedir.
`sort()` artan, `sort(a > b)` azalan sıralar. `index` değer eksikse `-1`
döndürür.

Ekleme ve kaldırma öğeleri kaydırır:

```v
fn main() {
    mut a := [3, 1, 2]
    a.insert(1, 9)
    a.prepend(0)
    println(a)
    println(a.pop())
    a.pop_left()
    a.delete(0)
    println(a)
}
```
```output
[0, 3, 9, 1, 2]
2
[9, 1]
```

`pop` son öğeyi, `pop_left` ilkini, `delete(i)` `i`'deki öğeyi kaldırır.
`reverse()` ters çevrilmiş bir kopya döndürür ve `reverse_in_place()` dizinin kendisini ters çevirir.

## arrays modülü

Standart kütüphanenin `arrays` modülü her diziye ait olmayan algoritmaları barındırır: arama, katlama, parçalama, küme benzeri işlemler.

```v
import arrays

fn main() {
    println(arrays.sum([1, 2, 3])!)
    println(arrays.max([3, 1, 2])!)
    println(arrays.binary_search([1, 3, 5, 7], 5)!)
}
```
```output
6
3
2
```

Başarısız olabilen fonksiyonlar bir result döndürür, bu yüzden `!` ile açılırlar; tam liste `v doc arrays` içinde.

## Derinlemesine

- **Bir dizi değişkeni veri değil bir başlıktır.** Bir pointer, bir uzunluk ve bir
  kapasite tutar. `mut b := a` başlığı kopyalar, yani `b[0] = 99` `a` üzerinden de
  görünür. `.clone()` tamponu kopyalar.
- **V'nin sahiplik kontrolleri güvensiz takma adlandırmayı durdurur.** Bir diziyi
  değişmez bir değişkenden `mut` bir değişkene kopyalamak reddedilir:
  `` `c` aliases mutable data from an immutable value, clone it first (or use `unsafe`) ``.
- **Kapasite geometrik büyür.** Ekleme, dizi dolduğunda kapasiteyi ikiye katlar
  (2, 4, 8, 16...), `<<`'in ortalama olarak ucuz olmasının nedeni budur:

  ```v
  fn main() {
      mut a := []int{}
      for i in 0 .. 5 {
          a << i
      }
      println(a.len)
      println(a.cap)
  }
  ```
```output
5
8
```

- **Bir diziyi eklemek öğelerini ekler.** İkisi de `[]int` iken `a << b`, `a`'yı
  `b`'nin tamamıyla genişletir ve `[0, ...a, 5]` bir sabitin içinde bir diziyi
  açar:

  ```v
  fn main() {
      mut a := [1, 2]
      b := [3, 4]
      a << b
      println(a)
      println([0, ...a, 5])
  }
  ```
```output
[1, 2, 3, 4]
[0, 1, 2, 3, 4, 5]
```

- **`join` string'ler içindir.** `['a', 'b'].join('-')` çalışır çünkü öğe tipi
  `string`'dir; `[1, 2].join('-')` ise `unknown function: join`. Önce
  `.map(it.str())` ile dönüştürün.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `a[a.len]` okumak | `V panic: array.get: index out of range` | Yalnızca `0 .. a.len - 1` aralığında indeksleyin |
| `a[-1]` | `error: negative index -1` | `a#[-1]` kullanın |
| `[1, 2].join('-')` | `unknown function: join` | Önce string'lere map edin |
| Değişmez bir diziye ekleme | `a` is immutable, declare it with `mut` | `mut a := ...` |
| `b := a`'nın kopyalayacağını beklemek | İki ad da tamponu paylaşır | `a.clone()` kullanın |
| Bir dilime ekleyip ebeveynin büyümesini beklemek | Dilim tamponunu klonlar | Ebeveyni koruyun ya da dilimin sonucunu kullanın |
| `[3]int{1, 2, 3}` | `array initializer elements must use square brackets` | Önce `[3]int{}` sonra atama ya da `{init: 7}` |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `[]T{}` / `[]T{len: n}` / `[]T{len: n, init: v}` / `[]T{cap: n}` | Dinamik dizi oluştur |
| `[N]T{}` / `[N]T{init: v}` | Sabit dizi oluştur |
| `a << v` | Bir öğe ekle (ya da bir dizinin tüm öğelerini) |
| `a[i]`, `a[i] = v` | Denetlenen indeks |
| `a#[-1]` | Sondan indeksle |
| `a[1..3]`, `a[..3]`, `a[1..]`, `a[..]` | Dilim |
| `a#[..-3]`, `a#[-3..]` | Sondan dilim (sınırlandırılır) |
| `a.len`, `a.cap` | Uzunluk ve kapasite |
| `a.clone()` | Bağımsız kopya |
| `for v in a`, `for i, v in a`, `for mut v in a` | Yinele |
| `a.sort()`, `a.sort(a > b)` | Artan / bir karşılaştırıcıyla sırala |
| `a.filter(it > 0)`, `a.map(it * 2)`, `a.any(...)`, `a.all(...)`, `a.count(...)` | Fonksiyonel yardımcılar |
| `a.contains(v)`, `a.index(v)` | Ara (`index` eksikse `-1`'dir) |
| `a.insert(i, v)`, `a.delete(i)`, `a.prepend(v)`, `a.pop()`, `a.pop_left()` | Konuma göre değiştir |

## Alıştırmalar

1. `sort` kullanmadan `[]int`'in en büyük öğesini döndüren bir fonksiyon yazın.
2. Bir `[][]int` matrisi kurun ve onu deviren bir fonksiyon yazın.
3. Yalnızca `filter` ve `map` kullanarak `[1, 2, 3, 4, 5]`'i `[4, 8]`'e dönüştürün.

## Sonraki

[Map'ler](ch08-02-maps.md)
