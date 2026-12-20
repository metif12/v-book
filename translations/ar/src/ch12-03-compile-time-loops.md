# حلقات وقت الترجمة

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
## الانعكاس وقت التصريف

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

