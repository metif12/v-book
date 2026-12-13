# Özel Hatalar

V'nin hata tipi `IError` interface'idir: `msg() string` ve `code() int` olan her şey bir hatadır. Bir kütüphane, bir cümle yerine veri taşıyan yapılandırılmış bir hata döndürebilir ve çağıran, mesajı eşleştirmeden belirli bir başarısızlığın ne anlama geldiğine karar verebilir.

## Temeller

Her iki metodu da uygulayan her tip bir hatadır:

```v
struct ValidationError {
    field   string
    message string
}

fn (e ValidationError) msg() string {
    return 'invalid ${e.field}: ${e.message}'
}

fn (e ValidationError) code() int {
    return 100
}

fn validate_age(age int) ! {
    if age < 0 {
        return ValidationError{
            field:   'age'
            message: 'must not be negative'
        }
    }
}

fn main() {
    validate_age(-1) or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
100: invalid age: must not be negative
```

Başarısız olabilen bir fonksiyon bir result döndürür: başarı değeri olmayan bir result için `!`, bir değer taşıyan için `!T`.

## Hatanın verisini okuma

Özel bir hata, bir `!` fonksiyonundan dönen normal bir struct değeridir. Bir struct olduğu için çağıran, bir tip kontrolünden sonra alanlarını okuyabilir:

```v
struct RangeError {
    value int
    max   int
}

fn (e RangeError) msg() string {
    return '${e.value} is above ${e.max}'
}

fn (e RangeError) code() int {
    return 422
}

fn check(n int) !int {
    if n > 10 {
        return RangeError{
            value: n
            max:   10
        }
    }
    return n
}

fn main() {
    check(12) or {
        if err is RangeError {
            println('bad value: ${err.value}, max ${err.max}')
        }
    }
}
```
```output
bad value: 12, max 10
```

`err is RangeError` dinamik tipi kontrol eder ve dalın içinde `err`'i ona açar.

## Bir hata tipi üzerinde eşleştirme

`match`, `is`'in çok yollu sürümüdür:

```v
struct NotFoundError {
    key string
}

fn (e NotFoundError) msg() string {
    return 'missing ${e.key}'
}

fn (e NotFoundError) code() int {
    return 300
}

struct LockedError {
    until i64
}

fn (e LockedError) msg() string {
    return 'locked until ${e.until}'
}

fn (e LockedError) code() int {
    return 301
}

fn lookup(k string) !string {
    if k == 'locked' {
        return LockedError{until: 5}
    }
    return NotFoundError{
        key: k
    }
}

fn main() {
    lookup('cache') or {
        match err {
            NotFoundError {
                println('missing ${err.key}')
            }
            LockedError {
                println('locked until ${err.until}')
            }
            else {
                println(err.msg())
            }
        }
    }
}
```
```output
missing cache
```

Bir toplam tip üzerindeki `match`'ten farklı olarak derleyici bir fonksiyonun döndürebileceği her hata tipini bilmez - `err` bir `IError` interface'idir. `else`'siz bir `match` eşleşmeyen bir hata için sessizce hiçbir şey yapmaz, bu yüzden `else`'i her zaman yazın:

```v
struct AError {
    x int
}

fn (e AError) msg() string {
    return 'A'
}

fn (e AError) code() int {
    return 1
}

struct BError {
    y string
}

fn (e BError) msg() string {
    return 'B'
}

fn (e BError) code() int {
    return 2
}

fn make(n int) !int {
    if n == 0 {
        return AError{x: 1}
    }
    return BError{y: 'b'}
}

fn main() {
    make(1) or {
        match err {
            AError {
                println('A ${err.x}')
            }
        }
        println('after match')
    }
}
```
```output
after match
```

Yalnızca `after match` yazdırılır: `BError` hiçbir dalla eşleşmedi ve hiçbir hata bildirilmedi.

## Özel bir hatayı yayma

`or { return err }` hatayı tipi dahil değiştirmeden iletir:

```v
struct MenuError {
    missing string
}

fn (e MenuError) msg() string {
    return 'no such dish: ${e.missing}'
}

fn (e MenuError) code() int {
    return 200
}

fn order(dish string) !string {
    if dish == 'pizza' {
        return 'one pizza'
    }
    return MenuError{
        missing: dish
    }
}

fn order_for_table(table string, dish string) !string {
    ordered := order(dish) or { return err }
    return 'table ${table}: ${ordered}'
}

fn main() {
    ok := order_for_table('4', 'pizza') or { 'failed' }
    bad := order_for_table('4', 'soup') or { err.msg() }
    println('${ok} / ${bad}')
}
```
```output
table 4: one pizza / no such dish: soup
```

