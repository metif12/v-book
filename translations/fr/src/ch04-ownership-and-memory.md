# Chapitre 4 : Propriété et mémoire

Chaque programme gère de la mémoire : il crée des valeurs, les utilise, et doit finalement les laisser partir. Les langages diffèrent sur qui est responsable de cette dernière étape. La réponse de V est sûre par défaut - un ramasse-miettes - avec des moyens explicites de reprendre le contrôle quand vous en avez besoin.

Ce chapitre construit le modèle mental. Les cinq sections vont plus loin :

- [Pile et tas](ch04-01-stack-and-heap.md) - où vivent les valeurs.
- [Ramasse-miettes](ch04-02-garbage-collection.md) - la politique par défaut de libération de la mémoire.
- [Autofree](ch04-03-autofree.md) - libérer sans collecteur.
- [Références](ch04-04-references.md) - comment les valeurs sont partagées et modifiées.
- [Memory Internals](ch04-05-memory-internals.md) - layout, attributes and the collector reference.

## Le modèle en une image

Trois questions couvrent tout le chapitre :

1. **Où vit une valeur ?** Sur la pile (rapide, petite, libérée au retour) ou sur le tas (dynamique, partagé, libéré par une politique).
2. **Qui libère la mémoire du tas ?** Par défaut le ramasse-miettes Boehm. Vous pouvez choisir `-gc none`, `-prealloc` ou `-autofree` à la place.
3. **Qui peut modifier une valeur ?** Seule une variable `mut` ou un argument `mut` - et pour un champ de struct, seul un champ déclaré `mut`.

## Copier versus partager

Les types valeur se copient à l'affectation :

```v
struct Point {
mut:
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    mut b := a
    b.x = 99
    println(a)
    println(b)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 99
    y: 2
}
```

`a` est inchangé : `b` est une copie indépendante.

Les tableaux se comportent différemment - la variable est un en-tête pointant vers un tampon partagé :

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

Les deux afficheraient `[99, 2, 3]`. Utilisez `.clone()` quand vous voulez un tableau indépendant. [Références](ch04-04-references.md) explique les détails.

## Choisir une politique mémoire

| Votre situation | À utiliser |
|---|---|
| Un programme ordinaire, un serveur | Le GC par défaut - ne rien faire |
| Un outil éphémère ou une tâche par lots | `-gc none` |
| Un travail par lots ponctuel et mono-thread | `-prealloc` |
| Vous ne pouvez pas livrer un collecteur | `-autofree` |
| Attraper l'usage après déplacement à la compilation | `-ownership` |
| Vous voulez tester les courses | Le GC par défaut plus `-race` |

Les modes sont comparés dans [Ramasse-miettes](ch04-02-garbage-collection.md).

## Nouveau dans la série 0.5.x

V 0.5.2 a ajouté VGC (un collecteur concurrent mark-and-sweep) et le vérificateur optionnel `-ownership` qui rejette l'usage d'une valeur après son déplacement. Les deux sont couverts dans [Ramasse-miettes](ch04-02-garbage-collection.md).

## Résumé

Vous connaissez maintenant la forme de l'histoire mémoire de V : placement sur la pile et le tas, un GC par défaut, des modes manuels optionnels, et `mut` qui contrôle ce qui peut changer. Dans le chapitre suivant, nous regardons les structs - la principale façon de regrouper des données en V.

## Suivant

[Chapitre 5 : Structs](ch05-structs.md)
