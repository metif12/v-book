# Cicli in fase di compilazione

`$for` svolge il suo corpo una volta per ogni elemento di una fonte che il compilatore conosce. Due
fonti quotidiane sono i segmenti di una stringa a tempo di compilazione e i valori di un
enum:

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

Ogni iterazione è codice generato: `segment` è un letterale stringa nel proprio
scope, e il `$if` è deciso separatamente per ognuno.
## Reflection a tempo di compilazione

Ogni struct porta metadati che il compilatore può leggere: i nomi e i tipi dei suoi
campi, e gli attributi scritti su di essi. `$for field in T.fields` percorre quei
metadati, e `$if field.typ is ...` li restringe.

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

`u.$(field.name)` è l'accesso a un campo tramite un nome a tempo di compilazione. Funziona solo fuori
dall'interpolazione di stringhe - assegnalo prima a una locale.

La stessa macchina scrive il codice di validazione una volta per ogni campo:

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

Il ciclo sparisce a tempo di compilazione: il programma finito contiene i controlli
svolti per i tre campi, e nulla che guardi i metadati a runtime.

I tipi sum espongono le loro varianti allo stesso modo:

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

Anche i metodi possono essere riflessi. `$method()` chiama il metodo che il ciclo sta
attualmente guardando:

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

