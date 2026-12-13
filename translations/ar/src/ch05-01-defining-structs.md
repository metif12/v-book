# تعريف Structs

الـ struct يجمع قيماً مترابطة تحت اسم واحد. إنه طريقة V لصنع نوع
جديد يحمل بيانات، وهو الشكل الذي يأخذه معظم بيانات البرنامج.
تغطي هذه الصفحة التعريف نفسه: الحقول، والحرفيات، والافتراضيات، وصيغة
التحديث، والسمات التي تغيّر كيفية بناء الـ struct أو تخطيطه.

## الأساسيات

التعريف يسرد الحقول كأزواج `name type`:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

يمكن أن يكون الحرفي موضعياً أيضاً - القيم تتبع ترتيب التعريف - والحرفي
الفارغ يملأ كل حقل محذوف بقيمته الافتراضية:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

الحرفيات الموضعية مضغوطة، لكنها تنكسر بصمت عند إعادة ترتيب حقل
أو إدخاله. استخدم الحقول المسمّاة لأي شيء أطول من زوج.

الحقول غير قابلة للتغيير افتراضياً، حتى عبر متغير `mut`. للإسناد إلى
حقل، يجب أن يُعرَّف الحقل نفسه تحت `mut:` (أو بـ `mut`
مضمّن)، ويجب أن يكون المتغير `mut`:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

## القيم الافتراضية

افتراضي الحقل يُكتب في التعريف ويُطبَّق كلما لم يضبط الحرفي
ذلك الحقل:

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

بلا افتراضي، يحصل الحقل على القيمة الصفرية لنوعه: `0`، و`false`، و`''`،
و`[]int{}` وهكذا. لهذا تُصرَّف `Point{}` رغم أنها لا تسمّي
أي حقل.

## الحقول المطلوبة

`@[required]` يزيل تلك الراحة: يجب ضبط الحقل في كل حرفي.

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## الحرفيات المتداخلة

الحقل الذي نوعه struct آخر يُملأ بحرفي آخر. اسم الحقل الداخلي
يُكتب على اليسار، والقيمة على اليمين:

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt` يحاذي أسماء الحقول في الحرفي، ولهذا تُظهر الأمثلة
النقطتين في عمود واحد.

## صيغة تحديث الـ struct

`...u` ينسخ كل حقل من `u` إلى الحرفي الجديد، ثم الحقول المذكورة
بعده تتجاوز ما تريد تغييره:

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

هذا بديل V عن وسائط الباني الاختيارية: الـ struct المصدر
يوفر الحقول المملة، وموقع الاستدعاء يسمّي فقط ما يتغير.

## وسائط struct الأخيرة

الـ struct المعلَّم `@[params]` يمكن تمريره كحرفي أخير يُحذف اسمه
وأقواسه:

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

دون `@[params]`، يحتاج الاستدعاء الأخير إلى حقل واحد على الأقل:
`make_button(text: '')`. هكذا تحصل V على وسائط مسمّاة واختيارية
دون إضافتها إلى اللغة.

## حرفيات المراجع والـ structs المجهولة

`&T{...}` يبني قيمة struct وينتج مرجعاً إليها؛ والوصول إلى الحقل
يبدو كما هو:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

لا يحتاج الـ struct إلى اسم عندما يُستخدم مرة واحدة، مثلاً كـ
معامل أو نوع حقل:

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

إنها مريحة للأشكال لمرة واحدة؛ وبمجرد أن يتكرر الشكل، أعطه
اسماً.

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

## التالي

[الدوال المرتبطة (Methods)](ch05-02-methods.md)
