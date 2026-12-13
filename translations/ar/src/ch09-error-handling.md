# الفصل 9: معالجة الأخطاء

في معظم اللغات، الفشل استثناء: يفكّ المكدس وقد يهبط في أي مكان. أما في V
فالفشل قيمة، وعلى المستدعي التعامل معه. هناك شكلان:

- **Option** `?T` - إما `T` أو `none`. استخدمه عندما تكون الإجابة المفيدة الوحيدة
  "لا يوجد شيء".
- **Result** `!T` - إما `T` أو خطأ. استخدمه عندما يسوء شيء
  وقد يريد المستدعي معرفة السبب.

المصرِّف يتتبع الاثنين، فلا تستطيع استخدام قيمة استدعاء فاشل دون
معالجتها أو تمريرها. يغطي هذا الفصل النوعين، وبلوك `or`
الذي يعالجهما، وكيف تعرّف أنواع أخطائك. وأقسامه الثلاثة
تتعمق في كل جزء.

## الأساسيات

دالة option تعيد قيمة أو `none`:

```v
struct User {
    id   int
    name string
}

fn find_user(id int) ?User {
    if id == 0 {
        return none
    }
    return User{id: id, name: 'Alice'}
}

fn main() {
    user := find_user(0) or {
        println('User not found')
        return
    }
    println(user.name)
}
```
```output
User not found
```

ودالة result تعيد قيمة أو خطأ:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

## شكلان، فكرة واحدة

| | Option `?T` | Result `!T` |
|---|---|---|
| قيمة النجاح | الـ `T` | الـ `T` |
| قيمة الفشل | `none` | `IError` |
| مرّرها بـ | `?` | `!` |
| عالجها بـ | `or { }`، حارس `if` | `or { }`، حارس `if` |

صيغة المعالجة نفسها للاثنين. ما يختلف هو قيمة الفشل:
`none` لا تحمل معلومات، والخطأ يحمل رسالة ورمزاً.

## معالجة فشل

`or { }` هو العمل الأساسي. البلوك يعمل فقط عند الفشل، وتعبيره الأخير
هو القيمة البديلة:

```v
import strconv

fn parse(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    println(parse('7') or { 0 })
    println(parse('x') or { -1 })
    x := parse('8') or { panic(err) }
    println(x)
}
```
```output
7
-1
8
```

يمكن للبلوك أيضاً مغادرة الدالة بدلاً من إنتاج قيمة:

- `or { return }` - استسلم، في دالة بلا قيمة إرجاع.
- `or { return none }` - حوّل الفشل إلى `none`، في دالة `?T`.
- `or { return err }` - مرّر الفشل دون تغيير، في دالة `!T`.
- `or { panic(err) }` - أجهض، عندما لا يكون الفشل قابلاً للاسترداد.

حارس `if` يفكّ عند النجاح ويمنح الفشل فرعه الخاص:

```v
import strconv

fn main() {
    if n := strconv.atoi('42') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
    if n := strconv.atoi('4x') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 42
bad: strconv.atoi: parsing "4x": invalid radix 10 character
```

## التمرير

داخل دالة option، `?` بعد استدعاء يعيد `none` إلى الأعلى. وداخل
دالة result، `!` يعيد الخطأ إلى الأعلى:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

```v
import strconv

fn double(s string) !int {
    n := strconv.atoi(s)!
    return n * 2
}

fn main() {
    println(double('21') or { -1 })
    println(double('x') or { -1 })
}
```
```output
42
-1
```

`?` يمرر option فقط و`!` يمرر result فقط. يتحقق المصرِّف
من أن المستدعي يعيد النوع المطابق.

## التعمق أكثر

- **لـ `err` نطاق.** إنها موجودة فقط داخل بلوك `or` أو فرع `else`
  في حارس `if`. وهي `IError`، فيها `msg()` و `code()`.
