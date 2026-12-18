# Chapitre 19 : Outillage

La commande `v` est une chaîne d'outils, pas seulement un compilateur. Ce chapitre couvre les commandes que vous utiliserez vraiment, ce que chacune fait, et ce qu'elle affiche.

## Les bases

### v fmt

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

### v vet

Signale les constructions de code suspectes. Il s'agit de correction et de forme, pas de compilation, donc lancez-le avant `v test` :

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

Il signale aussi les écarts de style comme l'indentation par espaces, ce qui en fait une seconde paire d'yeux bon marché sur un fichier qui n'est pas encore passé par `v fmt`.

### v test

Exécute les fichiers `_test.v` d'un répertoire ou d'un fichier :

```bash
v test .
v test mymodule/mymodule_test.v
```

Les fonctions `test_` sont appelées automatiquement, et `assert` à l'intérieur enregistre l'échec avec son emplacement.

#### Lancer un test spécifique

`-run-only` prend un motif glob, et seules les fonctions `test_` correspondantes s'exécutent. Un fichier sans fonction correspondante est ignoré :

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Les globs prennent en charge `*` et `?` - ce ne sont pas des expressions régulières. Une faute dans le motif ne correspond à rien, et V rapporte quand même un succès, donc vérifiez le total.

#### Plus d'options de test

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

### v doc

Génère la documentation d'un module à partir de ses commentaires de doc. Un module est nommé plutôt que pointé :

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` rend la documentation de tous les modules de la bibliothèque standard d'un coup. `-all` inclut les déclarations privées, `-os cross` documente les symboles de chaque plateforme, et `-check-examples` compile les exemples des commentaires de doc sans les exécuter.

## Pour aller plus loin

### Lire du code à travers le compilateur

Trois commandes répondent à des questions sur un codebase sans lire chaque fichier :

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` sans `-p` écrit `site/main.json` au lieu d'afficher. `v where` prend un genre (`fn`, `struct`, `method`, `enum`, `const`, ...) et un nom, et cherche aussi dans vlib sauf si `-mod main` le restreint au projet. `v mod why` affiche un module par ligne, du projet jusqu'à celui qui vous intéresse ; pour un module que rien n'importe, il le dit, ce qui est le cas qui mérite d'être traité.

### Couverture

La couverture est un processus en deux étapes : compiler avec `-coverage`, exécuter, puis lire les compteurs.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

Supprimez le répertoire de couverture entre les exécutions : les compteurs s'ajoutent, donc un répertoire périmé rapporte une couverture qui n'existe plus. `-no-skip-unused` est parfois nécessaire pour que les fonctions atteignables seulement par réflexion soient compilées et comptées.

### Réduire une erreur du compilateur

`v reduce` minimise un programme en échec jusqu'à la plus petite source qui reproduit encore l'erreur :

```bash
v reduce -m 'unknown function' bad.v
```

Sans `-m`, il ne cherche qu'une erreur de compilation C, donc une erreur de vérificateur doit voir son texte passé. Le résultat atterrit dans `rpdc_<file>.v` dans le dossier courant. Combinez-le avec `v bug`, qui ouvre une issue préremplie sur GitHub, pour que le rapport porte un reproducteur minimal au lieu du fichier que vous éditez par hasard.

### Hygiène du projet

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` sort en échec quand la documentation manque, ce qui est la forme pour la CI. `v check-md` compile les exemples V d'un fichier markdown - la même idée que le `tools/code_check.vsh` de ce livre - et signale les blocs cassés ou non formatés. `v bump` trouve la première ligne ressemblant à une version dans `v.mod` (ou dans les fichiers que vous nommez) et l'incrémente.

### Intégrer des fichiers

`v bin2v` transforme des fichiers arbitraires en constantes V, pour qu'un programme puisse porter ses images et polices au lieu de les lire sur le disque :

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

Le fichier généré contient `logo_png` et `logo_png_len` (des constantes privées, donc générez-le dans le module qui les utilise). Sans `-w`, la source va sur stdout. Pour un seul fichier, `$embed_file('logo.png')` fait la même chose à la compilation.

### Chronométrer et répéter

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` est la réponse quand vous vous demandez laquelle de deux commandes est vraiment la moins chère. `v repeat` exécute une commande plusieurs fois et rapporte une moyenne et une dispersion, avec `-w` pour des exécutions d'échauffement, `-s` pour les séries et `-m`/`-f` pour les limites de régression en CI. `v retry` est pour les appels réseau capricieux ou un port occupé ; `-r` et `-t` changent ses limites, et `--` avant la commande garde ses propres drapeaux hors de l'analyseur de V.

