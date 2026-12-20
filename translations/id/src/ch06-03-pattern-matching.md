# Pattern Matching

`match` adalah percabangan multi-arah V. Ia membandingkan sebuah nilai dengan daftar
pola, menjalankan cabang pertama yang cocok, dan - tidak seperti `switch` di banyak
bahasa - ia adalah ekspresi, jadi seluruh konstruknya bisa menghasilkan nilai.
Ia bekerja pada angka, string, rune, enum, option dan tipe sum, yang menjadikannya
pendamping alami [Bab 6](ch06-enums-and-sum-types.md).

## Dasarnya

Setiap cabang adalah pola diikuti blok. `else` menangkap apa yang tidak cocok
dengan pola mana pun:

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

Koma mendaftar beberapa nilai untuk satu cabang, dan `a...b` adalah range inklusif:
`3...5` cocok dengan `3`, `4` dan `5`. Cabang `else` menangkap nilai yang tidak
dicakup pola - tanpanya, `int` yang tidak cocok diam-diam menghasilkan nilai nol.

Bentuk yang sama bekerja pada string, dan ekspresi terakhir cabang yang cocok adalah
nilai dari seluruh `match`:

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

## Match pada kondisi

Mencocokkan `true` mengubah `match` menjadi rantai `if - else if - else`:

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

Ini cara idiomatik menulis cabang berguard - satu kondisi per cabang, dalam
urutan prioritas.

## Enum

Untuk enum, `.variant` adalah singkatan dari `Enum.variant`, dan cabangnya terbaca
seperti state machine:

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

## Tipe sum

Match pada tipe sum menyebut tipe-tipe variannya. Di dalam cabang nilainya
disempitkan ke tipe itu:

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

Tidak ada `else` di sini, dan kompiler menegakkan bahwa setiap varian tercakup:
cabang yang hilang adalah error, dan `else` yang tidak perlu juga error.

## Option

Nilai opsional di-match pada `none`; sisanya masuk ke `else`:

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

Di dalam cabang `else`, `o` tetap `?int` - untuk memakai nilainya, buka dengan
`if v := o { ... }` atau `or`.

## Menyelam lebih dalam

### Range bersifat inklusif dan memakai tiga titik

`1...5` cocok dengan `1` sampai `5`. Bentuk eksklusif `1..5` ditolak:

```v ignore
fn main() {
    n := 3
    println(match n {
        1..5 { 'in' } // error: match only supports inclusive (`...`) ranges
        else { 'out' }
    })
}
```

Range bekerja pada `int` dan `rune` (dan konstanta bertipe itu):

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

### Match pada enum tidak diperiksa, match pada tipe sum diperiksa

`match` pada enum tetap dikompilasi meskipun satu varian hilang. Jika varian itu
muncul saat runtime, ekspresinya menghasilkan hasil tak terdefinisi - string kosong di satu run,
crash di run lain. Selalu daftarkan setiap varian atau tambahkan
`else`.

`match` pada tipe sum diperiksa saat kompilasi, jadi kebiasaan aman dari
enum tidak diperlukan di sana - dan `else` dilarang begitu semuanya
tercakup.

### Array di-match berdasarkan isinya

Pola boleh berupa array, dan ia membandingkan elemen demi elemen:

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

### Apa yang tidak bisa menjadi pola

- Literal struct: `Point{x: 1, y: 2}` adalah syntax error di cabang match.
  Match sebuah field sebagai gantinya, atau pakai `if`.
- Nilai di dalam option: `match o { 5 { ... } }` ditolak dengan
  `` match expression with Option type only checks against `none` ``. Buka
  dulu.
- Cabang `ok` / `err` untuk result: V tidak punya pola seperti itu. Tangani `!T`
  dengan `or { ... }` atau `!`.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `1..5` di sebuah cabang | `` match only supports inclusive (`...`) ranges `` | Tulis `1...5` |
| Melewatkan varian enum tanpa `else` | Tetap dikompilasi; hasil tak terdefinisi saat runtime | Cakup setiap varian atau tambahkan `else` |
| Melewatkan varian tipe sum | `` match must be exhaustive `` | Tambahkan cabangnya |
| `else` pada match tipe sum yang lengkap | `` match expression is exhaustive, `else` is unnecessary `` | Hapus `else` |
| Match option terhadap sebuah nilai | `` only checks against `none` `` | Buka dengan `if v := o` |
| `ok` / `err` di match | `` undefined ident: `ok` `` | Pakai `or { ... }` atau `!` |
| `Point{x: 1}` sebagai pola | `` invalid expression: unexpected token `{` `` | Match `p.x`, atau pakai `if` |

## Referensi

| Pola | Cocok dengan |
|---|---|
| `5` | Nilai persis |
| `1, 2` | Salah satu dari beberapa nilai |
| `1...5` | Range inklusif |
| `'text'` | Sebuah string |
| `.variant` | Varian enum |
| `Type { ... }` | Varian tipe sum, dengan penyempitan tipe |
| `none` | Option kosong |
| `else` | Apa pun yang tidak cocok di atas |
| `match true { cond { ... } }` | Kondisi boolean |

## Latihan

1. Tulis `fn season(month int) string` memakai range, dengan `else` untuk bulan yang tidak valid.
2. Match `?string`: cetak `none` untuk kasus kosong dan buka nilainya jika tidak.
3. Perluas `Shape` dengan varian `Square` dan tangani di `area` serta `match` baru yang tanpa `else`.

## Berikutnya

[Struct, Enum dan Match](ch06-04-by-example-structs-and-enums.md)
