# فصل ۱۸: بررسی عمیق مدیریت حافظه

هر مقدار در یک برنامه جایی زندگی می‌کند: در فریم پشته یک تابع، یا روی هیپ که می‌تواند از فریمی که آن را ساخت عمر بیشتری داشته باشد. اینکه چه کسی بعداً حافظه هیپ را آزاد می‌کند - یک جمع‌آورنده زباله، کامپایلر، یا شما - همان انتخابی است که این فصل درباره‌اش است. پاسخ پیش‌فرض V تقریباً برای هر برنامه‌ای کار می‌کند؛ بقیه این فصل برای مواردی است که به پاسخ دیگری نیاز دارید.


## در این فصل

- [stack، heap و collector](ch18-01-stack-heap-and-the-collector.md)
- [راهبردهای حافظه](ch18-02-memory-strategies.md)

## عمیق‌تر

### VGC: جمع‌آورنده خود V

V جمع‌آورنده خودش را هم دارد که به V نوشته شده: `-gc vgc`. یک جمع‌آورنده mark-and-sweep سه‌رنگ هم‌زمان با علامت‌گذاری موازی و تخصیص بر اساس کلاس اندازه است، و چون کد V به علاوه یک هدر پلتفرم کوچک است، هنگام کامپایل متقابل هم کار می‌کند. صریح انتخاب می‌شود:

```v
fn main() {
    $if vgc ? {
        println('using VGC')
    } $else {
        println('using another mode')
    }
}
```
```output
using another mode
```

Boehm هنوز پیش‌فرض است؛ `-gc vgc` انتخاب اختیاری است. حالت‌های موجود در مرجع فهرست شده‌اند.

### بررسی مالکیت: `-ownership`

V یک سیستم مالکیت اختیاری دارد، با الهام از Rust، که استفاده پس از جابه‌جایی را در زمان کامپایل می‌گیرد. به‌طور پیش‌فرض خاموش است و با `-ownership` فعال می‌شود. مقادیر مالکیت‌دار را ردیابی می‌کند - رشته‌های ساخته‌شده با `.to_owned()` یا `.clone()`، و مجموعه‌هایی که فیلدهای مالک دارند - و استفاده از یکی پس از جابه‌جایی‌اش را رد می‌کند:

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

تخصیص یک مقدار مالک‌دار آن را جابه‌جا می‌کند؛ پاس دادن آن به تابع به صورت مقدار هم جابه‌جا می‌کند. `.clone()` به جای آن یک کپی مستقل می‌سازد و `&` بدون جابه‌جایی قرض می‌گیرد:

```v
fn length(s &string) int {
    return s.len
}

fn main() {
    s := 'hello'
    n := length(&s)
    println(n)
    println(s)
}
```
```output
5
hello
```

حالت مالکیت یک فلگ زمان کامپایل `ownership` تعریف می‌کند، تا کد بتواند سازگار شود:

```v
fn main() {
    $if ownership ? {
        println('ownership checking on')
    } $else {
        println('ownership checking off')
    }
}
```
```output
ownership checking off
```

این یک بررسی‌کننده است، نه جایگزینی برای جمع‌آورنده: یک برنامه می‌تواند با `-ownership` و هر حالت GC ساخته شود. آن را روی برنامه‌ای که از قبل کار می‌کند اجرا کنید و آنچه گزارش می‌دهد را اصلاح کنید - یا خاموشش بگذارید، که کاری است که بیشتر برنامه‌ها می‌کنند.

### چیدمان struct: `sizeof`، بسته‌بندی و جای‌گیری در هیپ

`sizeof` و `__offsetof` آنچه کامپایلر درباره یک نوع تصمیم گرفته را در معرض می‌گذارند:

