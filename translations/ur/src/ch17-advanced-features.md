# باب ۱۷: جدید خصوصیات

V کا زیادہ تر حصہ عام کوڈ ہے: قدریں، فنکشنز، کنٹرول فلو۔ یہ باب اس کے اوپر کی تہہ کے بارے میں
ہے - زبان کے وہ حصے جو پروگرام ابھی کمپائل ہو رہا ہوتے وقت چلتے ہیں۔ ایٹریبیوٹس کمپائلر کو کسی
اعلان کے بارے میں کچھ بتاتے ہیں، `$if` اور `$for` طے کرتے ہیں کہ پروگرام میں کیا ہوگا، اور آپریٹر
اوور لوڈنگ اور کمپائل ٹائم ریفلیکشن کسی ٹائپ کو اپنا بیان کرنے دیتے ہیں۔ اچھی طرح استعمال ہوں تو
یہ دہرائی ہٹاتے ہیں اور رن ٹائم پر کچھ خرچ نہیں کرتے۔

## بنیادی باتیں

### ایٹریبیوٹس

ایٹریبیوٹ کمپائلر کی ہدایت ہے جو اعلان سے فوراً پہلے `@[...]` میں لکھی جاتی ہے۔ یہ
صرف اسی اعلان پر لاگو ہوتی ہے، اور کئی کو `;` سے ملایا جا سکتا ہے۔

`@[deprecated]` کسی چیز کو پرانا نشان زد کرتا ہے۔ کمپائلر جہاں بھی یہ اب بھی استعمال ہو وارننگ دیتا ہے،
اور دلیل وجہ بھی شامل کر دیتی ہے:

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

وارننگز stderr پر کمپائل ٹائم پیغامات ہیں - پروگرام پھر بھی چلتا ہے۔

`@[inline]` C کمپائلر سے کہتا ہے کہ چھوٹے فنکشن کو اس کی کال سائٹس پر پیسٹ کر دے،
جس سے کال کا اوور ہیڈ ختم ہو جاتا ہے مگر بائنری بڑی ہو جاتی ہے:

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

`@[unsafe]` فنکشن کو خطرناک کام کرنے والا نشان زد کرتا ہے۔ کالرز کو وارننگ دی جاتی ہے
جب تک وہ اسے `unsafe` بلاک کے اندر نہ بلائیں:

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

### کمپائل ٹائم شرائط: `$if`

`$if` ایسا `if` ہے جسے کمپائلر جانچ کر ہٹا دیتا ہے۔ جو شاخ غلط ہے وہ
بالکل کمپائل نہیں ہوتی، اس لیے اس میں ایسا کوڈ بھی ہو سکتا ہے جو صرف
کسی اور پلیٹ فارم پر موجود ہو۔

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

`debug` وہ فلیگ ہے جو `v -g` سیٹ کرتا ہے۔ `custom ?` آپ کا اپنا فلیگ ہے: `?` کا مطلب
"کیا `-d custom` دیا گیا؟"، اس لیے `v -d custom run main.v` وہ شاخ بدل دیتا ہے۔ یہی شکل
بلٹ اِن فلیگز کے لیے بھی چلتی ہے - `$if windows`، `$if x64`،
`$if prealloc`، `$if ownership` - اور مکمل فہرست حوالہ جاتی حصے میں ہے۔

### کمپائل ٹائم لوپس: `$for`

`$for` اپنے باڈی کو اس ذریعے کے ہر آئٹم کے لیے ایک ایک بار کھول دیتا ہے جو کمپائلر جانتا ہے۔ دو
روزمرہ ذرائع کمپائل ٹائم اسٹرنگ کے سیگمنٹس اور enum کی قدریں ہیں:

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

ہر تکرار پیدا شدہ کوڈ ہے: `segment` اپنے اسکوپ میں ایک اسٹرنگ لٹرل ہے، اور `$if` ہر ایک کے لیے الگ طے ہوتا ہے۔

## گہرا جائزہ

### جنرک کوڈ میں `$if`

جنرک فنکشن کے اندر ٹائپ پیرامیٹر `T` کمپائل ٹائم پر معلوم ہے، اس لیے
`$if T is ...` ایک ہی فنکشن کو ہر ٹائپ کے لیے مختلف باڈی دینے دیتا ہے - کوئی انٹرفیس نہیں،
کوئی رن ٹائم ٹائپ جانچ نہیں:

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

### `$d` سے `-d` قدریں پڑھنا

