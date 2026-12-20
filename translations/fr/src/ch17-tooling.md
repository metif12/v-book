# Chapitre 17 : Outillage

La commande `v` est une chaîne d'outils, pas seulement un compilateur. Ce chapitre couvre les commandes que vous utiliserez vraiment, ce que chacune fait, et ce qu'elle affiche.


## Dans ce chapitre

- [Commandes du quotidien](ch17-01-everyday-commands.md)
- [Débogage et scripts](ch17-02-debugging-and-scripts.md)
- [Dumper une expression](ch17-03-dumping-an-expression.md)
- [Shaders GPU](ch17-04-gpu-shaders.md)
- [Working with Coding Agents](ch17-05-working-with-coding-agents.md)

## Paquets et outils

Les modules s'installent depuis [VPM](https://vpm.url4e.com) dans `~/.vmodules` :

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

Les dépendances résolues pour un projet sont enregistrées dans `v.mod.lock`, et `v install --locked` refuse de les résoudre autrement.

`v link` crée un lien symbolique du projet courant dans `~/.vmodules`, ce qui permet de développer un module et de l'utiliser en même temps. `v unlink` annule cela.

`v tool NAME` compile et exécute un module outil par son nom, comme le résoudrait un import - pas de chemin à retenir :

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Lancer `v fmt` en attendant que le fichier change | La source formatée est affichée | Utilisez `v fmt -w` |
| Utiliser `v fmt -c` comme seule porte de CI | C'est plus rapide mais moins précis que `-verify` | Utilisez `-verify` en CI |
| Une faute dans `-run-only` | Rien ne correspond, et V rapporte un succès avec 0 test | Vérifiez le motif et le total |
| Attendre de `v -check` qu'il attrape les erreurs C | Seul le code V est analysé et vérifié | Faites aussi une vraie compilation |
| `v up` dans un pipeline CI | Il change le compilateur sous la compilation | Épinglez une version |
| Considérer `v doctor` comme facultatif dans un rapport de bug | Il porte les avertissements d'incohérence vlib/compilateur | Collez-le en entier |
| Lancer `v watch` dans un script | Il continue de tourner et relance à chaque changement | Lancez-le dans un terminal |
| Réutiliser un répertoire de couverture | Les compteurs s'ajoutent, donc le rapport est périmé | Supprimez-le entre les exécutions |
| Analyser des diagnostics colorés dans un script | Les séquences ANSI polluent le texte | `-nocolor`, ou `-json-errors` pour de la structure |
| Croire que `v mcp install` a besoin d'un jeton | L'entrée nomme le compilateur, rien d'autre | Rien à configurer |

## Référence

| Commande | À quoi elle répond |
|---|---|
| `v fmt` | La source est-elle formatée ? (`-w`, `-diff`, `-l`, `-verify`, `-c`) |
| `v vet` | Quelque chose semble-t-il suspect ? (`-W`, `-F`, `-I`, `-r`, `-p`) |
| `v test` | Les tests passent-ils ? (`-run-only`, `-stats`, `VTEST_ONLY`) |
| `v doc` | Que documente ce module ? (`-all`, `-f`, `-o`, `-os cross`) |
| `v ast` | Quelle est la forme de ce fichier ? (`-p` pour du JSON sur stdout) |
| `v where` | Où ce symbole est-il déclaré ? (`-mod`, `-dir`, `-vis`) |
| `v mod why` | Qu'est-ce qui importe ce module ? |
| `v reduce` | Quelle est la plus petite source qui échoue encore ? |
| `v cover` | Qu'a exécuté la campagne de test ? (`-H`, `--uncovered`, `--lcov`) |
| `v missdoc` | Quelles fonctions publiques manquent de commentaire de doc ? (`-p`, `--verify`) |
| `v check-md` | Les blocs V de ce Markdown compilent-ils ? |
| `v bump` | Avance la version de `v.mod` (`--patch`, `--minor`, `--major`) |
| `v bin2v` | Intègre ces fichiers comme constantes V |
| `v time`, `v repeat`, `v retry` | Combien de temps cela prend-il, et est-ce capricieux ? |
| `v mcp` | Comment un agent de codage parle-t-il à ce compilateur ? (`serve`, `tools`, `install`) |
| `v skills` | Quelles compétences d'agent ce compilateur fournit-il ? (`list`, `add`, `update`, `remove`, `path`) |
| `v -check` | Le code V compile-t-il encore ? |
| `v -json-errors`, `v -agent-errors` | Un outil peut-il lire les diagnostics en JSON ? (la forme agent implique la forme JSON) |
| `v -color`, `v -nocolor` | Les diagnostics doivent-ils garder les couleurs ANSI ? |
| `v -profile` | Où le programme passe-t-il son temps ? |
| `v doctor`, `v env` | Que fait cette installation ? |
| `v up`, `v clean` | Mettre à jour le compilateur, retirer les restes de compilation |
| `v install`, `v list`, `v outdated`, `v update`, `v upgrade`, `v remove` | Gestion des paquets |
| `v link`, `v unlink` | Utiliser une copie locale comme module installé |
| `v tool` | Exécuter un module outil par nom |

## Exercices

1. Lancez `v fmt -l .` dans un projet, formatez un fichier listé avec `-w`, et confirmez qu'il disparaît de la liste.
2. Ajoutez deux fonctions `test_`, faites-en échouer une, et lancez seulement l'autre avec `-run-only`.
3. Compilez un petit programme avec `-profile profile.txt`, puis triez le rapport par temps exclusif et nommez la fonction la plus lente.

## Suivant

[Chapitre 18 : Compilation croisée et déploiement](ch18-cross-compilation-and-deployment.md)
