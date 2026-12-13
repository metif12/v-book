# الخرائط

الخريطة مجموعة من أزواج مفتاح/قيمة: كل مفتاح يظهر مرة واحدة، والبحث عن
مفتاح سريع بصرف النظر عن عدد المدخلات التي تحملها الخريطة. النوع هو
`map[K]V`، حيث `K` نوع المفتاح و`V` نوع القيمة.

الخرائط هي الأداة الصحيحة عندما تعدّ أشياء، أو تجمّع أشياء، أو
تتذكر شيئاً تحت اسم. ترتيب تكرارها تفصيل يجب ألا تبني عليه،
وهذه الحقيقة الوحيدة تسبب أخطاء أكثر من كل شيء آخر فيها مجتمعاً.

## الأساسيات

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

السطر الأول ينشئ خريطة فارغة. الإسناد يُدرج أو يستبدل، و`.len`
يعدّ المدخلات، وقراءة مفتاح لم يُضبط أبداً تعيد القيمة الصفرية لـ
`V` - هنا `0`. ذلك السلوك الأخير متعمد: يسمح بكتابة عدّاد
كـ `m[k]++` دون فحص أولاً.

الحرفي يملأ خريطة في تعبير واحد:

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

### هل كان المفتاح موجوداً؟

القيمة الصفرية تجعل المفتاح الغائب غير قابل للتمييز عن صفر مخزّن. عندما
يهم ذلك، اختبر العضوية بـ `in`، أو اقرأ بـ `or`:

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

`ages['Alan']!` سيتوقف - `V panic: map key does not exist` - لأن `!`
يؤكد وجود المفتاح. استخدم `or` عندما يكون الغياب طبيعياً، و`!` فقط عندما
يكون الغياب خطأً تريد سماعه.

### الكتابة

الكتابة تحتاج `mut`. الإسناد إلى مفتاح موجود يستبدل قيمته:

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

### التكرار

تكرار الخريطة يعطي مفتاحاً وقيمة. يجب تعريف كليهما - استخدم `_` لما
لا تحتاجه:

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

`for v in m` خطأ تصريف: `declare a key and a value variable when
ranging a map`.

**لا تعتمد على ترتيب التكرار.** وثائق V تصف حالياً ترتيب الإدراج،
لكن ذلك الضمان مسموح بتغييره صراحةً، فلا تبنِ منطقاً أبداً على
أي مفتاح يأتي أولاً. عندما يجب أن تكون المخرجات مستقرة، اجمع المفاتيح ورتّبها:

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

### الحذف والتفريغ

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

## قيم من أي نوع

يمكن أن تكون قيمة الخريطة مجموعة بحد ذاتها، وهكذا تُكتب التجميع والعدّ
عادةً:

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

`words['a']` على مفتاح غائب تُقرأ كمصفوفة فارغة، ثم يملؤها `<<` -
فالكتابة تنشئ المدخل. الخرائط المتداخلة تتصرف بالطريقة نفسها للكتابة:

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

قراءة مفتاح متداخل غائب تعيد القيمة الصفرية أيضاً، لذا
`m['missing']['x']` يساوي `0`؛ والكتابة وحدها تنشئ الخريطة الداخلية.

## الخرائط مراجع

متغير الخريطة يشير إلى بيانات مشتركة، وV 0.5.3 لا تسمح بنسخ ذلك
المرجع بالإسناد:

```v ignore
fn main() {
    m := {
        'a': 1
    }
    n := m // error: cannot copy map: call `move` or `clone` method (or use a reference)
}
```

استخدم `.clone()` لنسخة مستقلة، أو مرّر الخريطة إلى دالة:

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

الخريطة المخزنة في struct تُشارَك مع من يقرأ الحقل:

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

## المفاتيح

أنواع المفاتيح المدعومة تشمل النصوص والأعداد الصحيحة والقيم المنطقية والـ runes والـ enums و
الأعداد العشرية:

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