`-d` فلیگ کوئی قدر اٹھا سکتا ہے، اور `$d('name', default)` اسے کمپائل
ٹائم پر پڑھتا ہے۔ ٹائپ ڈیفالٹ کی پیروی کرتی ہے:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v`، `level = 3` پرنٹ کرتا ہے؛ فلیگ کے بغیر ڈیفالٹ
استعمال ہوتا ہے۔

### بلڈ پر منحصر ایٹریبیوٹس

`@[if condition]` اعلان صرف اسی وقت کمپائل کرتا ہے جب شرط پوری ہو، اسی طرح
صرف ڈیبگ بلڈ میں موجود مددگار ریلیز بلڈز میں غائب ہو جاتا ہے:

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

صرف وہ فنکشن `@[if]` اٹھا سکتے ہیں جو کچھ واپس نہ کریں، کیونکہ کالر ایسی قدر استعمال نہیں کر سکتا جو شاید موجود ہی نہ ہو۔

### کمپائل ٹائم ریفلیکشن

ہر struct میٹا ڈیٹا رکھتا ہے جو کمپائلر پڑھ سکتا ہے: اس کی فیلڈز کے نام اور ٹائپس،
اور ان پر لکھے گئے ایٹریبیوٹس۔ `$for field in T.fields` اس میٹا ڈیٹا پر چلتا ہے، اور
`$if field.typ is ...` اسے تنگ کرتا ہے۔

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

`u.$(field.name)` کمپائل ٹائم نام سے فیلڈ رسائی ہے۔ یہ صرف اسٹرنگ انٹرپولیشن سے باہر
چلتی ہے - پہلے اسے کسی مقامی متغیر میں رکھیں۔

یہی مشینری ہر فیلڈ کے لیے ایک بار تصدیقی کوڈ لکھ دیتی ہے:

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

لوپ کمپائل ٹائم پر غائب ہو جاتا ہے: تیار پروگرام میں تین فیلڈز کے لیے کھلی ہوئی جانچیں ہوتی ہیں، اور رن ٹائم پر میٹا ڈیٹا دیکھنے والا کچھ نہیں۔

سم ٹائپس اسی طرح اپنے ویریئنٹس ظاہر کرتی ہیں:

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

میتھڈز پر بھی ریفلیکشن ہو سکتی ہے۔ `$method()` وہ میتھڈ بلاتا ہے جسے لوپ
اس وقت دیکھ رہا ہے:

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

### آپریٹر اوور لوڈنگ

V آپریٹر اوور لوڈنگ کے بارے میں جان بوجھ کر قدامت پسند ہے، لیکن صارف کی بنائی ٹائپس پر
مختصر فہرست آپریٹرز کے لیے اجازت دیتا ہے۔ آپریٹر وہ میتھڈ ہے جس کا نام آپریٹر ہے:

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

`+` تعریف کرنا `+=` بھی پیدا کرتا ہے، اور `==` اور `<` تعریف کرنا `!=`،
`>`، `<=` اور `>=` پیدا کرتا ہے - اسی لیے وہ چار خود نہیں لکھے جا سکتے:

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

انڈیکسنگ `[]` سے اوور لوڈ ہوتی ہے، اور انڈیکس کے ذریعے اسمائنمنٹ `[]=` سے:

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

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| قدر واپس کرنے والے فنکشن پر `@[if debug]` | کمپائل خرابی: only functions that do NOT return values can have `@[if debug]` tags | پیرامیٹر سے واپس کریں، یا `$if` کو باڈی میں لے جائیں |
| `$for x in some_array` | باڈی خاموشی سے کبھی نہیں چلتی - `$for` رن ٹائم لوپ نہیں | ارےز کے لیے عام `for` استعمال کریں |
| `println('${u.$(field.name)}')` | پارس خرابی: unexpected token `${`, expecting name | اسے مقامی متغیر میں پڑھیں: `value := u.$(field.name)` |
| `>` یا `!=` تعریف کرنا | کمپائل خرابی: they are auto generated from `==` and `<` | اس کے بجائے `==` اور `<` تعریف کریں |
| `unsafe` سے باہر `@[unsafe]` فنکشن بلانا | وارننگ: must be called from an `unsafe` block | کال کو `unsafe { }` میں لپیٹیں |
| `$if sizeof(int) == 1` | کمپائل خرابی: cannot evaluate the condition at compile time | رن ٹائم `if` استعمال کریں، یا معاون `$if` میں `$compile_error` |

## حوالہ

### ایٹریبیوٹس

| ایٹریبیوٹ | اثر |
|---|---|
| `@[deprecated]` | جہاں اعلان استعمال ہو وہاں وارننگ دیں |
| `@[deprecated: 'reason']` | وہی، وارننگ میں وجہ کے ساتھ |
| `@[inline]` / `@[noinline]` | C کمپائلر سے فنکشن اِن لائن (یا نہ) کرنے کو کہیں |
| `@[unsafe]` | فنکشن کو غیر محفوظ نشان زد کریں؛ `unsafe` سے باہر کالرز کو وارننگ |
| `@[if flag]` | اعلان صرف اسی وقت کمپائل کریں جب `flag` پورا ہو؛ فنکشنز کو کچھ واپس نہیں کرنا چاہیے |
| `@[direct_array_access]` | فنکشن میں پروگرامر کے ارے انڈیکسز پر بھروسہ کریں، حدود کی جانچیں چھوڑ دیں |
| `@[heap]` | struct ہمیشہ ہیپ پر الاکیٹ کریں (دیکھیں [باب ۱۸](ch18-memory-management.md)) |
| `@[packed]` | struct فیلڈز بغیر پیڈنگ کے رکھیں (دیکھیں [باب ۱۸](ch18-memory-management.md)) |

### کمپائل ٹائم شکلیں

| شکل | مطلب |
|---|---|
| `$if cond { } $else { }` | صرف مطابق شاخ کمپائل کریں |
| `$if flag ? { }` | `-d flag` پر شاخ |
| `$if cond { a } $else { b }` | وہی، بطور اظہار |
| `$for field in T.fields` | struct فیلڈز پر کھولیں |
| `$for e in T.values` | enum قدریں کھولیں |
| `$for v in T.variants` | سم ٹائپ ویریئنٹس کھولیں |
| `$for m in T.methods` | میتھڈز کھولیں |
| `$for a in T.attributes` | اعلان کے ایٹریبیوٹس کھولیں |
| `$for part in 'a/b'.split('/')` | کمپائل ٹائم اسٹرنگ تقسیم پر کھولیں |
| `$d('name', default)` | `-d name=value` کی قدر پڑھیں |
| `$(field.name)` | فیلڈ تک اس کے ریفلیکٹڈ نام سے رسائی |
| `$method(args)` | میتھڈ اس کے ریفلیکٹڈ نام سے بلائیں |
| `$embed_file(path)` | کمپائل ٹائم پر فائل ایگزیکیوٹیبل میں ایمبیڈ کریں |
| `$compile_error('msg')` / `$compile_warn('msg')` | کمپائلیشن روکیں / وارننگ دیں |

### `$if` شرائط

| شرط | کب سچ |
|---|---|
| `windows`، `linux`، `macos` | اس OS کے لیے بن رہا ہے |
| `x64` | 64-بٹ ہدف کے لیے بن رہا ہے |
| `debug` | `-g` کے ساتھ بنا |
| `test` | `v test` نے بنایا |
| `prealloc` | `-prealloc` کے ساتھ بنا |
| `autofree` | `-autofree` کے ساتھ بنا |
| `ownership` | `-ownership` کے ساتھ بنا |
| `gcboehm` | Boehm کلکٹر استعمال ہو رہا ہے |
| `vgc` | V کا اپنا کلکٹر استعمال ہو رہا ہے |
| `myflag ?` | `-d myflag` کے ساتھ بنا |

### آپریٹرز جنہیں اوور لوڈ کر سکتے ہیں

| آپریٹر | میتھڈ شکل | نوٹس |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | مرکب اسمائنمنٹ پیدا ہوتی ہے |
| `< ==` | `fn (a T) < (b T) bool` | `> <= >=` اور `!=` پیدا کرتے ہیں |
| `[]` | `fn (a T) [] (i int) E` | انڈیکس پڑھنا |
| `[]=` | `fn (mut a T) []= (i int, v E)` | انڈیکس لکھنا |

## مشقیں

1. کسی فنکشن کے گرد `@[deprecated: 'use area2']` ریپر لکھیں، اسے بلائیں، اور وارننگ پڑھیں۔
2. `fn sum[T](values []T) T` لکھیں جو `$if T is int { ... } $else $if T is f64 { ... }` استعمال کرتے ہوئے صرف عددی `T` کے لیے کمپائل ہو۔
3. ایسا `validate` میتھڈ شامل کریں جو `$for field in Config.fields` سے خالی اسٹرنگز رد کرے، اور ایک فیلڈ پر `@[json: 'name']` ایٹریبیوٹ رکھیں جسے لوپ پرنٹ کرے۔

## اگلا

[باب ۱۸: میموری مینجمنٹ](ch18-memory-management.md)
