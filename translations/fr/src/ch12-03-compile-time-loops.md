# Boucles à la compilation

`$for` déroule son corps une fois par élément d'une source que le compilateur connaît. Deux sources du quotidien sont les segments d'une chaîne à la compilation et les valeurs d'un enum :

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

Chaque itération est du code généré : `segment` est un littéral de chaîne dans sa propre portée, et le `$if` est décidé séparément pour chacun.
## Réflexion à la compilation

Chaque struct porte des métadonnées que le compilateur peut lire : les noms et types de ses champs, et les attributs écrits dessus. `$for field in T.fields` parcourt ces métadonnées, et `$if field.typ is ...` les rétrécit.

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

`u.$(field.name)` est l'accès à un champ par un nom connu à la compilation. Cela ne fonctionne qu'en dehors de l'interpolation de chaînes - affectez-le d'abord à une locale.

La même mécanique écrit une fois du code de validation pour chaque champ :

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

La boucle disparaît à la compilation : le programme fini contient les vérifications déroulées pour les trois champs, et rien qui regarde des métadonnées à l'exécution.

Les types somme exposent leurs variantes de la même façon :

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

Les méthodes peuvent aussi être reflétées. `$method()` appelle la méthode que la boucle regarde en ce moment :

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