### Parler aux agents de codage : v mcp

V fournit un serveur Model Context Protocol (MCP) qui expose le compilateur lui-même comme outils. MCP est le protocole que parlent les agents de codage et les éditeurs ; le serveur est la façon dont un agent pose une question à V au lieu de deviner.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

Les outils répondent à des questions que seul le compilateur peut trancher : quel projet est-ce (`v_project_info`), ce qu'un fichier déclare (`v_symbols`), ce qui se trouve à une position (`v_symbol_at`), où un symbole est utilisé (`v_references`), une signature de la stdlib (`v_stdlib_doc`), si le code passe le contrôle de types (`v_check`), si les tests passent (`v_test_run`), les routes d'une application veb (`v_veb_routes`), plus des outils de formatage, de renommage et d'édition gardée (`v_format`, `v_rename_symbol`, `v_edit_replace`). L'analyseur et le formateur tournent dans le processus, donc ils répondent correctement sur du code qui ne compile pas encore ; `v_check` exécute le compilateur, donc sa réponse est celle que donnerait une compilation.

Enregistrez le serveur auprès d'un client au lieu d'éditer son JSON à la main :

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

Les clients qu'il connaît :

| Client | Fichier utilisateur | Fichier de projet | Clé |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | le `settings.json` de Zed | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

Une entrée opencode, telle que `v mcp install` l'écrit, ressemble à ceci :

```json
{
  "mcp": {
    "v": {
      "command": ["C:\\Users\\you\\v\\v.exe", "mcp", "serve"],
      "type": "local",
      "enabled": true
    }
  }
}
```

Les autres clients prennent une chaîne `command` plus un tableau `args` au lieu d'un seul tableau `command`. L'entrée nomme le compilateur qui a lancé l'installeur, par son chemin complet, pour qu'elle continue de fonctionner quand `PATH` change. L'installeur édite le fichier textuellement : les commentaires autour de l'entrée survivent, les autres réglages restent intacts, et un JSON invalide est signalé plutôt que réécrit. Il n'écrit ni jeton ni identifiant - il n'y a rien à authentifier.

Une boucle utile une fois le serveur connecté :

1. `v_project_info` une fois, pour connaître le module, le compilateur et la racine.
2. `v_symbols` avant de lire un fichier ; il porte les commentaires de doc.
3. `v_check` après chaque changement ; il renvoie fichier, ligne et colonne.
4. `v_test_run` pour le comportement - `v_check` ne peut pas attraper un résultat faux.

Le serveur publie aussi des ressources : chaque texte d'aide installé est lisible comme `v://help/<topic>`, et les compétences embarquées sont lisibles comme `skill://<name>/<path>`.

### Compétences d'agent : v skills

Le compilateur porte aussi des compétences d'agent - de courts ensembles d'instructions qu'un agent charge quand une tâche leur correspond. Une compétence est un répertoire avec un point d'entrée `SKILL.md`, la disposition que les agents de codage lisent déjà.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

Les compétences de projet vivent dans `.agents/skills/<name>/` et les globales dans `~/.agents/skills/<name>/`. N'installez que ce dont le travail a besoin : un agent peut garder les noms et les descriptions dans son contexte et charger la compétence complète à la demande. L'installation enregistre ce qu'elle a écrit dans `origin.json` à côté des répertoires de compétences, ce qui permet à `update` de distinguer une vieille copie inchangée (`stale`) d'une copie éditée localement (`edited or unrecorded`). `--force` écrase les éditions locales, `--dry-run` fait un aperçu, et `v up -skills` rafraîchit les compétences globales en mettant à jour V.

### Sortie de compilateur adaptée aux agents

