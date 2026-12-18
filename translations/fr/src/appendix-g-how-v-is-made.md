# Annexe G : Comment V est conçu

V est écrit en V. Le compilateur que vous exécutez est un programme V qui se compile lui-même - une propriété appelée *auto-hébergement* - et toute la chaîne d'outils est livrée en source que vous pouvez lire.

## Le pipeline

Un compilateur transforme du texte en un autre programme. V le fait par étapes, chacune un répertoire sous `vlib/v/` :

| Étape | Répertoire | Rôle |
|---|---|---|
| Scan | `scanner/`, `token/` | Découpe le texte source en tokens |
| Parse | `parser/` | Construit l'arbre syntaxique |
| Check | `checker/` | Vérifie les types et rapporte les erreurs |
| Transform | `transform/`, `markused/` | Réécrit et élague l'arbre |
| Generate | `gen/` | Émet le langage cible |

Le compilateur qui exécute ce pipeline est **V3**, le défaut depuis V 0.5.3. L'ancien compilateur de compatibilité et son drapeau `-new-compiler` ont été retirés dans cette release.

La sortie va vers l'un des backends de `gen/` :

- `gen/c/` - le backend C principal : la source V devient du C, puis un compilateur C construit le binaire.
- `gen/js/` - sortie JavaScript pour `-b js`.
- `gen/amd64/`, `gen/arm64/` - backends natifs en code machine.
- `gen/wasm/` - WebAssembly.
- `gen/v/` - un générateur V vers V.

Par défaut V compile via C en utilisant le TCC embarqué pour des compilations rapides ; `-cc gcc` ou `-cc clang` change le compilateur C, et `-b js` ou `-b native` change le backend.

Vous pouvez voir le C généré vous-même :

```bash
v -o program.c program.v    # write the C instead of a binary
```

La même commande appliquée à la source du compilateur produit le C du compilateur - c'est ainsi que le fichier de bootstrap ci-dessous a été fabriqué.

## Bootstrap et v self

`vc/v.c` est une version C générée du compilateur, committée dans le dépôt. Elle existe pour que V puisse être construit par un simple compilateur C avant qu'aucun compilateur V n'existe :

1. Un compilateur C construit `vc/v.c` en un `v` fonctionnel.
2. Ce `v` compile les vraies sources V.
3. `./v self` reconstruit le compilateur depuis sa propre source.

## Les outils en ligne de commande

| Répertoire | Ce que c'est |
|---|---|
| `cmd/v/` | Le frontal `v` : analyse et répartition des arguments |
| `cmd/tools/` | Les outils derrière les sous-commandes : `vpm`, `vcreate` (`v new`/`v init`), `vdoc`, et d'autres |
| `vlib/v/driver/` | Le pilote du compilateur : exécute le pipeline et les backends |

Les outils sont des programmes V ordinaires : `v install` exécute l'outil `vpm`, exactement comme les scripts de `tools/` de ce livre.

## La suite de tests est la spécification

V n'a pas encore de spécification formelle du langage. La référence est `doc/docs.md` plus les tests du compilateur :

- `vlib/v/tests/` - le comportement du langage, un petit programme par fonctionnalité.
- `vlib/v/parser/tests/`, `vlib/v/checker/tests/` - les diagnostics attendus.
- `vlib/v/slow_tests/` - les cas plus gros et plus lents.

Quand la documentation et l'implémentation divergent, le compilateur et ses tests font foi - c'est pourquoi chaque affirmation de ce livre a été vérifiée contre le compilateur.

## Lire la source

Le compilateur est assez petit pour être parcouru :

1. Commencez par `cmd/v/v.v` - le point d'entrée.
2. Suivez une commande, par exemple `v run file.v`, dans `vlib/v/driver/`.
3. Lisez `scanner` → `parser` → `checker` → `gen/c` dans cet ordre.

Chaque module de `vlib/` suit les règles que ce livre enseigne : un répertoire est un module, et `module <name>` y correspond.

## Suivant

[Annexe H : Exercices](appendix-h-exercises.md)
