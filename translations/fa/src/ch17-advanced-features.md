# فصل ۱۷: ویژگی‌های پیشرفته

بیشتر V کد معمولی است: مقادیر، توابع، کنترل جریان. این فصل درباره لایه بالای آن است - بخش‌هایی از زبان که در حالی که برنامه هنوز کامپایل می‌شود اجرا می‌شوند. ویژگی‌ها چیزی درباره یک اعلان به کامپایلر می‌گویند، `$if` و `$for` تصمیم می‌گیرند برنامه چه چیزی داشته باشد، و سربارگذاری عملگر و بازتاب زمان کامپایل به یک نوع اجازه می‌دهند خودش را توصیف کند. اگر درست استفاده شوند، تکرار را حذف می‌کنند و در زمان اجرا هیچ هزینه‌ای ندارند.

## مبانی

### ویژگی‌ها

یک ویژگی دستور کامپایلری است که به صورت `@[...]` مستقیماً پیش از یک اعلان نوشته می‌شود. فقط به همان اعلان اعمال می‌شود و چند تا با `;` ترکیب می‌شوند.

`@[deprecated]` یک آیتم را قدیمی علامت می‌زند. کامپایلر هر جا هنوز استفاده شود هشدار می‌دهد، و یک آرگومان دلیل را اضافه می‌کند:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

هشدارها پیام‌های زمان کامپایل روی stderr هستند - برنامه هنوز اجرا می‌شود.

`@[inline]` از کامپایلر C می‌خواهد تابع کوچکی را در محل‌های فراخوانی‌اش بچسباند، که هزینه فراخوانی را به بهای باینری بزرگ‌تر حذف می‌کند:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` تابعی را به عنوان تابعی که کارهای خطرناک می‌کند علامت می‌زند. به فراخوان‌ها هشدار داده می‌شود مگر آن را داخل بلوک `unsafe` صدا بزنند:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```

### شرط‌های زمان کامپایل: `$if`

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

### حلقه‌های زمان کامپایل: `$for`

`$for` بدنه‌اش را به ازای هر آیتم منبعی که کامپایلر می‌داند یک بار باز می‌کند. دو منبع روزمره بخش‌های یک رشته زمان کامپایل و مقادیر یک enum هستند:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

هر تکرار کد تولیدشده است: `segment` یک رشته ثابت در محدوده خودش است و `$if` برای هر کدام جداگانه تصمیم گرفته می‌شود.

## عمیق‌تر

### `$if` در کد ژنریک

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

### خواندن مقادیر `-d` با `$d`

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

### ویژگی‌هایی که به ساخت وابسته‌اند

`@[if condition]` یک اعلان را فقط وقتی شرط برقرار باشد کامپایل می‌کند، که روش وجود یک تابع کمکی فقط-دیباگ در ساخت دیباگ و ناپدید شدنش در ساخت انتشار است:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

فقط توابعی که چیزی برنمی‌گردانند می‌توانند `@[if]` داشته باشند، چون فراخوان نمی‌تواند از مقداری که ممکن است وجود نداشته باشد استفاده کند.

### بازتاب زمان کامپایل

هر struct متادیتایی دارد که کامپایلر می‌تواند بخواند: نام‌ها و انواع فیلدهایش، و ویژگی‌های نوشته‌شده روی آن‌ها. `$for field in T.fields` آن متادیتا را می‌پیماید و `$if field.typ is ...` باریکش می‌کند.

```v
struct User {
    id    int    @[json: 'userId'; required]
    name  string
    email string
}

fn main() {
    u := User{id: 1, name: 'Alice', email: 'alice@example.com'}
    $for field in User.fields {
        $if field.typ is string {
            value := u.$(field.name)
            println('${field.name} = ${value}')
        }
        for attr in field.attrs {
            println('  ${field.name} attr: ${attr}')
        }
    }
}
```
```output
id attr: json: 'userId'
  id attr: required
name = Alice
email = alice@example.com
```

`u.$(field.name)` دسترسی به فیلد با نامی در زمان کامپایل است. فقط بیرون درون‌یابی رشته کار می‌کند - اول آن را به یک متغیر محلی تخصیص دهید.

همان ماشین‌آلات کد اعتبارسنجی را یک بار برای هر فیلد می‌نویسد:

```v
struct Config {
    host    string
    port    int
    timeout f64
}

fn validate_config(c Config) ! {
    $for field in Config.fields {
        $if field.typ is string {
            if c.$(field.name).len == 0 {
                return error('${field.name} must not be empty')
            }
        } $else $if field.typ is int {
            if c.$(field.name) <= 0 {
                return error('${field.name} must be positive')
            }
        }
    }
}

fn main() {
    cfg := Config{
        host: 'localhost'
        port: 8080
        timeout: 30.0
    }
    validate_config(cfg) or {
        println('Config invalid: ${err}')
        return
    }
    println('Config is valid')
}
```
```output
Config is valid
```

