# شرط‌های compile-time

`$if` یک `if` است که کامپایلر ارزیابی و حذفش می‌کند. شاخه‌ای که نادرست است اصلاً کامپایل نمی‌شود، پس حتی می‌تواند کدی داشته باشد که فقط روی پلتفرم دیگری وجود دارد.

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

`debug` همان فلگی است که `v -g` تنظیم می‌کند. `custom ?` فلگ خودتان است: `?` یعنی «آیا `-d custom` پاس داده شد؟»، بنابراین `v -d custom run main.v` آن شاخه را برمی‌گرداند. همان شکل برای فلگ‌های توکار کار می‌کند - `$if windows`، `$if x64`، `$if prealloc`، `$if ownership` - و فهرست کامل در بخش مرجع است.
