# Tipe Sum

Tipe sum adalah tipe yang menyimpan tepat satu dari sekumpulan tipe lain yang tetap. Ia
adalah jawaban V untuk "nilai ini entah lingkaran atau persegi panjang" tanpa
memakai interface atau blob tanpa tipe: kompiler tahu setiap
varian yang mungkin, dan `match` bisa menangani masing-masing dengan field yang tepat.

## Dasarnya

Deklarasikan tipe sum dengan `type Name = A | B | C`:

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

Memberikan `Circle` di tempat `Shape` diharapkan dikonversi secara implisit. Di dalam
cabang `Circle` kompiler menyempitkan `s` menjadi `Circle`, jadi `s.radius` sah.
Konversinya juga bisa eksplisit: `Shape(c)`.

## `is` dan `as`

`is` menguji variannya, dan di dalam `if` ia menyempitkan tipenya:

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

`as` mengonversi nilai sum ke varian ketika Anda sudah tahu varian mana itu:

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

Cast `as` pada varian yang salah adalah panic saat runtime, bukan compile error.
Panic-nya berbunyi `as cast: cannot cast main.Rectangle to main.Circle`. Utamakan
`match` atau pemeriksaan `is`.

## Beberapa varian dalam satu cabang

Sebuah cabang bisa mencantumkan lebih dari satu tipe ketika keduanya ditangani dengan cara yang sama:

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

Cabang itu tidak menyempit ke satu varian, jadi Anda tidak bisa membaca field
khusus varian di dalamnya.

## Metode pada tipe sum

Metode melekat pada tipe sum seperti tipe lain, dan masing-masing melakukan match pada
`self`:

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

## Primitif dan array sebagai varian

Varian tidak harus struct - tipe apa pun bisa, termasuk primitif,
array dan referensi:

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

## Menyelam lebih dalam

### Match harus lengkap

Setiap varian tipe sum harus muncul di `match`, atau kompiler menolaknya:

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

Setelah setiap varian tercakup, menambahkan `else` justru menjadi error: kompiler
mengatakan match-nya sudah lengkap dan `else` tidak perlu. Pakai `else` hanya selama
ada varian yang benar-benar belum ditangani.

### Kesetaraan dan pencetakan

Nilai sum bisa dibandingkan dengan `==` dan `!=` ketika payload-nya juga bisa, dan tercetak sebagai
tipe sum yang membungkus variannya:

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

### Deklarasi `type` dengan satu tipe adalah tipe yang berbeda

`type One = Circle` bukan alias: ia adalah tipe bernama baru yang satu-satunya varian
adalah `Circle`, dan ia tercetak sebagai `One(Circle{...})`.

### Tipe sum bisa menyimpan referensi

Sebuah varian boleh berupa referensi, yang mencegah struktur rekursif menyalin
anak-anaknya:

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

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Melewatkan satu varian di `match` | `` match must be exhaustive `` | Tambahkan cabangnya atau `else` |
| `else` ketika semua varian tercakup | `` match expression is exhaustive, `else` is unnecessary `` | Hapus `else` |
| `s.radius` tanpa penyempitan | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | Pakai cabang `Circle` atau `if s is Circle` |
| `s as Circle` pada `Rectangle` | Panic runtime: `as cast: cannot cast ...` | Periksa dulu dengan `is`, atau pakai `match` |
| Menambahkan `none` sebagai varian | `` named sum type cannot have none as its variant `` | Pakai `?Shape` untuk tipe sum opsional |
| Mengharapkan dynamic dispatch dari interface | Tipe sum adalah himpunan tertutup tipe konkret | Pakai interface untuk polimorfisme terbuka |

## Referensi

| Bentuk | Arti |
|---|---|
| `type S = A ...` | Deklarasikan tipe sum; varian dipisahkan `|` |
| `S(a)` | Konversi varian ke tipe sum |
| `match s { A { ... } B { ... } }` | Tangani setiap varian, dengan penyempitan tipe |
| `s is A` | Uji variannya; menyempitkan di dalam `if` |
| `s as A` | Konversi ke varian; panic bila salah |

## Latihan

1. Definisikan `type Expr = int | string`, lalu tulis `describe(e Expr) string` dengan `match`.
2. Tambahkan varian `Square` ke `Shape` dan metode `perimeter()` yang menangani setiap varian.
3. Panggil `as` pada varian yang salah sekali, baca panic-nya, lalu tulis ulang dengan `is`.

## Berikutnya

[Pattern Matching](ch06-03-pattern-matching.md)
