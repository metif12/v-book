# Bölüm 9: Hata Yönetimi

Çoğu dilde bir başarısızlık bir istisnadır: yığını açar ve herhangi bir yere inebilir. V'de bir başarısızlık bir değerdir ve çağıran onunla ilgilenmek zorundadır. İki biçim vardır:

- **Option** `?T` - ya bir `T` ya da `none`. Tek kullanışlı yanıt "hiçbir şey yok" olduğunda kullanın.
- **Result** `!T` - ya bir `T` ya da bir hata. Bir şeyler ters gittiğinde ve çağıran nedenini bilmek isteyebileceğinde kullanın.

Derleyici ikisini de izler, bu yüzden başarısız olabilen bir çağrının değerini ele almadan ya da yaymadan kullanamazsınız. Bu bölüm iki tipi, onları ele alan `or` bloğunu ve kendi hata tiplerinizi nasıl tanımlayacağınızı kapsar. Üç kısmı her parçaya ayrıntılı olarak iner.

## Temeller

Bir option fonksiyonu bir değer ya da `none` döndürür:

```v
struct User {
    id   int
    name string
}

fn find_user(id int) ?User {
    if id == 0 {
        return none
    }
    return User{id: id, name: 'Alice'}
}

fn main() {
    user := find_user(0) or {
        println('User not found')
        return
    }
    println(user.name)
}
```
```output
User not found
```

Bir result fonksiyonu bir değer ya da bir hata döndürür:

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

## İki biçim, tek fikir

| | Option `?T` | Result `!T` |
|---|---|---|
| Başarı değeri | `T` | `T` |
| Başarısızlık değeri | `none` | bir `IError` |
| Şununla yayılır | `?` | `!` |
| Şununla ele alınır | `or { }`, `if` koruması | `or { }`, `if` koruması |

Ele alma sözdizimi ikisi için de aynıdır. Farklı olan başarısızlık değeridir:
`none` hiçbir bilgi taşımaz, bir hata bir mesaj ve bir kod taşır.

## Bir başarısızlığı ele alma

`or { }` iş atıdır. Blok yalnızca başarısızlıkta çalışır ve son ifadesi yedek değerdir:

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

Blok bir değer üretmek yerine fonksiyondan da çıkabilir:

- `or { return }` - dönüş değeri olmayan bir fonksiyonda vazgeç.
- `or { return none }` - bir `?T` fonksiyonunda başarısızlığı `none`'a çevir.
- `or { return err }` - bir `!T` fonksiyonunda başarısızlığı değiştirmeden ilet.
- `or { panic(err) }` - başarısızlık kurtarılamazsa iptal et.

Bir `if` koruması başarıda açar ve başarısızlığa kendi dalını verir:

```v
import strconv

fn main() {
    if n := strconv.atoi('42') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
    if n := strconv.atoi('4x') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 42
bad: strconv.atoi: parsing "4x": invalid radix 10 character
```

## Yayma

Bir option fonksiyonunun içinde bir çağrıdan sonra `?` yukarıya `none` döndürür. Bir result fonksiyonunun içinde `!` hatayı yukarıya döndürür:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

```v
import strconv

fn double(s string) !int {
    n := strconv.atoi(s)!
    return n * 2
}

fn main() {
    println(double('21') or { -1 })
    println(double('x') or { -1 })
}
```
```output
42
-1
```

`?` yalnızca bir option'ı, `!` yalnızca bir result'ı yayar. Derleyici çağıranın eşleşen tipi döndürdüğünü kontrol eder.

## Derinlemesine

- **`err`'in bir kapsamı vardır.** Yalnızca bir `or` bloğunun içinde ya da bir
  `if` korumasının `else` dalında vardır. `msg()` ve `code()` olan bir
  `IError`'dır.
- **`main` başarısız olamaz.** `fn main() !` bir derleme hatasıdır ("function `main`
  cannot return values"), bu yüzden result'ı `main` içinde ele alın.
- **Option'lar boolean değildir.** `x` bir `?int` iken `if x` bir derleme
  hatasıdır; `if x != none`, bir `if` koruması ya da `or` kullanın.
- **`match` açmaz.** `match opt { none { } else { } }` içinde `else` dalı hâlâ
  değeri değil option'ı tutar.
- **Kanallar bir başarısızlık taşıyabilir.** `ch.close(error('producer stopped'))`,
  tampon boşaltıldığında `<-ch or { }`'un o hatayı `err` olarak açığa çıkarmasını
  sağlar.

Ele alamadığınız bir başarısızlık bir programcı hatasıdır ve `panic` onun için doğru araçtır: imkânsız bir durum, bozulmuş bir değişmez. Çağıranın makul şekilde kurtulabileceği her şey için bir hata döndürün: eksik bir dosya, kötü girdi, başarısız bir istek. Standart kütüphane I/O'su hatalar döndürür; `panic`'i asla olmaması gereken durumlara saklayın.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `f` `!T` ya da `?T` döndürürken `x := f()` | Derleme hatası: çağrının `or` bloğu ya da `!`/`?` olmalı | `or { ... }` ekleyin ya da yayın |
| Bir result'ı ifade olarak atıp görmezden gelmek | Uyarı: `or` bloğu ya da `!` olmalıydı | Ele alın |
| `x` bir `?int` iken `if x` | Derleme hatası: non-bool type `?int` used as if condition | `if x != none` ya da bir `if` koruması |
| `or { none }` | Derleme hatası: `or` bloğu `T` tipinde bir değer sağlamalı | `or { return none }` |
| Result üzerinde `r()?` | Kullanımdan kaldırma hatası: propagating a Result like an Option | `r()!` kullanın |
| Option üzerinde `o()!` | Derleme hatası: to propagate a Result, the call must return a Result | `o()?` ya da `or` kullanın |
| `fn main() !` | Derleme hatası: `main` cannot return values | Hatayı `main` içinde ele alın |
| `err`'i `or`/`else` dışında kullanmak | Tanımsız ad | Kodu bloğun içine taşıyın |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `?T` | Option: bir `T` ya da `none` |
| `!T` | Result: bir `T` ya da bir `IError` |
| `!` | Başarı değeri olmayan result |
| `none` | Bir değerin yokluğu |
| `error('message')` | Mesajlı bir hata değeri |
| `error_with_code('message', code)` | Mesajlı ve kodlu bir hata değeri |
| `x or { fallback }` | Aç, ya da bloğu çalıştır |
| `x?` | `none`'ı yay (çağıran `?T` döndürür) |
| `x!` | Hatayı yay (çağıran `!T` döndürür) |
| `if x := f() { } else { }` | Başarı dalında aç |
| `if x != none { }` | Bir option'ı kontrol et, dal içinde açılmış |
| `err` | `or`/`else` içindeki başarısızlık |
| `err.msg()`, `err.code()` | Hatayı mesajı ve kodu |

## Alıştırmalar

1. Tek bir `n` için `none` döndüren `half(n int) ?int` yazın. Bir kez
   `or { 0 }` ile, bir kez de `or { return }` ile çağırın.
2. `os.read_file` etrafında `read_text(path string) !string` yazın. Bir kez
   `or { panic(err) }` ile, bir kez de yedek bir string ile çağırın.
3. Bir `?int` fonksiyonunun içinden bir `!int` fonksiyonu çağırın. Derleyici
   hatasını okuyun, sonra `or { return none }` ile düzeltin.

Bu bölümün geri kalanı her parçayı sırayla kapsar:
[Option Tipi](ch09-01-option-type.md), [Result Tipi](ch09-02-result-type.md)
ve [Özel Hatalar](ch09-03-custom-errors.md).
