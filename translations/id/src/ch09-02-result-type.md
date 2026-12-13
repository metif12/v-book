# Tipe Result

Result adalah nilai yang mungkin membawa kegagalan: `!T` adalah `T` atau error.
Berbeda dengan exception, error-nya adalah nilai biasa yang dikembalikan ke pemanggil, jadi
tidak ada yang membuka stack dan tidak ada yang dilempar melewati kode Anda. Kompiler
memaksa Anda melihatnya.

## Dasarnya

Fungsi yang mengembalikan `!T` mengembalikan nilai atau error:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

Blok `or` berjalan saat gagal. Di sini cabang gagal mencetak lalu return, jadi
jalur sukses bisa langsung memakai `n`.

## Nilai error

Di dalam blok `or`, kegagalan tersedia sebagai `err`, sebuah `IError` dengan
pesan dan kode numerik:

```v
fn fail() !int {
    return error_with_code('quota exceeded', 429)
}

fn main() {
    fail() or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
429: quota exceeded
```

`error('message')` membuat error dengan kode 0; `error_with_code` mengisi keduanya.
Error dari standard library sering juga membawa kode - error `os` untuk file yang tidak ada
berkode 2.

Jalur kegagalan yang realistis, dengan pesan yang dihasilkan parser:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('4x') or {
        println('Failed to parse: ${err.msg()}')
        -1
    }
    println(n)
}
```
```output
Failed to parse: strconv.atoi: parsing "4x": invalid radix 10 character
-1
```

## Menangani kegagalan

Blok `or` bisa menghasilkan nilai cadangan:

```v
import strconv

fn parse(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    println(parse('7') or { 0 })
    println(parse('x') or { -1 })
    x := parse('8') or { panic(err) }
    println(x)
}
```
```output
7
-1
8
```

Ia juga bisa meninggalkan fungsi: `or { return err }` meneruskan kegagalan tanpa
perubahan, dan `or { panic(err) }` membatalkan.

Guard `if` membuka nilai saat sukses, dan cabang `else`-nya memiliki `err`:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn main() {
    if age := check_age(30) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
    if age := check_age(-1) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 30
bad: age cannot be negative
```

## Meneruskan

`!` setelah pemanggilan mengembalikan error ke pemanggil Anda:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age)!
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    println(enter(-1) or { 'denied' })
}
```
```output
welcome, 30
denied
```

`or { return err }` melakukan hal yang sama secara eksplisit, dan adalah idiom ketika
Anda perlu menjalankan kode di antaranya:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age) or { return err }
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    enter(-1) or { println('top: ${err.msg()}') }
}
```
```output
welcome, 30
top: age cannot be negative
```

## Menyelam lebih dalam

**Result bisa tanpa nilai.** `!` sendirian berarti "bisa gagal, tidak ada yang
dikembalikan saat sukses" - bentuk sebuah validasi atau penulisan:

```v
fn check(ok bool) ! {
    if !ok {
        return error('check failed')
    }
}

fn main() {
    check(true) or { println('unreachable') }
    check(false) or { println('caught ${err.msg()}') }
}
```
```output
caught check failed
```

**Result bisa membawa beberapa nilai.** `!(int, int)` adalah pasangan atau error,
dan `or` menyediakan pasangan:

```v
fn pair(s string) !(int, int) {
    parts := s.split('-')
    if parts.len != 2 {
        return error('need two parts')
    }
    return parts[0].int(), parts[1].int()
}

fn main() {
    a, b := pair('3-4') or { 0, 0 }
    println('${a} ${b}')
    c, d := pair('bad') or { -1, -1 }
    println('${c} ${d}')
}
```
```output
3 4
-1 -1
```

**`main` tidak bisa mengembalikan result.** `fn main() !` adalah compile error: `main`
cannot return values. Tangani kegagalannya di dalam `main`.

**`?` dan `!` tidak bisa saling ditukar.** Memakai `?` pada pemanggilan result
deprecated - kompiler berkata "propagating a Result like an Option is
deprecated, use `r(n)!`". Memakai `!` pada pemanggilan option adalah compile error ("to
propagate a Result, the call must also return a Result type").

**Channel bisa melaporkan kegagalan saat ditutup.** `ch.close(error('...'))` menyimpan
error di channel; setelah buffer terkuras, membacanya menjalankan blok `or`
dengan error itu di `err`:

```v
fn main() {
    ch := chan int{cap: 1}
    ch <- 7
    ch.close(error('producer stopped'))
    println(<-ch or { -1 })
    x := <-ch or {
        println('err: ${err.msg()}')
        -2
    }
    println(x)
}
```
```output
7
err: producer stopped
-2
```

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `x := f()` padahal `f` mengembalikan `!T` | Compile error: pemanggilan harus punya blok `or` atau `!` | Tambahkan `or { ... }` atau `!` |
| Membuang result sebagai statement | Peringatan: seharusnya punya blok `or` atau `!` | Tangani |
| `r()?` pada Result | Deprecation error | `r()!` |
| `o()!` pada Option | Compile error: pemanggilan harus mengembalikan Result | `o()?` atau `or` |
| `fn main() !` | Compile error: `main` tidak bisa mengembalikan nilai | Tangani error di `main` |
| Memakai `err` di luar `or`/`else` | Nama tak terdefinisi | Pindahkan kode ke dalam bloknya |
| Blok `or` tanpa nilai untuk pemanggilan `!T` | Compile error: bloknya harus menyediakan `T` | Kembalikan nilai, atau `return`/`panic` |

## Referensi

| Bentuk | Arti |
|---|---|
| `!T` | `T` atau `IError` |
| `!` | Bisa gagal, tanpa nilai sukses |
| `error('message')` | Error dengan kode 0 |
| `error_with_code('message', code)` | Error dengan kode |
| `x or { fallback }` | Buka, atau pakai cadangannya |
| `x or { return err }` | Buka, atau teruskan |
| `x or { panic(err) }` | Buka, atau batalkan |
| `x!` | Teruskan error (pemanggil mengembalikan `!T`) |
| `if x := f() { } else { }` | Buka; `err` tersedia di `else` |
| `err.msg()`, `err.code()` | Pesan dan kode error |
| `!(A, B)` | Result dengan beberapa nilai |

## Latihan

1. Tulis `safe_div(a int, b int) !int` yang mengembalikan
   `error('division by zero')` ketika `b == 0`. Tangani sekali dengan default
   dan sekali dengan `return err`.
2. Tulis fungsi `!(int, int)` dan destructure di blok `or`.
3. Buka channel, tutup dengan `error('stopped')`, dan cetak pesannya
   dari blok `or` sebuah receive.

## Berikutnya

[Error Kustom](ch09-03-custom-errors.md)
