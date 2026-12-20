# Compile-time-Schleifen

`$for` rollt seinen Rumpf einmal pro Element einer Quelle aus, die der Compiler kennt. Zwei Alltagsquellen sind die Segmente eines Kompilierzeit-Strings und die Werte eines Enums:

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

Jede Iteration ist generierter Code: `segment` ist ein String-Literal in seinem eigenen Gültigkeitsbereich, und das `$if` wird für jedes einzeln entschieden.
## Reflexion zur Kompilierzeit

Jedes Struct trägt Metadaten, die der Compiler lesen kann: die Namen und Typen seiner Felder und die darauf geschriebenen Attribute. `$for field in T.fields` läuft über diese Metadaten, und `$if field.typ is ...` engt sie ein.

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

`u.$(field.name)` ist Feldzugriff über einen Kompilierzeit-Namen. Es funktioniert nur außerhalb von String-Interpolation - weisen Sie es zuerst einer lokalen Variablen zu.

Dieselbe Maschinerie schreibt Validierungscode einmal für jedes Feld:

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

Die Schleife verschwindet zur Kompilierzeit: Das fertige Programm enthält die Prüfungen für die drei Felder ausgerollt, und nichts, das zur Laufzeit Metadaten ansieht.

Sum Types legen ihre Varianten genauso offen:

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

Auch Methoden lassen sich reflektieren. `$method()` ruft die Methode auf, die die Schleife gerade betrachtet:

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

