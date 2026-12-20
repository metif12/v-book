# Chapitre 7 : Modules et paquets

Les programmes grandissent en se découpant. V le fait avec les modules : un module est un répertoire de fichiers `.v` partageant un même espace de noms, et `import` est le seul moyen pour un module d'atteindre un autre. Ce chapitre couvre les règles de disposition, ce qu'un module expose à ses importateurs, et comment les paquets voyagent entre machines avec VPM.

## Les bases

Un module est un dossier. `main.v` à la racine du projet est le module `main`, et chaque sous-dossier peut être un module à part :

```
my_project/
├── v.mod
├── main.v
└── math/
    └── math.v
```

```v ignore
// math/math.v
module math

pub fn add(a int, b int) int {
    return a + b
}
```

```v ignore
// main.v
import math

fn main() {
    println(math.add(2, 3))
}
```

Le nom d'import est le nom du dossier, et `pub` est ce qui rend `add` appelable de l'extérieur. Tout ce qui n'a pas `pub` reste à l'intérieur du module.

Le même mécanisme atteint la bibliothèque standard :

```v
import math

fn main() {
    println(math.sqrt(144))
    println(math.min(3, 5))
}
```
```output
12.0
3
```

Les modules peuvent aussi venir de VPM, le registre de paquets de V. `v install` place un paquet dans le dossier global de modules et l'import est identique :

```bash
v install PACKAGE
```

## Les trois pièces

| Page | La question à laquelle elle répond |
|---|---|
| [Système de modules](ch07-01-module-system.md) | Comment les fichiers et dossiers sont-ils organisés en modules, et comment `import` résout-il ? |
| [Visibilité](ch07-02-visibility.md) | Que peut voir et utiliser un autre module ? |
| [VPM](ch07-03-vpm.md) | Comment les paquets sont-ils installés, liés, mis à jour et supprimés ? |

## Pour aller plus loin

- **Un module est un espace de noms, pas un fichier.** Chaque fichier `.v` d'un répertoire partage l'espace de noms, donc découper un module en plusieurs fichiers ne change rien pour les importateurs.
- **L'import est par fichier.** Deux fichiers d'un même module ont chacun besoin de leur propre `import` avant d'utiliser un autre module.
- **Le défaut est privé.** Les fonctions, constantes, types et champs sont cachés jusqu'à ce qu'ils soient marqués `pub`, et les champs d'une struct ont leur propre visibilité, séparée de celle de la struct.
- **Les paquets sont des modules.** VPM n'introduit pas un second genre de dépendance ; il place simplement les modules là où le chemin de recherche des imports peut les trouver.
- **`v.mod` décrit le projet.** Il nomme le projet et liste ses dépendances ; `v.mod.lock` enregistre les versions exactes résolues.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Dossier et déclaration `module` en désaccord | `bad module definition` | Faites correspondre les noms |
| `v run main.v` avec des auxiliaires dans un autre fichier | `unknown function` | `v run .` |
| Oublier `pub` | `function ... is private` | Exportez-la |
| Importer un paquet non installé | `cannot import module ... (not found)` | `v install PACKAGE` |
| Réutiliser un nom de module de la bibliothèque standard | Un conflit de type au niveau C | Choisissez un nom unique |

## Référence

| Commande | But |
|---|---|
| `v run .` | Compile et exécute le module courant |
| `v run file.v` | Compile et exécute un fichier |
| `v doc MODULE` | Affiche l'API publique d'un module |
| `v install PACKAGE` | Installe un paquet |
| `v search TERM` | Cherche dans VPM |
| `v mod why MODULE` | Montre la chaîne d'imports d'un module |

## Exercices

1. Découpez un petit programme en `main.v` plus un module `tools/` avec une fonction publique et un auxiliaire privé.
2. Marquez une struct `pub` mais laissez ses champs privés. Depuis un autre module, essayez de lire un champ puis ajoutez une méthode publique qui le fait pour vous.
3. Installez un paquet depuis VPM et importez-le. Puis lancez `v list` et `v why` pour voir comment le projet le connaît.

## Suivant

[Chapitre 8 : Collections](ch08-collections.md)
