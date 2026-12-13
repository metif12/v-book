# الفصل 10: التعميمات (Generics)

التعميمات تسمح بكتابة كود يعمل مع أي نوع. معامل النوع - الـ
`T` في `[T]` - يمثل نوعاً ملموساً يختاره المستدعي، فيخدم تعريف `Stack`
واحد `Stack[int]` و `Stack[string]` وكل نوع عنصر آخر
دون التخلي عن الأنواع الساكنة.

تحلّ V التعميمات وقت التصريف. لكل نوع تستخدمه، ينتج المصرِّف
نسخة ملموسة من الكود - فمخرجات C لبرنامج يستدعي
`max[int]` و `max[f64]` تحتوي دالتين منفصلتين، واحدة لكل نوع.

## الأساسيات

الدالة المعممة تعرّف معاملات نوعها بين أقواس مربعة:

```v
fn max[T](a T, b T) T {
    return if a > b { a } else { b }
}

fn main() {
    println(max(3, 7))
    println(max(3.14, 2.71))
    println(max('apple', 'pear'))
    println(max[int](3, 7))
}
```
```output
7
3.14
pear
7
```

`T` يُستنتج من الوسائط، فـ `max(3, 7)` هي `max[int]`. يمكنك أيضاً
تسمية النوع صراحةً: `max[int](3, 7)`.

## Structs معممة

يمكن للـ struct حمل معاملات نوع أيضاً، والدوال المرتبطة تكررها:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) pop() ?T {
    if s.items.len == 0 {
        return none
    }
    return s.items.pop()
}

fn main() {
    mut s := Stack[int]{}
    s.push(1)
    s.push(2)
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
}
```
```output
2
1
-1
```

يجب كتابة نوع العنصر في موقع البناء: `Stack{}` لا يستطيع
استنتاج `T` من لا شيء.

يمكن للـ struct أن يحمل عدة معاملات، والدالة المرتبطة تراها كلها:

```v
struct Pair[A, B] {
    first  A
    second B
}

fn (p Pair[A, B]) describe() string {
    return '${p.first} and ${p.second}'
}

fn main() {
    p := Pair[int, string]{first: 1, second: 'one'}
    println(p.describe())
}
```
```output
1 and one
```

## ماذا يستطيع معامل النوع أن يفعل

لا تملك V صيغة قيود: `fn sum[T: int]` خطأ بناء جملة. بدلاً من ذلك، `T`
يستطيع فعل ما تدعمه الأنواع التي تنشئه بها:

- المعاملات: `>` يعمل لـ `int` و `f64` و `string`، لذا `max[T]` يعمل
  لها. وstruct بلا `>` يفشل عند الإنشاء.
- الدوال المرتبطة: يمكن لدالة معممة استدعاء دالة مرتبطة على `T` إذا كان كل نوع
  تُستدعى به يملكها:

```v
struct User {
    name string
}

fn (u User) hello() string {
    return 'hi ${u.name}'
}

fn greet[T](x T) string {
    return x.hello()
}

fn main() {
    println(greet(User{name: 'V'}))
}
```
```output
hi V
```

- التحويلات والانعكاس: `T(0)` يحوّل حرفياً (للأنواع الرقمية)،
  و`T.name` اسم النوع وقت التصريف:

```v
fn sum[T](items []T) T {
    mut total := T(0)
    for item in items {
        total += item
    }
    return total
}

fn describe[T](x T) string {
    return '${T.name}: ${x}'
}

fn main() {
    println(sum([1, 2, 3]))
    println(sum([1.0, 2.0, 3.0]))
    println(describe(1))
    println(describe('hi'))
}
```
```output
6
6.0
int: 1
string: hi
```

- الفروع وقت التصريف: `$if T is int` يُحلّ لكل إنشاء:

```v
fn kind[T](x T) string {
    $if T is int {
        return 'int ${x}'
    } $else $if T is string {
        return 'string ${x}'
    } $else {
        return 'other'
    }
}

fn main() {
    println(kind(1))
    println(kind('hi'))
    println(kind(1.5))
}
```
```output
int 1
string hi
other
```

## التعمق أكثر

**الاستنتاج يعمل من الوسائط، لا من الطرف الأيسر.** `Stack{}` يفشل
بـ "could not infer generic type `T` in generic struct `Stack[T]`"؛ اكتب
`Stack[int]{}`.

**الدوال المعممة تتركّب.** يمكن لدالة أن تأخذ دالة أخرى، وتتدفق
معاملات النوع عبرها:

```v
fn map_items[T, U](items []T, f fn (T) U) []U {
    mut out := []U{cap: items.len}
    for item in items {
        out << f(item)
    }
    return out
}

