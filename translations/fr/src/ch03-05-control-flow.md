# Flux de contrôle

Les programmes décident et répètent. V a trois outils pour cela : `if`, `for` et `match` (qui a sa propre page dans [Enums et types somme](ch06-enums-and-sum-types.md)).

## If

La condition doit être un `bool`, les accolades sont toujours obligatoires, et les parenthèses des langages de type C sont facultatives :

```v
fn main() {
    age := 25
    if age >= 18 {
        println('Adult')
    } else if age >= 13 {
        println('Teenager')
    } else {
        println('Minor')
    }
}
```
```output
Adult
```

Il n'y a pas de notion de vérité implicite : `if 1 {` ou `if 'text' {` ne compilent pas. Comparez explicitement - `if items.len > 0 {` plutôt que `if items.len {`.

## If comme expression

Un `if` produit une valeur, donc il peut initialiser une variable ou s'insérer dans une autre expression :

```v
fn main() {
    age := 25
    category := if age >= 18 { 'adult' } else { 'minor' }
    println(category)
    println(if age % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
adult
odd
```

Les deux branches doivent produire le même type.

## For

V a un seul mot-clé de boucle, `for`, avec plusieurs formes :

| Forme | Itère sur |
|---|---|
| `for {}` | indéfiniment - sortez avec `break` |
| `for i := 0; i < n; i++ {}` | compteur de style C |
| `for i in 0 .. n {}` | une plage, `n` exclu |
| `for x in arr {}` | les valeurs d'un tableau |
| `for i, x in arr {}` | l'indice et la valeur d'un tableau |
| `for k, v in m {}` | la clé et la valeur d'une map |

```v
fn main() {
    for i in 0 .. 3 {
        println(i)
    }
    fruits := ['apple', 'banana']
    for i, fruit in fruits {
        println('${i}: ${fruit}')
    }
    m := {'a': 1}
    for k, v in m {
        println('${k}=${v}')
    }
}
```
```output
0
1
2
0: apple
1: banana
a=1
```

`0 .. 3` vaut `0, 1, 2` : la borne supérieure n'est pas incluse.

La forme de style C est là quand vous avez besoin d'un compteur que vous contrôlez vous-même :

```v
fn main() {
    for i := 0; i < 3; i++ {
        println(i)
    }
}
```
```output
0
1
2
```

## Break et continue

`break` quitte la boucle, `continue` saute à l'itération suivante :

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    mut total := 0
    for n in nums {
        if n == 4 {
            break
        }
        if n % 2 == 0 {
            continue
        }
        total += n
    }
    println(total)
}
```
```output
4
```

Cela ajoute 1 et 3, puis s'arrête à 4 : le total est 4.

Une boucle infinie avec un `break` est une façon normale d'écrire « répéter jusqu'à » :

```v
fn main() {
    mut guard := 0
    for {
        guard++
        if guard == 2 {
            break
        }
    }
    println(guard)
}
```
```output
2
```

## Match

Un `match` choisit une branche par valeur et est vérifié pour l'exhaustivité sur les enums :

```v
fn main() {
    color := 'blue'
    match color {
        'red' { println('Red!') }
        'blue' { println('Blue!') }
        else { println('Other color') }
    }
}
```
```output
Blue!
```

Voir [Filtrage par motif](ch06-03-pattern-matching.md) pour les plages, les types et les types somme dans les motifs.

## L'opérateur `in`

`in` teste l'appartenance à un tableau ou à une clé de map :

```v
fn main() {
    x := 3
    println(x in [1, 2, 3])
    ages := {'ada': 36}
    println('ada' in ages)
    println('bob' in ages)
}
```
```output
true
true
false
```

## Pour aller plus loin

- Une plage `a .. b` avec `a > b` s'exécute zéro fois, ce qui rend `for i in 0 .. n` sûr pour `n == 0`.
- L'ordre d'itération d'une map n'est pas garanti. Triez les clés si l'ordre compte.
- `for x in arr` copie chaque élément dans `x`. Pour modifier le tableau lui-même, indexez-le (`for i in 0 .. arr.len { ... arr[i] ... }`) ou utilisez une forme avec élément `mut` - les détails sont dans [Collections](ch08-collections.md).

## Erreurs courantes

| Erreur | Pourquoi | Correction |
|---|---|---|
| `if x {` avec un nombre | V n'a pas de vérité implicite | `if x != 0 {` |
| `if x = 1 {` | `=` affecte ; la condition a besoin d'un bool | `if x == 1 {` |
| Croire que `0 .. 5` inclut 5 | La fin est exclusive | Utilisez `0 .. 6` |
| Compter sur l'ordre d'une map | L'ordre d'itération peut changer | Triez les clés |

## Exercices

1. Affichez les nombres pairs de 0 à 20 avec une boucle sur une plage.
2. Trouvez le premier nombre d'un tableau divisible par 7, en utilisant `break`.
3. Réécrivez une boucle de style C en boucle sur une plage, et expliquez quand la forme de style C reste nécessaire.

## Suivant

[Chapitre 4 : Propriété et mémoire](ch04-ownership-and-memory.md)
