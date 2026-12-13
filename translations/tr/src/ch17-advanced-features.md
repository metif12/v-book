# Bölüm 17: Gelişmiş Özellikler

V'nin çoğu sıradan koddur: değerler, fonksiyonlar, kontrol akışı. Bu bölüm onun üstündeki katmanla ilgilidir - program hâlâ derlenirken çalışan dil parçaları. Nitelikler derleyiciye bir bildirim hakkında bir şey söyler, `$if` ve `$for` programın neyi içereceğine karar verir ve operatör aşırı yükleme ile derleme zamanı reflection bir tipin kendini tanımlamasına izin verir. İyi kullanıldığında tekrarı kaldırırlar ve çalışma zamanında hiçbir maliyeti yoktur.

## Temeller

### Nitelikler

Bir nitelik, doğrudan bir bildirimin önüne `@[...]` içinde yazılan bir derleyici talimatıdır. Yalnızca o bildirime uygulanır ve birkaçı `;` ile birleştirilebilir.

`@[deprecated]` bir öğeyi eski olarak işaretler. Derleyici hâlâ kullanıldığı her yerde uyarır ve bir argüman nedeni ekler:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

Uyarılar stderr'e giden derleme zamanı mesajlarıdır - program yine çalışır.

`@[inline]` C derleyicisinden küçük bir fonksiyonu çağrı yerlerine yapıştırmasını ister, daha büyük bir ikili dosya pahasına çağrı yükünü kaldırır:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` bir fonksiyonu tehlikeli şeyler yapan olarak işaretler. Çağıranlar, onu bir `unsafe` bloğunun içinde çağırmadıkça uyarılır:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```

### Derleme zamanı koşulları: `$if`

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

### Derleme zamanı döngüleri: `$for`

`$for`, gövdesini derleyicinin bildiği bir kaynağın her öğesi için bir kez açar. Günlük iki kaynak, bir derleme zamanı string'inin parçaları ve bir enum'un değerleridir:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

Her yineleme üretilmiş koddur: `segment` kendi kapsamında bir string sabitidir ve `$if` her biri için ayrı ayrı kararlaştırılır.

## Derinlemesine

### Generic kodda `$if`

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

### `$d` ile `-d` değerlerini okuma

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

### Derlemeye bağlı nitelikler

`@[if condition]` bir bildirimi yalnızca koşul sağlandığında derler, bir debug'a özgü yardımcının debug derlemelerinde var olup release derlemelerinde kaybolmasının yolu budur:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

`@[if]` yalnızca hiçbir şey döndürmeyen fonksiyonlarda olabilir, çünkü bir çağıran var olmayabilecek bir değeri kullanamaz.

### Derleme zamanı reflection

Her struct derleyicinin okuyabileceği üst veriyi taşır: alanlarının adları ve tipleri ile üzerlerine yazılmış nitelikler. `$for field in T.fields` bu üst veri üzerinde dolaşır ve `$if field.typ is ...` onu daraltır.

```v
struct User {
    id    int    @[json: 'userId'; required]
    name  string
    email string
}

fn main() {
    u := User{id: 1, name: 'Alice', email: 'alice@example.com'}
    $for field in User.fields {
        $if field.typ is string {
            value := u.$(field.name)
            println('${field.name} = ${value}')
        }
        for attr in field.attrs {
            println('  ${field.name} attr: ${attr}')
        }
    }
}
```
```output
id attr: json: 'userId'
  id attr: required
name = Alice
email = alice@example.com
```

`u.$(field.name)` derleme zamanı adıyla alan erişimidir. Yalnızca string enterpolasyonunun dışında çalışır - önce bir yerel değişkene atayın.

Aynı mekanizma her alan için bir kez doğrulama kodu yazar:

```v
struct Config {
    host    string
    port    int
    timeout f64
}

fn validate_config(c Config) ! {
    $for field in Config.fields {
        $if field.typ is string {
            if c.$(field.name).len == 0 {
                return error('${field.name} must not be empty')
            }
        } $else $if field.typ is int {
            if c.$(field.name) <= 0 {
                return error('${field.name} must be positive')
            }
        }
    }
}

fn main() {
    cfg := Config{
        host: 'localhost'
        port: 8080
        timeout: 30.0
    }
    validate_config(cfg) or {
        println('Config invalid: ${err}')
        return
    }
    println('Config is valid')
}
```
```output
Config is valid
```