```v
struct Mixed {
    a u8
    b int
    c f64
}

fn main() {
    println(sizeof(int))
    println(sizeof(u8))
    println(sizeof(bool))
    println(sizeof(f64))
    println(sizeof(string))
    println(sizeof([]int))
    println(sizeof(Mixed))
    println(__offsetof(Mixed, a))
    println(__offsetof(Mixed, b))
    println(__offsetof(Mixed, c))
}
```
```output
8
1
1
8
24
48
24
0
8
16
```

این اعداد برای ساخت ۶۴ بیتی‌اند. یک struct پدینگ می‌گیرد تا هر فیلد از یک آفست هم‌تراز شروع شود - به همین دلیل `Mixed` از مجموع فیلدهایش بزرگ‌تر است. `@[packed]` پدینگ را وقتی اندازه از سرعت مهم‌تر است حذف می‌کند:

```v
@[packed]
struct Packed {
    a u8
    b int
}

struct Normal {
    a u8
    b int
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Normal))
}
```
```output
9
16
```

`@[heap]` جهت دیگر است: به کامپایلر می‌گوید همیشه struct را روی هیپ تخصیص دهد، که وقتی مرجعی به آن باید از تابع سازنده‌اش بیشتر عمر کند مهم است:

```v
@[heap]
struct Node {
mut:
    value int
}

fn make_node(value int) &Node {
    return &Node{value: value}
}

fn main() {
    node := make_node(7)
    println(node.value)
}
```
```output
7
```

### struct از آرایه‌ها: `@[soa]`

برای داده‌ای که فیلد به فیلد پیمایش می‌شود - ذرات، موجودیت‌ها، ستون‌های یک جدول - آرایه‌ای از struct کش را هدر می‌دهد: هر عنصر همه فیلدهایش را با خود می‌کشد. `@[soa]` باعث می‌شود backend C برای یک struct یک نوع همراه struct-of-arrays تولید کند: یک آرایه به ازای هر فیلد، به علاوه `len` و `cap`، با `_new`، `_push`، `_get`، `_free` و کمک‌تابع‌های مرتبط. نوع همراه در سطح C است، پس از طریق همکاری با C به آن می‌رسید:

```v
@[soa]
struct Particle {
    id   int
    name string
}

@[typedef]
struct C.Particle_SOA {
    len  int
    cap  int
    id   &int
    name &string
}

fn C.Particle_SOA_new(int, int) C.Particle_SOA
fn C.Particle_SOA_push(&C.Particle_SOA, Particle)
fn C.Particle_SOA_get(C.Particle_SOA, int) Particle
fn C.Particle_SOA_free(&C.Particle_SOA)

fn main() {
    mut soa := C.Particle_SOA_new(0, 2)
    for i in 0 .. 5 {
        C.Particle_SOA_push(&soa, Particle{id: i * 10, name: 'p' + i.str()})
    }
    last := C.Particle_SOA_get(soa, 4)
    println('${soa.len}:${soa.cap}:${last.id}:${last.name}')
    C.Particle_SOA_free(&soa)
    println('${soa.len}:${soa.cap}')
}
```
```output
5:8:40:p4
0:0
```

پیمایش هر `id` فقط آرایه `id` را لمس می‌کند - همین نکته این چیدمان است.

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| استفاده از `byte` | `byte(65)` همان `unknown function: byte` است | از `u8` استفاده کنید؛ `sizeof(u8) == 1` |
| `-gc none` در برنامه طولانی‌مدت | حافظه بدون کران رشد می‌کند | جمع‌آورنده را نگه دارید، از `-autofree` استفاده کنید، یا دستی آزاد کنید |
| `-prealloc` در یک سرور | آرناها به صورت انبوه آزاد می‌شوند، نه به ازای هر درخواست | از جمع‌آورنده یا آرناهای محدوده‌دار `arena` استفاده کنید |
| پاس دادن دوبار یک رشته مالک‌دار با `-ownership` | خطای کامپایل: use of moved value | `.clone()` کنید یا `&s` را پاس دهید |
| استفاده از مقدار پس از `free()` | رفتار تعریف‌نشده - حافظه ممکن است دوباره استفاده شود | فقط چیزی را آزاد کنید که دیگر استفاده نمی‌کنید |
| انتظار کپی از تخصیص `[]int` | هر دو نام بافر را شریک‌اند | `.clone()` را صدا بزنید |
| چاپ یک نشانی مثل اینکه پایدار است | بین اجراها و ساخت‌ها تغییر می‌کند | هرگز نشانی‌های چاپ‌شده را مقایسه نکنید |

