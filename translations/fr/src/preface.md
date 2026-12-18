# Préface

Ce livre enseigne le langage de programmation V en construisant des programmes, une petite idée à la fois. Il est écrit pour ceux qui apprennent en pratiquant : chaque concept arrive avec du code que vous pouvez exécuter.

## À qui s'adresse ce livre

Deux types de lecteurs :

- **Nouveau en V** - lisez les chapitres dans l'ordre, exécutez les exemples au fur et à mesure, et arrêtez-vous avant les sections marquées *Pour aller plus loin* à la première lecture.
- **Programmeur expérimenté** - chaque page sert aussi de référence. Sautez aux tableaux, aux sections *Pour aller plus loin* et aux annexes, et revenez aux chapitres qui vous sont nouveaux.

Aucune connaissance de V n'est supposée. Une expérience dans n'importe quel autre langage - en particulier Go, C, Rust ou Python - rend les premiers chapitres rapides, mais les règles du langage sont expliquées depuis le début.

## Comment ce livre est organisé

Le livre a quatre parties :

- **Partie I : Premiers pas** - installer V, écrire votre premier programme et apprendre la forme d'un projet V.
- **Partie II : Concepts de programmation courants** - variables, types, fonctions, flux de contrôle, mémoire, structs, enums, modules, collections et gestion des erreurs.
- **Partie III : V intermédiaire** - génériques, tests, concurrence, développement web, interop C, outillage et projets complets.
- **Annexes** - références des mots-clés, des opérateurs et de la syntaxe, carte de la bibliothèque standard, exercices, une histoire de V et traductions.

Les chapitres s'appuient les uns sur les autres, mais chaque page est autonome lorsque vous avez besoin de vérifier quelque chose. La [feuille de route de V](roadmap.md) transforme le livre en parcours : elle indique l'ordre de lecture et les projets à construire en chemin.

## Comment lire une page

Quelques conventions reviennent dans chaque chapitre :

- **Tableaux** - résument les règles qu'une page vient d'expliquer.
- **Pour aller plus loin** - couvre des détails que vous pouvez sauter à la première lecture.
- **Erreurs courantes** - liste les erreurs qui arrivent vraiment, et leur correction.
- **Exercices** en fin de page - une pratique facultative.
- **Suivant** - renvoie à la page qui suit.

## Exemples de code

- Les blocs `v` sont des programmes V complets que vous pouvez exécuter.
- Les blocs `v ignore` sont du pseudocode ou des exemples incomplets - pas faits pour être exécutés.
- Les blocs `v no_run` sont complets mais bloqueraient ou nécessiteraient une saisie, donc ils sont montrés sans être exécutés.
- Les blocs `output` montrent exactement ce que le bloc ci-dessus affiche.

Les commandes shell apparaissent dans des blocs `bash` ; elles sont pour votre terminal. Pour exécuter un exemple vous-même, mettez-le dans un fichier et lancez-le :

```bash
v run main.v
```

Ce livre est écrit pour **V 0.5.x** (0.5.3 pendant cette révision), et les fonctionnalités ajoutées dans la série 0.5 sont signalées comme telles. V est encore pré-1.0, donc de petits détails peuvent changer - lorsque quelque chose semble différent sur votre machine, le compilateur fait foi.

## Utiliser le site web

Le livre est aussi un site web. La barre latérale gauche est la table des matières, `Ctrl`/`Cmd`+`K` (ou `/`) ouvre la recherche, et le thème suit votre système jusqu'à ce que vous choisissiez clair, sépia, tamisé ou sombre. Le menu des langues vous garde sur la même page quand une traduction existe, et le site fonctionne hors ligne une fois que vous l'avez ouvert.

## Traductions

Ce livre est disponible en 16 langues en plus de l'anglais. Consultez l'[Annexe F](appendix-f-translations.md) pour la liste et l'état de chacune.

## Contribuer

Les corrections, les nouveaux exercices et l'aide à la traduction sont les bienvenus. Consultez l'[Annexe J](appendix-j-how-this-book-is-made.md) pour savoir comment le livre est construit et où se trouve la source.