الـ struct ليس نوع مفتاح مدعوماً:
`map key type 'Key' not supported`. المصفوفات مقبولة كمفاتيح في 0.5.3، لكنها
تُجزَّأ بالهوية لا بالمحتوى - فتخزينها تحت `[1, 2]` والبحث عن حرفي جديد `[1, 2]`
لا يجد المدخل. استخدم مفتاح نص أو عدد صحيح أو
enum بدلاً من ذلك.

## التعمق أكثر

- **الترتيب تفصيل يجب ألا تعتمد عليه.** اليوم يتبع الإدراج،
  لكن الوثائق تسمح بتغييره؛ عامل أي ترتيب كصدفة.
- **`keys()` و `values()` تتبعان ترتيب تكرار الخريطة**، وهو ما يجب ألا
  تعتمد عليه؛ رتّبهما قبل استخدامهما للمخرجات.
- **المساواة تقارن المحتوى.** `m == n` صحيحة عندما تملك الخريطتان
  المفاتيح والقيم نفسها، بما فيها القيم المتداخلة:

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

- **الحذف أو الإدراج أثناء التكرار** يسهل الخطأ فيه. اجمع
  المفاتيح أولاً، ثم احذف أو حدّث.
- **`for k, mut v in m` يعدّل القيم في مكانها**، وهذا مفيد
  لتطبيع خريطة:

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

- **البحث في الخريطة بحث تجزئة.** التكلفة المتوسطة لا تنمو مع
  عدد المدخلات، ولهذا تتفوق الخرائط على مسح مصفوفة للتحقق من العضوية.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `for v in m` | `declare a key and a value variable when ranging a map` | `for k, v in m` أو `for _, v in m` |
| `n := m` | `cannot copy map: call move or clone method` | `m.clone()`، أو مرّرها إلى دالة |
| الاعتماد على ترتيب تكرار الخريطة | الوثائق تسمح بتغيير الترتيب | رتّب المفاتيح أولاً |
| معاملة المفتاح الغائب كخطأ | تحصل على القيمة الصفرية، أو توقف مع `!` | استخدم `in` أو `or` |
| `m['missing']!` | `V panic: map key does not exist` | استخدم `or { ... }` |
| Struct كمفتاح | `map key type 'Key' not supported` | استخدم نصاً أو enum |
| مصفوفة كمفتاح وتوقع مساواة المحتوى | البحث بالهوية؛ الحرفي الجديد لا يجد | استخدم مفتاحاً نصياً |
| الكتابة إلى خريطة بلا `mut` | `` `m` is immutable, declare it with `mut` to make it mutable `` | `mut m := ...` |

## مرجع

| الشكل | المعنى |
|---|---|
| `map[K]V{}` | خريطة فارغة |
| `{'a': 1, 'b': 2}` | حرفي (النوع مستنتج) |
| `m[k]` | قراءة، القيمة الصفرية عند الغياب |
| `m[k] = v` | إدراج أو استبدال (يحتاج `mut`) |
| `m[k]++` | زيادة، بدءاً من الصفر |
| `k in m`, `k !in m` | العضوية |
| `m[k] or { default }` | قراءة مع بديل |
| `m[k]!` | قراءة، توقف عند الغياب |
| `m.len` | عدد المدخلات |
| `m.delete(k)`, `m.clear()` | إزالة واحد / الكل |
| `m.keys()`, `m.values()` | المفاتيح / القيم (لا تعتمد على الترتيب) |
| `m.clone()` | نسخة مستقلة |
| `m == n` | مساواة المحتوى |
| `for k, v in m`, `for k, mut v in m` | كرر (لا تعتمد على الترتيب) |

## تمارين

1. اكتب `fn invert(m map[string]int) map[int]string`.
2. اكتب دالة تبلّغ عن الكلمة الأكثر شيوعاً في شريحة من النصوص.
3. توقّع ما يفعله `map[[]int]bool` عندما تخزّن تحت مصفوفة وتبحث
   عن حرفي مساوٍ، ثم تحقق واشرح النتيجة.

## التالي

[النصوص](ch08-03-strings.md)
