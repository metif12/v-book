# قابلیت مشاهده

یک ماژول یک مرز است و قابلیت مشاهده تصمیم می‌گیرد چه چیزی از آن عبور کند. V همه چیز را به‌طور پیش‌فرض پنهان می‌کند: یک اعلان فقط داخل ماژول خودش قابل استفاده است تا وقتی `pub` علامت‌گذاری شود. این پیش‌فرض عمدی است - سطح یک ماژول کوچک می‌ماند مگر نویسنده‌اش آن را باز کند - و کامپایلر آن را در هر محل استفاده اعمال می‌کند.

## مبانی

با یک ماژول کتابخانه‌ای کوچک و برنامه‌ای که آن را ایمپورت می‌کند شروع کنید:

```v ignore
// lib/lib.v
module lib

pub const version = '1.0'

pub fn answer() int {
    return helper()
}

fn helper() int {
    return 42
}
```

```v ignore
// main.v
import lib

fn main() {
    println(lib.answer())   // OK: answer is pub
    println(lib.version)    // OK: version is pub
    // println(lib.helper()) // error: function `lib.helper` is private
}
```

`helper` هنوز اجرا می‌شود - `answer` آن را داخل ماژول صدا می‌زند - اما کد بیرون `lib` نمی‌تواند نامش را ببرد.

### انواع هم قابلیت مشاهده دارند

```v ignore
// lib/lib.v
module lib

pub struct User {
pub:
    name string
}

struct Session {
    token string
}

pub enum Role {
    admin
    guest
}

enum Secret {
    one
}
```

از `main`، `lib.User` و `lib.Role` قابل استفاده‌اند؛ `lib.Session` و `lib.Secret` نه:

```v ignore
import lib

fn main() {
    u := lib.User{name: 'Ada'}
    println(u.name)
    println(lib.Role.admin)
    // s := lib.Session{}  // error: struct `lib.Session` was declared as private
    // println(lib.Secret.one) // error: enum `lib.Secret` is private
}
```

### متدها

متد تابعی با گیرنده است، پس مثل هر تابع دیگری `pub` می‌گیرد:

```v ignore
module lib

pub struct Counter {
mut:
    n int
}

pub fn (mut c Counter) inc() {
    c.n++
}

fn (c Counter) reset() {
    // private: only lib can call this
}
```

از ماژول دیگر، `inc` قابل فراخوانی است و `reset` نه (`method 'lib.Counter.reset' is private`).

### فیلدها

فیلدهای struct قابلیت مشاهده خودشان را دارند، مستقل از struct. اصلاح‌کننده‌ها سرصفحه بخش یا پیشوند درخطی هستند:

```v
struct Account {
mut:
    balance int
pub:
    owner string
pub mut:
    note string
}

fn main() {
    mut a := Account{
        balance: 10
        owner:   'Ada'
        note:    'first'
    }
    a.balance += 5
    a.note = 'second'
    println('${a.owner} ${a.balance} ${a.note}')
}
```
```output
Ada 15 second
```

داخل ماژول مالک، هر فیلد در دسترس است. از ماژول دیگر همان struct بسیار متفاوت خوانده می‌شود:

| اصلاح‌کننده فیلد | همان ماژول | ماژول دیگر |
|---|---|---|
| (هیچ) | خواندن + نوشتن | بدون دسترسی |
| `mut` | خواندن + نوشتن | بدون دسترسی |
| `pub` | خواندن + نوشتن | خواندن |
| `pub mut` | خواندن + نوشتن | خواندن + نوشتن |

دو سطر مردم را شگفت‌زده می‌کند:

- `pub` عمومی است اما بیرون ماژول **فقط‌خواندنی**. تخصیص به آن با `field 'b' of struct 'lib.Mixed' is immutable` شکست می‌خورد.
- `pub mut` عمومی **و قابل نوشتن** بیرون ماژول است. یعنی «فقط در ماژول والد قابل تغییر» نیست.

struct literal ها از همان قواعد پیروی می‌کنند. از ماژول دیگر می‌توانید فیلدهای `pub` و `pub mut` را تنظیم کنید، اما نام بردن یک فیلد خصوصی با `cannot access private field 'a' on 'lib.Mixed'` شکست می‌خورد.

## عمیق‌تر

