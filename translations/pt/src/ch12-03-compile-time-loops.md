# Laços de compilação

`$for` desenrola seu corpo uma vez por item de uma fonte que o compilador conhece. Duas
fontes cotidianas são os segmentos de uma string de tempo de compilação e os valores de um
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

Cada iteração é código gerado: `segment` é um literal de string em seu próprio
escopo, e o `$if` é decidido separadamente para cada um.
## Reflexão em tempo de compilação

Toda struct carrega metadados que o compilador consegue ler: os nomes e tipos de seus
campos, e os atributos escritos neles. `$for field in T.fields` percorre esses
metadados, e `$if field.typ is ...` os estreita.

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

`u.$(field.name)` é acesso a campo por um nome de tempo de compilação. Ele só funciona fora
de interpolação de string - atribua a um local primeiro.

A mesma maquinaria escreve código de validação uma vez para cada campo:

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

O laço desaparece em tempo de compilação: o programa final contém as verificações
desenroladas para os três campos, e nada que olhe metadados em tempo de execução.

Tipos soma expõem suas variantes da mesma forma:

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

Métodos também podem ser refletidos. `$method()` chama o método que o laço está
olhando no momento:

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

