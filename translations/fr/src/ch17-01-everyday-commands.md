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

#### Se tenir à jour : v up et v clean

`v up` met à jour le compilateur V depuis GitHub, puis vérifie les mises à jour du TinyCC embarqué et vide les caches périmés quand quelque chose a changé :

```bash
v up
v up -prod      # build the updated compiler with optimizations
```

Une compilation laisse son exécutable à côté des sources, nommé d'après elles. `v clean` retire exactement ce nom, et rien d'autre :

```bash
v clean .                # remove the binary a `v .` build would write
v clean -n .             # show what it would do
```

Les compilations sont mises en cache par module par défaut : les modules inchangés réutilisent leurs déclarations analysées et leurs objets natifs, c'est pourquoi la seconde compilation d'un projet est bien plus rapide. `-nocache` désactive cela pour une compilation, et `v wipe-cache` supprime le cache quand vous le suspectez périmé. (L'ancien drapeau `-usecache` a disparu : le cache est simplement actif.)

## v doc

Génère la documentation d'un module à partir de ses commentaires de doc. Un module est nommé plutôt que pointé :

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` rend la documentation de tous les modules de la bibliothèque standard d'un coup. `-all` inclut les déclarations privées, `-os cross` documente les symboles de chaque plateforme, et `-check-examples` compile les exemples des commentaires de doc sans les exécuter.
## Lire du code à travers le compilateur

Trois commandes répondent à des questions sur un codebase sans lire chaque fichier :

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` sans `-p` écrit `site/main.json` au lieu d'afficher. `v where` prend un genre (`fn`, `struct`, `method`, `enum`, `const`, ...) et un nom, et cherche aussi dans vlib sauf si `-mod main` le restreint au projet. `v mod why` affiche un module par ligne, du projet jusqu'à celui qui vous intéresse ; pour un module que rien n'importe, il le dit, ce qui est le cas qui mérite d'être traité.

## Hygiène du projet

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` sort en échec quand la documentation manque, ce qui est la forme pour la CI. `v check-md` compile les exemples V d'un fichier markdown - la même idée que le `tools/code_check.vsh` de ce livre - et signale les blocs cassés ou non formatés. `v bump` trouve la première ligne ressemblant à une version dans `v.mod` (ou dans les fichiers que vous nommez) et l'incrémente.

## Intégrer des fichiers

`v bin2v` transforme des fichiers arbitraires en constantes V, pour qu'un programme puisse porter ses images et polices au lieu de les lire sur le disque :

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

Le fichier généré contient `logo_png` et `logo_png_len` (des constantes privées, donc générez-le dans le module qui les utilise). Sans `-w`, la source va sur stdout. Pour un seul fichier, `$embed_file('logo.png')` fait la même chose à la compilation.

## Vérifier une compilation

`-check` est un drapeau de compilation : il scanne, analyse et vérifie chaque fonction sans produire de binaire.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

C'est la réponse rapide à « est-ce que ça compile encore », et c'est ce qu'un éditeur exécute à l'enregistrement. Il n'attrape pas les erreurs qui n'apparaissent qu'à la compilation C ou à l'édition de liens - pour cela il faut une vraie compilation.

## Compilation croisée

V peut compiler du code pour d'autres systèmes d'exploitation et architectures depuis une seule machine :

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Compilation croisée et déploiement](ch18-cross-compilation-and-deployment.md) couvre les compilations de production et le pipeline de release.

