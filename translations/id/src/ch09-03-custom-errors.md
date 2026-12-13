# Error Kustom

Tipe error V adalah interface `IError`: apa pun yang memiliki `msg() string` dan
`code() int` adalah error. Sebuah library bisa mengembalikan error terstruktur yang membawa
data alih-alih satu kalimat, dan pemanggil bisa memutuskan arti kegagalan tertentu
tanpa mencocokkan pesannya.

## Dasarnya

Tipe apa pun yang mengimplementasikan kedua metode itu adalah error:

```v
struct ValidationError {
    field   string
    message string
}

fn (e ValidationError) msg() string {
    return 'invalid ${e.field}: ${e.message}'
}

fn (e ValidationError) code() int {
    return 100
}

fn validate_age(age int) ! {
    if age < 0 {
        return ValidationError{
            field:   'age'
            message: 'must not be negative'
        }
    }
}

fn main() {
    validate_age(-1) or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
100: invalid age: must not be negative
```

Fungsi yang bisa gagal mengembalikan result: `!` untuk result tanpa nilai sukses,
atau `!T` untuk result yang membawanya.

## Membaca data error

Error kustom adalah nilai struct biasa yang dikembalikan dari fungsi `!`. Karena
ia struct, pemanggil bisa membaca field-nya setelah pemeriksaan tipe:

```v
struct RangeError {
    value int
    max   int
}

fn (e RangeError) msg() string {
    return '${e.value} is above ${e.max}'
}

fn (e RangeError) code() int {
    return 422
}

fn check(n int) !int {
    if n > 10 {
        return RangeError{
            value: n
            max:   10
        }
    }
    return n
}

fn main() {
    check(12) or {
        if err is RangeError {
            println('bad value: ${err.value}, max ${err.max}')
        }
    }
}
```
```output
bad value: 12, max 10
```

`err is RangeError` memeriksa tipe dinamisnya dan membuka `err` ke tipe itu di dalam
cabang.

## Match pada tipe error

`match` adalah versi multi-arah dari `is`:

```v
struct NotFoundError {
    key string
}

fn (e NotFoundError) msg() string {
    return 'missing ${e.key}'
}

fn (e NotFoundError) code() int {
    return 300
}

struct LockedError {
    until i64
}

fn (e LockedError) msg() string {
    return 'locked until ${e.until}'
}

fn (e LockedError) code() int {
    return 301
}

fn lookup(k string) !string {
    if k == 'locked' {
        return LockedError{until: 5}
    }
    return NotFoundError{
        key: k
    }
}

fn main() {
    lookup('cache') or {
        match err {
            NotFoundError {
                println('missing ${err.key}')
            }
            LockedError {
                println('locked until ${err.until}')
            }
            else {
                println(err.msg())
            }
        }
    }
}
```
```output
missing cache
```

Berbeda dengan `match` pada tipe sum, kompiler tidak tahu setiap tipe error yang bisa
dikembalikan sebuah fungsi - `err` adalah interface `IError`. `match` tanpa `else`
diam-diam tidak melakukan apa pun untuk error yang tidak cocok, jadi selalu tulis `else`:

```v
struct AError {
    x int
}

fn (e AError) msg() string {
    return 'A'
}

fn (e AError) code() int {
    return 1
}

struct BError {
    y string
}

fn (e BError) msg() string {
    return 'B'
}

fn (e BError) code() int {
    return 2
}

fn make(n int) !int {
    if n == 0 {
        return AError{x: 1}
    }
    return BError{y: 'b'}
}

fn main() {
    make(1) or {
        match err {
            AError {
                println('A ${err.x}')
            }
        }
        println('after match')
    }
}
```
```output
after match
```

Hanya `after match` yang tercetak: `BError` tidak cocok dengan arm mana pun dan tidak ada error
yang dilaporkan.

## Meneruskan error kustom

`or { return err }` meneruskan error tanpa perubahan, termasuk tipenya:

```v
struct MenuError {
    missing string
}

fn (e MenuError) msg() string {
    return 'no such dish: ${e.missing}'
}

fn (e MenuError) code() int {
    return 200
}

fn order(dish string) !string {
    if dish == 'pizza' {
        return 'one pizza'
    }
    return MenuError{
        missing: dish
    }
}

fn order_for_table(table string, dish string) !string {
    ordered := order(dish) or { return err }
    return 'table ${table}: ${ordered}'
}

fn main() {
    ok := order_for_table('4', 'pizza') or { 'failed' }
    bad := order_for_table('4', 'soup') or { err.msg() }
    println('${ok} / ${bad}')
}
```
```output
table 4: one pizza / no such dish: soup
```

