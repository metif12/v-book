# اصلاح‌کننده‌های دسترسی

V همه چیز را به‌طور پیش‌فرض پنهان می‌کند. دقیقاً همان چیزی را باز می‌کنید که قصد اشتراکش را دارید، در دو سطح: اعلان‌های کامل، و فیلدهای تک‌تک struct.

## اعلان‌ها برای ماژول خودشان خصوصی‌اند

یک تابع، struct، enum، ثابت یا نوع فقط داخل ماژول خودش قابل مشاهده است مگر اینکه `pub` علامت‌گذاری شود:

```v ignore
module math

fn helper() int {          // private: math only
    return 42
}

pub fn answer() int {      // public: importers can call it
    return helper()
}
```

یک تابع عمومی می‌تواند نوعی خصوصی برگرداند: فراخوان می‌تواند مقدار و فیلدهای عمومی‌اش را بدون نام بردن نوع استفاده کند. برای چیدمان ماژول‌ها به [سیستم ماژول](ch07-01-module-system.md) مراجعه کنید.

## فیلدهای struct: پنج گزینه

فیلدهای struct به‌طور پیش‌فرض خصوصی و غیرقابل تغییرند. `pub` و `mut` این را تغییر می‌دهند، به صورت سرصفحه بخش یا درخطی پیش از یک فیلد:

```v
struct Foo {
    a int // private immutable (default)
mut:
    b int // private mutable
    c int // several fields can share one section
pub:
    d int // public immutable (readonly)
pub mut:
    e int // public and mutable
}
```

اصلاح‌کننده‌های درخطی ترتیب اعلان را حفظ می‌کنند:

```v
struct Record {
    a         int
    mut b     int
    pub c     int
    pub mut d int
}
```

یک اصلاح‌کننده درخطی فقط روی همان فیلد (یا گروه جداشده با ویرگول) اعمال می‌شود؛ فیلدهای بعدی به قواعد بخش برمی‌گردند.

## هر ترکیب چه چیزی را مجاز می‌کند

| اصلاح‌کننده فیلد | همان ماژول | ماژول دیگر |
|---|---|---|
| (هیچ) | خواندن | بدون دسترسی |
| `mut` | خواندن + نوشتن | بدون دسترسی |
| `pub` | خواندن | خواندن |
| `pub mut` | خواندن + نوشتن | خواندن + نوشتن |
| `__global` | خواندن + نوشتن | خواندن + نوشتن |

یک فیلد فقط وقتی قابل نوشتن است که `mut` یا `pub mut` باشد (یا `__global`): اعلان *متغیر* به صورت `mut` کافی نیست. `pub` تنها همه‌جا فقط‌خواندنی است، حتی داخل ماژول خودش.

`__global` عمداً زشت است - یک دریچه فرار شبه‌سراسری است و توصیه نمی‌شود.

## یک مثال کامل

همه چیز زیر یک ماژول است، بنابراین هر فیلد قابل دسترسی است:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com' // writable here: same module
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

از ماژول دیگر همان struct طور دیگری خوانده می‌شود:

```v ignore
import app

fn main() {
    mut u := app.User{name: 'Alice', age: 30, email: 'a@example.com'}
    println(u.age)   // OK: pub
    println(u.email) // OK: pub mut is readable outside
    u.email = 'x'    // OK: pub mut is also writable outside
    // println(u.name) // error: private field
}
```

## متدها هم قابلیت مشاهده دارند

یک متد مثل هر تابعی `pub` است:

```v
struct Account {
mut:
    balance int
}

pub fn (a Account) balance() int {
    return a.balance
}

fn (mut a Account) deposit(n int) {
    a.balance += n
}

fn main() {
    mut a := Account{}
    a.deposit(10)
    println(a.balance())
}
```
```output
10
```

## عمیق‌تر

- قابلیت مشاهده به ازای هر ماژول بررسی می‌شود، نه هر فایل: دو فایل در یک ماژول دسترسی را شریک‌اند.
- `pub` روی struct از `pub` روی فیلدهایش جداست - یک struct عمومی می‌تواند فیلدهای خصوصی داشته باشد.
- فیلدهای خصوصی از داخل ماژول هنوز با struct literal قابل مقداردهی‌اند؛ بیرون، literal نمی‌تواند نامشان را ببرد.
- V اخیر اصلاح‌کننده‌های فیلد درخطی (`pub mut d int`) را هم مجاز می‌داند، که vfmt حفظشان می‌کند.

## اشتباهات رایج

| اشتباه | چرا | اصلاح |
|---|---|---|
| `u.name` از ماژول دیگر | فیلدهای خصوصی فقط ماژولی‌اند | یک متد عمومی اضافه کنید |
| struct `pub` است، فیلدها نه | فیلدها قابلیت مشاهده خودشان را دارند | فیلدها را هم علامت بزنید |
| انتظار اینکه `mut` فیلدی را صادر کند | `mut` فقط داخل ماژول است | از `pub mut` استفاده کنید |
| نوشتن در فیلد `pub` | `pub` همه‌جا فقط‌خواندنی است | از `pub mut` استفاده کنید |

## تمرین‌ها

1. یک `BankAccount` تعریف کنید که موجودی‌اش خصوصی است، با متدهای `pub` به نام‌های `balance()` و `deposit()`.
2. توضیح دهید `pub` روی یک struct چه چیزی را در معرض می‌گذارد و چه چیزی را نه.
3. چرا `__global` این‌طور نوشته می‌شود؟

## بعدی

[فصل ۶: enum ها و انواع جمع](ch06-enums-and-sum-types.md)
