# Map'ler

Bir map, anahtar/değer çiftlerinin bir koleksiyonudur: her anahtar bir kez görünür ve bir anahtarı aramak, map'te kaç girdi olursa olsun hızlıdır. Tip `map[K]V`'dir; `K` anahtar tipi, `V` değer tipidir.

Map'ler bir şeyleri sayarken, gruplarken ya da bir ad altında bir şey hatırlarken doğru araçtır. Yineleme sırası üzerine kurmamanız gereken bir ayrıntıdır ve bu tek gerçek, map'ler hakkındaki diğer her şeyin toplamından daha fazla hataya yol açar.

## Temeller

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Grace'] = 45
    println(ages['Ada'])
    println(ages.len)
    println(ages['Nobody'])
}
```
```output
36
2
0
```

İlk satır boş bir map oluşturur. Atama ekler ya da değiştirir, `.len` girdileri sayar ve hiç ayarlanmamış bir anahtarı okumak `V`'nin sıfır değerini döndürür - burada `0`. Bu son davranış kasıtlıdır: bir sayacın önce kontrol yapmadan `m[k]++` olarak yazılmasına izin verir.

Bir sabit bir map'i tek ifadede doldurur:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    println(prices['book'])
    println(prices.len)
}
```
```output
12
2
```

### Anahtar var mıydı?

Sıfır değeri, eksik bir anahtarı saklanmış bir sıfırdan ayırt edilemez kılar. Bu önemli olduğunda `in` ile üyeliği test edin ya da `or` ile okuyun:

```v
fn main() {
    ages := {
        'Ada': 36
    }
    println('Ada' in ages)
    println('Alan' in ages)
    println(ages['Alan'] or { -1 })
    println(ages['Ada']!)
}
```
```output
true
false
-1
36
```

`ages['Alan']!` paniklerdi - `V panic: map key does not exist` - çünkü `!`
anahtarın var olduğunu iddia eder. Eksiklik normal olduğunda `or` kullanın, `!`'i
ise yalnızca eksiklik duymak istediğiniz bir hata olduğunda.

### Yazma

Yazma `mut` gerektirir. Var olan bir anahtara atama değerini değiştirir:

```v
fn main() {
    mut capitals := map[string]string{}
    capitals['france'] = 'paris'
    capitals['france'] = 'PARIS'
    println(capitals['france'])

    mut counts := map[string]int{}
    counts['a']++
    counts['a']++
    println(counts['a'])
}
```
```output
PARIS
2
```

### Yineleme

Bir map yinelemesi bir anahtar ve bir değer verir. İkisini de bildirmelisiniz - ihtiyaç duymadığınız için `_` kullanın:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut total := 0
    for _, price in prices {
        total += price
    }
    println(total)
}
```
```output
14
```

`for v in m` bir derleme hatasıdır: `declare a key and a value variable when
ranging a map`.

**Yineleme sırasına güvenmeyin.** V'nin dokümanları şu anda ekleme sırasını
tanımlar, ama bu garantinin açıkça değişmesine izin verilir, bu yüzden hangi
anahtarın önce geldiği üzerine asla mantık kurmayın. Çıktı kararlı olması
gerektiğinde anahtarları toplayın ve sıralayın:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut keys := prices.keys()
    keys.sort()
    for key in keys {
        println('${key}: ${prices[key]}')
    }
}
```
```output
book: 12
pencil: 2
```

### Silme ve temizleme

```v
fn main() {
    mut cache := map[string]int{}
    for i in 0 .. 4 {
        cache['k${i}'] = i
    }
    assert cache.len == 4
    cache.delete('k1')
    assert cache.len == 3
    assert 'k1' !in cache
    cache.clear()
    assert cache.len == 0
}
```

## Her tipten değerler

Bir map değeri kendisi de bir koleksiyon olabilir; gruplama ve sayma genellikle böyle yazılır:

```v
fn main() {
    mut words := map[string][]int{}
    words['a'] << 1
    words['a'] << 2
    println(words['a'])
    println(words.len)
}
```
```output
[1, 2]
1
```

Eksik anahtarda `words['a']` boş bir dizi olarak okunur ve `<<` sonra onu doldurur - girdi yazmayla oluşturulur. İç içe map'ler yazmalarda aynı şekilde davranır:

```v
fn main() {
    mut m := map[string]map[string]int{}
    m['a']['b'] = 1
    println(m['a']['b'])
    println(m.len)
}
```
```output
1
1
```

Eksik iç içe bir anahtarın okunması yine sıfır değerini döndürür, yani
`m['missing']['x']` `0`'dır; iç map'i yalnızca bir yazma oluşturur.

## Map'ler referanstır

Bir map değişkeni paylaşılan veriyi işaret eder ve V 0.5.3 o referansı atamayla kopyalamanıza izin vermez:

```v ignore
fn main() {
    m := {
        'a': 1
    }
    n := m // error: cannot copy map: call `move` or `clone` method (or use a reference)
}
```

Bağımsız bir kopya için `.clone()` kullanın ya da map'i bir fonksiyona geçirin:

```v
fn add(mut m map[string]int) {
    m['x'] = 1
}

fn main() {
    mut m := map[string]int{}
    add(mut m)
    println(m.len)
    mut c := m.clone()
    c['y'] = 2
    println(m.len)
    println(c.len)
}
```
```output
1
1
2
```

