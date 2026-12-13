# Bab 10: Generics

Generics memungkinkan Anda menulis kode yang bekerja dengan tipe apa pun. Parameter tipe -
`T` dalam `[T]` - mewakili tipe konkret yang dipilih pemanggil, sehingga satu definisi
`Stack` melayani `Stack[int]`, `Stack[string]` dan setiap tipe elemen lain
tanpa melepaskan pengetikan statis.

V me-resolusi generics saat kompilasi. Untuk setiap tipe yang Anda pakai, kompiler
menghasilkan versi konkret dari kodenya - output C sebuah program yang memanggil
`max[int]` dan `max[f64]` berisi dua fungsi terpisah, satu per tipe.

## Dasarnya

Fungsi generik mendeklarasikan parameter tipenya di kurung siku:

```v
fn max[T](a T, b T) T {
    return if a > b { a } else { b }
}

fn main() {
    println(max(3, 7))
    println(max(3.14, 2.71))
    println(max('apple', 'pear'))
    println(max[int](3, 7))
}
```
```output
7
3.14
pear
7
```

`T` disimpulkan dari argumen, jadi `max(3, 7)` adalah `max[int]`. Anda juga bisa
menyebut tipenya secara eksplisit: `max[int](3, 7)`.

## Struct generik

Struct juga bisa membawa parameter tipe, dan metodenya mengulanginya:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) pop() ?T {
    if s.items.len == 0 {
        return none
    }
    return s.items.pop()
}

fn main() {
    mut s := Stack[int]{}
    s.push(1)
    s.push(2)
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
}
```
```output
2
1
-1
```

Tipe elemennya harus ditulis di tempat konstruksi: `Stack{}` tidak bisa
menyimpulkan `T` dari ketiadaan.

Struct bisa punya beberapa parameter, dan metodenya melihat semuanya:

```v
struct Pair[A, B] {
    first  A
    second B
}

fn (p Pair[A, B]) describe() string {
    return '${p.first} and ${p.second}'
}

fn main() {
    p := Pair[int, string]{first: 1, second: 'one'}
    println(p.describe())
}
```
```output
1 and one
```

## Apa yang bisa dilakukan parameter tipe

V tidak punya sintaks constraint: `fn sum[T: int]` adalah syntax error. Sebagai gantinya,
`T` bisa melakukan apa pun yang didukung tipe yang Anda pakai untuk menginstansiasinya:

- Operator: `>` bekerja untuk `int`, `f64` dan `string`, jadi `max[T]` bekerja untuk
  mereka. Struct tanpa `>` gagal saat instansiasi.
- Metode: fungsi generik boleh memanggil metode pada `T` jika setiap tipe yang
  dipakai bersamanya memilikinya:

```v
struct User {
    name string
}

fn (u User) hello() string {
    return 'hi ${u.name}'
}

fn greet[T](x T) string {
    return x.hello()
}

fn main() {
    println(greet(User{name: 'V'}))
}
```
```output
hi V
```

- Konversi dan reflection: `T(0)` mengonversi literal (untuk tipe numerik),
  dan `T.name` adalah nama tipe itu saat kompilasi:

```v
fn sum[T](items []T) T {
    mut total := T(0)
    for item in items {
        total += item
    }
    return total
}

fn describe[T](x T) string {
    return '${T.name}: ${x}'
}

fn main() {
    println(sum([1, 2, 3]))
    println(sum([1.0, 2.0, 3.0]))
    println(describe(1))
    println(describe('hi'))
}
```
```output
6
6.0
int: 1
string: hi
```

- Cabang saat kompilasi: `$if T is int` diresolusi per instansiasi:

```v
fn kind[T](x T) string {
    $if T is int {
        return 'int ${x}'
    } $else $if T is string {
        return 'string ${x}'
    } $else {
        return 'other'
    }
}

