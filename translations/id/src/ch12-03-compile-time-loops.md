# Loop compile-time

`$for` membentangkan body-nya sekali per item dari sumber yang diketahui kompiler. Dua sumber sehari-hari adalah segmen string saat kompilasi dan nilai enum:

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

Setiap iterasi adalah kode yang dihasilkan: `segment` adalah literal string di scope-nya sendiri, dan `$if` diputuskan terpisah untuk masing-masing.
## Refleksi saat kompilasi

Setiap struct membawa metadata yang bisa dibaca kompiler: nama dan tipe field-nya, serta atribut yang tertulis padanya. `$for field in T.fields` menelusuri metadata itu, dan `$if field.typ is ...` menyempitkannya.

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

`u.$(field.name)` adalah akses field dengan nama saat kompilasi. Ia hanya bekerja di luar interpolasi string - simpan ke variabel lokal dulu.

Mesin yang sama menulis kode validasi sekali untuk setiap field:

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

Loop-nya hilang saat kompilasi: program yang selesai berisi pemeriksaan yang dibentangkan untuk ketiga field, dan tidak ada yang melihat metadata saat runtime.

Tipe sum mengekspos variannya dengan cara yang sama:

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

Metode juga bisa direfleksikan. `$method()` memanggil metode yang sedang dilihat loop:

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

