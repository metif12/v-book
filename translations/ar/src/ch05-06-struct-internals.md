# Struct Internals

## الطباعة والمقارنة

`println` يطبع struct حقلاً بحقل، واثنان من structs من النوع نفسه
يُقارنان بـ `==`:

```v
struct Point {
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    b := Point{x: 1, y: 2}
    println(a)
    println(a == b)
    println(a == Point{x: 1, y: 3})
}
```
```output
Point{
    x: 1
    y: 2
}
true
false
```

الـ struct الذي له دالة `str()` يُطبع عبرها بدلاً من ذلك - راجع
[الدوال المرتبطة (Methods)](ch05-02-methods.md).

## التعمق أكثر

### إسناد struct ينسخ الحقول، لا البيانات خلفها

الـ structs أنواع قيمة: `b := a` ينسخ كل حقل. للحقول العددية ذلك
نسخ كامل، لكن حقول المصفوفات والخرائط والنصوص رؤوس تشير إلى
بيانات مشتركة، فالنسخة تعيد استخدام المخزن نفسه:

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
    println(h2.inner.n)
    println(h2.items)
}
```
```output
1
[99, 2]
99
[99, 2]
```

يبقى `h.inner.n` يساوي `1`، لكن `h.items` يتغير أيضاً. استنسخ حقل المصفوفة عندما
يجب أن تكون النسخة مستقلة: `h2.items = h.items.clone()`.

### التخطيط والسمات

حقول الـ struct تُحشى للمحاذاة، وهذا عادةً ما تريده و
أحياناً ما يجب تجنبه عندما يعبر الـ struct إلى C:

```v
@[packed]
struct Packed {
    a u8
    b u32
}

struct Unpacked {
    a u8
    b u32
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Unpacked))
}
```
```output
5
8
```

`@[packed]` يزيل الحشو (`5` بايتات بدلاً من `8` هنا). استخدمه لـ
الصيغ الثنائية والتفاعل مع C، حيث التخطيط جزء من العقد.

الحقل ذو البايت الواحد يُكتب `u8`: فـ `byte` ليس نوعاً في V الحالية، لذا
`b byte` يفشل بخطأ نوع غير معروف.

يمكن أن يكون اسم الحقل كلمة مفتاحية مثل `type` - فهي مقبولة في موضع
الحقل:

```v
struct Employee {
    type string
    name string
}

fn main() {
    e := Employee{
        type: 'FTE'
        name: 'John'
    }
    println(e.type)
}
```
```output
FTE
```

### `@[noinit]`

`@[noinit]` على struct يمنع كل حرفي من خارج وحدته، فتصبح
الطريقة الوحيدة للحصول على قيمة دالة مصنع. هكذا تفرض مكتبة
ثابتاً (invariant) أثناء البناء:

```v ignore
// in module sample
@[noinit]
pub struct Info {
pub:
    data string
}

pub fn new_info(data string) Info {
    return Info{data: data}
}

// in another module
import sample

fn main() {
    // info := sample.Info{data: 'x'} // error: declared with @[noinit]
    info := sample.new_info('x')
    println(info.data)
}
```

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `p.x = 5` على حقل معرّف `x int` | `` field `x` of struct `Point` is immutable `` | عرّف الحقل تحت `mut:` والمتغير `mut` |
| نسيان حقل معلّم `@[required]` | `` field `Request.id` must be initialized `` | اضبطه في الحرفي |
| حرفي موضعي بعد إعادة ترتيب الحقول | القيم تهبط في الحقول الخطأ، أو خطأ نوع | استخدم الحقول المسمّاة |
| توقع أن نسخ struct ينسخ المصفوفات عميقاً | النسختان تشاركان مخزن المصفوفة | استنسخ الحقل صراحةً |
| استدعاء دالة `@[params]` بلا حقول | يعمل فقط مع `@[params]`؛ وإلا `` expected 1 argument, but got 0 `` | أضف السمة أو مرّر حقلاً واحداً |
| افتراض أن `@[packed]` مجاني | التخطيط هو أحجام الحقول بالضبط، بلا حشو محاذاة | استخدمه فقط للبيانات الحساسة للتخطيط |

## مرجع

| الشكل | المعنى |
|---|---|
| `T{field: value}` | حرفي مسمّى |
| `T{value1, value2}` | حرفي موضعي، بترتيب التعريف |
| `T{}` | كل حقل مضبوط على افتراضي أو قيمته الصفرية |
| `&T{...}` | مرجع إلى قيمة struct؛ التعبير من نوع `&T` |
| `...other` | انسخ كل حقل من `other`، ثم تجاوز |
| `@[required]` | يجب ضبط الحقل في كل حرفي |
| `@[params]` | يمكن حذف وسيط struct الأخير |
| `@[noinit]` | لا حرفيات خارج الوحدة المعرِّفة |
| `@[packed]` | لا حشو بين الحقول |
| `struct { ... }` | نوع struct مجهول |

## تمارين

1. موذج مستطيلاً بحقل `width` و`height`، أعطه افتراضياً `1`، واطبع نسختين تختلفان في حقل واحد.
2. اكتب `fn birthday(u User) User` بصيغة التحديث، ثم اطبع المستخدم القديم والجديد.
3. علّم حفلاً بـ `@[required]`، تأكد أن الحرفي الفارغ يفشل، ثم ابنِ حرفياً صالحاً.

## Next

[الفصل 6: Enums وأنواع الجمع](ch06-enums-and-sum-types.md)
