# Compile-time Conditions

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