## Menyelam lebih dalam

**`code()` wajib.** Struct yang hanya punya `msg()` bukan error. Meng-cast-nya
ke `IError` memberi pesan yang presisi - "`M` doesn't implement method `code` of
interface `IError`" - sementara mengembalikannya dari fungsi `!T` hanya mengatakan ia
tidak bisa dipakai sebagai tipe result. Menyematkan struct `Error` yang kosong menyediakan
`code()` bernilai 0:

```v
struct ParseError {
    Error
    text string
}

fn (e ParseError) msg() string {
    return 'cannot parse "${e.text}"'
}

fn parse(s string) !int {
    if s == '' {
        return ParseError{text: s}
    }
    return s.int()
}

fn main() {
    parse('') or {
        println('${err.msg()} code=${err.code()}')
    }
}
```
```output
cannot parse "" code=0
```

**`str()` bukan `msg()`.** `IError.str()` mengembalikan pesannya dan menambahkan
kode ketika kodenya positif:

```v
struct QuotaError {
    used int
}

fn (e QuotaError) msg() string {
    return 'quota exceeded'
}

fn (e QuotaError) code() int {
    return 429
}

fn upload() !int {
    return QuotaError{
        used: 10
    }
}

fn main() {
    upload() or {
        println('msg: ${err.msg()}')
        println('str: ${err.str()}')
    }
}
```
```output
msg: quota exceeded
str: quota exceeded; code: 429
```

**`error()` mengembalikan `MessageError`, bukan `Error` yang kosong.**
`error('plain')` berkode 0, dan `err is Error` bernilai false untuknya:

```v
fn main() {
    e := error('plain')
    println(e.msg())
    println(e.code())
    println(e is Error)
}
```
```output
plain
0
false
```

**Error bisa membawa enum.** Kodenya bisa diturunkan dari sebuah field, yang
menjaga kode numerik dan data terstruktur tetap sinkron:

```v
enum Stage {
    parse
    validate
}

struct PipelineError {
    stage Stage
    text  string
}

fn (e PipelineError) msg() string {
    return '${e.stage}: ${e.text}'
}

fn (e PipelineError) code() int {
    return int(e.stage) + 1
}

fn run(s string) !int {
    if s == '' {
        return PipelineError{
            stage: .parse
            text:  'empty input'
        }
    }
    return 1
}

fn main() {
    run('') or {
        println('${err.code()}: ${err.msg()}')
        if err is PipelineError {
            println('stage=${err.stage}')
        }
    }
}
```
```output
1: parse: empty input
stage=parse
```

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| Struct yang hanya punya `msg()` | Compile error: ia tidak mengimplementasikan `code()` | Tambahkan `code()`, atau sematkan `Error` |
| `match err` tanpa `else` | Error yang tidak cocok diabaikan diam-diam | Selalu tambahkan `else` |
| Memperlakukan `err` sebagai tipe konkret | Ia adalah `IError` | Pakai `err is T` atau `match` |
| Meratakan data ke `error('...')` | Strukturnya hilang | Kembalikan struct-nya |
| Mengira `str()` sama dengan `msg()` | `str()` menambahkan kodenya | Pakai `msg()` |

## Referensi

| Bentuk | Arti |
|---|---|
| `IError` | Interface error: `msg() string`, `code() int` |
| `error('message')` | `MessageError` dengan kode 0 |
| `error_with_code('message', code)` | `MessageError` dengan kode |
| `err.msg()`, `err.code()`, `err.str()` | Pesan, kode, dan bentuk tampilan error |
| `err is T` | Uji tipe; `err` adalah `T` di dalam cabang |
| `match err { T { } else { } }` | Dispatch berdasarkan tipe error |
| `struct E { Error }` | Warisi `code()` default |

## Latihan

1. Tulis `ConfigError` yang membawa path file config yang tidak ada, dan
   kembalikan dari fungsi `load_config(path string) !`.
2. Tulis `fn safe_div(a int, b int) ?int` dan dua titik pemanggilan: satu yang
   meneruskan, satu yang mengganti dengan default.
3. Ubah fungsi `!string` menjadi `?string` dan catat apa yang berubah di
   setiap titik pemanggilan.