Un agent qui lit la sortie du compilateur veut de la structure, pas un extrait de source. Trois drapeaux contrôlent cela :

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` affiche chaque erreur, avertissement et remarque comme un objet JSON par ligne sur stderr, avec `file`, `line`, `col`, `end_line`, `end_col`, `severity` et `message`. Les lignes et colonnes commencent à 1 et les colonnes comptent les octets.

`-agent-errors` implique `-json-errors` et ajoute `error_code` (un code stable comme `E_CHECK_UNDEFINED_VAR`), `context_snippet` (la ligne de source fautive), `explanation`, `suggested_fix`, `doc_url` et `location`. Les codes sont documentés dans `SKILL.md` à la racine du dépôt V. `-ai-diagnostics` et `-agent-diagnostics` sont acceptés comme alias. `v mcp` demande cette forme pour `v_check` et `v_test_run` automatiquement, donc un agent qui utilise le serveur MCP l'obtient sans passer le drapeau.

Pour un fichier contenant `x := y + 1` où `y` n'est pas défini, `-agent-errors` affiche ceci (embelli ici ; le compilateur l'affiche sur une ligne) :

```json
{
  "file": "main.v",
  "line": 2,
  "col": 7,
  "end_line": 2,
  "end_col": 8,
  "severity": "error",
  "message": "undefined variable: `y`",
  "error_code": "E_CHECK_UNDEFINED_VAR",
  "context_snippet": "\tx := y + 1",
  "explanation": "V requires every variable to be declared before it is used. An identifier that resolves to no declaration in scope is an error.",
  "suggested_fix": "Declare the variable before use, for example `name := value`, or fix the typo in its name.",
  "doc_url": "https://github.com/vlang/v/blob/master/SKILL.md#E_CHECK_UNDEFINED_VAR",
  "location": { "file": "main.v", "line": 2, "column": 7 }
}
```

`-color` et `-nocolor` forcent la coloration ANSI ou la désactivent ; un fichier de log ou un pipe veut `-nocolor`. `-W` transforme les avertissements en erreurs, ce que veut une tâche de CI. Les diagnostics vont sur stderr, donc stdout reste propre pour la sortie du programme lui-même.

### Vérifier une compilation

`-check` est un drapeau de compilation : il scanne, analyse et vérifie chaque fonction sans produire de binaire.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

C'est la réponse rapide à « est-ce que ça compile encore », et c'est ce qu'un éditeur exécute à l'enregistrement. Il n'attrape pas les erreurs qui n'apparaissent qu'à la compilation C ou à l'édition de liens - pour cela il faut une vraie compilation.

### Compilation croisée

V peut compiler du code pour d'autres systèmes d'exploitation et architectures depuis une seule machine :

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Compilation croisée et déploiement](ch21-cross-compilation-and-deployment.md) couvre les compilations de production et le pipeline de release.

### Profilage

Le profilage est un drapeau de compilation plutôt qu'une commande. `-profile` instrumente le programme, écrit un profil à sa sortie, et `-prof` est l'orthographe courte :

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

Le rapport a cinq colonnes : nombre d'appels, temps total, temps exclusif, temps moyen, et le nom de la fonction. La colonne du temps exclusif est celle qui montre où le programme passe réellement son temps, et c'est sur elle qu'il faut trier :

```bash
sort -n -k3 profile.txt | tail
```

Compagnons utiles :

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

Pour une mesure rapide, un chronomètre dans le programme suffit souvent - [Performance et benchmarking](ch22-performance-and-benchmarking.md) en donne le motif.

### Diagnostiquer : v doctor et v env

`v doctor` affiche les détails dont un rapport de bug a besoin : la version du compilateur, l'état git, l'environnement, et la chaîne d'outils C trouvée. Il signale aussi un `vlib` qui n'appartient pas à l'exécutable `v`, ou une copie qui n'est pas au commit depuis lequel V a été compilé.

```bash
v doctor
```

`v env` affiche les réglages qu'utilise le compilateur, un par ligne, avec la valeur vers laquelle V se rabattrait quand une variable n'est pas définie - `VEXE`, `VROOT`, `VOS`, `VARCH`, `VMODULES`, `VTMP`. Un nom seul donne juste sa valeur, ce que veut une substitution de shell, et `-json` les donne tous sous forme d'un objet :

```bash
v env
v env VMODULES
v env -json
```

### Se tenir à jour : v up et v clean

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

[Chapitre 20 : Projet final : Application web](ch20-final-project.md)
