# مطابقة الأنماط

`match` هو الفرع متعدد الاتجاهات في V. يقارن قيمة بقائمة
أنماط، ويشغّل أول فرع يناسب، و - خلافاً لـ `switch` في كثير
من اللغات - هو تعبير، فيمكن للبناء كله إنتاج قيمة.
يعمل على الأعداد والنصوص والـ runes والـ enums والـ options وأنواع الجمع، وهذا يجعله
الرفيق الطبيعي لـ [الفصل 6](ch06-enums-and-sum-types.md).

## الأساسيات

كل فرع نمط يتبعه بلوك. و`else` يلتقط ما لم يطابق أي نمط:

```v
fn grade(n int) string {
    return match n {
        0, 1, 2 { 'low' }
        3...5 { 'mid' }
        6...100 { 'high' }
        else { 'other' }
    }
}

fn main() {
    for n in [0, 4, 6, 101] {
        println('${n}: ${grade(n)}')
    }
}
```
```output
0: low
4: mid
6: high
101: other
```

الفواصل تسرد عدة قيم لفرع واحد، و`a...b` نطاق شامل:
`3...5` يطابق `3` و`4` و`5`. وفرع `else` يلتقط القيم التي لا تغطيها الأنماط -
وبدونه، ينتج `int` غير المطابق بصمت القيمة
الصفرية.

الشكل نفسه يعمل على النصوص، والتعبير الأخير في الفرع المطابق هو
قيمة `match` كله:

```v
fn shell(os_name string) string {
    return match os_name {
        'windows' { 'PowerShell' }
        'linux' { 'bash' }
        else { 'unknown' }
    }
}

fn main() {
    println(shell('windows'))
    println(shell('linux'))
    println(shell('plan9'))
}
```
```output
PowerShell
bash
unknown
```

## المطابقة على الشروط

مطابقة `true` تحوّل `match` إلى سلسلة `if - else if - else`:

```v
fn size(n int) string {
    return match true {
        n > 10 { 'big' }
        n > 3 { 'medium' }
        else { 'small' }
    }
}

fn main() {
    println(size(20))
    println(size(5))
    println(size(1))
}
```
```output
big
medium
small
```

هذه هي الطريقة الاصطلاحية لكتابة فروع محروسة - شرط واحد لكل
فرع، بترتيب الأولوية.

## Enums

بالنسبة لـ enum، `.variant` اختصار لـ `Enum.variant`، وتُقرأ الفروع
كآلة حالات:

```v
enum Direction {
    north
    south
    east
    west
}

fn turn(d Direction) string {
    return match d {
        .north { 'turning north' }
        .south { 'turning south' }
        .east { 'turning east' }
        .west { 'turning west' }
    }
}

fn main() {
    println(turn(.north))
    println(turn(.west))
}
```
```output
turning north
turning west
```

## أنواع الجمع

مطابقة نوع جمع تسمّي أنواع المتغيرات. وداخل الفرع تُضيّق القيمة
إلى ذلك النوع:

```v
type Shape = Circle | Rect

struct Circle {
    radius f64
}

struct Rect {
    w f64
    h f64
}

fn area(s Shape) f64 {
    return match s {
        Circle {
            c := s
            3.14 * c.radius * c.radius
        }
        Rect { s.w * s.h }
    }
}

fn main() {
    println(area(Circle{radius: 2.0}))
    println(area(Rect{w: 2.0, h: 3.0}))
}
```
```output
12.56
6.0
```

لا يوجد `else` هنا، ويفرض المصرِّف تغطية كل متغير:
الفرع الناقص خطأ، و`else` غير الضروري خطأ
أيضاً.

## Options

تُطابق القيمة الاختيارية على `none`؛ وكل شيء آخر يذهب إلى `else`:

```v
fn maybe(n int) ?int {
    if n > 0 {
        return n
    }
    return none
}

fn main() {
    o := maybe(3)
    match o {
        none { println('none') }
        else { println('some value') }
    }
    if v := maybe(5) {
        println('unwrapped ${v}')
    } else {
        println('none')
    }
}
```
```output
some value
unwrapped 5
```

داخل فرع `else` يظل `o` من نوع `?int` - لاستخدام القيمة، فُكّها
بـ `if v := o { ... }` أو `or`.

