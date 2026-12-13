# Structure du projet

Un projet V est un répertoire. V compile les fichiers `.v` qui s'y trouvent, cherche les modules dans ses sous-répertoires, et lit un `v.mod` à la racine quand il a besoin de connaître le nom et les dépendances du projet.

## Le plus petit projet

```
my_project/
├── v.mod
└── main.v
```

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

`module main` déclare que ce fichier fait partie du module exécutable ; `fn main()` est le point d'entrée. Depuis l'intérieur du dossier, `v run .` le compile et l'exécute.

## Les modules sont des répertoires

Un sous-répertoire est un module, et `module <name>` doit correspondre au nom du répertoire :

```
my_project/
├── main.v
├── math/
│   └── vector.v     // module math
└── text/
    └── wrap.v       // module text
```

```v ignore
import math

fn main() {
    println(math.add(2, 3))
}
```

La bibliothèque standard de V suit la même règle : `vlib/os/` est `module os`. Le chemin de recherche des modules est d'abord le dossier du projet, puis `vlib`, puis les dossiers de modules globaux - c'est pourquoi un module local masque un paquet installé portant le même nom.

## v.mod

Le manifeste à la racine. Il est facultatif pour un fichier unique, et utile pour tout ce qui est publié ou dépend de paquets - voir [v.mod](ch02-02-vmod.md).

## Les tests vivent à côté du code

Un fichier se terminant par `_test.v` appartient au même module et est exécuté par `v test .` :

```
my_project/
├── math/
│   ├── vector.v
│   └── vector_test.v
```

## Créer un projet

```bash
v init
```

`v init` échafaude un projet dans le répertoire courant (il pose quelques questions) : un `main.v` avec Hello World, un `v.mod` nommé d'après le dossier, et un `.gitignore`. `v new my_project` fait de même dans un nouveau dossier. Ajoutez `--agents-md` si vous voulez aussi un `AGENTS.md` pour les agents de codage IA.

## Un vrai exemple : ce livre

```
v-book/
├── v.mod                # the project manifest
├── src/                 # the book's Markdown pages
├── site/                # the site generator (V)
├── tools/               # CI gates (V scripts)
├── static/              # CSS, JS, images
└── translations/        # 16 translated editions
```

`v run site` exécute le générateur dans `site/`, qui est un dossier avec `main.v` comme n'importe quel autre projet exécutable.

## Pour aller plus loin

- `v run <dir>` exécute le `main.v` d'un répertoire - `v run .` pour le répertoire courant.
- Seuls les fichiers du même répertoire partagent un module ; les imports traversent les répertoires.
- Le code spécifique à une plateforme vit dans les fichiers `*_windows.v`, `*_linux.v` - V choisit automatiquement les bons.
- Les scripts d'extension `.vsh` sont des outils exécutables, pas des modules de projet - c'est ainsi que fonctionne `tools/code_check.vsh`.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `module foo` dans un répertoire nommé `bar` | L'import ne résout rien | Renommez le répertoire ou le module |
| Deux fonctions `main` dans un module | Erreur de compilation | Un point d'entrée par programme |
| Lancer `v run` dans un sous-répertoire | Il compile ce dossier seul et échoue s'il n'a pas de point d'entrée | Lancez depuis la racine du projet |

## Exercices

1. Créez un projet avec `v init`, ajoutez un module `greet/` et importez-le depuis `main.v`.
2. Lancez `v run .` depuis la racine, puis depuis l'intérieur de `greet/`, et comparez.
3. Où `v test .` cherche-t-il les tests ?

## Suivant

[v.mod](ch02-02-vmod.md)
