# Système de modules

Un programme V est un ensemble de modules. Un module est un répertoire de fichiers `.v` qui partagent un espace de noms : chaque déclaration de ce répertoire voit toutes les autres, quel que soit le fichier où elle vit. Les imports connectent les modules, et le nom du module est ce que vous écrivez avant le point.

C'est pour cela qu'un projet V reste lisible en grandissant. Vous découpez le code en dossiers par responsabilité, chaque dossier obtient un espace de noms, et un fichier ne peut atteindre un autre dossier que par un `import` explicite.

## Les bases

### Un programme est un module

Chaque fichier `.v` appartient à un module. Le point d'entrée est `fn main()` dans le module `main`, et un fichier sans déclaration de module fait partie de `main` :

```v
fn main() {
    println('hello from module main')
}
```
```output
hello from module main
```

Écrire la déclaration explicitement est permis aussi, et utile quand un fichier n'est pas visiblement le point d'entrée :

```v
module main

fn main() {
    println('explicit module main')
}
```
```output
explicit module main
```

### Importer un module

`import` amène un autre module dans le fichier. Vous appelez ensuite ses déclarations publiques à travers le nom du module :

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.max(2, 7))
}
```
```output
4.0
7
```

Un import est par fichier, pas par projet. Un autre fichier du même module doit écrire son propre `import` s'il veut aussi utiliser `math`.

### Votre propre module

Un module est simplement un répertoire à côté de votre code :

```
my_project/
├── v.mod
├── main.v
└── calc/
    ├── calc.v
    └── extra.v
```

`calc/calc.v` déclare le module et marque avec `pub` ce que l'extérieur peut utiliser :

```v ignore
module calc

pub const version = '1.0'

pub fn add(a int, b int) int {
    return a + b
}

fn secret() int {
    return 42
}
```

`calc/extra.v` est un second fichier du même module. Il partage l'espace de noms, donc il appelle `add` et `secret` sans rien importer :

```v ignore
module calc

pub fn double(x int) int {
    return add(x, x)
}

pub fn answer() int {
    return secret()
}
```

`main.v` importe le répertoire par son nom de module :

```v ignore
import calc

fn main() {
    println(calc.add(2, 3))
    println(calc.double(4))
    println(calc.answer())
    println(calc.version)
}
```

### Exécuter un projet

Il y a deux commandes différentes, et la différence compte :

```bash
v run .          # compile every .v file in the main module directory
v run main.v     # compile just this file
```

`v run .` est la commande de projet. Si `main.v` appelle un auxiliaire qui vit dans `util.v`, seul `v run .` le voit ; `v run main.v` signale `unknown function: helper`. Utilisez `v run .` pendant le développement d'un programme multi-fichiers.

### Imports sélectifs et alias

L'import complet n'est pas la seule forme. Les accolades amènent des noms précis dans la portée, et `as` renomme le module :

```v
import math as m

fn main() {
    println(m.abs(-3))
}
```
```output
3
```

```v
import math { max, min }

fn main() {
    println(max(2, 7))
    println(min(2, 7))
}
```
```output
7
2
```

Un import sélectif reste un import de module - le compilateur vérifie que chaque nom listé existe et est public.

### Sous-modules

Un répertoire à l'intérieur d'un répertoire de module est un sous-module. Son nom de module est son propre nom de répertoire, et le chemin d'import les joint avec un point :

```
shapes/
├── shapes.v          module shapes
└── circle/
    └── circle.v      module circle
```

```v ignore
// shapes/circle/circle.v
module circle

import math

pub fn area(r f64) f64 {
    return math.pi * r * r
}

pub fn name() string {
    return 'circle'
}
```

```v ignore
// main.v
import shapes.circle

fn main() {
    println(circle.area(2))
    println(circle.name())
}
```

Le chemin d'import est `shapes.circle`, mais le nom que vous appelez est le dernier segment : `circle.area`, pas `shapes.circle.area`.

### v.mod

`v.mod` marque la racine d'un projet et le décrit :

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Une compilation simple ne l'exige pas - `v run .` compile un dossier sans lui - mais VPM, `v link` et la résolution des dépendances le lisent, donc tout projet destiné à être partagé ou installé devrait en avoir un. La liste `dependencies` est ce que `v install` sans argument installe.

### Initialisation de module

Un module peut déclarer `fn init()`. Elle s'exécute une fois quand le module est importé, avant `main` :

```v ignore
// db/db.v
module db