## مرجع

### فلگ‌های جمع‌آورنده و حافظه

| فلگ | اثر |
|---|---|
| (پیش‌فرض) / `-gc boehm` | جمع‌آورنده محافظه‌کارانه Boehm |
| `-gc boehm_full`، `-gc boehm_incr` | جمع‌آوری کامل / افزایشی-نسلی |
| `-gc boehm_full_opt`، `-gc boehm_incr_opt` | نسخه‌های بهینه‌شده آن دو |
| `-gc boehm_leak` | حالت تشخیص نشت برای `gc_check_leaks()` |
| `-gc none` | بدون جمع‌آورنده؛ دستی آزاد کنید یا بگذارید سیستم‌عامل پاک کند |
| `-gc vgc` | جمع‌آورنده mark-and-sweep هم‌زمان خود V |
| `-autofree` | درج آزادسازی‌ها جایی که مقادیر می‌میرند |
| `-manualfree` | آن‌ها را درج نکن |
| `-prealloc` | تخصیص آرنا برای برنامه‌های دسته‌ای کوتاه‌عمر |
| `-ownership` | بررسی جابه‌جایی/قرض در زمان کامپایل |
| `-race` | آشکارساز مسابقه؛ از هیچ GC و `-prealloc` استفاده نمی‌کند |

### ویژگی‌های تخصیص

| ویژگی | اثر |
|---|---|
| `@[heap]` | همیشه struct را روی هیپ تخصیص بده |
| `@[packed]` | حذف پدینگ بین فیلدها |
| `@[soa]` | تولید نوع همراه struct-of-arrays |

### توابع زمان اجرا

| تابع | معنی |
|---|---|
| `gc_collect()` | همین حالا یک جمع‌آوری اجرا کن (اگر جمع‌آورنده‌ای هست) |
| `gc_heap_usage()` | `GCHeapUsage{heap_size, free_bytes, total_bytes, unmapped_bytes, bytes_since_gc}` |
| `gc_memory_use()` | بایت‌های بلوک‌های تخصیص‌یافته در حال استفاده |
| `gc_check_leaks()` | گزارش نشت‌ها زیر `-gc boehm_leak`؛ در غیر این صورت بی‌اثر |
| `free(ptr)` | آزاد کردن یک اشاره‌گر (در `unsafe`) |
| `container.free()` | آزاد کردن یک آرایه، نقشه یا رشته (در `unsafe`) |

### شرط‌های زمان کامپایل

| شرط | درست وقتی |
|---|---|
| `prealloc` | ساخته‌شده با `-prealloc` |
| `autofree` | ساخته‌شده با `-autofree` |
| `ownership ?` | ساخته‌شده با `-ownership` |
| `gcboehm` | استفاده از Boehm |
| `vgc ?` | استفاده از VGC |

## تمرین‌ها

1. مثال استفاده از هیپ را با GC پیش‌فرض و با `-gc none` اجرا کنید و هر مقدار بولی را توضیح دهید.
2. یک struct با فیلد رشته بنویسید، آن را دو بار به صورت مقدار به یک تابع زیر `-ownership` پاس دهید، خطا را بخوانید و سپس با پارامتر `&` اصلاحش کنید.
3. `@[packed]` را به structی با یک `u8` و یک `int` اضافه کنید و `sizeof` را با و بدون آن مقایسه کنید.

## بعدی

[فصل ۱۹: ابزارها](ch19-tooling.md)
