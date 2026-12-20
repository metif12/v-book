# Desen Eşleştirme

`match` V'nin çok yollu dalıdır. Bir değeri bir desenler listesiyle
karşılaştırır, uyan ilk dalı çalıştırır ve - birçok dildeki `switch`'ten farklı
olarak - bir ifadedir, yani yapının tamamı bir değer üretebilir. Sayılar,
string'ler, rune'lar, enum'lar, option'lar ve toplam tipler üzerinde çalışır, bu
da onu [Bölüm 6](ch06-enums-and-sum-types.md)'nın doğal yoldaşı yapar.

## Temeller

Her dal bir desen ve ardından bir bloktur. `else`, hiçbir desenin eşleşmediğini
yakalar:

```v
fn grade(n int) string {
    return match n {
        0, 1, 2 { 'low' }
        3...5 { 'mid' }
        6...100 { 'high' }
        else { 'other' }
    }
}

fn main() {
    for n in [0, 4, 6, 101] {
        println('${n}: ${grade(n)}')
    }
}
```
```output
0: low
4: mid
6: high
101: other
```

Virgüller bir dal için birkaç değer listeler ve `a...b` kapsayıcı bir aralıktır:
`3...5` `3`, `4` ve `5` ile eşleşir. `else` dalı desenlerin kapsamadığı değerleri
yakalar - o olmadan eşleşmeyen bir `int` sessizce sıfır değerini üretir.

Aynı biçim string'lerde de çalışır ve eşleşen dalın son ifadesi tüm `match`'in
değeridir:

```v
fn shell(os_name string) string {
    return match os_name {
        'windows' { 'PowerShell' }
        'linux' { 'bash' }
        else { 'unknown' }
    }
}

fn main() {
    println(shell('windows'))
    println(shell('linux'))
    println(shell('plan9'))
}
```
```output
PowerShell
bash
unknown
```

## Koşullara göre eşleştirme

`true` üzerinde eşleştirmek `match`'i bir `if - else if - else` zincirine dönüştürür:

```v
fn size(n int) string {
    return match true {
        n > 10 { 'big' }
        n > 3 { 'medium' }
        else { 'small' }
    }
}

fn main() {
    println(size(20))
    println(size(5))
    println(size(1))
}
```
```output
big
medium
small
```

Koşullu dalları yazmanın deyimsel yolu budur - dal başına bir koşul, öncelik
sırasıyla.

## Enum'lar

Bir enum için `.variant`, `Enum.variant`'ın kısa yoludur ve dallar bir durum
makinesi gibi okunur:

```v
enum Direction {
    north
    south
    east
    west
}

fn turn(d Direction) string {
    return match d {
        .north { 'turning north' }
        .south { 'turning south' }
        .east { 'turning east' }
        .west { 'turning west' }
    }
}

fn main() {
    println(turn(.north))
    println(turn(.west))
}
```
```output
turning north
turning west
```

## Toplam tipler

Bir toplam tipi eşleştirmek varyant tiplerini adlandırır. Bir dalın içinde değer
o tipe daraltılır:

```v
type Shape = Circle | Rect

struct Circle {
    radius f64
}

struct Rect {
    w f64
    h f64
}

fn area(s Shape) f64 {
    return match s {
        Circle {
            c := s
            3.14 * c.radius * c.radius
        }
        Rect { s.w * s.h }
    }
}

fn main() {
    println(area(Circle{radius: 2.0}))
    println(area(Rect{w: 2.0, h: 3.0}))
}
```
```output
12.56
6.0
```

Burada `else` yoktur ve derleyici her varyantın kapsandığını zorunlu kılar:
eksik bir dal hatadır ve gereksiz bir `else` de hatadır.

## Option'lar

İsteğe bağlı bir değer `none` üzerinde eşleşir; geri kalan her şey `else`'e gider:

```v
fn maybe(n int) ?int {
    if n > 0 {
        return n
    }
    return none
}

fn main() {
    o := maybe(3)
    match o {
        none { println('none') }
        else { println('some value') }
    }
    if v := maybe(5) {
        println('unwrapped ${v}')
    } else {
        println('none')
    }
}
```
```output
some value
unwrapped 5
```

`else` dalının içinde `o` hâlâ bir `?int`'tir - değeri kullanmak için onu
`if v := o { ... }` ya da `or` ile açın.

## Derinlemesine

### Aralıklar kapsayıcıdır ve üç nokta kullanır

