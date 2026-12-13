# Gömülü Struct'lar

Gömme, bir struct'ı alan adı olmadan başka birinin içine koyar. İç struct'ın
alanları ve metotları dıştakine yükseltilir; V'nin kalıtım olmadan "bir ...'a
sahiptir" ilişkilerini ifade etme biçimi budur: bir `Circle`'ın bir `Point`'i ve bir
yarıçapı vardır ve noktanın alanlarını doğrudan kullanabilir.

## Bir değer gömme

Tip adını dış struct'ın içinde tek başına bir satıra yazın:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        Name: Name{
            first: 'Ada'
            last:  'Lovelace'
        }
        age:   36
    }
    // Promoted fields: they are read as if they were declared on Person.
    println('${p.first} ${p.last}, ${p.age}')
    println(p.Name.first)
}
```
```output
Ada Lovelace, 36
Ada
```

Gömülü alan tip adını korur, yani `p.Name.first` her zaman açık biçim olarak
kullanılabilir. `p.first` yazmanıza izin veren şey yükseltmedir.

## Yükseltilmiş alanları başlatma

Bir sabit, iç struct'ı elle kurmak yerine yükseltilmiş adları doğrudan
ayarlayabilir:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        first: 'Ada'
        last:  'Lovelace'
        age:   36
    }
    println(p)
}
```
```output
Person{
    Name: Name{
        first: 'Ada'
        last: 'Lovelace'
    }
    age: 36
}
```

İki stil de geçerlidir; birkaç gömülü struct alan adlarını paylaştığında açık
`Name: Name{...}` biçimi daha nettir.

## Metotlar için gömme

Gömmenin yaygın nedeni metot yükseltmedir. Küçük, yeniden kullanılabilir bir tip
davranışını da beraberinde getirir:

```v
struct Timestamp {
    created_at i64
}

fn (t Timestamp) age_seconds(now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(note.age_seconds(160))
    println(note.text)
}
```
```output
60
buy milk
```

`Note`'un kendi `text`'i ve hiçbir şey bildirmeden `Timestamp`'ten gelen
`age_seconds`'i vardır.

## Bir ad çakışmasını çözme

İki gömülü tip aynı adı sunduğunda referans belirsizdir ve derleyici onu
reddeder:

```v ignore
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.value) // error: ambiguous field `value`
}
```

Çözüm, kullanım noktasında açık olmaktır:

```v
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.Alpha.value)
    println(o.Beta.value)
}
```
```output
from Alpha
from Beta
```

Dış struct'ın kendisinde bildirilen bir alan, aynı ada sahip tek bir gömülü alanı
yener:

```v
struct Base {
    value string = 'base'
}

struct Outer {
    Base
    value string = 'outer'
}

fn main() {
    o := Outer{}
    println(o.value)
    println(o.Base.value)
}
```
```output
outer
base
```

## Derinlemesine

### Bir dış metot, yükseltilmiş olanı geçersiz kılar

Dış tip, gömülü bir tipin metoduyla aynı ada sahip bir metot bildirirse doğrudan
çağrılar için dıştaki kazanır. Gömülü metot alan adı üzerinden erişilebilir kalır:

```v
struct Base {
mut:
    n int
}

fn (mut b Base) bump() {
    b.n++
}

fn (b Base) describe() string {
    return 'Base(${b.n})'
}

struct Child {
    Base
    name string
}

fn (c Child) describe() string {
    return 'Child ${c.name} / ${c.Base.describe()}'
}

fn main() {
    mut c := Child{
        Base: Base{n: 1}
        name: 'x'
    }
    c.bump()
    println(c.n)
    println(c.describe())
    println(c.Base.describe())
}
```
```output
2
Child x / Base(2)
Base(2)
```

`c.bump()` yükseltilmiş metottur, `c.describe()` `Child`'ınkidir ve
`c.Base.describe()` gömülü olandır.

### Modüller arasında dışa aktarılan üyeler yükseltilir

Başka bir modülden `pub` bir struct gömmek, onun `pub` alanlarını ve `pub`
metotlarını yükseltir, böylece dış tip onları kendisininmiş gibi kullanabilir:

```v ignore
// in module geo
pub struct Name {
pub:
    first string
}

pub fn (n Name) full() string {
    return n.first
}

// in main
import geo

struct Person {
    geo.Name
    age int
}

fn main() {
    p := Person{
        Name: geo.Name{first: 'Ada'}
        age:  36
    }
    println(p.first)    // promoted pub field
    println(p.full())   // promoted pub method
}
```

### Gömme kalıtım değildir

Gömülü bir struct, bir struct'ın içindeki bir değerdir, bir temel sınıf değil.
Sanal gönderim yoktur: gömülü bir değer üzerindeki metot çağrısı o değerin kendi
metodunu çalıştırır. Ve `Timestamp` beklenen yerde bir `Note` geçirilemez -
yerine `note.Timestamp` geçin:

```v
struct Timestamp {
    created_at i64
}

fn age(t Timestamp, now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(age(note.Timestamp, 160))
}
```
```output
60
```

Çok biçimliliğe ihtiyacınız varsa - birkaç tipi kabul eden tek bir fonksiyon -
bunun yerine bir interface ya da toplam tip kullanın; bkz.
[Bölüm 6](ch06-enums-and-sum-types.md).

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| İki gömülü `value` alanıyla `o.value` | `` ambiguous field `value` `` | Nitelendirin: `o.Alpha.value` |
| Yükseltilmiş alanları alt tip sanmak | Bir `Note` bir `Timestamp` değildir | `note.Timestamp` geçin |
| Gömülü struct'ı başlatmayı unutmak | Sıfır değerini alır | `Name: Name{...}` ya da yükseltilmiş alanları ayarlayın |
| Dış metodun sanal olarak geçersiz kılındığını sanmak | Dış metot sadece ada göre kazanır | İçteki için `c.Base.describe()` çağırın |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `struct Outer { Inner }` | `Inner`'ı bir değer olarak göm |
| `Outer{Inner: Inner{...}}` | Gömülü değeri açıkça başlat |
| `Outer{field: ...}` | Yükseltilmiş alanları doğrudan başlat |
| `o.field` | Yükseltilmiş alan erişimi |
| `o.Inner.field` | Açık alan erişimi |
| `o.method()` | Yükseltilmiş ya da geçersiz kılınmış metot çağrısı |
| `o.Inner.method()` | Gömülü tipin metodunu açıkça çağır |

## Alıştırmalar

1. Bir `Rect`'i bir `Frame`'e gömün ve `Frame` üzerinde yükseltilmiş bir metot gösterin.
2. İkisi de `Timestamp` gömen iki struct yazın ve her birinde `age_seconds` çağırın.
3. Kasıtlı bir ad çakışması oluşturun ve çağrı yerinde açık olarak düzeltin.

## Sonraki

[Erişim Belirleyiciler](ch05-04-access-modifiers.md)