## التعمق أكثر

### النطاقات شاملة وتستخدم ثلاث نقاط

`1...5` يطابق `1` حتى `5`. والشكل غير الشامل `1..5` مرفوض:

```v ignore
fn main() {
    n := 3
    println(match n {
        1..5 { 'in' } // error: match only supports inclusive (`...`) ranges
        else { 'out' }
    })
}
```

تعمل النطاقات على `int` و `rune` (وثوابت هذين النوعين):

```v
fn classify(c rune) string {
    return match c {
        `a`...`z` { 'lower' }
        `A`...`Z` { 'upper' }
        `0`...`9` { 'digit' }
        else { 'other' }
    }
}

fn main() {
    for c in [`q`, `Q`, `5`, `!`] {
        println('${c} ${classify(c)}')
    }
}
```
```output
q lower
Q upper
5 digit
! other
```

### مطابقات enum غير مفحوصة، ومطابقات أنواع الجمع مفحوصة

`match` على enum يُصرَّف حتى عندما ينقص متغير. إذا ظهر ذلك المتغير
وقت التشغيل، ينتج التعبير نتيجة غير معرّفة - نص فارغ في تشغيل،
وانهيار في آخر. اسرد دائماً كل متغير أو أضف
`else`.

أما `match` على نوع جمع فيُفحص وقت التصريف، فالعادة الآمنة من
الـ enums غير ضرورية هناك - و`else` ممنوع بمجرد تغطية
كل شيء.

### المصفوفات تُطابق بالمحتوى

يمكن أن يكون النمط مصفوفة، فيقارن عنصراً بعنصر:

```v
fn main() {
    a := [1, 2]
    b := [1, 2]
    match a {
        b { println('same contents') }
        else { println('different') }
    }
    match [1, 2] {
        [1, 3] { println('wrong') }
        [1, 2] { println('right') }
        else { println('else') }
    }
}
```
```output
same contents
right
```

### ما لا يمكن أن يكون نمطاً

- حرفيات الـ struct: `Point{x: 1, y: 2}` خطأ بناء جملة في فرع match.
  طابق حقلاً بدلاً من ذلك، أو استخدم `if`.
- قيمة داخل option: `match o { 5 { ... } }` مرفوض بـ
  `` match expression with Option type only checks against `none` ``. فُكّها
  أولاً.
- فرعا `ok` / `err` للنتائج: لا توجد أنماط كهذه في V. عالج `!T`
  بـ `or { ... }` أو `!`.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `1..5` في فرع | `` match only supports inclusive (`...`) ranges `` | اكتب `1...5` |
| نسيان متغير enum بلا `else` | يُصرَّف؛ نتيجة غير معرّفة وقت التشغيل | غطِّ كل متغير أو أضف `else` |
| نسيان متغير نوع جمع | `` match must be exhaustive `` | أضف الفرع |
| `else` على مطابقة نوع جمع مكتملة | `` match expression is exhaustive, `else` is unnecessary `` | أزل `else` |
| مطابقة option مقابل قيمة | `` only checks against `none` `` | فُكّها بـ `if v := o` |
| `ok` / `err` في match | `` undefined ident: `ok` `` | استخدم `or { ... }` أو `!` |
| `Point{x: 1}` كنمط | `` invalid expression: unexpected token `{` `` | طابق `p.x`، أو استخدم `if` |

## مرجع

| النمط | يطابق |
|---|---|
| `5` | قيمة محددة |
| `1, 2` | أي من عدة قيم |
| `1...5` | نطاق شامل |
| `'text'` | نص |
| `.variant` | متغير enum |
| `Type { ... }` | متغير نوع جمع، مضيّقاً |
| `none` | option فارغ |
| `else` | أي شيء لم يُطابق أعلاه |
| `match true { cond { ... } }` | شروط منطقية |

## تمارين

1. اكتب `fn season(month int) string` باستخدام النطاقات، مع `else` للأشهر غير الصالحة.
2. طابق `?string`: اطبع `none` للحالة الفارغة وفُكّ القيمة فيما عدا ذلك.
3. وسّع `Shape` بمتغير `Square` وعالجه في `area` وفي `match` جديد بلا `else`.

## التالي

[Structs وEnums والمطابقة](ch06-04-by-example-structs-and-enums.md)
