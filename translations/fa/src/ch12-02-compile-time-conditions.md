# شرط‌های compile-time

`$if` یک `if` است که کامپایلر ارزیابی و حذفش می‌کند. شاخه‌ای که نادرست است اصلاً کامپایل نمی‌شود، پس حتی می‌تواند کدی داشته باشد که فقط روی پلتفرم دیگری وجود دارد.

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

`debug` همان فلگی است که `v -g` تنظیم می‌کند. `custom ?` فلگ خودتان است: `?` یعنی «آیا `-d custom` پاس داده شد؟»، بنابراین `v -d custom run main.v` آن شاخه را برمی‌گرداند. همان شکل برای فلگ‌های توکار کار می‌کند - `$if windows`، `$if x64`، `$if prealloc`، `$if ownership` - و فهرست کامل در بخش مرجع است.
## `$if` در کد ژنریک

داخل تابع ژنریک پارامتر نوع `T` در زمان کامپایل معلوم است، بنابراین `$if T is ...` اجازه می‌دهد یک تابع به ازای هر نوع بدنه متفاوتی داشته باشد - بدون interface، بدون بررسی نوع در زمان اجرا:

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

## خواندن مقادیر `-d` با `$d`

یک فلگ `-d` می‌تواند مقدار حمل کند و `$d('name', default)` آن را در زمان کامپایل می‌خواند. نوع از پیش‌فرض پیروی می‌کند:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` چاپ می‌کند `level = 3`؛ بدون فلگ پیش‌فرض استفاده می‌شود.

