# کمپائل ٹائم شرائط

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
## جنرک کوڈ میں `$if`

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

## `$d` سے `-d` قدریں پڑھنا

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

