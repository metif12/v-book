# struct های تودرتو

تودرتو کردن یک struct را بدون نام فیلد داخل دیگری می‌گذارد. فیلدها و متدهای struct داخلی به بیرونی ارتقا می‌یابند، که روش بیان روابط «دارد» در V بدون ارث‌بری است: یک `Circle` یک `Point` و یک شعاع دارد و می‌تواند مستقیم از فیلدهای نقطه استفاده کند.

## تودرتو کردن یک مقدار

نام نوع را تنها در یک خط داخل struct بیرونی بنویسید:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        Name: Name{
            first: 'Ada'
            last:  'Lovelace'
        }
        age:   36
    }
    // Promoted fields: they are read as if they were declared on Person.
    println('${p.first} ${p.last}, ${p.age}')
    println(p.Name.first)
}
```
```output
Ada Lovelace, 36
Ada
```

فیلد تودرتوشده نام نوعش را نگه می‌دارد، بنابراین `p.Name.first` همیشه به عنوان شکل صریح در دسترس است. ارتقا همان چیزی است که اجازه می‌دهد `p.first` بنویسید.

## مقداردهی اولیه فیلدهای ارتقایافته

یک literal می‌تواند نام‌های ارتقایافته را مستقیم تنظیم کند به جای ساختن دستی struct داخلی:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        first: 'Ada'
        last:  'Lovelace'
        age:   36
    }
    println(p)
}
```
```output
Person{
    Name: Name{
        first: 'Ada'
        last: 'Lovelace'
    }
    age: 36
}
```

هر دو سبک معتبرند؛ شکل صریح `Name: Name{...}` وقتی چند struct تودرتوشده نام فیلد مشترک دارند روشن‌تر است.

## تودرتو کردن برای متدها

دلیل رایج تودرتو کردن، ارتقای متد است. یک نوع کوچک قابل استفاده مجدد رفتارش را با خود می‌آورد:

```v
struct Timestamp {
    created_at i64
}

fn (t Timestamp) age_seconds(now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(note.age_seconds(160))
    println(note.text)
}
```
```output
60
buy milk
```

`Note` فیلد `text` خودش را دارد و `age_seconds` را از `Timestamp`، بدون اعلان هیچ چیزی.

## حل یک تعارض نام

وقتی دو نوع تودرتوشده یک نام را ارائه می‌دهند، مرجع مبهم است و کامپایلر ردش می‌کند:

```v ignore
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.value) // error: ambiguous field `value`
}
```

راه‌حل، صریح بودن در محل استفاده است:

```v
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.Alpha.value)
    println(o.Beta.value)
}
```
```output
from Alpha
from Beta
```

فیلدی که روی خود struct بیرونی اعلان شده بر یک فیلد تودرتوشده تنها با همان نام پیروز می‌شود:

```v
struct Base {
    value string = 'base'
}

struct Outer {
    Base
    value string = 'outer'
}

fn main() {
    o := Outer{}
    println(o.value)
    println(o.Base.value)
}
```
```output
outer
base
```

## عمیق‌تر

### متد بیرونی بر متد ارتقایافته پیروز می‌شود

اگر نوع بیرونی متدی با همان نام متد یک نوع تودرتوشده اعلان کند، برای فراخوانی‌های مستقیم متد بیرونی پیروز می‌شود. متد تودرتوشده از طریق نام فیلد در دسترس می‌ماند:

```v
struct Base {
mut:
    n int
}

fn (mut b Base) bump() {
    b.n++
}

fn (b Base) describe() string {
    return 'Base(${b.n})'
}

struct Child {
    Base
    name string
}

fn (c Child) describe() string {
    return 'Child ${c.name} / ${c.Base.describe()}'
}

fn main() {
    mut c := Child{
        Base: Base{n: 1}
        name: 'x'
    }
    c.bump()
    println(c.n)
    println(c.describe())
    println(c.Base.describe())
}
```
```output
2
Child x / Base(2)
Base(2)
```

`c.bump()` متد ارتقایافته است، `c.describe()` مال `Child` است و `c.Base.describe()` مال تودرتوشده.

### بین ماژول‌ها، اعضای صادرشده ارتقا می‌یابند

تودرتو کردن یک struct `pub` از ماژول دیگر، فیلدهای `pub` و متدهای `pub` آن را ارتقا می‌دهد، بنابراین نوع بیرونی می‌تواند مثل مال خودش از آن‌ها استفاده کند:

```v ignore
// in module geo
pub struct Name {
pub:
    first string
}

pub fn (n Name) full() string {
    return n.first
}

// in main
import geo

struct Person {
    geo.Name
    age int
}

fn main() {
    p := Person{
        Name: geo.Name{first: 'Ada'}
        age:  36
    }
    println(p.first)    // promoted pub field
    println(p.full())   // promoted pub method
}
```

### تودرتو کردن ارث‌بری نیست

یک struct تودرتوشده مقداری داخل یک struct است، نه یک کلاس پایه. ارسال مجازی وجود ندارد: فراخوانی متد روی یک مقدار تودرتوشده متد خودش را اجرا می‌کند. و یک `Note` جایی که `Timestamp` انتظار می‌رود پاس داده نمی‌شود - به جای آن `note.Timestamp` را پاس دهید:

```v
struct Timestamp {
    created_at i64
}

fn age(t Timestamp, now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(age(note.Timestamp, 160))
}
```
```output
60
```

اگر چندریختی می‌خواهید - یک تابع که چند نوع را بپذیرد - از interface یا نوع جمع استفاده کنید؛ به [فصل ۶](ch06-enums-and-sum-types.md) مراجعه کنید.

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| `o.value` با دو فیلد تودرتوشده `value` | `` ambiguous field `value` `` | مشخص کنید: `o.Alpha.value` |
| انتظار اینکه فیلدهای ارتقایافته زیرنوع باشند | `Note` یک `Timestamp` نیست | `note.Timestamp` را پاس دهید |
| فراموش کردن مقداردهی struct تودرتوشده | مقدار صفرش را می‌گیرد | `Name: Name{...}` یا فیلدهای ارتقایافته را تنظیم کنید |
| فرض اینکه متد بیرونی به‌صورت مجازی بازنویسی می‌شود | متد بیرونی به سادگی با نام پیروز می‌شود | برای داخلی `c.Base.describe()` را صدا بزنید |

## مرجع

| شکل | معنی |
|---|---|
| `struct Outer { Inner }` | تودرتو کردن `Inner` به عنوان مقدار |
| `Outer{Inner: Inner{...}}` | مقداردهی صریح مقدار تودرتوشده |
| `Outer{field: ...}` | مقداردهی مستقیم فیلدهای ارتقایافته |
| `o.field` | دسترسی به فیلد ارتقایافته |
| `o.Inner.field` | دسترسی صریح به فیلد |
| `o.method()` | فراخوانی متد ارتقایافته یا بازنویسی‌شده |
| `o.Inner.method()` | فراخوانی صریح متد نوع تودرتوشده |

## تمرین‌ها

1. یک `Rect` را در یک `Frame` تودرتو کنید و یک متد ارتقایافته روی `Frame` نشان دهید.
2. دو struct بنویسید که هر دو `Timestamp` را تودرتو کنند و `age_seconds` را روی هر کدام صدا بزنید.
3. یک تعارض نام عمدی بسازید و آن را با صریح بودن در محل فراخوانی حل کنید.

## بعدی

[اصلاح‌کننده‌های دسترسی](ch05-04-access-modifiers.md)
