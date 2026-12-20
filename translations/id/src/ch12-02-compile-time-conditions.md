# Kondisi compile-time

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
## `$if` di kode generik

Di dalam fungsi generik parameter tipe `T` diketahui saat kompilasi, jadi `$if T is ...` memungkinkan satu fungsi punya body berbeda per tipe - tanpa interface, tanpa pemeriksaan tipe saat runtime:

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

## Membaca nilai `-d` dengan `$d`

Flag `-d` bisa membawa nilai, dan `$d('name', default)` membacanya saat kompilasi. Tipenya mengikuti default:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` mencetak `level = 3`; tanpa flag itu defaultnya dipakai.

