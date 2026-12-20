# Fonctions

Une fonction est un morceau de travail nommé : donnez-lui un nom, les valeurs dont elle a besoin (paramètres), et ce qu'elle rend (le type de retour). V a des fonctions simples et des méthodes sur les types - cette page couvre les fonctions simples ; les méthodes sont dans [Structs](ch05-structs.md).

## Déclarer et appeler

```v
fn add(a int, b int) int {
    return a + b
}

fn main() {
    result := add(2, 3)
    println(result)
}
```
```output
5
```

En lisant la signature de gauche à droite : `fn`, le nom, les paramètres sous forme de paires `name type`, puis le type de retour. `main` est spéciale : elle ne prend aucun paramètre et ne renvoie rien.

## Les paramètres sont immuables

Comme toute variable, un paramètre est en lecture seule sauf déclaration contraire :

```v ignore
fn inc(x int) {
    x++ // error: `x` is immutable
}
```

`mut` n'est autorisé que pour les tableaux, interfaces, maps, pointeurs et structs. Pour un nombre, renvoyez plutôt la nouvelle valeur :

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

Quand l'argument est une struct ou un tableau, `mut` permet à la fonction de modifier la valeur de l'appelant - cela est couvert dans [Propriété et mémoire](ch04-ownership-and-memory.md).

## Renvoyer des valeurs

Une fonction peut ne rien renvoyer, renvoyer une valeur, ou plusieurs :

```v
fn greet(name string) {
    println('Hello, ${name}!')
}

fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    greet('World')
    q, r := divmod(17, 5)
    println('quotient: ${q}, remainder: ${r}')
}
```
```output
Hello, World!
quotient: 3, remainder: 2
```

`(int, int)` est un tuple de types de retour. Au site d'appel, vous pouvez tous les déballer, ou en écarter un avec `_` :

```v
fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    q, _ := divmod(17, 5)
    println(q)
}
```
```output
3
```

`return` arrête aussi la fonction plus tôt, ce qui est souvent plus clair qu'imbriquer :

```v
fn sign(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n > 0 {
        return 'positive'
    }
    return 'zero'
}

fn main() {
    println(sign(-5))
    println(sign(0))
    println(sign(3))
}
```
```output
negative
zero
positive
```

## Fonctions variadiques

Un paramètre écrit `...T` accepte n'importe quel nombre d'arguments de type `T`, liés sous forme de tableau :

```v
fn sum(nums ...int) int {
    mut total := 0
    for n in nums {
        total += n
    }
    return total
}

fn main() {
    println(sum(1, 2, 3))
    println(sum(10, 20))
}
```
```output
6
30
```

## Les fonctions sont hissées

Une fonction peut être appelée avant la ligne qui la déclare :

```v
fn main() {
    println(add(2, 3))
}

fn add(a int, b int) int {
    return a + b
}
```
```output
5
```

## Fonctions comme valeurs

Le type d'une fonction s'écrit `fn (int) int` - les paramètres entre parenthèses, puis le type de retour. Cela rend les fonctions transmissibles comme n'importe quelle autre valeur :

```v
fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn double(x int) int {
    return x * 2
}

fn main() {
    println(apply(double, 21))
    square := fn (x int) int {
        return x * x
    }
    println(apply(square, 7))
}
```
```output
42
49
```

Les fonctions anonymes écrites avec `fn (...) { ... }` sont approfondies dans [Fonctionnalités fonctionnelles](ch11-functional-features.md).

## Récursion

Une fonction peut s'appeler elle-même ; le cas de base l'arrête :

```v
fn fact(n int) int {
    if n <= 1 {
        return 1
    }
    return n * fact(n - 1)
}

fn main() {
    println(fact(5))
}
```
```output
120
```

## Fonctions qui peuvent échouer

Un type de retour `?T` signifie « une valeur ou rien », et `!T` signifie « une valeur ou une erreur ». L'appelant doit gérer l'échec avant d'utiliser la valeur :

```v ignore
fn parse_port(s string) !int {
    n := s.int()
    if n < 1 || n > 65535 {
        return error('not a port: ${s}')
    }
    return n
}
```

C'est le sujet de [Gestion des erreurs](ch09-error-handling.md).

## Pour aller plus loin

- Les fonctions n'ont pas de valeur de paramètre par défaut et V n'a pas de surcharge : chaque nom est déclaré une fois.
- Tout ce qui est déclaré dans une fonction lui est local ; rien ne fuit, sauf par la valeur de retour (ou un argument `mut`).
- `@[inline]` demande au compilateur d'inliner une petite fonction - une indication pour les chemins chauds, couverte dans [Performance](ch19-performance-and-benchmarking.md).

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `mut` sur un paramètre `int` | Erreur de compilation : les arguments mutables ne sont autorisés que pour les tableaux, interfaces, maps, pointeurs, structs ou leurs alias | Renvoyez la nouvelle valeur |
| Modifier un paramètre | Erreur de compilation : il est immuable | Déclarez-le `mut` (structs/tableaux) ou renvoyez une valeur |
| Oublier le type de retour | La fonction ne peut pas renvoyer de valeur | Ajoutez `int`, `string`, ... après les paramètres |
| Deux fonctions du même nom | Erreur de compilation | Renommez-en une |

## Exercices

1. Écrivez `max(a int, b int) int` sans utiliser de fonction intégrée.
2. Écrivez `count_vowels(s string) int`, puis affichez-le pour `'naïve'`.
3. Écrivez un `fib(n int) int` récursif et comparez `fib(10)` avec une version itérative.

## Suivant

[Commentaires](ch03-04-comments.md)