`1...5`, `1`'den `5`'e kadar eşleşir. Hariç tutan biçim `1..5` reddedilir:

```v ignore
fn main() {
    n := 3
    println(match n {
        1..5 { 'in' } // error: match only supports inclusive (`...`) ranges
        else { 'out' }
    })
}
```

Aralıklar `int` ve `rune` (ve bu tiplerin sabitleri) üzerinde çalışır:

```v
fn classify(c rune) string {
    return match c {
        `a`...`z` { 'lower' }
        `A`...`Z` { 'upper' }
        `0`...`9` { 'digit' }
        else { 'other' }
    }
}

fn main() {
    for c in [`q`, `Q`, `5`, `!`] {
        println('${c} ${classify(c)}')
    }
}
```
```output
q lower
Q upper
5 digit
! other
```

### Enum match'leri denetlenmez, toplam tip match'leri denetlenir

Bir enum üzerindeki `match`, bir varyant eksik olduğunda bile derlenir. O varyant
çalışma zamanında ortaya çıkarsa ifade tanımsız bir sonuç üretir - bir çalıştırmada
boş string, başka birinde çökme. Her zaman her varyantı listeleyin ya da `else`
ekleyin.

Bir toplam tip üzerindeki `match` derleme zamanında denetlenir, yani enum'lardan
gelen güvenli alışkanlık orada gereksizdir - ve her şey kapsandığında `else`
yasaktır.

### Diziler içeriğe göre eşleşir

Bir desen bir dizi olabilir ve öğe öğe karşılaştırır:

```v
fn main() {
    a := [1, 2]
    b := [1, 2]
    match a {
        b { println('same contents') }
        else { println('different') }
    }
    match [1, 2] {
        [1, 3] { println('wrong') }
        [1, 2] { println('right') }
        else { println('else') }
    }
}
```
```output
same contents
right
```

### Neyin desen olamayacağı

- Struct sabitleri: `Point{x: 1, y: 2}` bir match dalında sözdizimi hatasıdır.
  Bunun yerine bir alanı eşleştirin ya da `if` kullanın.
- Bir option içindeki değer: `match o { 5 { ... } }` şu hatayla reddedilir:
  `` match expression with Option type only checks against `none` ``. Önce açın.
- Result'lar için `ok` / `err` dalları: V'de böyle desenler yoktur. Bir `!T`'yi
  `or { ... }` ya da `!` ile ele alın.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| Dalda `1..5` | `` match only supports inclusive (`...`) ranges `` | `1...5` yazın |
| `else` olmadan eksik enum varyantı | Derlenir; çalışma zamanında tanımsız sonuç | Her varyantı kapsayın ya da `else` ekleyin |
| Eksik toplam tip varyantı | `` match must be exhaustive `` | Dalı ekleyin |
| Kapsayıcı toplam tip match'inde `else` | `` match expression is exhaustive, `else` is unnecessary `` | `else`'i kaldırın |
| Bir option'ı değere karşı eşleştirmek | `` only checks against `none` `` | `if v := o` ile açın |
| Match içinde `ok` / `err` | `` undefined ident: `ok` `` | `or { ... }` ya da `!` kullanın |
| Desen olarak `Point{x: 1}` | `` invalid expression: unexpected token `{` `` | `p.x` eşleştirin ya da `if` kullanın |

## Başvuru

| Desen | Neyle eşleşir |
|---|---|
| `5` | Tam bir değer |
| `1, 2` | Birkaç değerden herhangi biri |
| `1...5` | Kapsayıcı bir aralık |
| `'text'` | Bir string |
| `.variant` | Bir enum varyantı |
| `Type { ... }` | Daraltılmış bir toplam tip varyantı |
| `none` | Boş bir option |
| `else` | Yukarıda eşleşmeyen her şey |
| `match true { cond { ... } }` | Boolean koşullar |

## Alıştırmalar

1. Aralıkları kullanarak `fn season(month int) string` yazın, geçersiz aylar için `else` ile.
2. Bir `?string` eşleştirin: boş durum için `none` yazdırın, aksi halde değeri açın.
3. `Shape`'i bir `Square` varyantıyla genişletin ve onu hem `area` içinde hem de `else`'i olmayan yeni bir `match` içinde ele alın.

## Sonraki

[Struct'lar, Enum'lar ve Match](ch06-04-by-example-structs-and-enums.md)
