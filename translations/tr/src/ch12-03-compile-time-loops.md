# Derleme zamanı döngüleri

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
## Derleme zamanı reflection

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

