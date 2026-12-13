# Annexe B : Opérateurs

V a l'ensemble d'opérateurs que vous attendez d'un langage de la famille C, avec quelques règles propres : les opérations ne convertissent pas les types implicitement, et `&&`/`||` court-circuitent.

## Arithmétique

```v
fn main() {
    println(1 + 2 * 3)
    println(7 / 2)
    println(7 % 2)
    println(2 ** 10)
}
```
```output
7
3
1
1024
```

| Opérateur | Signification |
|---|---|
| `+` | Addition (aussi concaténation de chaînes) |
| `-` | Soustraction |
| `*` | Multiplication |
| `/` | Division - tronque pour les entiers |
| `%` | Reste (modulo) |
| `**` | Puissance (nouveau dans la série 0.5.x) |

Les opérandes doivent partager un type : `1 + 2.0` ne compile pas. Convertissez explicitement (`f64(1) + 2.0`).

## Chaînes

```v
fn main() {
    name := 'V'
    mut s := 'Hello, ' + name
    s += '!'
    println(s)
}
```
```output
Hello, V!
```

`+` concatène des chaînes ; `+=` ajoute. Il n'y a pas d'opérateur de répétition de chaîne.

## Comparaison

| Opérateur | Signification |
|---|---|
| `==` | Égal |
| `!=` | Différent |
| `<` | Inférieur à |
| `>` | Supérieur à |
| `<=` | Inférieur ou égal |
| `>=` | Supérieur ou égal |

Les comparaisons renvoient `bool` et exigent des opérandes comparables du même type.

## Logique

```v
fn boom() bool {
    println('boom')
    return true
}

fn main() {
    println(1 < 2)
    println(1 == 2)
    println(false && boom())
    println(true || boom())
}
```
```output
true
false
false
true
```

| Opérateur | Signification |
|---|---|
| `&&` | ET logique |
| `\|\|` | OU logique |
| `!` | NON logique |

`boom()` ne s'exécute jamais : l'opérande gauche décide déjà du résultat. C'est le court-circuit.

## Binaire

```v
fn main() {
    println(10 & 6)
    println(10 | 6)
    println(10 ^ 6)
    println(~10)
    println(1 << 4)
    println(16 >> 2)
}
```
```output
2
14
12
-11
16
4
```

| Opérateur | Signification |
|---|---|
| `&` | ET binaire |
| `\|` | OU binaire |
| `^` | XOR binaire |
| `~` | NON binaire |
| `<<` | Décalage à gauche |
| `>>` | Décalage à droite |

Ils fonctionnent sur les types entiers.

## Affectation

```v
fn main() {
    mut x := 10
    x += 5
    x -= 3
    x *= 2
    x /= 4
    x %= 4
    println(x)
    mut bits := 12
    bits &= 10
    bits |= 1
    bits ^= 15
    bits <<= 2
    bits >>= 1
    println(bits)
}
```
```output
2
12
```

| Opérateur | Signification |
|---|---|
| `=` | Affecte à une variable existante |
| `:=` | Déclare et initialise |
| `+=` `-=` `*=` `/=` `%=` | Arithmétique et affectation |
| `&=` `\|=` `^=` `<<=` `>>=` | Binaire et affectation |

## Incrément et décrément

`++` et `--` sont des instructions, pas des expressions :

```v
fn main() {
    mut i := 0
    i++
    i++
    i--
    println(i)
}
```
```output
1
```

## Appartenance et plage

```v
fn main() {
    println(3 in [1, 2, 3])
    println('a' in {'a': 1})
    for i in 0 .. 3 {
        println(i)
    }
}
```
```output
true
true
0
1
2
```

| Opérateur | Signification |
|---|---|
| `in` | Appartenance à un tableau ou une map |
| `is` | Test de type (interfaces et types somme) |
| `..` | Plage, borne supérieure exclue |

## Priorité en pratique

En cas de doute, ajoutez des parenthèses. Ces expressions montrent comment V les groupe réellement - les valeurs affichées sont la réponse :

```v
fn main() {
    println(1 + 2 * 3)
    println(1 << 2 + 1)
    println(1 & 3 == 3)
    println(true || false && false)
}
```
```output
7
5
false
true
```

## Pas des opérateurs

V n'a pas de ternaire `? :` - utilisez une expression `if` à la place :

```v
fn main() {
    n := 5
    println(if n % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
odd
```

`&` (adresse) et `*` (déréférencement) sont couverts dans [Références](ch04-04-references.md).

## Suivant

[Annexe C : Référence de syntaxe V](appendix-c-syntax-reference.md)
