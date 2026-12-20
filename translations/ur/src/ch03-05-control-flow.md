# کنٹرول فلو

پروگرام فیصلہ کرتے اور دہراتے ہیں۔ V کے پاس اس کے لیے تین اوزار ہیں: `if`، `for`، اور
`match` (جس کا اپنا صفحہ
[enums اور سم ٹائپس](ch06-enums-and-sum-types.md) میں ہے)۔

## If

شرط لازماً `bool` ہونی چاہیے، بریسز ہمیشہ درکار ہوتی ہیں، اور C جیسی زبانوں کے
قوسین اختیاری ہیں:

```v
fn main() {
    age := 25
    if age >= 18 {
        println('Adult')
    } else if age >= 13 {
        println('Teenager')
    } else {
        println('Minor')
    }
}
```
```output
Adult
```

کوئی "truthiness" نہیں: `if 1 {` یا `if 'text' {` کمپائل نہیں ہوتا۔ صریح موازنہ
کریں — `if items.len {` کے بجائے `if items.len > 0 {`۔

## If بطور ایکسپریشن

ایک `if` قدر پیدا کرتا ہے، اس لیے یہ متغیر کو ابتدائی قدر دے سکتا ہے یا کسی اور
اظہار کے اندر بیٹھ سکتا ہے:

```v
fn main() {
    age := 25
    category := if age >= 18 { 'adult' } else { 'minor' }
    println(category)
    println(if age % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
adult
odd
```

دونوں شاخوں کو ایک ہی ٹائپ پیدا کرنی چاہیے۔

## For

V میں لوپ کا ایک ہی کی ورڈ ہے، `for`، جس کی کئی شکلیں ہیں:

| شکل | کس پر دہراتی ہے |
|---|---|
| `for {}` | ہمیشہ — `break` سے نکلیں |
| `for i := 0; i < n; i++ {}` | C انداز کا کاؤنٹر |
| `for i in 0 .. n {}` | ایک رینج، `n` شامل نہیں |
| `for x in arr {}` | ارے کی قدریں |
| `for i, x in arr {}` | ارے کی انڈیکس اور قدر |
| `for k, v in m {}` | میپ کی کلید اور قدر |

```v
fn main() {
    for i in 0 .. 3 {
        println(i)
    }
    fruits := ['apple', 'banana']
    for i, fruit in fruits {
        println('${i}: ${fruit}')
    }
    m := {'a': 1}
    for k, v in m {
        println('${k}=${v}')
    }
}
```
```output
0
1
2
0: apple
1: banana
a=1
```

`0 .. 3` یعنی `0, 1, 2`: بالائی حد شامل نہیں۔

C انداز کی شکل وہاں ہے جہاں آپ کو ایسا کاؤنٹر چاہیے جو آپ خود سنبھالیں:

```v
fn main() {
    for i := 0; i < 3; i++ {
        println(i)
    }
}
```
```output
0
1
2
```

## Break اور continue

`break` لوپ سے نکلتا ہے، `continue` اگلی تکرار پر چھلانگ لگاتا ہے:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    mut total := 0
    for n in nums {
        if n == 4 {
            break
        }
        if n % 2 == 0 {
            continue
        }
        total += n
    }
    println(total)
}
```
```output
4
```

یہ 1 اور 3 جمع کرتا ہے، پھر 4 پر رک جاتا ہے: کل 4 ہے۔

`break` والا لامتناہی لوپ "دہرائیں جب تک" لکھنے کا ایک عام طریقہ ہے:

```v
fn main() {
    mut guard := 0
    for {
        guard++
        if guard == 2 {
            break
        }
    }
    println(guard)
}
```
```output
2
```

## Match

`match` قدر کے مطابق شاخ چنتا ہے اور enums پر اس کی جامعیت جانچی جاتی ہے:

```v
fn main() {
    color := 'blue'
    match color {
        'red' { println('Red!') }
        'blue' { println('Blue!') }
        else { println('Other color') }
    }
}
```
```output
Blue!
```

پیٹرنز میں رینجز، ٹائپس اور سم ٹائپس کے لیے
[پیٹرن میچنگ](ch06-03-pattern-matching.md) دیکھیں۔

## `in` آپریٹر

`in` کسی ارے میں رکنیت یا میپ کی کلید جانچتا ہے:

```v
fn main() {
    x := 3
    println(x in [1, 2, 3])
    ages := {'ada': 36}
    println('ada' in ages)
    println('bob' in ages)
}
```
```output
true
true
false
```

## گہرا جائزہ

- رینج `a .. b` جہاں `a > b` ہو، صفر بار چلتی ہے، جس سے `for i in 0 .. n`
  `n == 0` کے لیے محفوظ رہتی ہے۔
- میپ کی تکرار کی ترتیب کی کوئی ضمانت نہیں۔ اگر ترتیب اہم ہو تو کلیدوں کو ترتیب دیں۔
- `for x in arr` ہر عنصر کو `x` میں کاپی کرتا ہے۔ خود ارے بدلنے کے لیے،
  اسے انڈیکس کریں (`for i in 0 .. arr.len { ... arr[i] ... }`) یا `mut` عنصر والی
  شکل استعمال کریں — تفصیلات [کلکشنز](ch08-collections.md) میں ہیں۔

## عام غلطیاں

| غلطی | کیوں | حل |
|---|---|---|
| عدد کے ساتھ `if x {` | V میں truthiness نہیں | `if x != 0 {` |
| `if x = 1 {` | `=` اسمائن کرتا ہے؛ شرط کو bool چاہیے | `if x == 1 {` |
| یہ توقع کہ `0 .. 5` میں 5 شامل ہے | آخر خارج ہے | `0 .. 6` استعمال کریں |
| میپ کی ترتیب پر انحصار | تکرار کی ترتیب بدل سکتی ہے | کلیدوں کو ترتیب دیں |

## مشقیں

1. رینج لوپ سے 0 سے 20 تک جفت اعداد پرنٹ کریں۔
2. `break` استعمال کرتے ہوئے کسی ارے میں پہلا وہ عدد ڈھونڈیں جو 7 سے تقسیم ہو۔
3. ایک C انداز لوپ کو رینج لوپ میں بدلیں، اور سمجھائیں کہ C انداز شکل اب بھی کب درکار ہوتی ہے۔

## اگلا

[متغیرات اور اقسام](ch03-06-by-example-variables-and-types.md)
