# Bab 10: Generics

Generics memungkinkan Anda menulis kode yang bekerja dengan tipe apa pun. Parameter tipe -
`T` dalam `[T]` - mewakili tipe konkret yang dipilih pemanggil, sehingga satu definisi
`Stack` melayani `Stack[int]`, `Stack[string]` dan setiap tipe elemen lain
tanpa melepaskan pengetikan statis.

V me-resolusi generics saat kompilasi. Untuk setiap tipe yang Anda pakai, kompiler
menghasilkan versi konkret dari kodenya - output C sebuah program yang memanggil
`max[int]` dan `max[f64]` berisi dua fungsi terpisah, satu per tipe.

## Di bab ini

- [Fungsi generik](ch10-01-generic-functions.md)
- [Struct generik](ch10-02-generic-structs.md)
- [Parameter tipe](ch10-03-type-parameters.md)
- [Generics dan Comptime](ch10-04-by-example-generics-and-comptime.md)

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
