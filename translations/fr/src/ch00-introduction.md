# Introduction

*Le livre du langage de programmation V* est un guide complet du [langage de programmation V](https://vlang.io) — un langage compilé simple, rapide et sûr pour construire des logiciels maintenables.

## Qu'est-ce que V

V est un petit langage à typage statique qui compile vers des binaires natifs via C (et vers JavaScript ou du code machine natif avec un drapeau). Il est conçu pour être appris en un week-end et pourtant utilisé dans de vrais systèmes : serveurs web, outils en ligne de commande, compilateurs.

- **Simple** - une seule façon d'écrire la plupart des choses, pas d'héritage, un minimum de cérémonie.
- **Rapide** - le compilateur est rapide, et les programmes s'exécutent aussi vite que leur C.
- **Sûr** - pas de null par défaut (`?T` et `!T` à la place), variables immuables par défaut, tableaux avec vérification des bornes.
- **Maintenable** - un petit langage avec une bibliothèque standard riche.

## Où commencer

La [Préface](preface.md) explique à qui s'adresse ce livre, les parcours de lecture et les conventions des exemples de code. En bref : lisez les chapitres dans l'ordre, exécutez les exemples, et traitez chaque page comme une référence à laquelle revenir.

## La philosophie de V en une page

La conception de V suit quatre mots - simple, rapide, sûr, maintenable. La page sur [la philosophie et les objectifs de V](v-philosophy.md) les détaille et explique les compromis derrière les règles du langage que vous êtes sur le point d'apprendre.

## Versions et exactitude

Ce livre est écrit pour **V 0.5.x** (0.5.3 pendant cette révision). Les fonctionnalités ajoutées dans la série 0.5 sont signalées comme telles. V est encore pré-1.0, donc de petits détails peuvent changer - chaque affirmation ici a été vérifiée contre le compilateur, et lorsque quelque chose semble différent sur votre machine, le compilateur fait foi.

## Traductions

Ce livre est disponible en 16 langues. Consultez l'[Annexe F](appendix-f-translations.md) pour la liste complète.

## Contribuer

Ce livre est un projet communautaire. Consultez [le dépôt GitHub](https://github.com/metif12/v-book) pour savoir comment contribuer.
