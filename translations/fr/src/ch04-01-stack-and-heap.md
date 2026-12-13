# Pile et tas

Chaque valeur qu'un programme crée vit quelque part en mémoire. V utilise deux régions pour cela, et la différence explique l'essentiel de ce que signifie « gestion de la mémoire » : la **pile** est rapide, petite et automatique ; le **tas** est grand, flexible et a besoin d'une politique de libération.

## La pile

Chaque appel de fonction obtient une frame sur la pile, contenant ses variables locales et son adresse de retour. La pile grandit et rétrécit au fil des appels, et une frame est libérée à l'instant où sa fonction se termine - sans comptabilité, sans collecteur.

Ce qui y vit : les valeurs dont la taille est connue à la compilation - nombres, booléens, runes, valeurs de struct, tableaux à taille fixe, pointeurs.

```v
struct Point {
    x int
    y int
}

fn main() {
    n := 42
    p := Point{x: 1, y: 2}
    println('${n} ${p}')
}
```
```output
42 Point{
    x: 1
    y: 2
}
```

## Le tas

Le tas est pour les choses dont la taille ou la durée de vie n'est pas connue quand la fonction est compilée : un tableau qui grandit, une chaîne construite à l'exécution, des données renvoyées par une fonction et utilisées après la disparition de sa frame.

```v
fn main() {
    mut big := []int{}
    for i in 0 .. 1000 {
        big << i
    }
    println(big.len)
}
```
```output
1000
```

L'allocation sur le tas est plus lente qu'un simple décalage de pile, et - c'est le point important - quelque chose doit décider quand la mémoire est libérée. C'est le travail du [ramasse-miettes](ch04-02-garbage-collection.md), de [l'autofree](ch04-03-autofree.md), ou de vous.

## Une variable n'est pas les données

Pour les types dynamiques, la variable contient un petit en-tête - pointeur, longueur, capacité - tandis que les éléments vivent dans un tampon sur le tas. Copier la variable copie l'en-tête, pas le tampon :

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a
    b[0] = 99
    println(a)
}
```
```output
[99, 2, 3]
```

Les deux noms voient `[99, 2, 3]`. [Références](ch04-04-references.md) approfondit ce qui est partagé et ce qui est copié.

## Valeurs qui s'échappent

Une valeur qui doit survivre à sa fonction ne peut pas rester sur la frame de pile de cette fonction, donc V la place sur le tas :

```v
fn make() []int {
    mut v := []int{}
    v << 1
    v << 2
    return v
}

fn main() {
    println(make())
}
```
```output
[1, 2]
```

## Vous ne placez pas les valeurs vous-même

Il n'y a ni `new` ni `malloc` dans le code V normal. Le compilateur décide où va une valeur ; vous choisissez la *politique* mémoire (mode GC) et, quand vous en avez besoin, vous demandez une adresse avec `&`.

## Pour aller plus loin

- La pile est petite (quelques mégaoctets au plus) et le tas est limité par la machine. Une récursion profonde fait grandir la pile ; les grosses données appartiennent au tas.
- `unsafe { &x }` vous donne l'adresse d'une valeur de pile. Cette adresse n'est valide que tant que la frame vit - ne la renvoyez jamais.
- `v -stats run main.v` rapporte les allocations, ce qui est la façon honnête de voir si un chemin chaud est chargé en tas avant de l'optimiser.

## Référence

| | Pile | Tas |
|---|---|---|
| Taille | Petite, fixe par frame | Grande, grandit à la demande |
| Vitesse | Très rapide | Plus lent |
| Libération | Automatiquement au retour | Par le mode GC, autofree ou vous |
| Contient | Nombres, bools, runes, structs, tableaux fixes, pointeurs | Tampons de tableaux, tables de map, chaînes, valeurs échappées |
| Partagé entre appels | Non | Oui, via en-têtes et pointeurs |

## Exercices

1. Prédisez où vivent `x := 5`, `[2]int{}` et `[1, 2, 3]`, puis expliquez chacun.
2. Écrivez une fonction qui renvoie une chaîne construite localement, et expliquez pourquoi la chaîne survit au retour.

## Suivant

[Ramasse-miettes](ch04-02-garbage-collection.md)
