# حلقه‌های compile-time

`$for` بدنه‌اش را به ازای هر آیتم منبعی که کامپایلر می‌داند یک بار باز می‌کند. دو منبع روزمره بخش‌های یک رشته زمان کامپایل و مقادیر یک enum هستند:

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

هر تکرار کد تولیدشده است: `segment` یک رشته ثابت در محدوده خودش است و `$if` برای هر کدام جداگانه تصمیم گرفته می‌شود.
## بازتاب زمان کامپایل

هر struct متادیتایی دارد که کامپایلر می‌تواند بخواند: نام‌ها و انواع فیلدهایش، و ویژگی‌های نوشته‌شده روی آن‌ها. `$for field in T.fields` آن متادیتا را می‌پیماید و `$if field.typ is ...` باریکش می‌کند.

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

`u.$(field.name)` دسترسی به فیلد با نامی در زمان کامپایل است. فقط بیرون درون‌یابی رشته کار می‌کند - اول آن را به یک متغیر محلی تخصیص دهید.

همان ماشین‌آلات کد اعتبارسنجی را یک بار برای هر فیلد می‌نویسد:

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

حلقه در زمان کامپایل ناپدید می‌شود: برنامه نهایی بررسی‌ها را برای سه فیلد بازشده دارد و هیچ چیز دیگری که در زمان اجرا به متادیتا نگاه کند.

انواع جمع واریانت‌هایشان را به همان شکل در معرض می‌گذارند:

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

متدها هم قابل بازتاب‌اند. `$method()` متدی را که حلقه همین حالا نگاهش می‌کند فراخوانی می‌کند:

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

