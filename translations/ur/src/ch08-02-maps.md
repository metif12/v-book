# میپس

میپ کلید/قدر جوڑوں کا کلکشن ہے: ہر کلید ایک بار آتی ہے، اور کسی کلید کو تلاش کرنا تیز ہوتا ہے،
چاہے میپ میں کتنے ہی اندراج ہوں۔ ٹائپ `map[K]V` ہے، جہاں `K` کلید کی ٹائپ اور `V` قدر کی ٹائپ ہے۔

میپس درست اوزار ہیں جب آپ چیزیں گن رہے ہوں، گروپ کر رہے ہوں، یا کسی چیز کو نام کے نیچے
یاد رکھ رہے ہوں۔ ان کی تکرار کی ترتیب ایک تفصیل ہے جس پر آپ کو بنیاد نہیں رکھنی چاہیے، اور یہی
ایک بات ان کے بارے میں باقی سب چیزوں سے مل کر زیادہ بگز پیدا کرتی ہے۔

## بنیادی باتیں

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

پہلی لائن ایک خالی میپ بناتی ہے۔ اسمائنمنٹ داخل کرتی یا بدلتی ہے، `.len`
اندراجات گنتا ہے، اور ایسی کلید پڑھنا جو کبھی سیٹ نہ ہوئی، `V` کی صفر قدر واپس کرتا ہے —
یہاں `0`۔ وہ آخری سلوک جان بوجھ کر ہے: یہ کاؤنٹر کو بغیر پہلے جانچے
`m[k]++` لکھنے دیتا ہے۔

لٹرل ایک اظہار میں میپ بھر دیتا ہے:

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

### کیا کلید موجود تھی؟

صفر قدر غائب کلید کو محفوظ صفر سے الگ نہیں رکھ سکتی۔ جب یہ اہم ہو، `in` سے رکنیت جانچیں، یا
`or` سے پڑھیں:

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

`ages['Alan']!` پینک کرتا — `V panic: map key does not exist` — کیونکہ `!`
کلید موجود ہونے کا دعوی ہے۔ جب غیبت معمول ہو تو `or` استعمال کریں، اور `!` صرف جب
غیبت ایسا بگ ہو جس کا آپ کو پتہ چلنا چاہیے۔

### لکھنا

لکھنے کے لیے `mut` درکار ہے۔ موجودہ کلید میں اسمائن کرنا اس کی قدر بدل دیتا ہے:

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

میپ کی تکرار کلید اور قدر دیتی ہے۔ دونوں اعلان کرنے لازم ہیں — جو نہ چاہیے اس کے لیے `_` استعمال کریں:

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

`for v in m` کمپائل خرابی ہے: `declare a key and a value variable when
ranging a map`۔

**تکرار کی ترتیب پر انحصار نہ کریں۔** V کی دستاویزات ابھی داخل کرنے کی
ترتیب بتاتی ہیں، لیکن یہ ضمانت صریحاً بدلنے کی اجازت رکھتی ہے، اس لیے کبھی منطق اس پر
نہ بنائیں کہ کون سی کلید پہلے آئے گی۔ جب آؤٹ پٹ مستحکم ہونا چاہیے، کلیدیں جمع کر کے ترتیب دیں:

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

### حذف کرنا اور صاف کرنا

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

## کسی بھی ٹائپ کی قدریں

میپ کی قدر خود ایک کلکشن ہو سکتی ہے، اسی طرح گروپنگ اور گنتی عام طور پر لکھی جاتی ہیں:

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

غائب کلید پر `words['a']` خالی ارے پڑھا جاتا ہے، اور پھر `<<` اسے بھر دیتا ہے —
اندراج لکھنے سے بنتا ہے۔ نیسٹڈ میپس لکھنے کے لیے ویسا ہی سلوک کرتے ہیں:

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

غائب نیسٹڈ کلید کی قرأت پھر بھی صفر قدر دیتی ہے، اس لیے
`m['missing']['x']` یعنی `0`؛ صرف لکھنا اندرونی میپ بناتا ہے۔

## میپس حوالہ جات ہیں

میپ متغیر مشترکہ ڈیٹا کی طرف اشارہ کرتا ہے، اور V 0.5.3 آپ کو وہ
حوالہ اسمائنمنٹ سے کاپی کرنے نہیں دیتا:

```v ignore
fn main() {
    m := {
        'a': 1
    }
    n := m // error: cannot copy map: call `move` or `clone` method (or use a reference)
}
```

آزاد کاپی کے لیے `.clone()` استعمال کریں، یا میپ کسی فنکشن کو دیں:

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

struct میں رکھا میپ اس کے ساتھ شیئر ہوتا ہے جو فیلڈ پڑھے:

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

## کلیدیں

معاونت یافتہ کلید ٹائپس میں اسٹرنگز، انٹیجرز، بولینز، رونز، enums اور
فلوٹس شامل ہیں:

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

