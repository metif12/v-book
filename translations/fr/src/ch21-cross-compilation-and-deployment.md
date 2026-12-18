# Compilation croisée et déploiement

Un langage compilé vaut son coût en bout de chaîne : une commande produit un binaire sans runtime à installer. Ce chapitre couvre le ciblage d'autres systèmes d'exploitation, la construction d'un binaire de release, et l'empaquetage de ce qui en sort.

L'idée unique derrière tout cela : V génère du C pour la *cible*, et une chaîne d'outils C l'édite en liens. `-os` et `-arch` choisissent la cible ; obtenir un exécutable dépend de la disponibilité d'un éditeur de liens correspondant.

## Les bases

### Compiler pour la machine hôte

Sans drapeaux, `v file.v` écrit un exécutable à côté de la source, et `-o` dit où :

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app` qui crée `build/` n'est pas une supposition : V crée le chemin de sortie.

### Choisir une cible

`-os` sélectionne le système d'exploitation et `-arch` l'architecture du processeur :

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

Les cibles testées en continu sont `windows`, `linux` et `macos`. `v help build-c` liste les autres - `freebsd`, `openbsd`, `android`, `ios`, `haiku`, `wasm32` et davantage - mais leur support change au fil du temps, donc la sortie d'aide de votre propre `v` fait foi.

Les releases de V incluent des binaires Windows ARM64 natifs, donc le compilateur tourne aussi nativement sur cette plateforme. La compilation croisée *vers* une architecture reste soumise aux règles de chaîne d'outils de l'hôte ci-dessous.

Ce qui se passe réellement dépend de l'hôte. Un programme qui n'utilise que du V pur n'a besoin d'aucune bibliothèque cible pour *générer* du code, mais l'édition de liens finale exécute toujours un compilateur C pour la cible. Sur un hôte Windows avec le compilateur par défaut, une cible Linux s'arrête à l'édition de liens :

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

Le message est l'instruction. Générez du C et remettez-le à une chaîne d'outils qui connaît la cible :

```bash
v -os linux -o app.c main.v
```

Sur un hôte avec le compilateur croisé correspondant installé, la même commande peut éditer directement les liens ; `-cc` choisit le compilateur C, et la variable d'environnement `VCROSS_COMPILER_NAME` remplace le compilateur croisé par défaut pour une session (l'aide mentionne `x86_64-w64-mingw32-gcc` pour les cibles Windows et `clang` pour les cibles Linux).

### La pseudo-cible `cross`

`-os cross` demande du C portable au lieu d'un binaire :

```bash
v -os cross -o app.c main.v
```

Le texte d'aide est précis à ce sujet : V ne résout pas un `$if` dépendant de la cible pendant la génération ; il garde chaque branche et émet la condition comme garde de préprocesseur C. Vous pouvez voir l'effet dans les fichiers générés - une compilation `-os linux` ne contient que les littéraux de la branche Linux, tandis qu'une compilation `-os cross` les contient tous. Les gardes ont cette forme :

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

C'est ainsi qu'est produit le `vc/v.c` de bootstrap : un fichier C que le compilateur de n'importe quelle plateforme peut terminer.

### Code spécifique à une plateforme

`$if` est à la compilation : seule la branche correspondante est émise pour la cible.

```v no_run
fn data_dir() string {
	$if windows {
		return 'C:/ProgramData/app'
	} $else $if macos {
		return '/Library/Application Support/app'
	} $else {
		return '/var/lib/app'
	}
}

