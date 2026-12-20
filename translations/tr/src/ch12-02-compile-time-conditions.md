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
## Generic kodda `$if`

Generic bir fonksiyonun içinde tip parametresi `T` derleme zamanında bilinir, bu yüzden `$if T is ...` bir fonksiyonun tip başına farklı bir gövdeye sahip olmasını sağlar - interface yok, çalışma zamanı tip kontrolü yok:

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

## `$d` ile `-d` değerlerini okuma

Bir `-d` bayrağı bir değer taşıyabilir ve `$d('name', default)` onu derleme zamanında okur. Tip varsayılanı izler:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` `level = 3` yazdırır; bayrak olmadan varsayılan kullanılır.

