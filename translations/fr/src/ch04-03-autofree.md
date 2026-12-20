# Autofree

Autofree est un mode où le compilateur insère les appels à `free` à votre place, en suivant la durée de vie de chaque valeur à la compilation au lieu d'exécuter un ramasse-miettes.

```bash
v -autofree main.v
```

## Sa façon de raisonner

Chaque valeur du tas a un propriétaire. Quand le propriétaire sort de sa portée, le compilateur place une libération à la fin de cette portée. Renvoyer une valeur transfère la propriété à l'appelant ; la stocker dans une struct la transfère là.

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data // ownership moves to the caller
}

fn main() {
    result := build(4)
    println(result)
}
```
```output
[0, 1, 2, 3]
```

## Ce qu'il vous coûte

Le compilateur ne peut libérer que ce qu'il peut suivre. Le code qui partage une valeur d'une façon que l'analyse ne peut pas prouver sûre est rejeté plutôt que fui, et les règles sont plus strictes que celles d'un collecteur à parcours. C'est pourquoi autofree est un choix pour les environnements contraints, pas le défaut.

## Quand l'utiliser

- Vous ne devez pas livrer de collecteur (cibles embarquées, WASM, code proche du temps réel).
- Vous voulez que la mémoire soit libérée de façon déterministe à la fin d'une portée.
- Pas pour les programmes ordinaires - le collecteur est plus indulgent ([Ramasse-miettes](ch04-02-garbage-collection.md)).

## Comparé au collecteur

| | GC (défaut) | Autofree |
|---|---|---|
| Qui libère | Le collecteur à l'exécution | Le compilateur, statiquement |
| Suit les données partagées | Oui | Seulement ce qu'il peut prouver |
| Pauses | Pauses de parcours | Aucune |
| Restrictions sur votre code | Aucune | Règles plus strictes |

## Référence

| Drapeau | Effet |
|---|---|
| `-autofree` | Insère des libérations en fin de portée au lieu de collecter |

## Exercices

1. Compilez l'exemple avec et sans `-autofree` et observez que les deux affichent le même résultat.
2. Expliquez pourquoi autofree ne peut pas suivre un tableau stocké à deux endroits.

## Autofree

`-autofree` fait insérer par le compilateur des appels `free` là où la durée de vie d'une valeur se termine, donc moins d'objets atteignent jamais le collecteur :

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data
}

fn main() {
    result := build(4)
    println(result)
}

// v -autofree main.v
```
```output
[0, 1, 2, 3]
```

Le compilateur libère ce qu'il peut prouver mort et laisse le reste au GC, donc autofree n'est pas un interrupteur qui supprime le collecteur - c'est un complément. Il est toujours marqué en cours de développement ; le collecteur par défaut reste le choix sûr. `-manualfree` désactive les libérations insérées, par compilation ou par fonction avec `@[manualfree]`.

## Suivant

[Références](ch04-04-references.md)