fn main() {
	println(data_dir())
}
```

Le bloc est `v no_run` parce que sa sortie diffère selon la plateforme, mais c'est justement le but : la branche de la mauvaise plateforme n'est jamais émise, donc une compilation croisée n'a jamais à compiler l'appel au registre sur Linux ou l'appel `epoll` sur Windows.

## Pour aller plus loin

### Compilations de production

`-prod` active les optimisations de V et transforme la plupart des avertissements en erreurs :

```bash
v -prod -o app main.v
```

Cette seconde moitié est la partie utile en pratique : une variable inutilisée qui est un avertissement en compilation normale arrête une compilation de production, donc `-prod` sert aussi de porte de qualité. Corrigez l'avertissement au lieu de le taire.

À savoir avant de compter dessus :

- Le temps de compilation augmente.
- `-prod` est un drapeau de compilation, pas un mode d'exécution : compilez d'abord, puis lancez le binaire.
- TinyCC n'est pas un compilateur `-prod` ; V s'arrête avec `tcc is not allowed with -prod`.
- Le C optimisé passe quand même par votre compilateur C. Si la chaîne d'outils elle-même est mal configurée, l'erreur est une erreur C, pas V.

### Configuration à la compilation

`-d flag=value` définit un drapeau de compilation, lu avec `$d('flag', default)` :

```v
fn version() string {
	return $d('version', 'dev')
}

fn main() {
	println('app ${version()}')
}
```
```output
app dev
```

```bash
v -d version=1.4.2 -o app main.v
```

Le même mécanisme pilote `$if`, y compris des drapeaux qui n'existent que dans certaines compilations. Le suffixe `?` signifie « peut être indéfini » :

```v
fn main() {
	$if trace ? {
		println('trace on')
	} $else {
		println('trace off')
	}
}
```
```output
trace off
```

Lancé simplement, il affiche `trace off` ; `v -d trace run trace.v` affiche `trace on`. Deux drapeaux prédéfinis viennent du mode de compilation : `$if prod` est vrai dans une compilation `-prod`, et `$if debug` est vrai dans une compilation `-g`.

### Compilations de debug et profils

`-g` conserve les informations de debug et pose `$if debug`, l'endroit pour les vérifications coûteuses :

```v
fn main() {
	$if debug {
		println('checks enabled')
	} $else {
		println('checks disabled')
	}
}
```
```output
checks disabled
```

`v -g` affiche `checks enabled` ; une compilation simple affiche `checks disabled`. Même partage avec `-profile file.txt` qui enregistre les temps par fonction - voir [Chapitre 22](ch22-performance-and-benchmarking.md).

### Backends

Le backend par défaut est `c`. `v help build` liste les autres, et leur maturité varie :

- `-b native` compile en code machine sans C. Sur un hôte amd64, il est limité à Linux/amd64 : sous Windows il s'arrête avec `the amd64 backend currently supports only linux/amd64`.
- `-b js` émet du JavaScript pour un runtime JS comme Node. Consultez `v help build-js` pour ce que votre compilation prend en charge - le backend est expérimental et toutes les constructions V ne survivent pas au voyage.

Pour le déploiement, le défaut sûr reste le backend C : il atteint chaque plateforme que V prend en charge, et le binaire est un exécutable natif normal.

### Livrer le binaire

Un pipeline de release pour un petit CLI :

```bash
set -e
v fmt -verify .
v vet .
v -prod -o dist/app-linux-amd64 -os linux -arch amd64 main.v
v -prod -o dist/app-windows-amd64.exe -os windows -arch amd64 main.v
```

`v fmt -verify` échoue quand un fichier a besoin d'être formaté, et `v vet` signale les constructions suspectes - les deux font de bonnes portes. Archivez chaque binaire avec une somme de contrôle et donnez aux fichiers des noms qu'un utilisateur peut installer sans README.

Un binaire V de production porte le runtime V à l'intérieur ; ce contre quoi il est encore lié, c'est la bibliothèque C du système d'exploitation. La liaison statique retire même cette dépendance et est un travail pour la chaîne d'outils C, transmis par V :

```bash
v -cflags "-static" -o app main.v
```

`-cflags` et `-ldflags` sont passés au compilateur C textuellement. Sur un Linux basé sur musl, vous pouvez aussi épingler la libc avec `-musl`, ce que vérifie la branche `$if musl ?` dans le code de bibliothèque.

### Images de conteneur

Comme un binaire de release est autonome, l'étage runtime est trivial. Une compilation multi-étages garde le compilateur hors de l'image finale :

```dockerfile ignore
FROM vlang/v:latest AS build
WORKDIR /src
COPY . .
RUN v -prod -o /out/server main.v

