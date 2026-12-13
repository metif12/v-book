# Bab 17: Fitur Lanjutan

Sebagian besar V adalah kode biasa: nilai, fungsi, alur kontrol. Bab ini membahas lapisan di atasnya - bagian bahasa yang berjalan saat program masih dikompilasi. Atribut memberi tahu kompiler sesuatu tentang sebuah deklarasi, `$if` dan `$for` menentukan apa yang akan terkandung di program, dan operator overloading serta refleksi saat kompilasi memungkinkan sebuah tipe mendeskripsikan dirinya sendiri. Jika dipakai dengan baik, keduanya menghilangkan duplikasi dan tidak memakan biaya saat runtime.

## Dasarnya

### Atribut

Atribut adalah instruksi kompiler yang ditulis dalam `@[...]` tepat sebelum sebuah deklarasi. Ia hanya berlaku untuk deklarasi itu, dan beberapa bisa digabung dengan `;`.

`@[deprecated]` menandai sebuah item sebagai lama. Kompiler memberi peringatan di mana pun ia masih dipakai, dan argumen menambahkan alasannya:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

Peringatannya adalah pesan saat kompilasi di stderr - programnya tetap berjalan.

`@[inline]` meminta kompiler C menempelkan fungsi kecil ke titik pemanggilannya, menghapus overhead pemanggilan dengan harga biner yang lebih besar:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` menandai fungsi sebagai fungsi yang melakukan hal berbahaya. Pemanggil diperingatkan kecuali mereka memanggilnya di dalam blok `unsafe`:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```

### Kondisi saat kompilasi: `$if`

`$if` adalah `if` yang dievaluasi dan dihapus oleh kompiler. Cabang yang false tidak dikompilasi sama sekali, jadi ia bahkan boleh berisi kode yang hanya ada di platform lain.

```v
fn main() {
    $if debug {
        println('debug build')
    } $else {
        println('release build')
    }
    $if custom ? {
        println('custom flag set')
    } $else {
        println('no custom flag')
    }
}
```
```output
release build
no custom flag
```

`debug` adalah flag yang diatur `v -g`. `custom ?` adalah flag Anda sendiri: `?` berarti "apakah `-d custom` diberikan?", jadi `v -d custom run main.v` membalik cabang itu. Bentuk yang sama berlaku untuk flag bawaan - `$if windows`, `$if x64`, `$if prealloc`, `$if ownership` - dan daftar lengkapnya ada di bagian referensi.

### Loop saat kompilasi: `$for`

`$for` membentangkan body-nya sekali per item dari sumber yang diketahui kompiler. Dua sumber sehari-hari adalah segmen string saat kompilasi dan nilai enum:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

Setiap iterasi adalah kode yang dihasilkan: `segment` adalah literal string di scope-nya sendiri, dan `$if` diputuskan terpisah untuk masing-masing.

## Menyelam lebih dalam

### `$if` di kode generik

Di dalam fungsi generik parameter tipe `T` diketahui saat kompilasi, jadi `$if T is ...` memungkinkan satu fungsi punya body berbeda per tipe - tanpa interface, tanpa pemeriksaan tipe saat runtime:

```v
fn describe[T](value T) string {
    $if T is int {
        return 'int: ${value}'
    } $else $if T is string {
        return 'string: ${value}'
    } $else {
        return 'other: ${value}'
    }
}

fn main() {
    println(describe(42))
    println(describe('hi'))
    println(describe(1.5))
}
```
```output
int: 42
string: hi
other: 1.5
```

### Membaca nilai `-d` dengan `$d`

Flag `-d` bisa membawa nilai, dan `$d('name', default)` membacanya saat kompilasi. Tipenya mengikuti default:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` mencetak `level = 3`; tanpa flag itu defaultnya dipakai.

### Atribut yang bergantung pada build

`@[if condition]` mengompilasi deklarasi hanya ketika kondisinya terpenuhi, begitulah helper khusus debug ada di build debug dan hilang di build release:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

Hanya fungsi yang tidak mengembalikan apa pun yang bisa membawa `@[if]`, karena pemanggil tidak bisa memakai nilai yang mungkin tidak ada.

### Refleksi saat kompilasi

Setiap struct membawa metadata yang bisa dibaca kompiler: nama dan tipe field-nya, serta atribut yang tertulis padanya. `$for field in T.fields` menelusuri metadata itu, dan `$if field.typ is ...` menyempitkannya.

```v
struct User {
    id    int    @[json: 'userId'; required]
    name  string
    email string
}

