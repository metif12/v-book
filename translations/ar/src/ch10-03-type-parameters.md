# Type Parameters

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
