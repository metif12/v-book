# Chapitre 2 : Créer un projet

Un programme, c'est plus qu'un fichier. Un projet V a une arborescence de dossiers, un manifeste, un formateur et des tests - et `v` vous donne les quatre. Ce chapitre met en place le flux de travail que vous utiliserez pour tous vos projets ensuite.

## Ce que vous allez apprendre

- [Structure du projet](ch02-01-project-structure.md) - dossiers, modules et point d'entrée.
- [v.mod](ch02-02-vmod.md) - le manifeste du projet et ses dépendances.
- [Formatage avec v fmt](ch02-03-formatting.md) - un style canonique unique, écrit par l'outil.
- [Tests avec v test](ch02-04-testing.md) - des tests qui s'exécutent en une commande.

## Un avant-goût

`v init` échafaude un projet dans le répertoire courant. Son `main.v` est le programme que vous connaissez déjà :

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

Puis les quatre commandes du chapitre :

```bash
v run .        # run the project
v fmt -w .     # format it
v test .       # run its tests
v mod graph    # inspect its dependencies
```

## Comment lire ce chapitre

- **Nouveau en V :** suivez les quatre pages dans l'ordre - elles s'appuient les unes sur les autres.
- **Venant d'un autre langage :** les différences intéressantes sont la règle V d'un module par répertoire et l'absence de fichier de gestionnaire de paquets au-delà de `v.mod`.
- **Vous montez un nouveau projet :** les tableaux de référence de [Structure du projet](ch02-01-project-structure.md) et de [v.mod](ch02-02-vmod.md) suffisent.

## Résumé

Vous avez maintenant un projet qui s'exécute, se formate et se teste tout seul. Le chapitre suivant, c'est le langage lui-même.

## Suivant

[Chapitre 3 : Concepts courants](ch03-common-concepts.md)