fn main() {
    u := User{id: 1, name: 'Alice', email: 'alice@example.com'}
    $for field in User.fields {
        $if field.typ is string {
            value := u.$(field.name)
            println('${field.name} = ${value}')
        }
        for attr in field.attrs {
            println('  ${field.name} attr: ${attr}')
        }
    }
}
```
```output
id attr: json: 'userId'
  id attr: required
name = Alice
email = alice@example.com
```

`u.$(field.name)` adalah akses field dengan nama saat kompilasi. Ia hanya bekerja di luar interpolasi string - simpan ke variabel lokal dulu.

Mesin yang sama menulis kode validasi sekali untuk setiap field:

```v
struct Config {
    host    string
    port    int
    timeout f64
}

fn validate_config(c Config) ! {
    $for field in Config.fields {
        $if field.typ is string {
            if c.$(field.name).len == 0 {
                return error('${field.name} must not be empty')
            }
        } $else $if field.typ is int {
            if c.$(field.name) <= 0 {
                return error('${field.name} must be positive')
            }
        }
    }
}

fn main() {
    cfg := Config{
        host: 'localhost'
        port: 8080
        timeout: 30.0
    }
    validate_config(cfg) or {
        println('Config invalid: ${err}')
        return
    }
    println('Config is valid')
}
```
```output
Config is valid
```

Loop-nya hilang saat kompilasi: program yang selesai berisi pemeriksaan yang dibentangkan untuk ketiga field, dan tidak ada yang melihat metadata saat runtime.

Tipe sum mengekspos variannya dengan cara yang sama:

```v
type Value = int | string

fn main() {
    $for v in Value.variants {
        $if v.typ is int {
            println('int variant')
        } $else {
            println('string variant')
        }
    }
}
```
```output
int variant
string variant
```

Metode juga bisa direfleksikan. `$method()` memanggil metode yang sedang dilihat loop:

```v
struct Calc {}

fn (c Calc) double(n int) int {
    return n * 2
}

fn (c Calc) triple(n int) int {
    return n * 3
}

fn main() {
    c := Calc{}
    $for m in Calc.methods {
        $if m.return_type is int {
            result := c.$method(5)
            println('${m.name}: ${result}')
        }
    }
}
```
```output
double: 10
triple: 15
```

### Operator overloading

V sengaja konservatif soal operator overloading, tetapi mengizinkannya untuk daftar pendek operator pada tipe yang didefinisikan pengguna. Operator adalah metode yang namanya adalah operator itu:

```v
struct Vec2 {
    x int
    y int
}

fn (a Vec2) + (b Vec2) Vec2 {
    return Vec2{x: a.x + b.x, y: a.y + b.y}
}

fn (a Vec2) - (b Vec2) Vec2 {
    return Vec2{x: a.x - b.x, y: a.y - b.y}
}

fn (a Vec2) * (b Vec2) Vec2 {
    return Vec2{x: a.x * b.x, y: a.y * b.y}
}

fn (a Vec2) str() string {
    return '(${a.x}, ${a.y})'
}

fn main() {
    a := Vec2{x: 10, y: 20}
    b := Vec2{x: 2, y: 4}
    println(a + b)
    println(a - b)
    println(a * b)
    mut c := a
    c += b
    println(c)
}
```
```output
(12, 24)
(8, 16)
(20, 80)
(12, 24)
```

Mendefinisikan `+` juga menghasilkan `+=`, dan mendefinisikan `==` dan `<` menghasilkan `!=`, `>`, `<=` dan `>=` - itulah sebabnya keempatnya tidak bisa ditulis sendiri:

```v
struct Version {
    major int
    minor int
}

fn (a Version) == (b Version) bool {
    return a.major == b.major && a.minor == b.minor
}

fn (a Version) < (b Version) bool {
    if a.major != b.major {
        return a.major < b.major
    }
    return a.minor < b.minor
}

fn main() {
    a := Version{major: 1, minor: 2}
    b := Version{major: 2, minor: 0}
    println(a == b)
    println(a != b)
    println(a < b)
    println(a > b)
    println(a <= b)
    println(a >= b)
}
```
```output
false
true
true
false
true
false
```

Indexing di-overload dengan `[]`, dan assignment melalui indeks dengan `[]=`:

```v
struct Grid {
mut:
    data [][]int
}

fn (g Grid) [] (row int) []int {
    return g.data[row]
}

fn (mut g Grid) []= (row int, value []int) {
    g.data[row] = value
}