## Derinlemesine

**`code()` zorunludur.** Yalnızca `msg()` olan bir struct hata değildir. Onu `IError`'a dönüştürmek kesin bir mesaj verir - "`M` doesn't implement method `code` of interface `IError`" - oysa bir `!T` fonksiyonundan döndürmek yalnızca result tipi olarak kullanılamayacağını söyler. Boş `Error` struct'ını gömmek 0 değerinde bir `code()` sağlar:

```v
struct ParseError {
    Error
    text string
}

fn (e ParseError) msg() string {
    return 'cannot parse "${e.text}"'
}

fn parse(s string) !int {
    if s == '' {
        return ParseError{text: s}
    }
    return s.int()
}

fn main() {
    parse('') or {
        println('${err.msg()} code=${err.code()}')
    }
}
```
```output
cannot parse "" code=0
```

**`str()` ile `msg()` aynı şey değildir.** `IError.str()` mesajı döndürür ve pozitif olduğunda kodu ekler:

```v
struct QuotaError {
    used int
}

fn (e QuotaError) msg() string {
    return 'quota exceeded'
}

fn (e QuotaError) code() int {
    return 429
}

fn upload() !int {
    return QuotaError{
        used: 10
    }
}

fn main() {
    upload() or {
        println('msg: ${err.msg()}')
        println('str: ${err.str()}')
    }
}
```
```output
msg: quota exceeded
str: quota exceeded; code: 429
```

**`error()` boş `Error` değil bir `MessageError` döndürür.** `error('plain')`'in kodu 0'dır ve onun için `err is Error` yanlıştır:

```v
fn main() {
    e := error('plain')
    println(e.msg())
    println(e.code())
    println(e is Error)
}
```
```output
plain
0
false
```

**Bir hata bir enum taşıyabilir.** Kod bir alandan türetilebilir, bu da sayısal kodu ve yapılandırılmış veriyi senkron tutar:

```v
enum Stage {
    parse
    validate
}

struct PipelineError {
    stage Stage
    text  string
}

fn (e PipelineError) msg() string {
    return '${e.stage}: ${e.text}'
}

fn (e PipelineError) code() int {
    return int(e.stage) + 1
}

fn run(s string) !int {
    if s == '' {
        return PipelineError{
            stage: .parse
            text:  'empty input'
        }
    }
    return 1
}

fn main() {
    run('') or {
        println('${err.code()}: ${err.msg()}')
        if err is PipelineError {
            println('stage=${err.stage}')
        }
    }
}
```
```output
1: parse: empty input
stage=parse
```

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| Yalnızca `msg()` olan bir struct | Derleme hatası: `code()` uygulamıyor | `code()` ekleyin ya da `Error` gömün |
| `else`'siz `match err` | Eşleşmeyen hatalar sessizce yok sayılır | Her zaman `else` ekleyin |
| `err`'i somut bir tip sanmak | O bir `IError`'dır | `err is T` ya da `match` kullanın |
| Veriyi `error('...')` içinde düzleştirmek | Yapı kaybolur | Struct'ı döndürün |
| `str()`'nin `msg()`'e eşit olmasını beklemek | `str()` kodu ekler | `msg()` kullanın |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `IError` | Hata interface'i: `msg() string`, `code() int` |
| `error('message')` | Kodu 0 olan bir `MessageError` |
| `error_with_code('message', code)` | Kodu olan bir `MessageError` |
| `err.msg()`, `err.code()`, `err.str()` | Hatanın mesajı, kodu ve görüntüleme biçimi |
| `err is T` | Tip testi; dalın içinde `err` bir `T`'dir |
| `match err { T { } else { } }` | Hata tipine göre dağıt |
| `struct E { Error }` | Varsayılan bir `code()` devral |

## Alıştırmalar

1. Eksik bir yapılandırma dosyasının yolunu taşıyan bir `ConfigError` yazın ve
   onu bir `load_config(path string) !` fonksiyonundan döndürün.
2. `fn safe_div(a int, b int) ?int` ve iki çağrı yeri yazın: biri yayan, biri
   varsayılan bir değer koyan.
3. Bir `!string` fonksiyonunu `?string` olan bir fonksiyona çevirin ve her çağrı
   yerinde neyin değiştiğini not edin.
