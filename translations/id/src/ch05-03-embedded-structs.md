# Struct Tersemat

Embedding menaruh satu struct di dalam struct lain tanpa nama field. Field dan metode
struct dalamnya dipromosikan ke struct luar, begitulah V mengungkapkan relasi
"memiliki" tanpa inheritance: sebuah `Circle` memiliki `Point` dan radius, dan
bisa memakai field point itu secara langsung.

## Menyematkan sebuah nilai

Tulis nama tipe sendirian pada satu baris di dalam struct luar:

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

Field tersemat mempertahankan nama tipenya, jadi `p.Name.first` selalu tersedia
sebagai bentuk eksplisit. Promosi-lah yang memungkinkan Anda menulis `p.first`.

## Menginisialisasi field yang dipromosikan

Literal boleh mengisi nama yang dipromosikan langsung alih-alih membangun struct
dalamnya dengan tangan:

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

Kedua gaya valid; bentuk eksplisit `Name: Name{...}` lebih jelas ketika
beberapa struct tersemat berbagi nama field.

## Menyematkan untuk metode

Alasan umum untuk menyematkan adalah promosi metode. Tipe kecil yang bisa dipakai ulang membawa
perilakunya bersama dirinya:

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

`Note` punya `text` miliknya sendiri dan `age_seconds` dari `Timestamp`, tanpa
mendeklarasikan apa pun.

## Menyelesaikan benturan nama

Ketika dua tipe tersemat mengekspos nama yang sama, rujukannya ambigu dan
kompiler menolaknya:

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

Solusinya adalah bersikap eksplisit di titik pemakaian:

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

Field yang dideklarasikan pada struct luar itu sendiri menang atas satu field tersemat
dengan nama yang sama:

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

## Menyelam lebih dalam

### Metode luar menimpa metode yang dipromosikan

Jika tipe luar mendeklarasikan metode dengan nama yang sama dengan metode tipe
tersemat, yang luar menang untuk pemanggilan langsung. Metode tersemat tetap
dapat dijangkau melalui nama field:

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

`c.bump()` adalah metode yang dipromosikan, `c.describe()` milik `Child`, dan
`c.Base.describe()` milik yang tersemat.

### Antar modul, anggota yang diekspor dipromosikan

Menyematkan struct `pub` dari modul lain mempromosikan field `pub` dan
metode `pub`-nya, sehingga tipe luar bisa memakainya seperti miliknya sendiri:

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

### Embedding bukan inheritance

Struct tersemat adalah nilai di dalam struct, bukan base class. Tidak ada
virtual dispatch: pemanggilan metode pada nilai tersemat menjalankan metode milik
nilai itu sendiri. Dan `Note` tidak bisa diberikan di tempat `Timestamp`
diharapkan - berikan `note.Timestamp` sebagai gantinya:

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

Jika Anda butuh polimorfisme - satu fungsi menerima beberapa tipe - gunakan
interface atau tipe sum sebagai gantinya; lihat
[Bab 6](ch06-enums-and-sum-types.md).

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `o.value` dengan dua field tersemat `value` | `` ambiguous field `value` `` | Kualifikasi: `o.Alpha.value` |
| Mengira field yang dipromosikan berarti subtype | `Note` bukan `Timestamp` | Berikan `note.Timestamp` |
| Lupa menginisialisasi struct tersemat | Ia mendapat nilai nolnya | Isi `Name: Name{...}` atau field yang dipromosikan |
| Mengira metode luar ditimpa secara virtual | Metode luar menang berdasarkan nama | Panggil `c.Base.describe()` untuk yang dalam |

## Referensi

| Bentuk | Arti |
|---|---|
| `struct Outer { Inner }` | Sematkan `Inner` sebagai nilai |
| `Outer{Inner: Inner{...}}` | Inisialisasi nilai tersemat secara eksplisit |
| `Outer{field: ...}` | Inisialisasi field yang dipromosikan langsung |
| `o.field` | Akses field yang dipromosikan |
| `o.Inner.field` | Akses field eksplisit |
| `o.method()` | Pemanggilan metode yang dipromosikan atau ditimpa |
| `o.Inner.method()` | Panggil metode tipe tersemat secara eksplisit |

## Latihan

1. Sematkan `Rect` ke dalam `Frame` dan tunjukkan metode yang dipromosikan pada `Frame`.
2. Tulis dua struct yang keduanya menyematkan `Timestamp`, dan panggil `age_seconds` pada masing-masing.
3. Buat benturan nama yang disengaja dan perbaiki dengan bersikap eksplisit di titik pemanggilan.

## Berikutnya

[Modifier Akses](ch05-04-access-modifiers.md)