Bir struct içinde saklanan map, alanı okuyan herkesle paylaşılır:

```v
struct Registry {
mut:
    counts map[string]int
}

fn (mut r Registry) add(word string) {
    r.counts[word]++
}

fn main() {
    mut r := Registry{}
    r.add('the')
    r.add('the')
    r.add('cat')
    println(r.counts['the'])
    println(r.counts.len)
}
```
```output
2
2
```

## Anahtarlar

Desteklenen anahtar tipleri string'leri, tamsayıları, boolean'ları, rune'ları, enum'ları ve ondalıkları içerir:

```v
enum Color {
    red
    green
}

fn main() {
    mut by_color := map[Color]int{}
    by_color[.red] = 1
    println(by_color[.red])

    mut by_rune := map[rune]int{}
    by_rune[`a`] = 2
    println(by_rune[`a`])

    mut by_bool := map[bool]string{}
    by_bool[true] = 'yes'
    println(by_bool[true])

    mut by_float := map[f64]int{}
    by_float[1.5] = 3
    println(by_float[1.5])
}
```
```output
1
2
yes
3
```

Bir struct desteklenen bir anahtar tipi değildir:
`map key type 'Key' not supported`. Diziler 0.5.3'te anahtar olarak kabul edilir, ama içeriğe göre değil kimliğe göre hash'lenir - `[1, 2]` altında saklayıp taze bir `[1, 2]` sabitiyle aramak girdiyi bulmaz. Bunun yerine string, tamsayı ya da enum anahtar kullanın.

## Derinlemesine

- **Sıra, güvenmemeniz gereken bir ayrıntıdır.** Bugün ekleme sırasını izler,
  ama dokümanlar bunun değişebileceğine izin verir; herhangi bir sırayı kaza
  sayın.
- **`keys()` ve `values()` map'in yineleme sırasını izler**, ki ona
  güvenmemelisiniz; çıktı için kullanmadan önce onları sıralayın.
- **Eşitlik içerikleri karşılaştırır.** İki map aynı anahtarlara ve değerlere
  sahipse, iç içe değerler dahil, `m == n` doğrudur:

  ```v
  fn main() {
      a := {
          'x': 1
      }
      b := {
          'x': 1
      }
      c := {
          'x': 2
      }
      println(a == b)
      println(a == c)
  }
  ```
```output
true
false
```

- **Yineleme sırasında silmek ya da eklemek** yanlış yapılması kolaydır. Önce
  anahtarları toplayın, sonra silin ya da güncelleyin.
- **`for k, mut v in m` değerleri yerinde düzenler**, bu da bir map'i
  normalleştirmek için kullanışlıdır:

  ```v
  fn main() {
      mut m := {
          'a': 1
      }
      for _, mut v in m {
          v += 10
      }
      println(m['a'])
  }
  ```
```output
11
```

- **Bir map araması bir hash aramasıdır.** Ortalama maliyet girdi sayısıyla
  büyümez, map'lerin üyelik için bir diziyi taramayı yenmesinin nedeni budur.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `for v in m` | `declare a key and a value variable when ranging a map` | `for k, v in m` ya da `for _, v in m` |
| `n := m` | `cannot copy map: call move or clone method` | `m.clone()` ya da bir fonksiyona geçirin |
| Map yineleme sırasına güvenmek | Dokümanlar sıranın değişmesine izin verir | Önce anahtarları sıralayın |
| Eksik anahtarı hata sanmak | Sıfır değeri alırsınız ya da `!` ile panik | `in` ya da `or` kullanın |
| `m['missing']!` | `V panic: map key does not exist` | `or { ... }` kullanın |
| Anahtar olarak struct | `map key type 'Key' not supported` | Bir string ya da enum kullanın |
| Anahtar olarak dizi ve içerik eşitliği beklemek | Arama kimliğe göredir; taze bir sabit bulamaz | String anahtar kullanın |
| `mut` olmadan bir map'e yazmak | `` `m` is immutable, declare it with `mut` to make it mutable `` | `mut m := ...` |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `map[K]V{}` | Boş map |
| `{'a': 1, 'b': 2}` | Sabit (tip çıkarılır) |
| `m[k]` | Okuma, eksikse sıfır değeri |
| `m[k] = v` | Ekle ya da değiştir (`mut` gerektirir) |
| `m[k]++` | Artır, sıfırdan başlayarak |
| `k in m`, `k !in m` | Üyelik |
| `m[k] or { default }` | Yedekle okuma |
| `m[k]!` | Okuma, eksikse panik |
| `m.len` | Girdi sayısı |
| `m.delete(k)`, `m.clear()` | Birini / hepsini kaldır |
| `m.keys()`, `m.values()` | Anahtarlar / değerler (sıraya güvenmeyin) |
| `m.clone()` | Bağımsız kopya |
| `m == n` | İçerik eşitliği |
| `for k, v in m`, `for k, mut v in m` | Yinele (sıraya güvenmeyin) |

## Alıştırmalar

1. `fn invert(m map[string]int) map[int]string` yazın.
2. Bir string diliminde en sık geçen kelimeyi bildiren bir fonksiyon yazın.
3. `map[[]int]bool`'un bir dizi altında saklayıp eşit bir sabitle aradığınızda ne yapacağını tahmin edin, sonra doğrulayın ve sonucu açıklayın.

## Sonraki

[String'ler](ch08-03-strings.md)