fn init() {
    println('db ready')
}

pub fn connect() string {
    return 'connected'
}
```

Gardez `init` petite. Elle s'exécute comme effet de bord d'un import, ce qui en fait un mauvais endroit pour du travail que l'appelant n'attend pas.

## Pour aller plus loin

- **Un espace de noms par module.** Tous les fichiers d'un répertoire le partagent. L'ordre des fichiers n'importe pas, et un auxiliaire privé de `calc.v` est appelable depuis `extra.v`.
- **Le nom du module doit correspondre au nom du répertoire.** Un répertoire `calc` dont un fichier dit `module maths` échoue avec `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'`.
- **Le chemin de recherche** est le dossier du projet, `vlib` (la bibliothèque standard), et les dossiers globaux de modules (VMODULES). C'est pourquoi `import math` trouve la bibliothèque standard tandis que `import calc` trouve votre dossier.
- **Constantes de localisation à la compilation.** `@MOD` est le nom du module courant et `@FILE` le chemin du fichier courant :

  ```v
  fn main() {
      println(@MOD)
  }
  ```
```output
main
```

  Dans un module de bibliothèque, `@MOD` affiche le nom de ce module ; dans un programme, il affiche `main`.
- **La documentation suit la visibilité.** `v doc calc` affiche l'API publique du module - constantes, fonctions, types et méthodes `pub` - ce qui en fait un moyen rapide de revoir ce qu'un module expose réellement.
- **Ne réutilisez pas un nom de la bibliothèque standard.** Un module local appelé `math` entre en collision avec `vlib/math` au niveau C (`conflicting types for 'math__abs'`). Choisissez un nom propre au projet.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `module maths` dans un répertoire appelé `calc` | `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'` | Faites en sorte que le nom du module égale le nom du répertoire |
| `v run main.v` alors qu'un auxiliaire vit dans `util.v` | `unknown function: helper` | Utilisez `v run .` |
| Importer un module et ne jamais l'utiliser | Avertissement : `module 'os' is imported but never used` | Retirez l'import, ou écrivez `import os as _` |
| Nommer un module d'après un module de la bibliothèque standard | Un conflit de type au niveau C à la compilation | Choisissez un nom de module unique |
| Appeler `shapes.circle.area()` pour `import shapes.circle` | `unknown function` sur `shapes` | Appelez `circle.area()` |
| Oublier `pub` sur la fonction importée | `function ... is private` | Marquez la déclaration `pub` |

## Référence

| Forme | Signification |
|---|---|
| `module name` | Déclare le module de ce fichier (facultatif pour `main`) |
| `import m` | Importe le module `m`, appelé `m.fn()` |
| `import m { a, b }` | Importe le module `m`, amène `a` et `b` dans la portée |
| `import m as x` | Importe le module `m`, appelé `x.fn()` |
| `import parent.child` | Importe un sous-module, appelé `child.fn()` |
| `pub fn f()` | Exporte une fonction vers d'autres modules |
| `pub const c = 1` | Exporte une constante |
| `pub struct S {}` | Exporte un type |
| `fn init()` | S'exécute une fois quand le module est importé |
| `@MOD` / `@FILE` | Nom du module courant / chemin du fichier |
| `v run .` | Compile et exécute le module main du répertoire courant |
| `v run file.v` | Compile et exécute un fichier |
| `v doc m` | Affiche l'API publique du module `m` |

## Exercices

1. Créez un module `greet` avec `pub fn hello(name string) string`, importez-le depuis `main.v`, et lancez le projet avec `v run .`.
2. Découpez un programme en deux fichiers du même module : un auxiliaire privé dans `util.v` utilisé par `main.v`. Confirmez que `v run main.v` échoue et que `v run .` réussit.
3. Ajoutez un sous-module `shapes/circle` et importez-le comme `shapes.circle`. Expliquez pourquoi l'appel est `circle.area(2)` et non `shapes.circle.area(2)`.

## Suivant

[Visibilité](ch07-02-visibility.md)
