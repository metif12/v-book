# Débogage et scripts

V ships a small debugger. Put `$dbg` where you want to stop, run the program, and a REPL opens with the scope ready:

```v no_run
fn main() {
	for i in 0 .. 3 {
		$dbg
		println(i)
	}
}
```

Commands include `scope`, `p <var>`, `w`/`u` to watch and unwatch, `l` to list source, `bt` for a backtrace, `c` to continue and `q` to quit. For C-level debugging, build with `-g` (V source locations) or `-cg` (C locations) and open the binary in `gdb` or `lldb`.

## Vsh scripts

A `.vsh` file is a V script: it runs without a separate compile step, and `os` is imported for you, so `mkdir()` works unqualified:

```bash
#!/usr/bin/env -S v
mkdir('build')!
execute('ls')
```

`v script.vsh` runs it, and on Unix-like systems `chmod +x` plus the shebang makes it directly executable. The book's own `tools/*.vsh` gates are written this way.

#### Diagnostiquer : v doctor et v env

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

## Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.
## Couverture

La couverture est un processus en deux étapes : compiler avec `-coverage`, exécuter, puis lire les compteurs.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

Supprimez le répertoire de couverture entre les exécutions : les compteurs s'ajoutent, donc un répertoire périmé rapporte une couverture qui n'existe plus. `-no-skip-unused` est parfois nécessaire pour que les fonctions atteignables seulement par réflexion soient compilées et comptées.

## Réduire une erreur du compilateur

`v reduce` minimise un programme en échec jusqu'à la plus petite source qui reproduit encore l'erreur :

```bash
v reduce -m 'unknown function' bad.v
```

Sans `-m`, il ne cherche qu'une erreur de compilation C, donc une erreur de vérificateur doit voir son texte passé. Le résultat atterrit dans `rpdc_<file>.v` dans le dossier courant. Combinez-le avec `v bug`, qui ouvre une issue préremplie sur GitHub, pour que le rapport porte un reproducteur minimal au lieu du fichier que vous éditez par hasard.

## Chronométrer et répéter

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` est la réponse quand vous vous demandez laquelle de deux commandes est vraiment la moins chère. `v repeat` exécute une commande plusieurs fois et rapporte une moyenne et une dispersion, avec `-w` pour des exécutions d'échauffement, `-s` pour les séries et `-m`/`-f` pour les limites de régression en CI. `v retry` est pour les appels réseau capricieux ou un port occupé ; `-r` et `-t` changent ses limites, et `--` avant la commande garde ses propres drapeaux hors de l'analyseur de V.

## Profilage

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

Pour une mesure rapide, un chronomètre dans le programme suffit souvent - [Performance et benchmarking](ch19-performance-and-benchmarking.md) en donne le motif.