Döngü derleme zamanında kaybolur: bitmiş program üç alan için açılmış kontrolleri içerir ve çalışma zamanında üst veriye bakan hiçbir şey yoktur.

Toplam tipler varyantlarını aynı şekilde sunar:

```v
type Value = int | string

fn main() {
    $for v in Value.variants {
        $if v.typ is int {
            println('int variant')
        } $else {
            println('string variant')
        }
    }
}
```
```output
int variant
string variant
```

Metotlar da yansıtılabilir. `$method()` döngünün şu anda baktığı metodu çağırır:

```v
struct Calc {}

fn (c Calc) double(n int) int {
    return n * 2
}

fn (c Calc) triple(n int) int {
    return n * 3
}

fn main() {
    c := Calc{}
    $for m in Calc.methods {
        $if m.return_type is int {
            result := c.$method(5)
            println('${m.name}: ${result}')
        }
    }
}
```
```output
double: 10
triple: 15
```

### Operatör aşırı yükleme

V operatör aşırı yükleme konusunda bilerek muhafazakârdır, ama kullanıcı tanımlı tiplerde kısa bir operatör listesi için izin verir. Bir operatör, adı operatör olan bir metottur:

```v
struct Vec2 {
    x int
    y int
}

fn (a Vec2) + (b Vec2) Vec2 {
    return Vec2{x: a.x + b.x, y: a.y + b.y}
}

fn (a Vec2) - (b Vec2) Vec2 {
    return Vec2{x: a.x - b.x, y: a.y - b.y}
}

fn (a Vec2) * (b Vec2) Vec2 {
    return Vec2{x: a.x * b.x, y: a.y * b.y}
}

fn (a Vec2) str() string {
    return '(${a.x}, ${a.y})'
}

fn main() {
    a := Vec2{x: 10, y: 20}
    b := Vec2{x: 2, y: 4}
    println(a + b)
    println(a - b)
    println(a * b)
    mut c := a
    c += b
    println(c)
}
```
```output
(12, 24)
(8, 16)
(20, 80)
(12, 24)
```

`+` tanımlamak `+=`'i de üretir ve `==` ile `<` tanımlamak `!=`, `>`, `<=` ve `>=`'i üretir - bu dördünün kendiniz yazılamamasının nedeni budur:

```v
struct Version {
    major int
    minor int
}

fn (a Version) == (b Version) bool {
    return a.major == b.major && a.minor == b.minor
}

fn (a Version) < (b Version) bool {
    if a.major != b.major {
        return a.major < b.major
    }
    return a.minor < b.minor
}

fn main() {
    a := Version{major: 1, minor: 2}
    b := Version{major: 2, minor: 0}
    println(a == b)
    println(a != b)
    println(a < b)
    println(a > b)
    println(a <= b)
    println(a >= b)
}
```
```output
false
true
true
false
true
false
```

İndeksleme `[]` ile, indeks üzerinden atama `[]=` ile aşırı yüklenir:

```v
struct Grid {
mut:
    data [][]int
}

fn (g Grid) [] (row int) []int {
    return g.data[row]
}

fn (mut g Grid) []= (row int, value []int) {
    g.data[row] = value
}

fn main() {
    mut g := Grid{
        data: [[1, 2, 3], [4, 5, 6]]
    }
    println(g[1])
    g[0] = [7, 8, 9]
    println(g[0])
}
```
```output
[4, 5, 6]
[7, 8, 9]
```

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| Değer döndüren bir fonksiyonda `@[if debug]` | Derleme hatası: only functions that do NOT return values can have `@[if debug]` tags | Bir parametre üzerinden döndürün ya da `$if`'i gövdeye taşıyın |
| `$for x in some_array` | Gövde sessizce hiç çalışmaz - `$for` bir çalışma zamanı döngüsü değildir | Diziler için normal bir `for` kullanın |
| `println('${u.$(field.name)}')` | Ayrıştırma hatası: unexpected token `${`, expecting name | Bir yerele okuyun: `value := u.$(field.name)` |
| `>` ya da `!=` tanımlamak | Derleme hatası: they are auto generated from `==` and `<` | Bunun yerine `==` ve `<` tanımlayın |
| `@[unsafe]` fonksiyonu `unsafe` dışında çağırmak | Uyarı: must be called from an `unsafe` block | Çağrıyı `unsafe { }` içine alın |
| `$if sizeof(int) == 1` | Derleme hatası: cannot evaluate the condition at compile time | Bir çalışma zamanı `if` ya da desteklenen bir `$if` içinde `$compile_error` kullanın |