fn main() {
    mut g := Grid{
        data: [[1, 2, 3], [4, 5, 6]]
    }
    println(g[1])
    g[0] = [7, 8, 9]
    println(g[0])
}
```
```output
[4, 5, 6]
[7, 8, 9]
```

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `@[if debug]` pada fungsi yang mengembalikan nilai | Compile error: only functions that do NOT return values can have `@[if debug]` tags | Kembalikan lewat parameter, atau pindahkan `$if` ke body |
| `$for x in some_array` | Body diam-diam tidak pernah berjalan - `$for` bukan loop runtime | Pakai `for` biasa untuk array |
| `println('${u.$(field.name)}')` | Parse error: unexpected token `${`, expecting name | Baca ke variabel lokal: `value := u.$(field.name)` |
| Mendefinisikan `>` atau `!=` | Compile error: they are auto generated from `==` and `<` | Definisikan `==` dan `<` saja |
| Memanggil fungsi `@[unsafe]` di luar `unsafe` | Peringatan: must be called from an `unsafe` block | Bungkus pemanggilannya dengan `unsafe { }` |
| `$if sizeof(int) == 1` | Compile error: cannot evaluate the condition at compile time | Pakai `if` saat runtime, atau `$compile_error` di dalam `$if` yang didukung |

## Referensi

### Atribut

| Atribut | Efek |
|---|---|
| `@[deprecated]` | Peringatkan di tempat deklarasinya dipakai |
| `@[deprecated: 'reason']` | Sama, dengan alasan di peringatannya |
| `@[inline]` / `@[noinline]` | Minta kompiler C meng-inline (atau tidak) sebuah fungsi |
| `@[unsafe]` | Tandai fungsi unsafe; pemanggil diperingatkan di luar `unsafe` |
| `@[if flag]` | Kompilasi deklarasi hanya ketika `flag` terpenuhi; fungsi harus tidak mengembalikan apa pun |
| `@[direct_array_access]` | Percayai indeks array programmer di fungsi itu, lewati pemeriksaan batas |
| `@[heap]` | Selalu alokasikan struct di heap (lihat [Bab 18](ch18-memory-management.md)) |
| `@[packed]` | Padatkan field struct tanpa padding (lihat [Bab 18](ch18-memory-management.md)) |

### Bentuk saat kompilasi

| Bentuk | Arti |
|---|---|
| `$if cond { } $else { }` | Kompilasi hanya cabang yang cocok |
| `$if flag ? { }` | Bercabang pada `-d flag` |
| `$if cond { a } $else { b }` | Sama, sebagai ekspresi |
| `$for field in T.fields` | Bentangkan atas field struct |
| `$for e in T.values` | Bentangkan atas nilai enum |
| `$for v in T.variants` | Bentangkan atas varian tipe sum |
| `$for m in T.methods` | Bentangkan atas metode |
| `$for a in T.attributes` | Bentangkan atas atribut deklarasi |
| `$for part in 'a/b'.split('/')` | Bentangkan atas split string saat kompilasi |
| `$d('name', default)` | Baca nilai `-d name=value` |
| `$(field.name)` | Akses field berdasarkan nama hasil refleksinya |
| `$method(args)` | Panggil metode berdasarkan nama hasil refleksinya |
| `$embed_file(path)` | Sematkan file ke executable saat kompilasi |
| `$compile_error('msg')` / `$compile_warn('msg')` | Hentikan / beri peringatan kompilasi |

### Kondisi `$if`

| Kondisi | True ketika |
|---|---|
| `windows`, `linux`, `macos` | Membangun untuk OS itu |
| `x64` | Membangun untuk target 64-bit |
| `debug` | Dibangun dengan `-g` |
| `test` | Dibangun oleh `v test` |
| `prealloc` | Dibangun dengan `-prealloc` |
| `autofree` | Dibangun dengan `-autofree` |
| `ownership` | Dibangun dengan `-ownership` |
| `gcboehm` | Memakai collector Boehm |
| `vgc` | Memakai collector milik V |
| `myflag ?` | Dibangun dengan `-d myflag` |

### Operator yang bisa di-overload

| Operator | Bentuk metode | Catatan |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | Compound assignment dihasilkan otomatis |
| `< ==` | `fn (a T) < (b T) bool` | Menghasilkan `> <= >=` dan `!=` |
| `[]` | `fn (a T) [] (i int) E` | Baca indeks |
| `[]=` | `fn (mut a T) []= (i int, v E)` | Tulis indeks |

## Latihan

1. Tulis wrapper `@[deprecated: 'use area2']` di sekitar sebuah fungsi, panggil, dan baca peringatannya.
2. Tulis `fn sum[T](values []T) T` yang hanya bisa dikompilasi untuk `T` numerik memakai `$if T is int { ... } $else $if T is f64 { ... }`.
3. Tambahkan metode `validate` yang memakai `$for field in Config.fields` untuk menolak string kosong, dan atribut `@[json: 'name']` pada satu field yang dicetak loop itu.

## Berikutnya

[Bab 18: Manajemen Memori](ch18-memory-management.md)
