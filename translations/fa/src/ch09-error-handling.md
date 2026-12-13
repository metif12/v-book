# فصل ۹: مدیریت خطا

در بیشتر زبان‌ها شکست یک استثناست: پشته را باز می‌کند و می‌تواند هر جایی فرود بیاید. در V شکست یک مقدار است و فراخوان باید با آن کنار بیاید. دو شکل وجود دارد:

- **Option** `?T` - یا یک `T` یا `none`. وقتی استفاده کنید که تنها پاسخ مفید «چیزی وجود ندارد» است.
- **Result** `!T` - یا یک `T` یا یک خطا. وقتی استفاده کنید که چیزی اشتباه پیش رفت و فراخوان ممکن است بخواهد بداند چرا.

کامپایلر هر دو را ردیابی می‌کند، بنابراین نمی‌توانید مقدار یک فراخوانی شکست‌خوردنی را بدون مدیریت یا انتشار استفاده کنید. این فصل دو نوع، بلوک `or` که آن‌ها را مدیریت می‌کند، و نحوه تعریف انواع خطای خودتان را پوشش می‌دهد. سه بخش آن هر قسمت را با جزئیات بررسی می‌کنند.

## مبانی

یک تابع option یک مقدار یا `none` برمی‌گرداند:

```v
struct User {
    id   int
    name string
}

fn find_user(id int) ?User {
    if id == 0 {
        return none
    }
    return User{id: id, name: 'Alice'}
}

fn main() {
    user := find_user(0) or {
        println('User not found')
        return
    }
    println(user.name)
}
```
```output
User not found
```

یک تابع result یک مقدار یا یک خطا برمی‌گرداند:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

## دو شکل، یک ایده

| | Option `?T` | Result `!T` |
|---|---|---|
| مقدار موفقیت | همان `T` | همان `T` |
| مقدار شکست | `none` | یک `IError` |
| انتشار با | `?` | `!` |
| مدیریت با | `or { }`، گارد `if` | `or { }`، گارد `if` |

نحو مدیریت برای هر دو یکسان است. آنچه متفاوت است مقدار شکست است: `none` هیچ اطلاعاتی حمل نمی‌کند، یک خطا پیام و کد حمل می‌کند.

## مدیریت یک شکست

`or { }` پرکارترین است. بلوک فقط هنگام شکست اجرا می‌شود و آخرین عبارت آن مقدار جایگزین است:

```v
import strconv

fn parse(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    println(parse('7') or { 0 })
    println(parse('x') or { -1 })
    x := parse('8') or { panic(err) }
    println(x)
}
```
```output
7
-1
8
```

بلوک می‌تواند به جای تولید مقدار، از تابع خارج هم بشود:

- `or { return }` - رها کردن، در تابعی بدون مقدار بازگشتی.
- `or { return none }` - تبدیل شکست به `none`، در تابعی `?T`.
- `or { return err }` - فرستادن شکست بدون تغییر، در تابعی `!T`.
- `or { panic(err) }` - توقف، وقتی شکست قابل بازیابی نیست.

گارد `if` در موفقیت باز می‌کند و به شکست شاخه خودش را می‌دهد:

```v
import strconv

fn main() {
    if n := strconv.atoi('42') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
    if n := strconv.atoi('4x') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 42
bad: strconv.atoi: parsing "4x": invalid radix 10 character
```

## انتشار

داخل تابع option، `?` بعد از یک فراخوانی `none` را به بالا برمی‌گرداند. داخل تابع result، `!` خطا را به بالا برمی‌گرداند:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

```v
import strconv

fn double(s string) !int {
    n := strconv.atoi(s)!
    return n * 2
}

fn main() {
    println(double('21') or { -1 })
    println(double('x') or { -1 })
}
```
```output
42
-1
```

`?` فقط یک option را منتشر می‌کند و `!` فقط یک result را. کامپایلر بررسی می‌کند که فراخوان نوع منطبق را برمی‌گرداند.

## عمیق‌تر

