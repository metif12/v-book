# Bölüm 10: Generics

Generics herhangi bir tiple çalışan kod yazmanıza izin verir. Bir tip parametresi -
`[T]` içindeki `T` - çağıran tarafından seçilen somut bir tipi temsil eder, böylece tek bir `Stack` tanımı statik tiplendirmeden vazgeçmeden `Stack[int]`, `Stack[string]` ve diğer her öğe tipine hizmet eder.

V generics'i derleme zamanında çözer. Kullandığınız her tip için derleyici kodun somut bir sürümünü üretir - `max[int]` ve `max[f64]` çağıran bir programın C çıktısı, tip başına bir tane olmak üzere iki ayrı fonksiyon içerir.

## Temeller

Bir generic fonksiyon tip parametrelerini köşeli parantez içinde bildirir:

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

`T` argümanlardan çıkarılır, yani `max(3, 7)` bir `max[int]`'tir. Tipi açıkça da adlandırabilirsiniz: `max[int](3, 7)`.

## Generic struct'lar

Bir struct da tip parametreleri taşıyabilir ve metotlar onları tekrarlar:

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

Öğe tipi kurulum yerinde yazılmalıdır: `Stack{}` `T`'yi hiçbir şeyden çıkaramaz.

Bir struct birkaç parametreye sahip olabilir ve bir metot hepsini görür:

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

## Bir tip parametresi ne yapabilir

V'de kısıt sözdizimi yoktur: `fn sum[T: int]` bir sözdizimi hatasıdır. Bunun yerine `T`, onu örneklediğiniz tiplerin desteklediği her şeyi yapabilir:

- Operatörler: `>` `int`, `f64` ve `string` için çalışır, yani `max[T]` onlar için çalışır. `>` olmayan bir struct örneklemede başarısız olur.
- Metotlar: generic bir fonksiyon, çağrıldığı her tip onda varsa `T` üzerinde bir metot çağırabilir:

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

- Dönüşümler ve reflection: `T(0)` bir sabiti dönüştürür (sayısal tipler için) ve `T.name` derleme zamanında tipin adıdır:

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

- Derleme zamanı dalları: `$if T is int` her örnekleme için çözümlenir:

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

## Derinlemesine

**Çıkarım argümanlardan çalışır, sol taraftan değil.** `Stack{}` şu hatayla başarısız olur: "could not infer generic type `T` in generic struct `Stack[T]`"; `Stack[int]{}` yazın.

**Generic fonksiyonlar birleşir.** Bir fonksiyon başka bir fonksiyon alabilir ve tip parametreleri akar:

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

**Generic map yardımcıları iki parametre ister.** Anahtar ve değer tipi birbirinden bağımsızdır:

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

**Metotlar kendi parametrelerini ekleyebilir.** Alıcının `T`'si ve metodun `U`'su ayrıdır:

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

**Generic struct'lar option tutabilir**, bir kabın boş bir yuvayı ifade etme biçimi budur:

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

**Başka generic biçimler de vardır**: interface'ler (`interface Speaker[T]`), toplam tip takma adları (`type Value[T] = Foo | Bar`) ve düz takma adlar (`type List[T] = []T`):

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

**Generic bir struct üzerinde reflection** derleme zamanında kullanılabilir:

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

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `Stack{}` | Derleme hatası: could not infer generic type `T` | `Stack[int]{}` |
| `fn f[T: int]` | Sözdizimi hatası: unexpected token `:` | V'de kısıt yoktur; ihtiyacınız olan işlemleri kullanın |
| Bir struct `T` üzerinde `a > b` | Örneklemede derleme hatası | Tipe o işlemi verin ya da başka bir tip kullanın |
| `hello()` olmayan bir `T` üzerinde `x.hello()` | Örneklemede derleme hatası | Yalnızca onu uygulayan tipleri geçin |
| Bir struct sabitinde tipi unutmak | Çıkarım hatası | `Stack[int]{}` yazın |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `fn f[T](x T) T` | Generic bir fonksiyon |
| `f[int](x)` | Açık örnekleme |
| `struct S[T] { }` | Generic bir struct |
| `S[int]{}` | Onu örnekle |
| `fn (s S[T]) m() T` | Generic bir struct üzerinde metot |
| `fn (s S[T]) m[U](...)` | Kendi parametresi olan bir metot |
| `interface I[T] { }` | Generic bir interface |
| `type L[T] = []T` | Generic bir takma ad |
| `T(0)`, `sizeof(T)`, `T.name` | Generic kod içindeki işlemler |
| `$if T is int { }` | Derleme zamanı tip dalı |
| `$for field in T.fields { }` | Derleme zamanı alan reflection'ı |

## Alıştırmalar

1. `min[T]` yazın ve onu `int`, `f64` ve `string` değerleriyle çağırın.
2. `push` ve `pop() ?T` olan generic bir `Queue[T]` yazın ve `none` dönene kadar
   boşaltın.
3. `==` kullanarak `contains[T](items []T, x T) bool` yazın. Hangi tiplerle
   çağrılabilir ve neden?
