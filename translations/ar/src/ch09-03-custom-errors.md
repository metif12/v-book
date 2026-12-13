# أخطاء مخصصة

نوع الخطأ في V هو الواجهة `IError`: أي شيء فيه `msg() string` و
`code() int` خطأ. يمكن لمكتبة أن تعيد خطأً منظّماً يحمل
بيانات بدلاً من جملة، ويستطيع المستدعي أن يقرر معنى فشل معين
دون مطابقة الرسالة.

## الأساسيات

أي نوع ينفّذ الدالتين هو خطأ:

```v
struct ValidationError {
    field   string
    message string
}

fn (e ValidationError) msg() string {
    return 'invalid ${e.field}: ${e.message}'
}

fn (e ValidationError) code() int {
    return 100
}

fn validate_age(age int) ! {
    if age < 0 {
        return ValidationError{
            field:   'age'
            message: 'must not be negative'
        }
    }
}

fn main() {
    validate_age(-1) or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
100: invalid age: must not be negative
```

الدالة التي قد تفشل تعيد result: `!` لنتيجة بلا قيمة نجاح،
أو `!T` لنتيجة تحمل قيمة.

## قراءة بيانات الخطأ

الخطأ المخصص قيمة struct عادية تعود من دالة `!`. ولأنه
struct، يستطيع المستدعي قراءة حقوله بعد فحص النوع:

```v
struct RangeError {
    value int
    max   int
}

fn (e RangeError) msg() string {
    return '${e.value} is above ${e.max}'
}

fn (e RangeError) code() int {
    return 422
}

fn check(n int) !int {
    if n > 10 {
        return RangeError{
            value: n
            max:   10
        }
    }
    return n
}

fn main() {
    check(12) or {
        if err is RangeError {
            println('bad value: ${err.value}, max ${err.max}')
        }
    }
}
```
```output
bad value: 12, max 10
```

`err is RangeError` يفحص النوع الديناميكي ويفكّ `err` إليه داخل
الفرع.

## المطابقة على نوع خطأ

`match` هو الإصدار متعدد الاتجاهات من `is`:

```v
struct NotFoundError {
    key string
}

fn (e NotFoundError) msg() string {
    return 'missing ${e.key}'
}

fn (e NotFoundError) code() int {
    return 300
}

struct LockedError {
    until i64
}

fn (e LockedError) msg() string {
    return 'locked until ${e.until}'
}

fn (e LockedError) code() int {
    return 301
}

fn lookup(k string) !string {
    if k == 'locked' {
        return LockedError{until: 5}
    }
    return NotFoundError{
        key: k
    }
}

fn main() {
    lookup('cache') or {
        match err {
            NotFoundError {
                println('missing ${err.key}')
            }
            LockedError {
                println('locked until ${err.until}')
            }
            else {
                println(err.msg())
            }
        }
    }
}
```
```output
missing cache
```

خلافاً لـ `match` على نوع جمع، لا يعرف المصرِّف كل أنواع الأخطاء التي
قد تعيدها الدالة - فـ `err` واجهة `IError`. و`match` بلا `else`
لا يفعل شيئاً بصمت لخطأ غير مطابق، لذا اكتب `else` دائماً:

```v
struct AError {
    x int
}

fn (e AError) msg() string {
    return 'A'
}

fn (e AError) code() int {
    return 1
}

struct BError {
    y string
}

fn (e BError) msg() string {
    return 'B'
}

fn (e BError) code() int {
    return 2
}

fn make(n int) !int {
    if n == 0 {
        return AError{x: 1}
    }
    return BError{y: 'b'}
}

fn main() {
    make(1) or {
        match err {
            AError {
                println('A ${err.x}')
            }
        }
        println('after match')
    }
}
```
```output
after match
```

لا يُطبع إلا `after match`: فـ `BError` لم يطابق أي فرع، ولم يُبلَّغ عن أي خطأ.

## تمرير خطأ مخصص

`or { return err }` يمرر الخطأ دون تغيير، بما فيه نوعه:

```v
struct MenuError {
    missing string
}

fn (e MenuError) msg() string {
    return 'no such dish: ${e.missing}'
}

fn (e MenuError) code() int {
    return 200
}

fn order(dish string) !string {
    if dish == 'pizza' {
        return 'one pizza'
    }
    return MenuError{
        missing: dish
    }
}

fn order_for_table(table string, dish string) !string {
    ordered := order(dish) or { return err }
    return 'table ${table}: ${ordered}'
}

fn main() {
    ok := order_for_table('4', 'pizza') or { 'failed' }
    bad := order_for_table('4', 'soup') or { err.msg() }
    println('${ok} / ${bad}')
}
```
```output
table 4: one pizza / no such dish: soup
```