- **`main` لا تستطيع الفشل.** `fn main() !` خطأ تصريف ("function `main`
  cannot return values")، فعالج النتيجة داخل `main`.
- **الـ Options ليست قيماً منطقية.** `if x` حيث `x` من نوع `?int` خطأ تصريف؛
  استخدم `if x != none`، أو حارس `if`، أو `or`.
- **`match` لا يفكّ.** في `match opt { none { } else { } }` يظل فرع
  `else` يحمل option، لا القيمة.
- **القنوات يمكن أن تحمل فشلاً.** `ch.close(error('producer stopped'))`
  يجعل `<-ch or { }` تعرّض ذلك الخطأ كـ `err` بعد استنزاف المخزن.

الفشل الذي لا تستطيع معالجته خطأ مبرمج، و`panic` الأداة الصحيحة
له: حالة مستحيلة، أو ثابت مكسور. أعِد خطأً لكل ما يستطيع المستدعي
استرداده بشكل معقول: ملف غائب، مدخل سيئ، طلب فاشل. إدخال/إخراج المكتبة
القياسية يعيد أخطاء؛ احتفظ بـ `panic` للحالات التي يجب ألا تحدث.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `x := f()` عندما تعيد `f` النوع `!T` أو `?T` | خطأ تصريف: يجب أن يكون للاستدعاء بلوك `or` أو `!`/`?` | أضف `or { ... }` أو مرّره |
| إسقاط نتيجة كعبارة | تحذير: يجب أن يكون لها بلوك `or` أو `!` | عالجها |
| `if x` حيث `x` من نوع `?int` | خطأ تصريف: نوع غير منطقي `?int` مستخدم كشرط if | `if x != none`، أو حارس `if` |
| `or { none }` | خطأ تصريف: يجب أن يقدّم بلوك `or` قيمة من النوع `T` | `or { return none }` |
| `r()?` على Result | خطأ إهمال: تمرير Result كأنه Option | استخدم `r()!` |
| `o()!` على Option | خطأ تصريف: لتمرير Result، يجب أن يعيد الاستدعاء Result | استخدم `o()?` أو `or` |
| `fn main() !` | خطأ تصريف: `main` cannot return values | عالج الخطأ داخل `main` |
| استخدام `err` خارج `or`/`else` | اسم غير معرّف | انقل الكود إلى البلوك |

## مرجع

| الشكل | المعنى |
|---|---|
| `?T` | Option: `T` أو `none` |
| `!T` | Result: `T` أو `IError` |
| `!` | Result بلا قيمة نجاح |
| `none` | غياب قيمة |
| `error('message')` | قيمة خطأ برسالة |
| `error_with_code('message', code)` | قيمة خطأ برسالة ورمز |
| `x or { fallback }` | فُكّها، أو شغّل البلوك |
| `x?` | مرّر `none` (المستدعي يعيد `?T`) |
| `x!` | مرّر الخطأ (المستدعي يعيد `!T`) |
| `if x := f() { } else { }` | فُكّها في فرع النجاح |
| `if x != none { }` | افحص option، مفكوكة داخل الفرع |
| `err` | الفشل داخل `or`/`else` |
| `err.msg()`, `err.code()` | رسالة الخطأ ورمزه |

## تمارين

1. اكتب `half(n int) ?int` تعيد `none` لـ `n` الفردي. استدعها مرة
   بـ `or { 0 }` ومرة بـ `or { return }`.
2. اكتب `read_text(path string) !string` حول `os.read_file`. استدعها
   بـ `or { panic(err) }` وببنص بديل.
3. استدعِ دالة `!int` من داخل دالة `?int`. اقرأ خطأ المصرِّف،
   ثم أصلحه بـ `or { return none }`.

بقية هذا الفصل تغطي كل قطعة بدورها:
[نوع الخيار (Option)](ch09-01-option-type.md)، و[نوع النتيجة (Result)](ch09-02-result-type.md)،
و[أخطاء مخصصة](ch09-03-custom-errors.md).
