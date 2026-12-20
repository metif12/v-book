# Derleme zamanı koşulları

`$if`, derleyicinin değerlendirip kaldırdığı bir `if`'tir. Yanlış olan dal hiç derlenmez, bu yüzden yalnızca başka bir platformda var olan kodu bile içerebilir.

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

`debug`, `v -g`'nin ayarladığı bayraktır. `custom ?` kendi bayrağınızdır: `?` "`-d custom` geçildi mi?" demektir, yani `v -d custom run main.v` o dalı çevirir. Aynı biçim yerleşik bayraklar için de çalışır - `$if windows`, `$if x64`, `$if prealloc`, `$if ownership` - ve tam liste başvuru bölümündedir.