struct معاونت یافتہ کلید ٹائپ نہیں:
`map key type 'Key' not supported`۔ 0.5.3 میں ارےز بطور کلید قبول ہوتے ہیں، لیکن
وہ مندرجات کے بجائے شناخت سے ہیش ہوتے ہیں — `[1, 2]` کے نیچے رکھ کر
تازہ `[1, 2]` لٹرل سے تلاش کرنے پر اندراج نہیں ملتا۔ اس کے بجائے اسٹرنگ، انٹیجر یا
enum کلید استعمال کریں۔

## گہرا جائزہ

- **ترتیب ایک تفصیل ہے جس پر انحصار نہیں کرنا چاہیے۔** آج یہ داخل کرنے کی ترتیب کی پیروی
  کرتی ہے، لیکن دستاویزات اسے بدلنے کی اجازت دیتی ہیں؛ کسی بھی ترتیب کو اتفاق سمجھیں۔
- **`keys()` اور `values()` میپ کی تکرار کی ترتیب کی پیروی کرتے ہیں**، جس پر آپ کو
  انحصار نہیں کرنا چاہیے؛ آؤٹ پٹ کے لیے استعمال سے پہلے انہیں ترتیب دیں۔
- **برابری مندرجات کا موازنہ کرتی ہے۔** `m == n` سچ ہے جب دونوں میپس کی کلیدیں اور
  قدریں ایک جیسی ہوں، بشمول نیسٹڈ قدریں:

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

- **تکرار کے دوران حذف یا داخل کرنا** آسانی سے غلط ہو جاتا ہے۔ پہلے
  کلیدیں جمع کریں، پھر حذف یا اپ ڈیٹ کریں۔
- **`for k, mut v in m` قدریں جگہ پر بدلتا ہے**، جو میپ کو نارملائز کرنے کے لیے مفید ہے:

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

- **میپ میں تلاش ہیش تلاش ہے۔** اوسط لاگت اندراجات کی تعداد کے ساتھ نہیں بڑھتی، اسی لیے
  رکنیت کے لیے میپس ارے اسکین کرنے سے بہتر ہیں۔

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| `for v in m` | `declare a key and a value variable when ranging a map` | `for k, v in m` یا `for _, v in m` |
| `n := m` | `cannot copy map: call move or clone method` | `m.clone()`، یا اسے کسی فنکشن کو دیں |
| میپ کی تکرار کی ترتیب پر انحصار | دستاویزات ترتیب بدلنے کی اجازت دیتی ہیں | پہلے کلیدوں کو ترتیب دیں |
| غائب کلید کو خرابی سمجھنا | آپ کو صفر قدر ملتی ہے، یا `!` کے ساتھ پینک | `in` یا `or` استعمال کریں |
| `m['missing']!` | `V panic: map key does not exist` | `or { ... }` استعمال کریں |
| struct بطور کلید | `map key type 'Key' not supported` | اسٹرنگ یا enum استعمال کریں |
| ارے بطور کلید اور مندرجات کی برابری کی توقع | تلاش شناخت سے ہوتی ہے؛ تازہ لٹرل نہیں ملتا | اسٹرنگ کلید استعمال کریں |
| `mut` کے بغیر میپ میں لکھنا | `` `m` is immutable, declare it with `mut` to make it mutable `` | `mut m := ...` |

## حوالہ

| شکل | مطلب |
|---|---|
| `map[K]V{}` | خالی میپ |
| `{'a': 1, 'b': 2}` | لٹرل (ٹائپ استنتاج) |
| `m[k]` | پڑھیں، غائب ہو تو صفر قدر |
| `m[k] = v` | داخل کریں یا بدلیں (`mut` درکار) |
| `m[k]++` | بڑھائیں، صفر سے شروع کرتے ہوئے |
| `k in m`، `k !in m` | رکنیت |
| `m[k] or { default }` | متبادل کے ساتھ پڑھیں |
| `m[k]!` | پڑھیں، غائب ہو تو پینک |
| `m.len` | اندراجات کی تعداد |
| `m.delete(k)`، `m.clear()` | ایک / سب ہٹائیں |
| `m.keys()`، `m.values()` | کلیدیں / قدریں (ترتیب پر انحصار نہ کریں) |
| `m.clone()` | آزاد کاپی |
| `m == n` | مندرجات کی برابری |
| `for k, v in m`، `for k, mut v in m` | تکرار (ترتیب پر انحصار نہ کریں) |

## مشقیں

1. `fn invert(m map[string]int) map[int]string` لکھیں۔
2. ایسا فنکشن لکھیں جو اسٹرنگز کے سلائس میں سب سے عام لفظ بتائے۔
3. اندازہ لگائیں کہ `map[[]int]bool` کیا کرتا ہے جب آپ ایک ارے کے نیچے رکھیں اور
   برابر والا لٹرل تلاش کریں، پھر تصدیق کریں اور نتیجہ سمجھائیں۔

## اگلا

[اسٹرنگز](ch08-03-strings.md)
