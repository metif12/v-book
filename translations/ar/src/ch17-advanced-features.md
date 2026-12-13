# الفصل 17: الميزات المتقدمة

معظم V كود عادي: قيم، ودوال، وتحكم في التدفق. هذا الفصل عن الطبقة
فوق ذلك - أجزاء اللغة التي تعمل بينما البرنامج ما زال يُصرَّف. السمات تخبر المصرِّف
بشيء عن تعريف، و`$if` و `$for` تقرران ما سيحتويه البرنامج، والتحميل الزائد
للمعاملات والانعكاس وقت التصريف يتيحان لنوع أن يصف نفسه. عند استخدامها جيداً،
تزيل التكرار ولا تكلف شيئاً وقت التشغيل.

## الأساسيات

### السمات

السمة تعليمة للمصرِّف تُكتب `@[...]` مباشرة قبل
تعريف. تنطبق على ذلك التعريف فقط، ويمكن دمج عدة سمات بـ `;`.

`@[deprecated]` يعلّم عنصراً بأنه قديم. يحذّر المصرِّف في كل مكان يُستخدم فيه
ما زال، والوسيط يضيف السبب:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

التحذيرات رسائل وقت تصريف على stderr - والبرنامج ما زال يعمل.

`@[inline]` يطلب من مصرِّف C لصق دالة صغيرة في مواقع استدعائها،
مما يزيل تكلفة الاستدعاء على حساب ملف تنفيذي أكبر:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` يعلّم دالة بأنها تفعل أشياء خطرة. يُحذَّر المستدعون
ما لم يستدعوها داخل بلوك `unsafe`:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```

### الشروط وقت التصريف: `$if`

`$if` هو `if` يقيّمها المصرِّف ويزيلها. الفرع الذي
يكون خاطئاً لا يُصرَّف أبداً، فيمكن أن يحتوي حتى على كود موجود فقط على
منصة أخرى.

```v
fn main() {
    $if debug {
        println('debug build')
    } $else {
        println('release build')
    }
    $if custom ? {
        println('custom flag set')
    } $else {
        println('no custom flag')
    }
}
```
```output
release build
no custom flag
```

`debug` هو العلم الذي يضبطه `v -g`. و`custom ?` علم خاص بك: `?` تعني
"هل مُرِّر `-d custom`؟"، فـ `v -d custom run main.v` يقلب ذلك الفرع. الشكل
نفسه يعمل للأعلام المدمجة - `$if windows`، `$if x64`،
`$if prealloc`، `$if ownership` - والقائمة الكاملة في قسم المرجع.

### حلقات وقت التصريف: `$for`

`$for` يفرد جسمه مرة لكل عنصر من مصدر يعرفه المصرِّف. مصدران
يوميان هما مقاطع نص وقت التصريف وقيم enum:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

كل تكرار كود مولَّد: `segment` نص حرفي في نطاقه الخاص،
و`$if` يُقرَّر لكل واحد على حدة.

## التعمق أكثر

### `$if` في الكود المعمم

داخل دالة معممة يكون معامل النوع `T` معروفاً وقت التصريف، فـ
`$if T is ...` يتيح لدالة واحدة أن يكون لها جسم مختلف لكل نوع - بلا واجهة،
وبلا فحص نوع وقت التشغيل:

```v
fn describe[T](value T) string {
    $if T is int {
        return 'int: ${value}'
    } $else $if T is string {
        return 'string: ${value}'
    } $else {
        return 'other: ${value}'
    }
}

fn main() {
    println(describe(42))
    println(describe('hi'))
    println(describe(1.5))
}
```
```output
int: 42
string: hi
other: 1.5
```

### قراءة قيم `-d` بـ `$d`

يمكن لعلم `-d` أن يحمل قيمة، و`$d('name', default)` يقرؤها وقت التصريف.
النوع يتبع الافتراضي:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` يطبع `level = 3`؛ وبدون العلم يُستخدم الافتراضي.

### سمات تعتمد على البناء

`@[if condition]` يصرّف تعريفاً فقط عندما يتحقق الشرط، وهكذا يوجد مساعد
خاص بالتصحيح في بناءات التصحيح ويختفي في بناءات الإصدار:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

الدوال التي لا تعيد شيئاً فقط يمكن أن تحمل `@[if]`، لأن المستدعي لا يستطيع
استخدام قيمة قد لا تكون موجودة.

### الانعكاس وقت التصريف

كل struct يحمل بيانات وصفية يستطيع المصرِّف قراءتها: أسماء حقوله وأنواعها،
والسمات المكتوبة عليها. `$for field in T.fields` يمشي على تلك
البيانات، و`$if field.typ is ...` يضيّقها.

```v
struct User {
    id    int    @[json: 'userId'; required]
    name  string
    email string
}

