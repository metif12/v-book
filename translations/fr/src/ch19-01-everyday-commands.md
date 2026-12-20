# Commandes du quotidien

Formate le code source V. `v fmt` écrit la source formatée sur la sortie standard, donc c'est `-w` qui modifie le fichier :

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify` et `-c` vérifient tous deux, `-c` étant le plus rapide des deux et `-verify` le plus précis. `-w` est ce que vous voulez à l'enregistrement. Pour laisser un bloc de code exactement tel qu'écrit, enveloppez-le dans `// vfmt off` et `// vfmt on`.

Par défaut, `v fmt` migre aussi le module `json` supprimé vers `json2` ; passez `-no-migrate-json2` pour laisser les imports tranquilles.

## v vet

Signale les constructions de code suspectes. Il s'agit de correction et de forme, pas de compilation, donc lancez-le avant `v test` :

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

Il signale aussi les écarts de style comme l'indentation par espaces, ce qui en fait une seconde paire d'yeux bon marché sur un fichier qui n'est pas encore passé par `v fmt`.

## v test

Exécute les fichiers `_test.v` d'un répertoire ou d'un fichier :

```bash
v test .
v test mymodule/mymodule_test.v
```

Les fonctions `test_` sont appelées automatiquement, et `assert` à l'intérieur enregistre l'échec avec son emplacement.

### Lancer un test spécifique

`-run-only` prend un motif glob, et seules les fonctions `test_` correspondantes s'exécutent. Un fichier sans fonction correspondante est ignoré :

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Les globs prennent en charge `*` et `?` - ce ne sont pas des expressions régulières. Une faute dans le motif ne correspond à rien, et V rapporte quand même un succès, donc vérifiez le total.

### Plus d'options de test

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

## v doc

Génère la documentation d'un module à partir de ses commentaires de doc. Un module est nommé plutôt que pointé :

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` rend la documentation de tous les modules de la bibliothèque standard d'un coup. `-all` inclut les déclarations privées, `-os cross` documente les symboles de chaque plateforme, et `-check-examples` compile les exemples des commentaires de doc sans les exécuter.
