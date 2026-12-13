# Toplam Tipler

Bir toplam tip, sabit bir diğer tipler kümesinden tam olarak birini tutan bir
tiptir. V'nin "bu değer ya bir dairedir ya bir dikdörtgen" sorusuna interface'e
ya da tipsiz bir yığına başvurmadan verdiği yanıttır: derleyici olası her varyantı
bilir ve bir `match` her birini doğru alanlarla ele alabilir.

## Temeller

Bir toplam tipi `type Name = A | B | C` ile bildirin:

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
    c := Circle{radius: 5.0}
    r := Rectangle{width: 10.0, height: 20.0}
    println(area(c))
    println(area(r))
}
```
```output
78.5
200.0
```

`Shape` beklenen yerde bir `Circle` geçirmek örtük olarak dönüştürür. `Circle`
dalının içinde derleyici `s`'yi `Circle`'a daraltır, yani `s.radius` geçerlidir.
Dönüşüm açık da olabilir: `Shape(c)`.

## `is` ve `as`

`is` varyantı test eder ve bir `if` içinde tipi daraltır:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn describe(s Shape) string {
    if s is Circle {
        return 'circle with radius ${s.radius}'
    }
    return 'rectangle'
}

fn main() {
    println(describe(Circle{radius: 2.0}))
    println(describe(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
circle with radius 2.0
rectangle
```

`as`, hangisi olduğunu zaten biliyorsanız bir toplam değeri bir varyanta dönüştürür:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    s := Shape(Circle{radius: 2.0})
    if s is Circle {
        c := s as Circle
        println(c.radius)
    }
}
```
```output
2.0
```

Yanlış varyant üzerinde bir `as` dönüşümü derleme hatası değil, çalışma zamanı
paniğidir. Panik şöyle okunur: `as cast: cannot cast main.Rectangle to main.Circle`.
`match` ya da bir `is` kontrolü tercih edin.

## Tek dalda birkaç varyant

Aynı şekilde ele alındıklarında bir dal birden fazla tip listeleyebilir:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn kind(s Shape) string {
    return match s {
        Circle, Rectangle { 'shape' }
    }
}

fn main() {
    println(kind(Circle{radius: 1.0}))
    println(kind(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
shape
shape
```

Dal tek bir varyanta daralmaz, bu yüzden içinde varyanta özgü alanları okuyamazsınız.

## Toplam tip üzerinde metotlar

Metotlar herhangi bir tip gibi toplam tipe bağlanır ve her biri `self` üzerinde
eşleştirir:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn (s Shape) area() f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn (s Shape) str() string {
    return match s {
        Circle { 'circle(${s.radius})' }
        Rectangle { 'rect(${s.width}x${s.height})' }
    }
}

fn main() {
    shapes := [Shape(Circle{radius: 1.0}), Shape(Rectangle{width: 2.0, height: 3.0})]
    for s in shapes {
        println('${s} area=${s.area()}')
    }
}
```
```output
circle(1.0) area=3.14
rect(2.0x3.0) area=6.0
```

## Varyant olarak ilkel tipler ve diziler

Varyantlar struct olmak zorunda değildir - ilkel tipler, diziler ve referanslar
dahil her tip çalışır:

```v
type Value = int | string | []int

fn show(v Value) string {
    return match v {
        int { 'int ${v}' }
        string { 'string ${v}' }
        []int { 'ints ${v}' }
    }
}

fn main() {
    println(show(1))
    println(show('hi'))
    println(show([1, 2]))
}
```
```output
int 1
string hi
ints [1, 2]
```

## Derinlemesine

### Match'ler kapsayıcı olmalıdır

Her toplam tip varyantı bir `match` içinde görünmelidir, yoksa derleyici onu
reddeder:

```v ignore
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { s.radius } // error: match must be exhaustive (add `Rectangle` or `else`)
    }
}
```

Her varyant kapsandığında `else` eklemek kendi başına bir hatadır: derleyici
match'in kapsayıcı olduğunu ve `else`'in gereksiz olduğunu söyler. `else`'i
yalnızca bir varyant gerçekten ele alınmamışken kullanın.

### Eşitlik ve yazdırma

Toplam değerler, yükleri de yapabildiğinde `==` ve `!=` ile karşılaştırılır ve
varyantı saran toplam tip olarak yazdırılır:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    a := Shape(Circle{radius: 1.0})
    b := Shape(Circle{radius: 1.0})
    c := Shape(Rectangle{width: 1.0, height: 2.0})
    println(a == b)
    println(a == c)
    println(a)
}
```
```output
true
false
Shape(Circle{
    radius: 1.0
})
```

### Tek tipli bir `type` bildirimi ayrı bir tiptir

`type One = Circle` bir takma ad değildir: tek varyantı `Circle` olan yeni,
adlandırılmış bir tiptir ve `One(Circle{...})` olarak yazdırılır.

### Toplam tipler referans tutabilir

Bir varyant bir referans olabilir, bu da özyinelemeli bir yapının çocuklarını
kopyalamasını engeller:

```v
type Node = &Leaf | &Branch

struct Leaf {
    value int
}

struct Branch {
    left  int
    right int
}

fn main() {
    l := &Leaf{value: 1}
    n := Node(l)
    println(n is &Leaf)
    println(match n {
        &Leaf { n.value }
        &Branch { n.left + n.right }
    })
}
```
```output
true
1
```

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `match` içinde bir varyantı atlamak | `` match must be exhaustive `` | Dalı ya da `else`'i ekleyin |
| Tüm varyantlar kapsanmışken `else` | `` match expression is exhaustive, `else` is unnecessary `` | `else`'i kaldırın |
| Daraltma olmadan `s.radius` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | `Circle` dalı ya da `if s is Circle` kullanın |
| Bir `Rectangle` üzerinde `s as Circle` | Çalışma zamanı paniği: `as cast: cannot cast ...` | Önce `is` ile kontrol edin ya da `match` kullanın |
| Varyant olarak `none` eklemek | `` named sum type cannot have none as its variant `` | İsteğe bağlı toplam tip için `?Shape` kullanın |
| Interface'in dinamik gönderimini beklemek | Toplam tip kapalı bir somut tipler kümesidir | Açık çok biçimlilik için interface kullanın |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `type S = A ...` | Bir toplam tip bildirir; varyantlar `|` ile ayrılır |
| `S(a)` | Bir varyantı toplam tipe dönüştürür |
| `match s { A { ... } B { ... } }` | Her varyantı daraltılmış olarak ele alır |
| `s is A` | Varyantı test eder; `if` içinde daraltır |
| `s as A` | Bir varyanta dönüştürür; yanlışsa panikler |

## Alıştırmalar

1. `type Expr = int | string` tanımlayın, sonra bir `match` ile `describe(e Expr) string` yazın.
2. `Shape`'e bir `Square` varyantı ve her varyantı ele alan bir `perimeter()` metodu ekleyin.
3. Bir kez yanlış varyant üzerinde `as` çağırın, paniği okuyun, sonra `is` ile yeniden yazın.

## Sonraki

[Desen Eşleştirme](ch06-03-pattern-matching.md)
