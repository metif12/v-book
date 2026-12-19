# Compile-time Conditions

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
