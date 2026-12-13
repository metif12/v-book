# باب ۱۰: جنرکس

جنرکس آپ کو ایسا کوڈ لکھنے دیتے ہیں جو کسی بھی ٹائپ کے ساتھ کام کرے۔ ٹائپ پیرامیٹر — `[T]`
میں `T` — کسی ٹھوس ٹائپ کی نمائندگی کرتا ہے جو کالر چنتا ہے، اس لیے ایک `Stack`
تعریف `Stack[int]`، `Stack[string]` اور ہر دوسری عنصر ٹائپ کی خدمت کرتی ہے
بغیر جامد ٹائپنگ چھوڑے۔

V جنرکس کو کمپائل ٹائم پر حل کرتا ہے۔ آپ کی استعمال کردہ ہر ٹائپ کے لیے کمپائلر
کوڈ کا ایک ٹھوس ورژن بناتا ہے — وہ پروگرام جو `max[int]` اور `max[f64]` بلاتا ہے
اس کا C آؤٹ پٹ دو الگ فنکشن رکھتا ہے، ہر ٹائپ کے لیے ایک۔

## بنیادی باتیں

جنرک فنکشن اپنے ٹائپ پیرامیٹرز مربع بریکٹس میں اعلان کرتا ہے:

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

`T` دلیلوں سے استنتاج ہوتا ہے، اس لیے `max(3, 7)` یعنی `max[int]`۔ آپ ٹائپ کا نام
صریحاً بھی دے سکتے ہیں: `max[int](3, 7)`۔

## جنرک structs

struct بھی ٹائپ پیرامیٹرز اٹھا سکتا ہے، اور میتھڈز انہیں دہراتے ہیں:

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

عنصر کی ٹائپ تعمیر کی جگہ لکھنی ہوتی ہے: `Stack{}` کسی چیز سے `T` استنتاج نہیں کر سکتا۔

struct کے کئی پیرامیٹرز ہو سکتے ہیں، اور میتھڈ ان سب کو دیکھتا ہے:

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

## ٹائپ پیرامیٹر کیا کر سکتا ہے

V میں constraint نحو نہیں ہے: `fn sum[T: int]` نحوی خرابی ہے۔ اس کے بجائے `T`
وہ سب کر سکتا ہے جو ان ٹائپس کو معاونت حاصل ہو جن کے ساتھ آپ اسے instantiate کرتے ہیں:

- آپریٹرز: `>`، `int`، `f64` اور `string` کے لیے چلتا ہے، اس لیے `max[T]` ان کے لیے
  چلتا ہے۔ `>` کے بغیر struct instantiation پر ناکام ہوتا ہے۔
- میتھڈز: جنرک فنکشن `T` پر کوئی میتھڈ بلا سکتا ہے اگر ہر وہ ٹائپ جس کے ساتھ اسے
  بلایا جائے وہ رکھتی ہو:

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

- کنورژنز اور ریفلیکشن: `T(0)` کسی لٹرل کو کنورٹ کرتا ہے (عددی ٹائپس کے لیے)،
  اور `T.name` کمپائل ٹائم پر ٹائپ کا نام ہے:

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

- کمپائل ٹائم شاخیں: `$if T is int` ہر instantiation کے لیے حل ہوتا ہے:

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

## گہرا جائزہ

**استنتاج دلیلوں سے ہوتا ہے، بائیں طرف سے نہیں۔** `Stack{}` اس پیغام کے ساتھ ناکام ہوتا ہے
"could not infer generic type `T` in generic struct `Stack[T]`"؛ `Stack[int]{}` لکھیں۔

**جنرک فنکشنز مل کر کام کرتے ہیں۔** ایک فنکشن دوسرا فنکشن لے سکتا ہے، اور
ٹائپ پیرامیٹرز اس میں بہتے ہیں:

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

**جنرک میپ مددگاروں کو دو پیرامیٹر چاہییں۔** کلید اور قدر کی ٹائپ آزاد ہیں:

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

**میتھڈز اپنا پیرامیٹر شامل کر سکتے ہیں۔** ریسیور کا `T` اور میتھڈ کا
`U` الگ ہیں:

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

**جنرک structs آپشنز رکھ سکتے ہیں**، اسی طرح کنٹینر خالی جگہ کا اظہار کرتا ہے:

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

**دیگر جنرک شکلیں بھی ہیں**: انٹرفیسز (`interface Speaker[T]`)، سم ٹائپ
ایلیاسز (`type Value[T] = Foo | Bar`)، اور سادہ ایلیاسز (`type List[T] = []T`):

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

**جنرک struct پر ریفلیکشن** کمپائل ٹائم پر دستیاب ہے:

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

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| `Stack{}` | کمپائل خرابی: جنرک ٹائپ `T` استنتاج نہیں ہو سکی | `Stack[int]{}` |
| `fn f[T: int]` | نحوی خرابی: غیر متوقع ٹوکن `:` | V میں constraints نہیں؛ جو عمل چاہیے وہ استعمال کریں |
| struct `T` پر `a > b` | instantiation پر کمپائل خرابی | ٹائپ کو وہ عمل دیں، یا دوسری ٹائپ استعمال کریں |
| `hello()` کے بغیر `T` پر `x.hello()` بلانا | instantiation پر کمپائل خرابی | صرف وہ ٹائپس دیں جو اسے implement کریں |
| struct لٹرل پر ٹائپ بھول جانا | استنتاج کی خرابی | `Stack[int]{}` لکھیں |

## حوالہ

| شکل | مطلب |
|---|---|
| `fn f[T](x T) T` | ایک جنرک فنکشن |
| `f[int](x)` | صریح instantiation |
| `struct S[T] { }` | ایک جنرک struct |
| `S[int]{}` | اسے instantiate کریں |
| `fn (s S[T]) m() T` | جنرک struct پر میتھڈ |
| `fn (s S[T]) m[U](...)` | اپنے پیرامیٹر والا میتھڈ |
| `interface I[T] { }` | ایک جنرک انٹرفیس |
| `type L[T] = []T` | ایک جنرک ایلیاس |
| `T(0)`، `sizeof(T)`، `T.name` | جنرک کوڈ کے اندر عمل |
| `$if T is int { }` | کمپائل ٹائم ٹائپ شاخ |
| `$for field in T.fields { }` | کمپائل ٹائم فیلڈ ریفلیکشن |

## مشقیں

1. `min[T]` لکھیں اور اسے `int`، `f64` اور `string` قدروں کے ساتھ بلائیں۔
2. جنرک `Queue[T]` لکھیں جس میں `push` اور `pop() ?T` ہوں، اور اسے خالی کریں جب تک
   `none` واپس نہ آئے۔
3. `==` استعمال کرتے ہوئے `contains[T](items []T, x T) bool` لکھیں۔ اسے کن ٹائپس کے ساتھ
   بلایا جا سکتا ہے، اور کیوں؟
