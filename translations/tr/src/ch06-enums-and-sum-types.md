# Bölüm 6: Enum'lar ve Toplam Tipler

"Sabit bir kümeden biri" için iki tip. Bir enum, sabit bir adlandırılmış sabitler
kümesinden biridir - bir renk, bir durum, bir yön. Bir toplam tip, sabit bir
*tipler* kümesinden biridir - ya daire ya da dikdörtgen olan bir şekil, ya int ya
da string olan bir değer. İkisi de denetlenen tiplerdir ve ikisi de V'nin
desen eşleştirme yapısı olan `match` ile doğal olarak eşleşir.

## Enum'lar

Bir enum bir varyant kümesi bildirir. Her varyantın bir tamsayı değeri vardır ve
derleyici enum tipindeki bir değerin onlardan biri olduğunu kontrol eder:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.blue
    println(c)
    println(int(c))
    match c {
        .red { println('warm') }
        .green { println('cool') }
        .blue { println('cool') }
    }
}
```
```output
blue
2
cool
```

Bir `match` dalının içinde `.red`, `Color.red`'in kısa yoludur. Enum'lar ayrıca
açık değerler taşıyabilir (`ok = 200`), daha dar bir tamsayı tabanı kullanabilir
(`enum Code as u8`), `@[flag]` ile bit bayrağı olarak davranabilir ve `int`'e ve
ondan dönüştürülebilir. Hepsi [Enum'lar](ch06-01-enums.md) sayfasında.

## Toplam tipler

Bir toplam tip, var olan tiplerin bir birleşimini adlandırır:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    println(area(Circle{radius: 5.0}))
    println(area(Rectangle{width: 10.0, height: 20.0}))
}
```
```output
78.5
200.0
```

Bir `Circle` dalının içinde derleyici `s`'nin bir `Circle` olduğunu bilir, yani
`s.radius` geçerlidir. Daraltma tam da mesele budur: match her varyantı ele alır
ve her dal doğru tipi görür. `is` kontrolleri ve `as` dönüşümleri dahil tam
hikâye [Toplam Tipler](ch06-02-sum-types.md) sayfasında.

## Desen eşleştirme

`match` bir değeri dallarla karşılaştırır ve uyan ilkini çalıştırır. O da bir
ifadedir, yani bir değer üretebilir:

```v
fn describe(x ?int) string {
    if v := x {
        return 'value: ${v}'
    }
    return 'no value'
}

fn main() {
    println(describe(42))
    println(describe(none))
}
```
```output
value: 42
no value
```

`if v := x` bir option'ı yalnızca bir değeri olduğunda açar - birkaç desen
biçiminden biri, [Desen Eşleştirme](ch06-03-pattern-matching.md) sayfasında ele alınır.

## Derinlemesine: kapsayıcılık tek biçimli değildir

Bir toplam tip üzerindeki match her varyantı kapsamalıdır, yoksa derleyici onu
reddeder. Bir enum üzerindeki match *aynı şekilde* denetlenmez: bir varyantı
atlamak derlenir ve eşleşmeyen değer tanımsız bir sonuca düşer. Her zaman her enum
varyantını listeleyin ya da `else` ekleyin. Bu asimetriyi gözden kaçırmak kolaydır
ve hatırlamaya değer;
[Desen Eşleştirme](ch06-03-pattern-matching.md) sayfasında gösterilir.

## Bu bölümde

| Sayfa | Neyi kapsar |
|---|---|
| [Enum'lar](ch06-01-enums.md) | Varyantlar, değerler, `from`, bayraklar, temel tipler |
| [Toplam Tipler](ch06-02-sum-types.md) | Tip birleşimleri, `is`, `as`, metotlar, kapsayıcılık |
| [Desen Eşleştirme](ch06-03-pattern-matching.md) | `match` biçimleri, aralıklar, option'lar, `match true` ile koşullar |
| [Struct'lar, Enum'lar ve Match](ch06-04-by-example-structs-and-enums.md) | |

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `else` olmadan ve bir varyantı atlayarak enum üzerinde `match` | Derlenir; eşleşmeyen değer tanımsız bir sonuç üretir | Her varyantı kapsayın ya da `else` ekleyin |
| `else` olmadan ve bir varyantı atlayarak toplam tip üzerinde `match` | `` match must be exhaustive `` | Dalı ya da `else`'i ekleyin |
| `Circle` dalının dışında `s.radius` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | Önce `match` ya da `is` ile daraltın |
| Int'ten `Color(2)` dönüşümü | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | `Color.from(2)` kullanın |
| Bir option üzerinde değere karşı `match` | `` only checks against none `` | Önce açın: `if v := x { ... }` |

## Alıştırmalar

1. Bir trafik lambasını `next()` metotlu bir enum olarak modelleyin ve üzerinde match kullanın.
2. `type Expr = int | string` tanımlayın ve `describe(e Expr) string` yazın.
3. Bir enum üzerinde bir varyantı atlayan bir match yazın, sonra `else` ekleyin ve farkı açıklayın.

## Sonraki

[Bölüm 7: Modüller ve Paketler](ch07-modules-and-packages.md)