- **`err` یک محدوده دارد.** فقط داخل یک بلوک `or` یا شاخه `else` یک گارد `if` وجود دارد. یک `IError` است با `msg()` و `code()`.
- **`main` نمی‌تواند شکست بخورد.** `fn main() !` خطای کامپایل است («function `main` cannot return values»)، پس result را داخل `main` مدیریت کنید.
- **Option ها بولی نیستند.** `if x` که `x` یک `?int` است خطای کامپایل است؛ از `if x != none`، یک گارد `if` یا `or` استفاده کنید.
- **`match` باز نمی‌کند.** در `match opt { none { } else { } }` شاخه `else` هنوز option را دارد، نه مقدار را.
- **کانال‌ها می‌توانند شکست حمل کنند.** `ch.close(error('producer stopped'))` باعث می‌شود `<-ch or { }` آن خطا را به عنوان `err` پس از تخلیه بافر در معرض بگذارد.

شکستی که نمی‌توانید مدیریت کنید خطای برنامه‌نویس است و `panic` ابزار درست برای آن است: یک وضعیت غیرممکن، یک ناوردای شکسته. برای هر چیزی که فراخوان منطقاً می‌تواند از آن بازیابی شود خطا برگردانید: فایل گمشده، ورودی بد، درخواست شکست‌خورده. I/O کتابخانه استاندارد خطا برمی‌گرداند؛ `panic` را برای وضعیت‌هایی نگه دارید که هرگز نباید رخ دهند.

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| `x := f()` وقتی `f` یک `!T` یا `?T` برمی‌گرداند | خطای کامپایل: فراخوانی باید بلوک `or` یا `!`/`?` داشته باشد | `or { ... }` اضافه کنید یا منتشر کنید |
| دور انداختن یک result به عنوان دستور | هشدار: باید بلوک `or` یا `!` داشته باشد | مدیریتش کنید |
| `if x` که `x` یک `?int` است | خطای کامپایل: non-bool type `?int` used as if condition | `if x != none`، یا یک گارد `if` |
| `or { none }` | خطای کامپایل: بلوک `or` باید مقداری از نوع `T` بدهد | `or { return none }` |
| `r()?` روی یک Result | خطای منسوخ‌شدن: propagating a Result like an Option | از `r()!` استفاده کنید |
| `o()!` روی یک Option | خطای کامپایل: to propagate a Result, the call must return a Result | از `o()?` یا `or` استفاده کنید |
| `fn main() !` | خطای کامپایل: `main` cannot return values | خطا را داخل `main` مدیریت کنید |
| استفاده از `err` بیرون `or`/`else` | نام تعریف‌نشده | کد را به داخل بلوک ببرید |

## مرجع

| شکل | معنی |
|---|---|
| `?T` | Option: یک `T` یا `none` |
| `!T` | Result: یک `T` یا یک `IError` |
| `!` | Result بدون مقدار موفقیت |
| `none` | نبود یک مقدار |
| `error('message')` | یک مقدار خطا با یک پیام |
| `error_with_code('message', code)` | یک مقدار خطا با پیام و کد |
| `x or { fallback }` | باز کردن، یا اجرای بلوک |
| `x?` | انتشار `none` (فراخوان `?T` برمی‌گرداند) |
| `x!` | انتشار خطا (فراخوان `!T` برمی‌گرداند) |
| `if x := f() { } else { }` | باز کردن در شاخه موفقیت |
| `if x != none { }` | بررسی یک option، درون شاخه باز شده |
| `err` | شکست داخل `or`/`else` |
| `err.msg()`، `err.code()` | پیام و کد خطا |

## تمرین‌ها

1. `half(n int) ?int` بنویسید که برای `n` فرد `none` برگرداند. یک بار با `or { 0 }` و یک بار با `or { return }` فراخوانی‌اش کنید.
2. `read_text(path string) !string` را دور `os.read_file` بنویسید. با `or { panic(err) }` و با یک رشته جایگزین فراخوانی‌اش کنید.
3. یک تابع `!int` را از داخل تابعی `?int` صدا بزنید. خطای کامپایلر را بخوانید، سپس با `or { return none }` اصلاحش کنید.

بقیه این فصل هر تکه را به نوبت پوشش می‌دهد:
[نوع Option](ch09-01-option-type.md)، [نوع Result](ch09-02-result-type.md)
و [خطاهای سفارشی](ch09-03-custom-errors.md).
