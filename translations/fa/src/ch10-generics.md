# فصل ۱۰: ژنریک‌ها

ژنریک‌ها به شما اجازه می‌دهند کدی بنویسید که با هر نوعی کار کند. یک پارامتر نوع - همان `T` در `[T]` - نماینده یک نوع مشخص است که فراخوان انتخاب می‌کند، بنابراین یک تعریف `Stack` هم `Stack[int]` و هم `Stack[string]` و هر نوع عنصر دیگری را بدون از دست دادن تایپ ایستا سرویس می‌دهد.

V ژنریک‌ها را در زمان کامپایل حل می‌کند. برای هر نوعی که استفاده می‌کنید، کامپایلر نسخه مشخصی از کد را تولید می‌کند - خروجی C برنامه‌ای که `max[int]` و `max[f64]` را صدا می‌زند شامل دو تابع جدا، یکی برای هر نوع، است.

## مبانی

یک تابع ژنریک پارامترهای نوعش را در براکت مربع اعلان می‌کند:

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

`T` از آرگومان‌ها استنتاج می‌شود، بنابراین `max(3, 7)` همان `max[int]` است. می‌توانید نوع را صریح هم نام ببرید: `max[int](3, 7)`.

## struct های ژنریک

یک struct هم می‌تواند پارامتر نوع داشته باشد، و متدها آن‌ها را تکرار می‌کنند:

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

نوع عنصر باید در محل ساخت نوشته شود: `Stack{}` نمی‌تواند `T` را از هیچ استنتاج کند.

یک struct می‌تواند چند پارامتر داشته باشد و یک متد همه را می‌بیند:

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

## یک پارامتر نوع چه کاری می‌تواند بکند

V نحو محدودیت ندارد: `fn sum[T: int]` خطای نحوی است. در عوض، `T` هر کاری را که انواعی که با آن نمونه می‌سازید پشتیبانی کنند می‌تواند انجام دهد:

- عملگرها: `>` برای `int`، `f64` و `string` کار می‌کند، بنابراین `max[T]` برای آن‌ها کار می‌کند. structی بدون `>` در زمان نمونه‌سازی شکست می‌خورد.
- متدها: یک تابع ژنریک می‌تواند متدی روی `T` صدا بزند اگر هر نوعی که با آن فراخوانی می‌شود آن را داشته باشد:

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

- تبدیل‌ها و بازتاب: `T(0)` یک literal را تبدیل می‌کند (برای انواع عددی) و `T.name` نام نوع در زمان کامپایل است:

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

- شاخه‌های زمان کامپایل: `$if T is int` به ازای هر نمونه‌سازی حل می‌شود:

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

## عمیق‌تر

**استنتاج از آرگومان‌ها کار می‌کند، نه از سمت چپ.** `Stack{}` با «could not infer generic type `T` in generic struct `Stack[T]`» شکست می‌خورد؛ بنویسید `Stack[int]{}`.

**توابع ژنریک ترکیب می‌شوند.** یک تابع می‌تواند تابع دیگری بگیرد و پارامترهای نوع جریان می‌یابند:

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

**کمک‌تابع‌های ژنریک نقشه به دو پارامتر نیاز دارند.** نوع کلید و مقدار مستقل‌اند:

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

**متدها می‌توانند پارامتر خودشان را اضافه کنند.** `T` گیرنده و `U` متد جدا هستند:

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

**struct های ژنریک می‌توانند option نگه دارند**، که روش بیان یک خانه خالی در یک نگهدارنده است:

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

**شکل‌های ژنریک دیگری هم وجود دارند**: interface ها (`interface Speaker[T]`)، نام‌های مستعار نوع جمع (`type Value[T] = Foo | Bar`) و نام‌های مستعار ساده (`type List[T] = []T`):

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

**بازتاب روی یک struct ژنریک** در زمان کامپایل در دسترس است:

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

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| `Stack{}` | خطای کامپایل: could not infer generic type `T` | `Stack[int]{}` |
| `fn f[T: int]` | خطای نحوی: unexpected token `:` | V محدودیت ندارد؛ از عملیاتی که لازم دارید استفاده کنید |
| `a > b` روی struct `T` | خطای کامپایل در زمان نمونه‌سازی | به نوع آن عملیات را بدهید، یا نوع دیگری استفاده کنید |
| فراخوانی `x.hello()` روی `T` بدون `hello()` | خطای کامپایل در زمان نمونه‌سازی | فقط انواعی را پاس دهید که آن را پیاده‌سازی می‌کنند |
| فراموش کردن نوع در struct literal | خطای استنتاج | بنویسید `Stack[int]{}` |

## مرجع

| شکل | معنی |
|---|---|
| `fn f[T](x T) T` | یک تابع ژنریک |
| `f[int](x)` | نمونه‌سازی صریح |
| `struct S[T] { }` | یک struct ژنریک |
| `S[int]{}` | نمونه‌سازی آن |
| `fn (s S[T]) m() T` | متدی روی یک struct ژنریک |
| `fn (s S[T]) m[U](...)` | متدی با پارامتر خودش |
| `interface I[T] { }` | یک interface ژنریک |
| `type L[T] = []T` | یک نام مستعار ژنریک |
| `T(0)`، `sizeof(T)`، `T.name` | عملیات داخل کد ژنریک |
| `$if T is int { }` | شاخه نوع در زمان کامپایل |
| `$for field in T.fields { }` | بازتاب فیلد در زمان کامپایل |

## تمرین‌ها

1. `min[T]` بنویسید و با مقادیر `int`، `f64` و `string` فراخوانی‌اش کنید.
2. یک `Queue[T]` ژنریک با `push` و `pop() ?T` بنویسید و آن را تا وقتی `none` برمی‌گرداند تخلیه کنید.
3. `contains[T](items []T, x T) bool` را با `==` بنویسید. با چه انواعی می‌توان آن را فراخوانی کرد و چرا؟