fn main() {
    u := User{id: 1, name: 'Alice', email: 'alice@example.com'}
    $for field in User.fields {
        $if field.typ is string {
            value := u.$(field.name)
            println('${field.name} = ${value}')
        }
        for attr in field.attrs {
            println('  ${field.name} attr: ${attr}')
        }
    }
}
```
```output
id attr: json: 'userId'
  id attr: required
name = Alice
email = alice@example.com
```

`u.$(field.name)` وصول إلى حقل باسم وقت التصريف. يعمل فقط خارج
استيفاء النصوص - أسنده إلى متغير محلي أولاً.

الآلية نفسها تكتب كود تحقق مرة واحدة لكل حقل:

```v
struct Config {
    host    string
    port    int
    timeout f64
}

fn validate_config(c Config) ! {
    $for field in Config.fields {
        $if field.typ is string {
            if c.$(field.name).len == 0 {
                return error('${field.name} must not be empty')
            }
        } $else $if field.typ is int {
            if c.$(field.name) <= 0 {
                return error('${field.name} must be positive')
            }
        }
    }
}

fn main() {
    cfg := Config{
        host: 'localhost'
        port: 8080
        timeout: 30.0
    }
    validate_config(cfg) or {
        println('Config invalid: ${err}')
        return
    }
    println('Config is valid')
}
```
```output
Config is valid
```

الحلقة تختفي وقت التصريف: البرنامج النهائي يحتوي الفحوص مفروضة
على الحقول الثلاثة، ولا شيء ينظر إلى البيانات الوصفية وقت التشغيل.

أنواع الجمع تعرض متغيراتها بالطريقة نفسها:

```v
type Value = int | string

fn main() {
    $for v in Value.variants {
        $if v.typ is int {
            println('int variant')
        } $else {
            println('string variant')
        }
    }
}
```
```output
int variant
string variant
```

الدوال المرتبطة يمكن أن تُعكس أيضاً. `$method()` يستدعي الدالة التي تنظر إليها
الحلقة حالياً:

```v
struct Calc {}

fn (c Calc) double(n int) int {
    return n * 2
}

fn (c Calc) triple(n int) int {
    return n * 3
}

fn main() {
    c := Calc{}
    $for m in Calc.methods {
        $if m.return_type is int {
            result := c.$method(5)
            println('${m.name}: ${result}')
        }
    }
}
```
```output
double: 10
triple: 15
```

### تحميل زائد للمعاملات (Operator Overloading)

V محافظة عمداً بشأن التحميل الزائد للمعاملات، لكنها تسمح به لقائمة قصيرة
من المعاملات على الأنواع المعرّفة من المستخدم. المعامل دالة اسمها
هو المعامل:

```v
struct Vec2 {
    x int
    y int
}

fn (a Vec2) + (b Vec2) Vec2 {
    return Vec2{x: a.x + b.x, y: a.y + b.y}
}

fn (a Vec2) - (b Vec2) Vec2 {
    return Vec2{x: a.x - b.x, y: a.y - b.y}
}

fn (a Vec2) * (b Vec2) Vec2 {
    return Vec2{x: a.x * b.x, y: a.y * b.y}
}

fn (a Vec2) str() string {
    return '(${a.x}, ${a.y})'
}

fn main() {
    a := Vec2{x: 10, y: 20}
    b := Vec2{x: 2, y: 4}
    println(a + b)
    println(a - b)
    println(a * b)
    mut c := a
    c += b
    println(c)
}
```
```output
(12, 24)
(8, 16)
(20, 80)
(12, 24)
```

تعريف `+` يولّد `+=` أيضاً، وتعريف `==` و `<` يولّد `!=`
و `>` و `<=` و `>=` - ولهذا لا يمكن كتابة الأربعة الأخيرة بنفسك:

```v
struct Version {
    major int
    minor int
}

fn (a Version) == (b Version) bool {
    return a.major == b.major && a.minor == b.minor
}

fn (a Version) < (b Version) bool {
    if a.major != b.major {
        return a.major < b.major
    }
    return a.minor < b.minor
}

fn main() {
    a := Version{major: 1, minor: 2}
    b := Version{major: 2, minor: 0}
    println(a == b)
    println(a != b)
    println(a < b)
    println(a > b)
    println(a <= b)
    println(a >= b)
}
```
```output
false
true
true
false
true
false
```

الفهرسة تُحمَّل زائداً بـ `[]`، والإسناد عبر فهرس بـ `[]=`:

```v
struct Grid {
mut:
    data [][]int
}

fn (g Grid) [] (row int) []int {
    return g.data[row]
}

fn (mut g Grid) []= (row int, value []int) {
    g.data[row] = value
}

