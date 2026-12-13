# La feuille de route de V

Un parcours à travers ce livre, du premier `println` jusqu'à un programme que vous mettriez entre les mains de quelqu'un d'autre. Chaque étape nomme le chapitre qui l'enseigne, afin que la feuille de route et le livre se lisent ensemble.

## Ce que construit un développeur V

V est un langage compilé à typage statique pour des logiciels maintenables, avec une bibliothèque standard qui couvre la plupart des besoins d'un programme. Il compile vers C, donc les binaires sont aussi rapides que du C et n'ont pas de runtime à installer. Les développeurs l'utilisent pour des outils en ligne de commande, des services web, des utilitaires multiplateformes et des logiciels qui doivent dialoguer avec C — pilotes, noyaux, graphismes, embarqué.

Le rôle relève surtout du travail de tout langage compilé : écrire le code, garder la structure simple, le tester, le profiler, livrer un seul binaire. Ce qui change avec V, c'est le peu de choses qui séparent l'intention du code machine.

## Le parcours

Parcourez les étapes dans l'ordre. Chacune se termine par quelque chose que vous pouvez exécuter.


```roadmap
Stage 1 — The language
  Install V and run your first program | ch01-01-installation
  Read a program out loud | ch01-02-hello-world
  Set up the workflow: v fmt and v test | ch02-building-a-project
  Learn the core concepts | ch03-common-concepts
  Model data with structs, enums and match | ch05-structs
  Split a program into modules | ch07-modules-and-packages
Stage 2 — Data and errors
  Arrays, maps and the methods that replace loops | ch08-collections
  ?T for a value that may not exist, !T for one that can fail | ch09-error-handling
  Stack, heap and the GC modes | ch04-ownership-and-memory
Stage 3 — Build something a stranger can use
  Tests first: _test.v and assert | ch11-testing
  Ship a command-line tool | ch12-io-project
  Closures, map, filter and sort with a comparator | ch13-functional-features
  Goroutines, channels and shared state | ch14-concurrency
  Routes, JSON, templates, middleware, static files | ch15-veb-web-framework
  Call C, and let C call you | ch16-c-interop
  Store data in SQL with the ORM | ch23-orm
Stage 4 — Go deeper
  Generics and comptime | ch17-advanced-features
  What the compiler checks, and what it cannot prove | ch24-formal-verification
  GC modes, autofree and what a profile says | ch18-memory-management
  Measure: stopwatches and v -profile | ch22-performance-and-benchmarking
  The toolchain: v -check, v clean, v doctor | ch19-tooling
  Cross-compile and ship one binary | ch21-cross-compilation-and-deployment
  A whole application | ch20-final-project
```


## Choisir une piste

Les étapes ci-dessus sont communes à tout programme V. Ce que vous construisez ensuite dépend de ce que vous voulez faire de V, et chaque piste réutilise différentes parties du livre.

| Piste | Ce qu'il faut | Où dans ce livre |
|-------|---------------|--------------------|
| Outils CLI | module `os`, arguments, codes de sortie, tests | [Projet E/S](ch12-io-project.md), [Tests](ch11-testing.md) |
| Services web | veb, JSON, SQL | [Veb](ch15-veb-web-framework.md), [ORM](ch23-orm.md) |
| Systèmes et bas niveau | mémoire, unsafe, interop C | [Interop C](ch16-c-interop.md), [Gestion mémoire](ch18-memory-management.md) |
| Graphismes et jeux | `gg`, `sokol`, le module UI | [Fonctionnalités avancées](ch17-advanced-features.md) |
| Scripts et automatisation | `.vsh`, `os.exec`, `os.system` | [Outillage](ch19-tooling.md) |
| Compilateurs et métaprogrammation | comptime `$for`, `$if`, réflexion | [Fonctionnalités avancées](ch17-advanced-features.md), [Génériques](ch10-generics.md) |

## Projets, par ordre de difficulté

1. **Un compteur de mots** — un fichier en entrée, un tableau en sortie. Étape 3.
2. **Une API JSON avec veb et SQLite** — routes, persistance, gestion des erreurs. Étape 3.
3. **Un générateur de site statique** — du Markdown en entrée, du HTML en sortie, une CLI autour. Ce livre en est un.
4. **Un serveur de chat** — goroutines, canaux, un port.
5. **Un banc d'essai de benchmarks** — chronomètres, `v -profile`, et un rapport que vous montreriez à quelqu'un. Étape 4.

## Questions fréquentes

**Est-ce que V est utilisé en production ?** V est pré-1.0 et le langage est stable, mais des changements cassants surviennent encore avant le gel de la 1.0, et la bibliothèque standard grandit après sans casser. Épinglez une version si vous dépendez d'une, et attendez-vous à lire un journal de changements.

**En quoi V est-il vraiment bon ?** Des programmes rapides avec de petits binaires, du code qui reste lisible, et l'appel à C. Si un projet est un outil en ligne de commande, un service, ou une mécanique qui doit parler à une bibliothèque C existante, V y est à son meilleur.

**Puis-je utiliser V pour <telle chose> ?** Il existe des applications veb, des interfaces en terminal, des programmes graphiques et des composants de système d'exploitation écrits en V. Ce qui n'existe pas encore, c'est un écosystème de paquets profond : la bibliothèque standard couvre beaucoup, et VPM est petit, donc prévoyez du temps pour le code que vous auriez sinon installé.

**Combien de temps prend ce livre ?** La documentation de V est conçue pour être lue en un week-end ; ce livre va plus loin, avec plus d'exemples et le raisonnement derrière eux. Lire et exécuter chaque chapitre représente quelques soirées de travail, pas quelques heures.