## Başvuru

### Nitelikler

| Nitelik | Etkisi |
|---|---|
| `@[deprecated]` | Bildirimin kullanıldığı yerde uyar |
| `@[deprecated: 'reason']` | Aynısı, uyarıda nedenle |
| `@[inline]` / `@[noinline]` | C derleyicisinden bir fonksiyonu satır içine almasını (ya da almamasını) iste |
| `@[unsafe]` | Bir fonksiyonu güvensiz işaretle; çağıranlar `unsafe` dışında uyarılır |
| `@[if flag]` | Bildirimi yalnızca `flag` sağlandığında derle; fonksiyonlar hiçbir şey döndürmemeli |
| `@[direct_array_access]` | Fonksiyondaki dizi indekslerine güven, sınır kontrollerini atla |
| `@[heap]` | Struct'ı her zaman heap'te ayır (bkz. [Bölüm 18](ch18-memory-management.md)) |
| `@[packed]` | Struct alanlarını dolgusuz paketle (bkz. [Bölüm 18](ch18-memory-management.md)) |

### Derleme zamanı biçimleri

| Biçim | Anlamı |
|---|---|
| `$if cond { } $else { }` | Yalnızca eşleşen dalı derle |
| `$if flag ? { }` | Bir `-d flag` üzerinde dallan |
| `$if cond { a } $else { b }` | Aynısı, ifade olarak |
| `$for field in T.fields` | Struct alanları üzerinde aç |
| `$for e in T.values` | Enum değerleri üzerinde aç |
| `$for v in T.variants` | Toplam tip varyantları üzerinde aç |
| `$for m in T.methods` | Metotlar üzerinde aç |
| `$for a in T.attributes` | Bildirim nitelikleri üzerinde aç |
| `$for part in 'a/b'.split('/')` | Derleme zamanı bir string bölmesi üzerinde aç |
| `$d('name', default)` | `-d name=value` değerini oku |
| `$(field.name)` | Bir alana yansıtılmış adıyla eriş |
| `$method(args)` | Bir metodu yansıtılmış adıyla çağır |
| `$embed_file(path)` | Derleme zamanında bir dosyayı çalıştırılabilire göm |
| `$compile_error('msg')` / `$compile_warn('msg')` | Derlemeyi durdur / uyar |

### `$if` koşulları

| Koşul | Şu durumda doğru |
|---|---|
| `windows`, `linux`, `macos` | O işletim sistemi için derleniyorsa |
| `x64` | 64 bitlik bir hedef için derleniyorsa |
| `debug` | `-g` ile derlendiyse |
| `test` | `v test` ile derlendiyse |
| `prealloc` | `-prealloc` ile derlendiyse |
| `autofree` | `-autofree` ile derlendiyse |
| `ownership` | `-ownership` ile derlendiyse |
| `gcboehm` | Boehm toplayıcısı kullanılıyorsa |
| `vgc` | V'nin kendi toplayıcısı kullanılıyorsa |
| `myflag ?` | `-d myflag` ile derlendiyse |

### Aşırı yükleyebileceğiniz operatörler

| Operatör | Metot biçimi | Notlar |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | Bileşik atama üretilir |
| `< ==` | `fn (a T) < (b T) bool` | `> <= >=` ve `!=` üretir |
| `[]` | `fn (a T) [] (i int) E` | İndeks okuma |
| `[]=` | `fn (mut a T) []= (i int, v E)` | İndeks yazma |

## Alıştırmalar

1. Bir fonksiyonun etrafına `@[deprecated: 'use area2']` sarmalayıcı yazın, onu çağırın ve uyarıyı okuyun.
2. `$if T is int { ... } $else $if T is f64 { ... }` kullanarak yalnızca sayısal `T` için derlenen `fn sum[T](values []T) T` yazın.
3. `$for field in Config.fields` kullanarak boş string'leri reddeden bir `validate` metodu ve döngünün yazdırdığı bir alana `@[json: 'name']` niteliği ekleyin.

## Sonraki

[Bölüm 18: Bellek Yönetimi](ch18-memory-management.md)
