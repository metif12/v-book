# فصل ۱۰: ژنریک‌ها

ژنریک‌ها به شما اجازه می‌دهند کدی بنویسید که با هر نوعی کار کند. یک پارامتر نوع - همان `T` در `[T]` - نماینده یک نوع مشخص است که فراخوان انتخاب می‌کند، بنابراین یک تعریف `Stack` هم `Stack[int]` و هم `Stack[string]` و هر نوع عنصر دیگری را بدون از دست دادن تایپ ایستا سرویس می‌دهد.

V ژنریک‌ها را در زمان کامپایل حل می‌کند. برای هر نوعی که استفاده می‌کنید، کامپایلر نسخه مشخصی از کد را تولید می‌کند - خروجی C برنامه‌ای که `max[int]` و `max[f64]` را صدا می‌زند شامل دو تابع جدا، یکی برای هر نوع، است.

## در این فصل

- [توابع generic](ch10-01-generic-functions.md)
- [ساختارهای generic](ch10-02-generic-structs.md)
- [پارامترهای type](ch10-03-type-parameters.md)
- [ژنریک‌ها و comptime](ch10-04-by-example-generics-and-comptime.md)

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