## التعمق أكثر

**`code()` مطلوبة.** struct فيه `msg()` فقط ليس خطأً. تحويله
إلى `IError` يعطي رسالة دقيقة - "`M` doesn't implement method `code` of
interface `IError`" - بينما إعادته من دالة `!T` تقول فقط إنه
لا يمكن استخدامه كنوع النتيجة. تضمين struct `Error` الفارغ يوفّر
`code()` تساوي 0:

```v
struct ParseError {
    Error
    text string
}

fn (e ParseError) msg() string {
    return 'cannot parse "${e.text}"'
}

fn parse(s string) !int {
    if s == '' {
        return ParseError{text: s}
    }
    return s.int()
}

fn main() {
    parse('') or {
        println('${err.msg()} code=${err.code()}')
    }
}
```
```output
cannot parse "" code=0
```

**`str()` ليست `msg()`.** `IError.str()` يعيد الرسالة ويضيف
الرمز عندما يكون موجباً:

```v
struct QuotaError {
    used int
}

fn (e QuotaError) msg() string {
    return 'quota exceeded'
}

fn (e QuotaError) code() int {
    return 429
}

fn upload() !int {
    return QuotaError{
        used: 10
    }
}

fn main() {
    upload() or {
        println('msg: ${err.msg()}')
        println('str: ${err.str()}')
    }
}
```
```output
msg: quota exceeded
str: quota exceeded; code: 429
```

**`error()` يعيد `MessageError`، لا `Error` الفارغ.**
`error('plain')` رمزه 0، و`err is Error` خاطئة له:

```v
fn main() {
    e := error('plain')
    println(e.msg())
    println(e.code())
    println(e is Error)
}
```
```output
plain
0
false
```

**يمكن للخطأ أن يحمل enum.** يمكن اشتقاق الرمز من حقل، وهذا
يبقي الرمز الرقمي والبيانات المنظمة متزامنين:

```v
enum Stage {
    parse
    validate
}

struct PipelineError {
    stage Stage
    text  string
}

fn (e PipelineError) msg() string {
    return '${e.stage}: ${e.text}'
}

fn (e PipelineError) code() int {
    return int(e.stage) + 1
}

fn run(s string) !int {
    if s == '' {
        return PipelineError{
            stage: .parse
            text:  'empty input'
        }
    }
    return 1
}

fn main() {
    run('') or {
        println('${err.code()}: ${err.msg()}')
        if err is PipelineError {
            println('stage=${err.stage}')
        }
    }
}
```
```output
1: parse: empty input
stage=parse
```

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| struct فيه `msg()` فقط | خطأ تصريف: لا ينفّذ `code()` | أضف `code()`، أو ضمّن `Error` |
| `match err` بلا `else` | الأخطاء غير المطابقة تُتجاهل بصمت | أضف `else` دائماً |
| معاملة `err` كنوع ملموس | إنها `IError` | استخدم `err is T` أو `match` |
| تسطيح البيانات في `error('...')` | تضيع البنية | أعِد الـ struct |
| توقع أن `str()` تساوي `msg()` | `str()` تضيف الرمز | استخدم `msg()` |

## مرجع

| الشكل | المعنى |
|---|---|
| `IError` | واجهة الخطأ: `msg() string`، `code() int` |
| `error('message')` | `MessageError` برمز 0 |
| `error_with_code('message', code)` | `MessageError` برمز |
| `err.msg()`, `err.code()`, `err.str()` | رسالة الخطأ ورمزه وشكله المعروض |
| `err is T` | فحص نوع؛ `err` من نوع `T` داخل الفرع |
| `match err { T { } else { } }` | إرسال حسب نوع الخطأ |
| `struct E { Error }` | وراثة `code()` افتراضية |

## تمارين

1. اكتب `ConfigError` يحمل مسار ملف إعدادات غائب، و
   أعده من دالة `load_config(path string) !`.
2. اكتب `fn safe_div(a int, b int) ?int` وموقعَي استدعاء: واحد
   يمرر، وواحد يستبدل ببديل افتراضي.
3. حوّل دالة `!string` إلى `?string` ولاحظ ما يتغير في
   كل موقع استدعاء.