- **قابلیت مشاهده به ازای هر ماژول است، نه هر فایل.** دو فایل در `lib/` دسترسی را شریک‌اند. تابع خصوصی در `lib.v` از `other.v` در همان پوشه قابل فراخوانی است.
- **`v doc` نمای API است.** `v doc lib` فقط اعلان‌های صادرشده را چاپ می‌کند: ثابت‌ها، توابع، انواع، فیلدها و متدهای عمومی. اگر چیزی در آن خروجی نیست، ماژول‌های دیگر نمی‌توانند استفاده‌اش کنند.
- **خطاها مسیر ماژول را نام می‌برند.** پیام‌ها مسیر کامل را دارند، مثل `function 'modC.lib.priv_fn' is private`، که دقیق اما پرگو است.
- **`pub` روی نوع از `pub` روی فیلدهایش جداست.** struct عمومی با فیلدهای خصوصی طبیعی است: فراخوان‌ها می‌توانند آن را نگه دارند و پاس دهند، اما فقط ماژول شما می‌تواند وضعیت پنهان را بخواند یا بنویسد.
- **نام‌های مستعار نوع شفاف‌اند.** در 0.5.3 یک `type Alias = string` صادرنشده هنوز از ماژول دیگر حل می‌شود، چون نام مستعار با نوع پایه‌اش جایگزین می‌شود. با این حال `pub` علامت‌گذاری‌اش کنید: `v doc` یک نام مستعار خصوصی را حذف می‌کند، پس بخشی از API مستند نیست.
- **متدها را به فیلدهای `pub mut` ترجیح دهید.** فیلد عمومی قابل تغییر اجازه می‌دهد هر واردکننده‌ای ناورداهای شما را بشکند. فیلد خصوصی به علاوه متدهای `pub fn` بررسی‌ها را در یک جا نگه می‌دارد.

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| فراخوانی تابع خصوصی از ماژول دیگر | `function 'lib.priv_fn' is private` | آن را `pub` علامت بزنید، یا یک پوشش عمومی ارائه کنید |
| خواندن ثابت خصوصی | `constant 'lib.priv_c' is private` | `pub` اضافه کنید |
| استفاده از struct خصوصی | `struct 'lib.PrivStruct' was declared as private to module 'lib'` | آن را `pub struct` اعلان کنید |
| خواندن فیلد خصوصی | `field 'lib.Mixed.a' is not public` | فیلد را `pub` علامت بزنید |
| نوشتن در فیلد `pub` | `field 'b' of struct 'lib.Mixed' is immutable` | از `pub mut` یا متد setter استفاده کنید |
| انتظار اینکه `mut` فیلدی را صادر کند | ماژول‌های دیگر هنوز آن را نمی‌بینند | از `pub mut` استفاده کنید |
| نام بردن فیلد خصوصی در یک literal | `cannot access private field 'a' on 'lib.Mixed'` | از تابع سازنده استفاده کنید |
| فراخوانی متد خصوصی | `method 'lib.PubStruct.priv_method' is private` | `pub` را به متد اضافه کنید |

## مرجع

| اعلان | بیرون ماژول قابل مشاهده است؟ |
|---|---|
| `fn f()` | خیر |
| `pub fn f()` | بله |
| `const c = 1` | خیر |
| `pub const c = 1` | بله |
| `struct S {}` | خیر |
| `pub struct S {}` | بله |
| `enum E {}` / `pub enum E {}` | خیر / بله |
| `type A = int` / `pub type A = int` | نام مستعار هر طور حل می‌شود؛ `pub` آن را مستند می‌کند |
| `fn (s S) m()` | خیر |
| `pub fn (s S) m()` | بله |

## تمرین‌ها

1. ماژولی `bank` با فیلد خصوصی `balance` و متدهای عمومی `balance()` و `deposit()` بسازید. از `main` سعی کنید موجودی را تغییر دهید و خطا را بخوانید.
2. یک فیلد `pub` و یک فیلد `pub mut` به همان struct اضافه کنید. از ماژول دیگر کشف کنید کدام را می‌توانید تخصیص دهید و کدام را نه.
3. `v doc` را روی ماژولتان اجرا کنید و خروجی‌اش را با سورس مقایسه کنید. کدام اعلان‌ها ناپدید شدند؟

## بعدی

[VPM](ch07-03-vpm.md)
