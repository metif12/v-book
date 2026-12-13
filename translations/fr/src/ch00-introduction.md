# Introduction

*Le livre du langage de programmation V* est un guide complet du [langage de programmation V](https://vlang.io) — un langage compilé simple, rapide et sûr pour construire des logiciels maintenables.

## Qu'est-ce que V

V est un petit langage à typage statique qui compile vers des binaires natifs via C (et vers JavaScript ou du code machine natif avec un drapeau). Il est conçu pour être appris en un week-end et pourtant utilisé dans de vrais systèmes : serveurs web, outils en ligne de commande, compilateurs.

- **Simple** - une seule façon d'écrire la plupart des choses, pas d'héritage, un minimum de cérémonie.
- **Rapide** - le compilateur est rapide, et les programmes s'exécutent aussi vite que leur C.
- **Sûr** - pas de null par défaut (`?T` et `!T` à la place), variables immuables par défaut, tableaux avec vérification des bornes.
- **Maintenable** - un petit langage avec une bibliothèque standard riche.

## À qui s'adresse ce livre

Pour les deux types de lecteurs :

- **Débutant en programmation ou en V** - lisez les chapitres dans l'ordre et arrêtez-vous avant les sections *Pour aller plus loin*.
- **Programmeur expérimenté** - chaque page est aussi une référence : sautez aux tableaux, aux sections *Pour aller plus loin* et aux annexes.

Aucune connaissance de V n'est supposée. Une expérience dans n'importe quel autre langage rend les premiers chapitres rapides.

## Comment utiliser ce livre

Le livre est organisé en parties :

- **Partie I : Premiers pas** - installer V, écrire votre premier programme, comprendre la structure d'un projet.
- **Partie II : Concepts de programmation courants** - variables, types, fonctions, flux de contrôle, mémoire, structs, enums, modules, collections, gestion des erreurs.
- **Partie III : V intermédiaire** - génériques, tests, concurrence, développement web, interop C, fonctionnalités avancées, outillage et projets complets.
- **Annexes** - références des mots-clés, des opérateurs et de la syntaxe, carte de la bibliothèque standard, exercices et traductions.

Chaque chapitre s'appuie sur les précédents, mais chaque page est aussi autonome lorsque vous avez besoin de vérifier quelque chose.

## Exemples de code

Chaque bloc de code V de ce livre est compilé et exécuté automatiquement en CI :

- Les blocs `v` sont compilés et exécutés.
- Les blocs `v ignore` ne sont pas compilés (pseudocode ou exemples incomplets).
- Les blocs `v no_run` sont compilés mais pas exécutés (exemples qui bloqueraient ou nécessiteraient une saisie).
- Les blocs `output` montrent exactement ce que le bloc ci-dessus affiche - et la CI échoue si le programme et la sortie affichée divergent un jour.

## Versions et exactitude

Ce livre est écrit pour **V 0.5.x** (0.5.3 pendant cette révision). Les fonctionnalités ajoutées dans la série 0.5 sont signalées comme telles. V est encore pré-1.0, donc de petits détails peuvent changer - chaque affirmation ici a été vérifiée contre le compilateur, et lorsque quelque chose semble différent sur votre machine, le compilateur fait foi.

## Traductions

Ce livre est disponible en 16 langues. Consultez l'[Annexe F](appendix-f-translations.md) pour la liste complète.

## Contribuer

Ce livre est un projet communautaire. Consultez [le dépôt GitHub](https://github.com/metif12/v-book) pour savoir comment contribuer.
