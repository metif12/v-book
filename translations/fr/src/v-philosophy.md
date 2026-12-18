# La philosophie et les objectifs de V

V se décrit en une phrase : *simple, rapide, sûr, compilé - pour développer des logiciels maintenables*. Cette phrase est un cahier des charges, et la plupart des règles du langage en découlent. Connaître ce cahier des charges rend V plus facile à apprendre : quand une règle paraît inhabituelle, il y a généralement une raison que vous pouvez nommer.

## Simple

V vise à être un petit langage que vous pouvez apprendre en un week-end et garder en tête. La plupart du temps, il n'y a qu'une façon de faire les choses, donc du code écrit par des inconnus paraît familier :

- Pas d'héritage, pas d'exceptions, pas de null (en dehors de `unsafe`), pas de valeurs indéfinies.
- Un seul style officiel, imposé par `v fmt` - il n'y a rien à discuter.
- Un petit ensemble de mots-clés et d'opérateurs (voir l'[Annexe A](appendix-a-keywords.md) et l'[Annexe B](appendix-b-operators.md)).
- Les génériques, les types somme et le code à la compilation sont là, mais s'écrivent simplement.

Le but n'est pas le minimalisme pour lui-même. Un langage plus petit est plus facile à lire, plus facile à enseigner, et plus facile à garder stable.

## Rapide

Rapide veut dire deux choses en V :

- **Compilation rapide.** Le compilateur est écrit en V et conçu pour se compiler lui-même et compiler des projets ordinaires rapidement. C'est pourquoi la boucle édition-exécution paraît instantanée et pourquoi `v run` est utilisé partout dans ce livre.
- **Programmes rapides.** V compile vers du C lisible par défaut, donc la chaîne d'outils C fait l'optimisation lourde, et un programme V obtient la même performance que le C équivalent. Il n'y a pas de runtime à installer : un serveur web est un petit binaire.

## Sûr

La sûreté en V tient surtout aux valeurs par défaut :

- Les variables et les structs sont immuables sauf si vous les marquez `mut`.
- Les arguments de fonction sont immuables sauf si l'appelant écrit `mut`.
- Les tableaux et les chaînes ont une vérification des bornes.
- Il n'y a pas de null. Une valeur qui peut manquer est `?T`, et une qui peut échouer est `!T` - et le compilateur vous oblige à gérer les deux.
- Les types somme plus `match` rendent explicite le « une de ces formes ».

Ces choix coûtent un peu de frappe et économisent une classe de bugs. Le chapitre 9 couvre le modèle d'erreurs ; le chapitre 4 couvre la mémoire et la propriété.

## Maintenable

La maintenabilité est l'objectif que les trois autres servent : du code facile à modifier des années plus tard. V la poursuit avec un format standard, un langage compact, des tests intégrés (fichiers `_test.v` avec `assert`), une documentation générée à partir des commentaires de doc, et une bibliothèque standard qui couvre le travail de tous les jours. Un projet, c'est un `v.mod` et une arborescence de fichiers `.v` - pas de système de compilation à reconstituer.

## Les compromis

Une philosophie, c'est aussi ce qu'un langage refuse de faire. Les choix de V sont pragmatiques plutôt que puristes :

- **La gestion de la mémoire est un choix.** Le défaut est un GC à traçage, mais `-autofree`, `-gc none`, `-prealloc` et la vérification optionnelle `-ownership` vous laissent vous déplacer sur le spectre du confort au contrôle (chapitre 18).
- **C est une fonctionnalité.** V compile vers C et parle à C sans cérémonie, donc il réutilise des décennies de chaînes d'outils et de bibliothèques au lieu de les cacher.
- **Le pragmatisme plutôt que la pureté.** Les fonctionnalités arrivent quand elles sont prêtes, et le projet le dit plutôt que de prétendre le contraire. V est pré-1.0 : le langage change encore, et le compilateur est toujours l'autorité finale.
- **La compatibilité avec un but.** La série V 0.5 a gardé les anciens programmes fonctionnels là où elle le pouvait pendant que le compilateur V3 devenait le défaut, et n'a retiré les anciennes orthographes que quand un remplacement était établi.

## Les objectifs

Les objectifs déclarés du projet, en bref :

- Un langage pour des **logiciels maintenables** qui est aussi agréable à écrire.
- **Une compilation rapide** et **des programmes rapides** sans runtime lourd.
- **La sûreté par défaut**, avec une porte de sortie (`unsafe`) quand la machine l'exige.
- **L'interop C** et la **compilation croisée** comme fonctionnalités de première classe, pour qu'une seule base de code puisse être livrée partout.
- **Des outils inclus** : formateur, lanceur de tests, documentation, profileur, gestionnaire de paquets, et désormais l'outillage d'agent du [chapitre 19](ch19-tooling.md).

Le projet suit ce qui reste avant la 1.0 dans sa [feuille de route](https://github.com/vlang/v/blob/master/ROADMAP.md), et les notes de version sont sur [vlang.io](https://vlang.io).

## Comment cela se voit dans le livre

Vous rencontrerez la philosophie comme des règles concrètes. Quand un chapitre explique *pourquoi* V fait quelque chose d'une certaine façon - pourquoi les erreurs sont des valeurs, pourquoi `mut` est explicite, pourquoi le modèle mémoire a plusieurs modes - c'est généralement l'un de ces quatre piliers qui transparaît.

Si vous voulez la formulation officielle plutôt que ce résumé, lisez la documentation de V sur [docs.vlang.io](https://docs.vlang.io) et la page d'accueil du langage sur [vlang.io](https://vlang.io).
