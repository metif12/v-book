# Mendefinisikan Struct

Struct mengelompokkan nilai-nilai terkait di bawah satu nama. Itulah cara V membuat
tipe baru yang membawa data, dan itulah bentuk yang diambil sebagian besar data
sebuah program. Halaman ini membahas deklarasinya sendiri: field, literal, default,
sintaks update, dan atribut yang mengubah cara struct dibangun atau ditata.

## Dasarnya

Deklarasi mencantumkan field sebagai `name type`:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

Literal juga bisa posisional - nilainya mengikuti urutan deklarasi - dan
literal kosong mengisi setiap field yang tidak disebut dengan default-nya:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

Literal posisional ringkas, tetapi diam-diam rusak ketika sebuah field
diurutkan ulang atau disisipkan. Gunakan field bernama untuk apa pun yang lebih panjang
dari sepasang.

Field immutable secara default, bahkan melalui variabel `mut`. Untuk mengisi sebuah
field, field itu sendiri harus dideklarasikan di bawah `mut:` (atau dengan inline
`mut`), dan variabelnya harus `mut`:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

## Nilai default

Default field ditulis dalam deklarasi dan berlaku setiap kali literal
tidak mengisi field itu:

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

Tanpa default, sebuah field mendapat nilai nol tipenya: `0`, `false`, `''`,
`[]int{}` dan seterusnya. Itulah sebabnya `Point{}` bisa dikompilasi meskipun tidak
menyebut field apa pun.

## Field wajib

`@[required]` menghapus kenyamanan itu: field harus diisi di setiap literal.

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## Literal bersarang

Field yang tipenya struct lain diisi dengan literal lain. Nama field dalam
ditulis di kiri, nilainya di kanan:

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt` menyelaraskan nama field sebuah literal, itulah sebabnya contoh-contoh
menampilkan titik dua dalam satu kolom.

## Sintaks update struct

`...u` menyalin setiap field `u` ke literal baru, lalu field yang dicantumkan
setelahnya menimpa apa yang ingin Anda ubah:

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

Ini pengganti V untuk argumen konstruktor opsional: struct sumber
menyediakan field yang membosankan, dan titik pemanggilan hanya menyebut yang berubah.

## Argumen struct di akhir

Struct yang ditandai `@[params]` bisa diberikan sebagai literal di akhir yang nama
dan kurung kurawalnya dihilangkan:

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

Tanpa `@[params]`, pemanggilan terakhir butuh setidaknya satu field:
`make_button(text: '')`. Begitulah V mendapatkan argumen bernama dan opsional
tanpa menambahkannya ke bahasanya.

## Literal referensi dan struct anonim

`&T{...}` membangun nilai struct dan menghasilkan referensi ke sana; akses field
terlihat sama:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

Struct tidak perlu nama ketika dipakai sekali, misalnya sebagai
parameter atau tipe field:

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

Mereka nyaman untuk bentuk sekali pakai; begitu bentuknya dipakai ulang, beri ia
nama.

## Berikutnya

[Metode](ch05-02-methods.md)
