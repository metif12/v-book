# التحكم في التدفق

البرامج تقرر وتكرر. لدى V ثلاث أدوات لذلك: `if`، و`for`،
و`match` (التي لها صفحتها الخاصة في
[Enums وأنواع الجمع](ch06-enums-and-sum-types.md)).

## If

يجب أن يكون الشرط `bool`، والأقواس المعقوفة مطلوبة دائماً، وأقواس
اللغات الشبيهة بـ C اختيارية:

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

لا وجود لمفهوم "صحة القيمة" (truthiness): `if 1 {` أو `if 'text' {` لا تُصرَّف. قارن
صراحةً - `if items.len > 0 {` بدلاً من `if items.len {`.

## If كتعبير

`if` ينتج قيمة، لذا يمكنه تهيئة متغير أو أن يجلس داخل تعبير
آخر:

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

يجب أن ينتج الفرعان النوع نفسه.

## For

لدى V كلمة حلقة واحدة، `for`، بأشكال عدة:

| الشكل | ما يتكرر عليه |
|---|---|
| `for {}` | إلى الأبد - اخرج بـ `break` |
| `for i := 0; i < n; i++ {}` | عداد بأسلوب C |
| `for i in 0 .. n {}` | نطاق، و`n` غير مشمول |
| `for x in arr {}` | قيم المصفوفة |
| `for i, x in arr {}` | فهرس المصفوفة وقيمتها |
| `for k, v in m {}` | مفتاح الخريطة وقيمته |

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

`0 .. 3` هو `0, 1, 2`: الحد الأعلى غير مشمول.

الشكل بأسلوب C موجود عندما تحتاج عداداً تتحكم فيه بنفسك:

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

## Break و continue

`break` يترك الحلقة، و`continue` يقفز إلى التكرار التالي:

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

هذا يجمع 1 و3، ثم يتوقف عند 4: المجموع 4.

الحلقة اللانهائية مع `break` طريقة عادية لكتابة "كرر حتى":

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

`match` يختار فرعاً حسب القيمة ويُفحص اكتماله (exhaustiveness) على الـ enums:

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

راجع [مطابقة الأنماط](ch06-03-pattern-matching.md) للنطاقات والأنواع وأنواع الجمع
داخل الأنماط.

## المعامل `in`

`in` يختبر العضوية في مصفوفة أو مفتاح خريطة:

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

## التعمق أكثر

- النطاق `a .. b` عندما `a > b` ينفَّذ صفر مرة، وهذا يجعل `for i in 0 .. n`
  آمناً عند `n == 0`.
- ترتيب التكرار على الخريطة غير مضمون. رتّب المفاتيح إذا كان الترتيب مهماً.
- `for x in arr` ينسخ كل عنصر إلى `x`. لتغيير المصفوفة نفسها،
  فهرِسها (`for i in 0 .. arr.len { ... arr[i] ... }`) أو استخدم صيغة عنصر
  `mut` - التفاصيل في [المجموعات](ch08-collections.md).

## أخطاء شائعة

| الخطأ | لماذا | الإصلاح |
|---|---|---|
| `if x {` مع رقم | لا مفهوم truthiness في V | `if x != 0 {` |
| `if x = 1 {` | `=` يسند؛ والشرط يحتاج bool | `if x == 1 {` |
| توقع أن `0 .. 5` يشمل 5 | النهاية غير مشمولة | استخدم `0 .. 6` |
| الاعتماد على ترتيب الخريطة | قد يتغير ترتيب التكرار | رتّب المفاتيح |

## تمارين

1. اطبع الأعداد الزوجية من 0 إلى 20 بحلقة نطاق.
2. اعثر على أول رقم في مصفوفة يقبل القسمة على 7، باستخدام `break`.
3. أعد كتابة حلقة بأسلوب C كحلقة نطاق، واشرح متى يظل الشكل بأسلوب C ضرورياً.

## التالي

[المتغيرات والأنواع](ch03-06-by-example-variables-and-types.md)
