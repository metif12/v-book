# Compile-time Conditions

`$if` adalah `if` yang dievaluasi dan dihapus oleh kompiler. Cabang yang false tidak dikompilasi sama sekali, jadi ia bahkan boleh berisi kode yang hanya ada di platform lain.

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

`debug` adalah flag yang diatur `v -g`. `custom ?` adalah flag Anda sendiri: `?` berarti "apakah `-d custom` diberikan?", jadi `v -d custom run main.v` membalik cabang itu. Bentuk yang sama berlaku untuk flag bawaan - `$if windows`, `$if x64`, `$if prealloc`, `$if ownership` - dan daftar lengkapnya ada di bagian referensi.
