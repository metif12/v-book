# Result Tipi

Bir result, başarısızlık taşıyabilecek bir değerdir: `!T` ya bir `T`'dir ya da bir hata. Bir istisnadan farklı olarak hata, çağırana döndürülen sıradan bir değerdir, yani hiçbir şey yığını açmaz ve kodunuzun ötesine hiçbir şey fırlatılmaz. Derleyici ona bakmanızı sağlar.

## Temeller

`!T` döndüren bir fonksiyon ya bir değer ya da bir hata döndürür:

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

`or` bloğu başarısızlıkta çalışır. Burada başarısızlık dalı yazdırıp döner, böylece başarı yolu `n`'i doğrudan kullanabilir.

## Hata değeri

Bir `or` bloğunun içinde başarısızlık `err` olarak erişilebilirdir; bir mesaj ve sayısal bir kodu olan bir `IError`'dır:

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

`error('message')` kodu 0 olan bir hata oluşturur; `error_with_code` ikisini de ayarlar. Standart kütüphaneden gelen hatalar da çoğunlukla bir kod taşır - eksik bir dosya için bir `os` hatasının kodu 2'dir.

Gerçekçi bir başarısızlık yolu, ayrıştırıcının ürettiği mesajla:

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

## Bir başarısızlığı ele alma

`or` bloğu yedek değeri üretebilir:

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

Fonksiyondan da çıkabilir: `or { return err }` başarısızlığı değiştirmeden iletir ve `or { panic(err) }` iptal eder.

Bir `if` koruması başarıda açar ve `else` dalı `err`'e sahiptir:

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

## Yayma

Bir çağrıdan sonra `!` hatayı çağıranınıza döndürür:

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

`or { return err }` aynı şeyi açıkça yapar ve arada kod çalıştırmanız gerektiğinde deyimdir:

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

## Derinlemesine

**Bir result değer taşımayabilir.** Tek başına `!` "başarısız olabilir, başarıda hiçbir şey" anlamına gelir - bir doğrulamanın ya da bir yazmanın şekli:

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

**Bir result birkaç değer taşıyabilir.** `!(int, int)` bir çift ya da bir hatadır ve `or` bir çift sağlar:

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

**`main` bir result döndüremez.** `fn main() !` bir derleme hatasıdır: `main` değer döndüremez. Başarısızlığı `main` içinde ele alın.

**`?` ve `!` birbirinin yerine geçmez.** Bir result çağrısında `?` kullanmak kullanımdan kaldırılmıştır - derleyici "propagating a Result like an Option is deprecated, use `r(n)!`" der. Bir option çağrısında `!` kullanmak bir derleme hatasıdır ("to propagate a Result, the call must also return a Result type").

**Kanallar kapanışta bir başarısızlık bildirebilir.** `ch.close(error('...'))` kanala bir hata saklar; tampon boşaldığında ondan okumak `or` bloğunu o hatayla `err` içinde çalıştırır:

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

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `f` `!T` döndürürken `x := f()` | Derleme hatası: çağrının `or` bloğu ya da `!` olmalı | `or { ... }` ya da `!` ekleyin |
| Bir result'ı ifade olarak atıp görmezden gelmek | Uyarı: `or` bloğu ya da `!` olmalıydı | Ele alın |
| Result üzerinde `r()?` | Kullanımdan kaldırma hatası | `r()!` |
| Option üzerinde `o()!` | Derleme hatası: çağrı bir Result döndürmeli | `o()?` ya da `or` |
| `fn main() !` | Derleme hatası: `main` değer döndüremez | Hatayı `main` içinde ele alın |
| `err`'i `or`/`else` dışında kullanmak | Tanımsız ad | Kodu bloğun içine taşıyın |
| `!T` çağrısı için değersiz bir `or` bloğu | Derleme hatası: blok bir `T` sağlamalı | Bir değer döndürün ya da `return`/`panic` |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `!T` | Bir `T` ya da bir `IError` |
| `!` | Başarısız olabilir, başarı değeri yok |
| `error('message')` | Kodu 0 olan bir hata |
| `error_with_code('message', code)` | Kodu olan bir hata |
| `x or { fallback }` | Aç, ya da yedeği kullan |
| `x or { return err }` | Aç, ya da yay |
| `x or { panic(err) }` | Aç, ya da iptal et |
| `x!` | Hatayı yay (çağıran `!T` döndürür) |
| `if x := f() { } else { }` | Aç; `err` `else` içinde erişilebilir |
| `err.msg()`, `err.code()` | Hatanın mesajı ve kodu |
| `!(A, B)` | Birkaç değerli bir result |

## Alıştırmalar

1. `b == 0` olduğunda `error('division by zero')` döndüren
   `safe_div(a int, b int) !int` yazın. Bir kez varsayılanla, bir kez de
   `return err` ile ele alın.
2. Bir `!(int, int)` fonksiyonu yazın ve onu bir `or` bloğunda parçalara ayırın.
3. Bir kanal açın, onu `error('stopped')` ile kapatın ve mesajı bir almanın
   `or` bloğundan yazdırın.

## Sonraki

[Özel Hatalar](ch09-03-custom-errors.md)
