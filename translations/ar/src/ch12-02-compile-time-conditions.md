# شروط وقت الترجمة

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
## `$if` في الكود المعمم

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

## قراءة قيم `-d` بـ `$d`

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

