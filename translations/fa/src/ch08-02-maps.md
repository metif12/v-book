# نقشه‌ها

نقشه مجموعه‌ای از جفت‌های کلید/مقدار است: هر کلید یک بار ظاهر می‌شود و جستجوی یک کلید صرف‌نظر از تعداد ورودی‌ها سریع است. نوع `map[K]V` است، که `K` نوع کلید و `V` نوع مقدار است.

نقشه‌ها ابزار درست برای شمردن چیزها، گروه‌بندی چیزها، یا به یاد سپردن چیزی زیر یک نام هستند. ترتیب تکرارشان جزئیاتی است که نباید بر آن بنا کنید، و همین یک واقعیت بیش از همه چیزهای دیگر درباره‌شان باگ ایجاد می‌کند.

## مبانی

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Grace'] = 45
    println(ages['Ada'])
    println(ages.len)
    println(ages['Nobody'])
}
```
```output
36
2
0
```

خط اول یک نقشه خالی می‌سازد. تخصیص درج یا جایگزینی می‌کند، `.len` ورودی‌ها را می‌شمارد، و خواندن کلیدی که هرگز تنظیم نشده مقدار صفر `V` را برمی‌گرداند - اینجا `0`. این رفتار آخر عمدی است: اجازه می‌دهد یک شمارنده بدون بررسی اولیه به صورت `m[k]++` نوشته شود.

یک literal نقشه را در یک عبارت پر می‌کند:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    println(prices['book'])
    println(prices.len)
}
```
```output
12
2
```

### آیا کلید وجود داشت؟

مقدار صفر کلید غایب را از صفر ذخیره‌شده غیرقابل تشخیص می‌کند. وقتی این مهم است، عضویت را با `in` بیازمایید یا با `or` بخوانید:

```v
fn main() {
    ages := {
        'Ada': 36
    }
    println('Ada' in ages)
    println('Alan' in ages)
    println(ages['Alan'] or { -1 })
    println(ages['Ada']!)
}
```
```output
true
false
-1
36
```

`ages['Alan']!` panic می‌کرد - `V panic: map key does not exist` - چون `!` اصرار دارد کلید حاضر است. وقتی غیاب طبیعی است از `or` استفاده کنید و `!` را فقط وقتی که غیاب باگی است که می‌خواهید بشنوید.

### نوشتن

نوشتن `mut` لازم دارد. تخصیص به کلید موجود مقدارش را جایگزین می‌کند:

```v
fn main() {
    mut capitals := map[string]string{}
    capitals['france'] = 'paris'
    capitals['france'] = 'PARIS'
    println(capitals['france'])

    mut counts := map[string]int{}
    counts['a']++
    counts['a']++
    println(counts['a'])
}
```
```output
PARIS
2
```

### تکرار

تکرار نقشه یک کلید و یک مقدار می‌دهد. باید هر دو را اعلان کنید - برای آنکه لازم ندارید از `_` استفاده کنید:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut total := 0
    for _, price in prices {
        total += price
    }
    println(total)
}
```
```output
14
```

`for v in m` خطای کامپایل است: `declare a key and a value variable when ranging a map`.

**به ترتیب تکرار تکیه نکنید.** مستندات V در حال حاضر ترتیب درج را توصیف می‌کنند، اما آن تضمین صراحتاً مجاز است تغییر کند، پس هرگز منطقی بر اینکه کدام کلید اول می‌آید بنا نکنید. وقتی خروجی باید پایدار باشد، کلیدها را جمع و مرتب کنید:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut keys := prices.keys()
    keys.sort()
    for key in keys {
        println('${key}: ${prices[key]}')
    }
}
```
```output
book: 12
pencil: 2
```

### حذف و پاک کردن

```v
fn main() {
    mut cache := map[string]int{}
    for i in 0 .. 4 {
        cache['k${i}'] = i
    }
    assert cache.len == 4
    cache.delete('k1')
    assert cache.len == 3
    assert 'k1' !in cache
    cache.clear()
    assert cache.len == 0
}
```

