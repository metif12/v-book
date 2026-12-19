# The Project

```
wordcount/
  v.mod
  main.v
```

Un seul fichier suffit pour un outil de cette taille. `main.v` contient la logique de comptage, l'analyseur d'arguments et `fn main` ; un fichier de test se placera à côté plus tard.

## Mise en place du projet

`v init` crée le fichier de module et un `main.v` hello-world :

```bash
mkdir wordcount
cd wordcount
v init
```

Il écrit un `v.mod` avec le nom du projet, et un `main.v` qui affiche `Hello World!`. À partir d'ici, nous remplaçons `main.v` par notre propre code et l'exécutons avec `v run .`.