FROM alpine:3.20
COPY --from=build /out/server /usr/local/bin/server
CMD ["server"]
```

### Intégrer des ressources

Un serveur qui a besoin d'un fichier CSS et d'un favicon est plus facile à livrer quand ils vivent dans le binaire. `v bin2v` transforme des fichiers en source V :

```bash
v bin2v -m main -w assets.v static/style.css static/logo.png
```

Le fichier généré contient chaque fichier comme constante :

```v ignore
const style_css = [u8(104), 101, ...]!

fn main() {
	println(style_css.bytestr()) // the original bytes as a string
}
```

`bytestr()` retransforme le tableau d'octets en `string`. Les constantes générées sont privées à leur module, donc générez-les dans le module qui les utilise - généralement `main`, comme ci-dessus. Le binaire n'a alors plus de surprises de répertoire courant : les ressources sont toujours là.

### Mettre à jour la chaîne d'outils

`v up` met à jour le compilateur vers la dernière version du dépôt V, et vérifie le TinyCC embarqué au passage :

```bash
v up
```

Lancez-le entre les releases, pas au milieu d'une - un nouveau compilateur peut ajouter des avertissements qu'une compilation `-prod` transforme en erreurs.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Éditer les liens vers un autre OS sans chaîne d'outils cible | `linking target linux/amd64 from host windows/amd64 is not supported by the default C compiler` | `-o app.c` et compilez avec la chaîne d'outils cible, ou compilez sur la cible |
| `-os linux -arch arm64` depuis un hôte Windows | Le sysroot embarqué ne contient que des fichiers runtime x86_64 | Compilez pour arm64 sur la cible ou en CI |
| Croire que `-os` permet d'exécuter le binaire | Une compilation croisée produit un fichier que vous ne pouvez pas lancer sur l'hôte | Lancez-le sur la cible (ou un émulateur) |
| `-prod` avec le TinyCC par défaut | `tcc is not allowed with -prod` | Utilisez gcc ou clang |
| Une sortie dépendante de la plateforme dans un test | La sortie attendue diffère selon l'OS | Testez les branches par plateforme avec `$if` et assertez par branche |
| Commiter avant de formater | `v fmt -verify` fait échouer le pipeline | Lancez `v fmt -w .` |

## Référence

| Drapeau / commande | Signification |
|---|---|
| `-o path` | Chemin de sortie ; les répertoires parents sont créés |
| `-os <os>` | Système d'exploitation cible |
| `-os cross` | C portable, toutes les branches `$if` gardées comme gardes |
| `-arch <arch>` | Architecture CPU cible |
| `-cc <compiler>` | Compilateur C à utiliser |
| `-prod` | Compilation optimisée ; la plupart des avertissements deviennent des erreurs |
| `-g` | Compilation de debug ; pose `$if debug` |
| `-d flag[=value]` | Définition à la compilation, lue avec `$d` |
| `-gc <mode>` | Choix du ramasse-miettes ; `-gc none` le désactive |
| `-cflags <flag>` | Passe un drapeau au compilateur C |
| `-ldflags <flag>` | Passe un drapeau à l'éditeur de liens |
| `-musl` / `-glibc` | Épingle la libc cible |
| `-b <backend>` | `c` (défaut), `native`, `js`, ... |
| `v bin2v` | Intègre des fichiers comme source V |
| `v up` | Met à jour le compilateur V |
| `v fmt -verify .` / `v vet .` | Portes de formatage et de lint |

## Exercices

1. Cross-compilez un « hello, world » pour Windows depuis votre machine, et vérifiez le type du binaire avec `file app.exe`.
2. Ajoutez un `-d version=` à un programme et affichez-le depuis `$d`.
3. Écrivez un programme qui affiche l'OS pour lequel il a été *compilé*, compilez-le pour deux cibles en sortie `.c`, et trouvez la branche sélectionnée dans chaque fichier généré.
