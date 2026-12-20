# الفصل 6: Enums وأنواع الجمع

نوعان لـ "واحد من مجموعة ثابتة من الأشياء". الـ enum واحد من مجموعة ثابتة
من الثوابت المسمّاة - لون، حالة، اتجاه. ونوع الجمع واحد من
مجموعة ثابتة من *الأنواع* - شكل يكون إما دائرة أو مستطيلاً، وقيمة
تكون إما int أو string. كلاهما نوع مفحوص، وكلاهما يتزاوج
طبيعياً مع `match`، بناء مطابقة الأنماط في V.

## Enums

الـ enum يعرّف مجموعة من المتغيرات (variants). لكل متغير قيمة صحيحة، و
يتحقق المصرِّف من أن قيمة النوع enum إحداها:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.blue
    println(c)
    println(int(c))
    match c {
        .red { println('warm') }
        .green { println('cool') }
        .blue { println('cool') }
    }
}
```
```output
blue
2
cool
```

داخل فرع `match`، `.red` اختصار لـ `Color.red`. يمكن للأ enums أيضاً
أن تحمل قيماً صريحة (`ok = 200`)، وأن تستخدم أساساً صحيحاً أضيق
(`enum Code as u8`)، وأن تعمل كأعلام بتية بـ `@[flag]`، وأن تتحول من وإلى
`int`. كل ذلك في [Enums](ch06-01-enums.md).

## أنواع الجمع

نوع الجمع يسمّي اتحاداً من أنواع موجودة:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    println(area(Circle{radius: 5.0}))
    println(area(Rectangle{width: 10.0, height: 20.0}))
}
```
```output
78.5
200.0
```

داخل فرع `Circle`، يعرف المصرِّف أن `s` هي `Circle`، لذا
`s.radius` قانوني. ذلك التضييق هو المقصود: يعالج match
كل متغير، ويرى كل فرع النوع الصحيح. القصة الكاملة، بما فيها فحوص `is`
وتحويلات `as`، في [أنواع الجمع](ch06-02-sum-types.md).

## مطابقة الأنماط

`match` يقارن قيمة بفروع ويشغّل أول ما يناسب. وهو
أيضاً تعبير، لذا يمكنه إنتاج قيمة:

```v
fn describe(x ?int) string {
    if v := x {
        return 'value: ${v}'
    }
    return 'no value'
}

fn main() {
    println(describe(42))
    println(describe(none))
}
```
```output
value: 42
no value
```

`if v := x` يفكّ optional فقط عندما تكون له قيمة - إحدى عدة
أشكال أنماط مغطاة في [مطابقة الأنماط](ch06-03-pattern-matching.md).

## التعمق أكثر: الاكتمال ليس موحداً

match على نوع جمع يجب أن يغطي كل متغير، وإلا رفضه المصرِّف. أما
match على enum فـ *لا* يُفحص بالطريقة نفسها: حذف متغير يُصرَّف،
وتسقط القيمة غير المطابقة إلى نتيجة غير معرّفة. اسرد دائماً
كل متغيرات enum، أو أضف `else`. هذا التفاوت يسهل تفويته ويستحق
التذكر؛ وهو موضّح في
[مطابقة الأنماط](ch06-03-pattern-matching.md).

## في هذا الفصل

| الصفحة | ما تغطيه |
|---|---|
| [Enums](ch06-01-enums.md) | المتغيرات، والقيم، و`from`، والأعلام، والأنواع الأساس |
| [أنواع الجمع](ch06-02-sum-types.md) | اتحادات الأنواع، و`is`، و`as`، والدوال المرتبطة، والاكتمال |
| [مطابقة الأنماط](ch06-03-pattern-matching.md) | أشكال `match`، والنطاقات، والـ options، والحُرّاس عبر `match true` |
| [Structs وEnums والمطابقة](ch06-04-by-example-structs-and-enums.md) | |

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `match` على enum بلا `else` مع نسيان متغير | يُصرَّف؛ القيمة غير المطابقة تنتج نتيجة غير معرّفة | غطِّ كل متغير أو أضف `else` |
| `match` على نوع جمع بلا `else` مع نسيان متغير | `` match must be exhaustive `` | أضف الفرع، أو `else` |
| `s.radius` خارج فرع `Circle` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | ضيّق أولاً بـ `match` أو `is` |
| تحويل `Color(2)` من int | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | استخدم `Color.from(2)` |
| `match` على option مقابل قيمة | `` only checks against none `` | فُكّها أولاً: `if v := x { ... }` |

## تمارين

1. موذج إشارة مرور كـ enum بدالة `next()`، واعمل match عليها.
2. عرّف `type Expr = int | string` واكتب `describe(e Expr) string`.
3. اكتب match على enum يحذف متغيراً، ثم أضف `else` واشرح الفرق.

## التالي

[الفصل 7: الوحدات والحزم](ch07-modules-and-packages.md)