fn main() {
    mut g := Grid{
        data: [[1, 2, 3], [4, 5, 6]]
    }
    println(g[1])
    g[0] = [7, 8, 9]
    println(g[0])
}
```
```output
[4, 5, 6]
[7, 8, 9]
```

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `@[if debug]` على دالة تعيد قيمة | خطأ تصريف: only functions that do NOT return values can have `@[if debug]` tags | أعِد عبر معامل، أو انقل `$if` إلى الجسم |
| `$for x in some_array` | الجسم لا يعمل أبداً بصمت - `$for` ليست حلقة وقت تشغيل | استخدم `for` عادية للمصفوفات |
| `println('${u.$(field.name)}')` | خطأ تحليل: unexpected token `${`, expecting name | اقرأها في متغير محلي: `value := u.$(field.name)` |
| تعريف `>` أو `!=` | خطأ تصريف: they are auto generated from `==` and `<` | عرّف `==` و `<` بدلاً من ذلك |
| استدعاء دالة `@[unsafe]` خارج `unsafe` | تحذير: must be called from an `unsafe` block | غلّف الاستدعاء في `unsafe { }` |
| `$if sizeof(int) == 1` | خطأ تصريف: cannot evaluate the condition at compile time | استخدم `if` وقت التشغيل، أو `$compile_error` داخل `$if` مدعوم |

## مرجع

### السمات

| السمة | التأثير |
|---|---|
| `@[deprecated]` | حذّر حيث يُستخدم التعريف |
| `@[deprecated: 'reason']` | الشيء نفسه، مع السبب في التحذير |
| `@[inline]` / `@[noinline]` | اطلب من مصرِّف C تضمين دالة (أو عدم تضمينها) |
| `@[unsafe]` | علّم دالة غير آمنة؛ يُحذَّر المستدعون خارج `unsafe` |
| `@[if flag]` | صرّف التعريف فقط عندما يتحقق `flag`؛ يجب ألا تعيد الدوال شيئاً |
| `@[direct_array_access]` | ثق بفهارس المصفوفة في الدالة، متجاوزاً فحوص الحدود |
| `@[heap]` | خصص الـ struct على الكومة دائماً (راجع [الفصل 18](ch18-memory-management.md)) |
| `@[packed]` | احزم حقول الـ struct بلا حشو (راجع [الفصل 18](ch18-memory-management.md)) |

### أشكال وقت التصريف

| الشكل | المعنى |
|---|---|
| `$if cond { } $else { }` | صرّف الفرع المطابق فقط |
| `$if flag ? { }` | فرّع على `-d flag` |
| `$if cond { a } $else { b }` | الشيء نفسه، كتعبير |
| `$for field in T.fields` | افرد على حقول struct |
| `$for e in T.values` | افرد على قيم enum |
| `$for v in T.variants` | افرد على متغيرات نوع جمع |
| `$for m in T.methods` | افرد على الدوال المرتبطة |
| `$for a in T.attributes` | افرد على سمات التعريف |
| `$for part in 'a/b'.split('/')` | افرد على تقسيم نص وقت التصريف |
| `$d('name', default)` | اقرأ قيمة `-d name=value` |
| `$(field.name)` | وصل إلى حقل باسمه المعكوس |
| `$method(args)` | استدعِ دالة باسمها المعكوس |
| `$embed_file(path)` | ضمّن ملفاً في الملف التنفيذي وقت التصريف |
| `$compile_error('msg')` / `$compile_warn('msg')` | أوقف / حذّر التصريف |

### شروط `$if`

| الشرط | يتحقق عندما |
|---|---|
| `windows`, `linux`, `macos` | البناء لذلك النظام |
| `x64` | البناء لهدف 64-بت |
| `debug` | بُني بـ `-g` |
| `test` | بُني بـ `v test` |
| `prealloc` | بُني بـ `-prealloc` |
| `autofree` | بُني بـ `-autofree` |
| `ownership` | بُني بـ `-ownership` |
| `gcboehm` | باستخدام جامع Boehm |
| `vgc` | باستخدام جامع V الخاص |
| `myflag ?` | بُني بـ `-d myflag` |

### معاملات يمكنك تحميلها زائداً

| المعامل | صيغة الدالة | ملاحظات |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | الإسناد المركّب يُولَّد |
| `< ==` | `fn (a T) < (b T) bool` | يولّد `> <= >=` و `!=` |
| `[]` | `fn (a T) [] (i int) E` | قراءة فهرس |
| `[]=` | `fn (mut a T) []= (i int, v E)` | كتابة فهرس |

## تمارين

1. اكتب غلافاً `@[deprecated: 'use area2']` حول دالة، استدعِه، واقرأ التحذير.
2. اكتب `fn sum[T](values []T) T` لا تُصرَّف إلا لأنواع `T` الرقمية باستخدام `$if T is int { ... } $else $if T is f64 { ... }`.
3. أضف دالة `validate` تستخدم `$for field in Config.fields` لرفض النصوص الفارغة، وسمة `@[json: 'name']` على حقل واحد تطبعها الحلقة.

## التالي

[الفصل 18: إدارة الذاكرة](ch18-memory-management.md)