حلقه در زمان کامپایل ناپدید می‌شود: برنامه نهایی بررسی‌ها را برای سه فیلد بازشده دارد و هیچ چیز دیگری که در زمان اجرا به متادیتا نگاه کند.

انواع جمع واریانت‌هایشان را به همان شکل در معرض می‌گذارند:

```v
type Value = int | string

fn main() {
    $for v in Value.variants {
        $if v.typ is int {
            println('int variant')
        } $else {
            println('string variant')
        }
    }
}
```
```output
int variant
string variant
```

متدها هم قابل بازتاب‌اند. `$method()` متدی را که حلقه همین حالا نگاهش می‌کند فراخوانی می‌کند:

```v
struct Calc {}

fn (c Calc) double(n int) int {
    return n * 2
}

fn (c Calc) triple(n int) int {
    return n * 3
}

fn main() {
    c := Calc{}
    $for m in Calc.methods {
        $if m.return_type is int {
            result := c.$method(5)
            println('${m.name}: ${result}')
        }
    }
}
```
```output
double: 10
triple: 15
```

### سربارگذاری عملگر

V درباره سربارگذاری عملگر عمداً محافظه‌کار است، اما آن را برای فهرست کوتاهی از عملگرها روی انواع تعریف‌شده توسط کاربر مجاز می‌داند. یک عملگر متدی است که نامش همان عملگر است:

```v
struct Vec2 {
    x int
    y int
}

fn (a Vec2) + (b Vec2) Vec2 {
    return Vec2{x: a.x + b.x, y: a.y + b.y}
}

fn (a Vec2) - (b Vec2) Vec2 {
    return Vec2{x: a.x - b.x, y: a.y - b.y}
}

fn (a Vec2) * (b Vec2) Vec2 {
    return Vec2{x: a.x * b.x, y: a.y * b.y}
}

fn (a Vec2) str() string {
    return '(${a.x}, ${a.y})'
}

fn main() {
    a := Vec2{x: 10, y: 20}
    b := Vec2{x: 2, y: 4}
    println(a + b)
    println(a - b)
    println(a * b)
    mut c := a
    c += b
    println(c)
}
```
```output
(12, 24)
(8, 16)
(20, 80)
(12, 24)
```

تعریف `+` هم `+=` را تولید می‌کند، و تعریف `==` و `<` هم `!=`، `>`، `<=` و `>=` را - به همین دلیل آن چهار تا را خودتان نمی‌توانید بنویسید:

```v
struct Version {
    major int
    minor int
}

fn (a Version) == (b Version) bool {
    return a.major == b.major && a.minor == b.minor
}

fn (a Version) < (b Version) bool {
    if a.major != b.major {
        return a.major < b.major
    }
    return a.minor < b.minor
}

fn main() {
    a := Version{major: 1, minor: 2}
    b := Version{major: 2, minor: 0}
    println(a == b)
    println(a != b)
    println(a < b)
    println(a > b)
    println(a <= b)
    println(a >= b)
}
```
```output
false
true
true
false
true
false
```

اندیس‌گذاری با `[]` سربارگذاری می‌شود و تخصیص از طریق اندیس با `[]=`:

```v
struct Grid {
mut:
    data [][]int
}

fn (g Grid) [] (row int) []int {
    return g.data[row]
}

fn (mut g Grid) []= (row int, value []int) {
    g.data[row] = value
}

fn main() {
    mut g := Grid{
        data: [[1, 2, 3], [4, 5, 6]]
    }
    println(g[1])
    g[0] = [7, 8, 9]
    println(g[0])
}
```
```output
[4, 5, 6]
[7, 8, 9]
```

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| `@[if debug]` روی تابعی که مقدار برمی‌گرداند | خطای کامپایل: only functions that do NOT return values can have `@[if debug]` tags | از طریق یک پارامتر برگردانید، یا `$if` را به بدنه ببرید |
| `$for x in some_array` | بدنه بی‌صدا هرگز اجرا نمی‌شود - `$for` حلقه زمان اجرا نیست | برای آرایه‌ها از یک `for` معمولی استفاده کنید |
| `println('${u.$(field.name)}')` | خطای تجزیه: unexpected token `${`, expecting name | آن را در یک متغیر محلی بخوانید: `value := u.$(field.name)` |
| تعریف `>` یا `!=` | خطای کامپایل: they are auto generated from `==` and `<` | به جای آن `==` و `<` را تعریف کنید |
| فراخوانی تابع `@[unsafe]` بیرون `unsafe` | هشدار: must be called from an `unsafe` block | فراخوانی را در `unsafe { }` بپیچید |
| `$if sizeof(int) == 1` | خطای کامپایل: cannot evaluate the condition at compile time | از یک `if` زمان اجرا، یا `$compile_error` داخل یک `$if` پشتیبانی‌شده استفاده کنید |