fn main() {
    println(map_items([1, 2, 3], fn (x int) string { return 'n${x}' }))
}
```
```output
['n1', 'n2', 'n3']
```

**مساعدات الخرائط المعممة تحتاج معاملين.** نوع المفتاح ونوع القيمة
مستقلان:

```v
fn get_or[K, V](m map[K]V, key K, fallback V) V {
    return m[key] or { fallback }
}

fn main() {
    m := {
        'a': 1
        'b': 2
    }
    println(get_or(m, 'a', 0))
    println(get_or(m, 'z', 0))
}
```
```output
1
0
```

**الدوال المرتبطة يمكن أن تضيف معاملها الخاص.** `T` الخاصة بالمستقبل و
`U` الخاصة بالدالة منفصلتان:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) map[U](f fn (T) U) []U {
    mut out := []U{}
    for item in s.items {
        out << f(item)
    }
    return out
}

fn main() {
    mut s := Stack[int]{}
    s.push(2)
    s.push(3)
    println(s.map(fn (x int) string { return x.str() }))
}
```
```output
['2', '3']
```

**الـ structs المعممة يمكن أن تحمل options**، وهكذا تعبّر حاوية عن
خانة فارغة:

```v
struct Box[T] {
    value ?T
}

fn main() {
    b := Box[int]{}
    println(b.value or { -1 })
    c := Box[int]{value: 5}
    println(c.value or { -1 })
}
```
```output
-1
5
```

**توجد أشكال معممة أخرى**: الواجهات (`interface Speaker[T]`)، وأسماء أنواع الجمع
المستعارة (`type Value[T] = Foo | Bar`)، والأسماء المستعارة العادية (`type List[T] = []T`):

```v
type List[T] = []T

fn main() {
    x := List[int]([7, 8])
    println(x[0])
}
```
```output
7
```

**الانعكاس على struct معمم** متاح وقت التصريف:

```v
struct User {
    name string
    age  int
}

fn fields[T](x T) {
    $for field in T.fields {
        println(field.name)
    }
}

fn main() {
    fields(User{name: 'V', age: 3})
}
```
```output
name
age
```

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `Stack{}` | خطأ تصريف: could not infer generic type `T` | `Stack[int]{}` |
| `fn f[T: int]` | خطأ بناء جملة: unexpected token `:` | لا قيود في V؛ استخدم العمليات التي تحتاجها |
| `a > b` على struct `T` | خطأ تصريف عند الإنشاء | أعطِ النوع العملية، أو استخدم نوعاً آخر |
| استدعاء `x.hello()` على `T` بلا `hello()` | خطأ تصريف عند الإنشاء | مرّر فقط أنواعاً تنفّذها |
| نسيان النوع في حرفي struct | خطأ استنتاج | اكتب `Stack[int]{}` |

## مرجع

| الشكل | المعنى |
|---|---|
| `fn f[T](x T) T` | دالة معممة |
| `f[int](x)` | إنشاء صريح |
| `struct S[T] { }` | struct معمم |
| `S[int]{}` | أنشئه |
| `fn (s S[T]) m() T` | دالة مرتبطة على struct معمم |
| `fn (s S[T]) m[U](...)` | دالة مرتبطة بمعاملها الخاص |
| `interface I[T] { }` | واجهة معممة |
| `type L[T] = []T` | اسم مستعار معمم |
| `T(0)`, `sizeof(T)`, `T.name` | عمليات داخل الكود المعمم |
| `$if T is int { }` | فرع نوع وقت التصريف |
| `$for field in T.fields { }` | انعكاس حقول وقت التصريف |

## تمارين

1. اكتب `min[T]` واستدعها بقيم `int` و `f64` و `string`.
2. اكتب `Queue[T]` معممة بـ `push` و `pop() ?T`، واستنزفها حتى
   تعيد `none`.
3. اكتب `contains[T](items []T, x T) bool` باستخدام `==`. مع أي أنواع يمكن
   استدعاؤها، ولماذا؟