## مقادیر از هر نوع

مقدار یک نقشه می‌تواند خودش یک مجموعه باشد، که روش معمول نوشتن گروه‌بندی و شمارش است:

```v
fn main() {
    mut words := map[string][]int{}
    words['a'] << 1
    words['a'] << 2
    println(words['a'])
    println(words.len)
}
```
```output
[1, 2]
1
```

`words['a']` روی کلید غایب به صورت آرایه خالی خوانده می‌شود و `<<` سپس پر می‌کند - ورودی با نوشتن ساخته می‌شود. نقشه‌های تودرتو برای نوشتن هم همین‌طور رفتار می‌کنند:

```v
fn main() {
    mut m := map[string]map[string]int{}
    m['a']['b'] = 1
    println(m['a']['b'])
    println(m.len)
}
```
```output
1
1
```

خواندن کلید تودرتوی غایب هنوز مقدار صفر را برمی‌گرداند، بنابراین `m['missing']['x']` برابر `0` است؛ فقط نوشتن نقشه داخلی را می‌سازد.

## نقشه‌ها مرجع‌اند

متغیر نقشه به داده مشترک اشاره می‌کند، و V 0.5.3 اجازه نمی‌دهد آن مرجع را با تخصیص کپی کنید:

```v ignore
fn main() {
    m := {
        'a': 1
    }
    n := m // error: cannot copy map: call `move` or `clone` method (or use a reference)
}
```

برای کپی مستقل از `.clone()` استفاده کنید، یا نقشه را به یک تابع پاس دهید:

```v
fn add(mut m map[string]int) {
    m['x'] = 1
}

fn main() {
    mut m := map[string]int{}
    add(mut m)
    println(m.len)
    mut c := m.clone()
    c['y'] = 2
    println(m.len)
    println(c.len)
}
```
```output
1
1
2
```

نقشه‌ای که در یک struct ذخیره شده با هر کسی که فیلد را می‌خواند شریک است:

```v
struct Registry {
mut:
    counts map[string]int
}

fn (mut r Registry) add(word string) {
    r.counts[word]++
}

fn main() {
    mut r := Registry{}
    r.add('the')
    r.add('the')
    r.add('cat')
    println(r.counts['the'])
    println(r.counts.len)
}
```
```output
2
2
```

## کلیدها

انواع کلید پشتیبانی‌شده شامل رشته‌ها، اعداد صحیح، بولی‌ها، rune ها، enum ها و اعشاری‌هاست:

```v
enum Color {
    red
    green
}

fn main() {
    mut by_color := map[Color]int{}
    by_color[.red] = 1
    println(by_color[.red])

    mut by_rune := map[rune]int{}
    by_rune[`a`] = 2
    println(by_rune[`a`])

    mut by_bool := map[bool]string{}
    by_bool[true] = 'yes'
    println(by_bool[true])

    mut by_float := map[f64]int{}
    by_float[1.5] = 3
    println(by_float[1.5])
}
```
```output
1
2
yes
3
```

یک struct نوع کلید پشتیبانی‌شده نیست: `map key type 'Key' not supported`. آرایه‌ها در 0.5.3 به عنوان کلید پذیرفته می‌شوند، اما بر اساس هویت هش می‌شوند نه محتوا - ذخیره زیر `[1, 2]` و جستجوی یک literal تازه `[1, 2]` ورودی را پیدا نمی‌کند. به جای آن از کلید رشته، عدد صحیح یا enum استفاده کنید.

## عمیق‌تر

