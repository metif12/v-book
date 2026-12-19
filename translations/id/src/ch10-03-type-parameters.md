# Type Parameters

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