## مرجع

### ویژگی‌ها

| ویژگی | اثر |
|---|---|
| `@[deprecated]` | هشدار هر جا اعلان استفاده شود |
| `@[deprecated: 'reason']` | همان، با دلیل در هشدار |
| `@[inline]` / `@[noinline]` | درخواست از کامپایلر C برای inline کردن (یا نکردن) یک تابع |
| `@[unsafe]` | علامت زدن تابع به عنوان ناامن؛ فراخوان‌ها بیرون `unsafe` هشدار می‌گیرند |
| `@[if flag]` | کامپایل اعلان فقط وقتی `flag` برقرار است؛ توابع باید هیچ برنگردانند |
| `@[direct_array_access]` | اعتماد به اندیس‌های آرایه برنامه‌نویس در تابع، رد کردن بررسی محدوده |
| `@[heap]` | همیشه struct را روی هیپ تخصیص بده (به [فصل ۱۸](ch18-memory-management.md) مراجعه کنید) |
| `@[packed]` | بسته‌بندی فیلدهای struct بدون پدینگ (به [فصل ۱۸](ch18-memory-management.md) مراجعه کنید) |

### شکل‌های زمان کامپایل

| شکل | معنی |
|---|---|
| `$if cond { } $else { }` | فقط شاخه منطبق را کامپایل کن |
| `$if flag ? { }` | شاخه بر اساس `-d flag` |
| `$if cond { a } $else { b }` | همان، به صورت عبارت |
| `$for field in T.fields` | باز کردن روی فیلدهای struct |
| `$for e in T.values` | باز کردن روی مقادیر enum |
| `$for v in T.variants` | باز کردن روی واریانت‌های نوع جمع |
| `$for m in T.methods` | باز کردن روی متدها |
| `$for a in T.attributes` | باز کردن روی ویژگی‌های اعلان |
| `$for part in 'a/b'.split('/')` | باز کردن روی تقسیم یک رشته زمان کامپایل |
| `$d('name', default)` | خواندن مقدار `-d name=value` |
| `$(field.name)` | دسترسی به فیلد با نام بازتاب‌یافته‌اش |
| `$method(args)` | فراخوانی متد با نام بازتاب‌یافته‌اش |
| `$embed_file(path)` | تعبیه یک فایل در فایل اجرایی در زمان کامپایل |
| `$compile_error('msg')` / `$compile_warn('msg')` | توقف / هشدار کامپایل |

### شرط‌های `$if`

| شرط | درست وقتی |
|---|---|
| `windows`، `linux`، `macos` | ساخت برای آن سیستم‌عامل |
| `x64` | ساخت برای هدف ۶۴ بیتی |
| `debug` | ساخته‌شده با `-g` |
| `test` | ساخته‌شده با `v test` |
| `prealloc` | ساخته‌شده با `-prealloc` |
| `autofree` | ساخته‌شده با `-autofree` |
| `ownership` | ساخته‌شده با `-ownership` |
| `gcboehm` | استفاده از جمع‌آورنده Boehm |
| `vgc` | استفاده از جمع‌آورنده خود V |
| `myflag ?` | ساخته‌شده با `-d myflag` |

### عملگرهایی که می‌توانید سربارگذاری کنید

| عملگر | شکل متد | یادداشت |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | تخصیص مرکب تولید می‌شود |
| `< ==` | `fn (a T) < (b T) bool` | `> <= >=` و `!=` را تولید می‌کند |
| `[]` | `fn (a T) [] (i int) E` | خواندن اندیس |
| `[]=` | `fn (mut a T) []= (i int, v E)` | نوشتن اندیس |

## تمرین‌ها

1. یک پوشش `@[deprecated: 'use area2']` دور یک تابع بنویسید، آن را صدا بزنید و هشدار را بخوانید.
2. `fn sum[T](values []T) T` بنویسید که فقط برای `T` عددی با `$if T is int { ... } $else $if T is f64 { ... }` کامپایل شود.
3. متد `validate` اضافه کنید که با `$for field in Config.fields` رشته‌های خالی را رد کند، و یک ویژگی `@[json: 'name']` روی یک فیلد که حلقه چاپش کند.

## بعدی

[فصل ۱۸: مدیریت حافظه](ch18-memory-management.md)
