# پارامترهای type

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