- **ترتیب جزئیاتی است که نباید به آن وابسته باشید.** امروز از درج پیروی می‌کند، اما مستندات اجازه تغییرش را می‌دهند؛ هر ترتیبی را تصادفی بدانید.
- **`keys()` و `values()` از ترتیب تکرار نقشه پیروی می‌کنند**، که نباید به آن تکیه کنید؛ پیش از استفاده برای خروجی مرتبشان کنید.
- **تساوی محتوا را مقایسه می‌کند.** `m == n` وقتی هر دو نقشه همان کلیدها و مقادیر را دارند درست است، از جمله مقادیر تودرتو:

  ```v
  fn main() {
      a := {
          'x': 1
      }
      b := {
          'x': 1
      }
      c := {
          'x': 2
      }
      println(a == b)
      println(a == c)
  }
  ```
```output
true
false
```

- **حذف یا درج در حین تکرار** آسان اشتباه می‌شود. اول کلیدها را جمع کنید، سپس حذف یا به‌روزرسانی کنید.
- **`for k, mut v in m` مقادیر را درجا ویرایش می‌کند**، که برای نرمال‌سازی یک نقشه مفید است:

  ```v
  fn main() {
      mut m := {
          'a': 1
      }
      for _, mut v in m {
          v += 10
      }
      println(m['a'])
  }
  ```
```output
11
```

- **جستجوی نقشه همان جستجوی هش است.** هزینه میانگین با تعداد ورودی‌ها رشد نمی‌کند، به همین دلیل نقشه‌ها برای عضویت از پیمایش آرایه بهترند.

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| `for v in m` | `declare a key and a value variable when ranging a map` | `for k, v in m` یا `for _, v in m` |
| `n := m` | `cannot copy map: call move or clone method` | `m.clone()`، یا آن را به تابع پاس دهید |
| تکیه بر ترتیب تکرار نقشه | مستندات اجازه تغییر ترتیب را می‌دهند | اول کلیدها را مرتب کنید |
| برخورد با کلید غایب مثل خطا | مقدار صفر می‌گیرید، یا با `!` panic | از `in` یا `or` استفاده کنید |
| `m['missing']!` | `V panic: map key does not exist` | از `or { ... }` استفاده کنید |
| struct به عنوان کلید | `map key type 'Key' not supported` | از رشته یا enum استفاده کنید |
| آرایه به عنوان کلید و انتظار تساوی محتوا | جستجو بر اساس هویت است؛ literal تازه پیدا نمی‌شود | از کلید رشته استفاده کنید |
| نوشتن در نقشه بدون `mut` | `` `m` is immutable, declare it with `mut` to make it mutable `` | `mut m := ...` |

## مرجع

| شکل | معنی |
|---|---|
| `map[K]V{}` | نقشه خالی |
| `{'a': 1, 'b': 2}` | literal (نوع استنتاج می‌شود) |
| `m[k]` | خواندن، مقدار صفر وقتی غایب است |
| `m[k] = v` | درج یا جایگزینی (به `mut` نیاز دارد) |
| `m[k]++` | افزایش، از صفر شروع می‌شود |
| `k in m`، `k !in m` | عضویت |
| `m[k] or { default }` | خواندن با جایگزین |
| `m[k]!` | خواندن، panic وقتی غایب است |
| `m.len` | تعداد ورودی‌ها |
| `m.delete(k)`، `m.clear()` | حذف یکی / همه |
| `m.keys()`، `m.values()` | کلیدها / مقادیر (به ترتیب تکیه نکنید) |
| `m.clone()` | کپی مستقل |
| `m == n` | تساوی محتوا |
| `for k, v in m`، `for k, mut v in m` | تکرار (به ترتیب تکیه نکنید) |

## تمرین‌ها

1. `fn invert(m map[string]int) map[int]string` را بنویسید.
2. تابعی بنویسید که رایج‌ترین کلمه در یک برش از رشته‌ها را گزارش دهد.
3. پیش‌بینی کنید `map[[]int]bool` وقتی زیر یک آرایه ذخیره می‌کنید و یک literal برابر را جستجو می‌کنید چه می‌کند، سپس بررسی و نتیجه را توضیح دهید.

## بعدی

[رشته‌ها](ch08-03-strings.md)