fn main() {
    println(kind(1))
    println(kind('hi'))
    println(kind(1.5))
}
```
```output
int 1
string hi
other
```

## Menyelam lebih dalam

**Inferensi bekerja dari argumen, bukan dari sisi kiri.** `Stack{}` gagal
dengan "could not infer generic type `T` in generic struct `Stack[T]`"; tulis
`Stack[int]{}`.

**Fungsi generik bisa dikomposisi.** Sebuah fungsi bisa menerima fungsi lain, dan
parameter tipenya mengalir melalui:

```v
fn map_items[T, U](items []T, f fn (T) U) []U {
    mut out := []U{cap: items.len}
    for item in items {
        out << f(item)
    }
    return out
}

fn main() {
    println(map_items([1, 2, 3], fn (x int) string { return 'n${x}' }))
}
```
```output
['n1', 'n2', 'n3']
```

**Helper map generik butuh dua parameter.** Tipe key dan value saling
independen:

```v
fn get_or[K, V](m map[K]V, key K, fallback V) V {
    return m[key] or { fallback }
}

fn main() {
    m := {
        'a': 1
        'b': 2
    }
    println(get_or(m, 'a', 0))
    println(get_or(m, 'z', 0))
}
```
```output
1
0
```

**Metode bisa menambah parameter sendiri.** `T` milik receiver dan
`U` milik metode saling terpisah:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) map[U](f fn (T) U) []U {
    mut out := []U{}
    for item in s.items {
        out << f(item)
    }
    return out
}

fn main() {
    mut s := Stack[int]{}
    s.push(2)
    s.push(3)
    println(s.map(fn (x int) string { return x.str() }))
}
```
```output
['2', '3']
```

**Struct generik bisa menyimpan option**, begitulah sebuah container menyatakan
slot kosong:

```v
struct Box[T] {
    value ?T
}

fn main() {
    b := Box[int]{}
    println(b.value or { -1 })
    c := Box[int]{value: 5}
    println(c.value or { -1 })
}
```
```output
-1
5
```

**Bentuk generik lain juga ada**: interface (`interface Speaker[T]`), alias tipe
sum (`type Value[T] = Foo | Bar`), dan alias biasa (`type List[T] = []T`):

```v
type List[T] = []T

fn main() {
    x := List[int]([7, 8])
    println(x[0])
}
```
```output
7
```

**Reflection atas struct generik** tersedia saat kompilasi:

```v
struct User {
    name string
    age  int
}

fn fields[T](x T) {
    $for field in T.fields {
        println(field.name)
    }
}

fn main() {
    fields(User{name: 'V', age: 3})
}
```
```output
name
age
```

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `Stack{}` | Compile error: could not infer generic type `T` | `Stack[int]{}` |
| `fn f[T: int]` | Syntax error: unexpected token `:` | V tidak punya constraint; pakai operasi yang Anda butuhkan |
| `a > b` pada struct `T` | Compile error saat instansiasi | Beri tipe itu operasinya, atau pakai tipe lain |
| Memanggil `x.hello()` pada `T` tanpa `hello()` | Compile error saat instansiasi | Hanya berikan tipe yang mengimplementasikannya |
| Lupa tipe pada literal struct | Inferensi error | Tulis `Stack[int]{}` |

## Referensi

| Bentuk | Arti |
|---|---|
| `fn f[T](x T) T` | Fungsi generik |
| `f[int](x)` | Instansiasi eksplisit |
| `struct S[T] { }` | Struct generik |
| `S[int]{}` | Instansiasinya |
| `fn (s S[T]) m() T` | Metode pada struct generik |
| `fn (s S[T]) m[U](...)` | Metode dengan parameter sendiri |
| `interface I[T] { }` | Interface generik |
| `type L[T] = []T` | Alias generik |
| `T(0)`, `sizeof(T)`, `T.name` | Operasi di dalam kode generik |
| `$if T is int { }` | Cabang tipe saat kompilasi |
| `$for field in T.fields { }` | Reflection field saat kompilasi |

## Latihan

1. Tulis `min[T]` dan panggil dengan nilai `int`, `f64` dan `string`.
2. Tulis `Queue[T]` generik dengan `push` dan `pop() ?T`, dan kuras sampai
   mengembalikan `none`.
3. Tulis `contains[T](items []T, x T) bool` memakai `==`. Dengan tipe apa ia bisa
   dipanggil, dan mengapa?
