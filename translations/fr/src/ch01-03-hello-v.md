# Bonjour, V !

Un programme un peu plus intéressant :

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
    println('${name} is a great language.')
}
```
```output
Hello, V!
V is a great language.
```

Enregistrez-le sous `hello.v` et exécutez-le :

```bash
v run hello.v
```

```text
Hello, V!
V is a great language.
```

## Interpolation de chaînes

`${expr}` à l'intérieur d'une chaîne entre guillemets simples évalue l'expression et convertit son résultat en texte :

```v
fn main() {
    a := 42
    b := 3.14
    println('a = ${a}, b = ${b}')
    println('a + 10 = ${a + 10}')
}
```
```output
a = 42, b = 3.14
a + 10 = 52
```

Toute expression fonctionne, pas seulement un nom : arithmétique, appels de fonction, accès à un champ.

Pour une simple variable, les accolades peuvent être omises :

```v
fn main() {
    name := 'V'
    println('Hello, $name!')
    println('Hello, ${name.to_upper()}!')
}
```
```output
Hello, $name!
Hello, V!
```

`$name` est un raccourci pour `${name}` ; tout ce qui est plus complexe nécessite les accolades.

## L'interpolation convertit ; `+` non

`+` exige que les deux côtés soient du même type, donc un nombre ne peut pas être collé à une chaîne :

```v ignore
fn main() {
    n := 1
    println('n = ' + n) // does not compile: string + int
}
```

L'interpolation est la solution - elle convertit n'importe quoi :

```v
fn main() {
    n := 1
    println('n = ${n}')
}
```
```output
n = 1
```

## Variables

`:=` déclare une variable et l'initialise. Le type est inféré :

```v
fn main() {
    name := 'V'
    version := 0.5
    is_awesome := true
    println('${name} v${version} is awesome: ${is_awesome}')
}
```
```output
V v0.5 is awesome: true
```

Les variables sont immuables par défaut - voir
[Variables et mutabilité](ch03-01-variables.md) pour `mut`.

## L'interpolation appelle `str()`

Pour une struct, `${value}` utilise sa méthode `str()` quand elle existe :

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 1, y: 2}
    println('point: ${p}')
}
```
```output
point: (1, 2)
```

C'est ainsi que les types personnalisés s'affichent joliment - voir
[Méthodes](ch05-02-methods.md).

## Suivant

[Chapitre 2 : Créer un projet](ch02-building-a-project.md)
