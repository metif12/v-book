# Chapitre 12 : Projet E/S : Créer un outil CLI

Un outil en ligne de commande est la plus petite forme utile d'un vrai programme : il lit des arguments, ouvre des fichiers, gère des erreurs, écrit une sortie, et renvoie un code de sortie sur lequel le shell peut agir. Ce chapitre en construit un - `wordcount`, un petit clone de `wc` - et s'en sert pour pratiquer en même temps tout ce qui précède.

L'outil fini compte les lignes, les mots et les caractères dans des fichiers ou sur l'entrée standard, accepte les drapeaux `-l`, `-w` et `-c`, continue quand un fichier manque, et sort avec un code non nul quand quelque chose a échoué. Chaque pièce est montrée comme un programme complet, donc vous pouvez exécuter chacune au fil de la lecture.

## Ce que nous construisons

```
wordcount/
  v.mod
  main.v
```

Un seul fichier suffit pour un outil de cette taille. `main.v` contient la logique de comptage, l'analyseur d'arguments et `fn main` ; un fichier de test se placera à côté plus tard.

## Mise en place du projet

`v init` crée le fichier de module et un `main.v` hello-world :

```bash
mkdir wordcount
cd wordcount
v init
```

Il écrit un `v.mod` avec le nom du projet, et un `main.v` qui affiche `Hello World!`. À partir d'ici, nous remplaçons `main.v` par notre propre code et l'exécutons avec `v run .`.

## Les bases

### Étape 1 : lire les arguments

`os.args` est la liste des arguments du processus. L'indice `0` est l'exécutable lui-même, donc les arguments de l'utilisateur commencent à `1` :

```v
import os

fn main() {
	if os.args.len < 2 {
		println('usage: wordcount <file>')
		return
	}
	println('counting ${os.args[1]}')
}
```
```output
usage: wordcount <file>
```

Lancé sans argument, vous obtenez la ligne d'usage. Lancé comme `wordcount notes.txt`, `os.args[1]` est `notes.txt`.

### Étape 2 : lire un fichier

`os.read_file` renvoie un `!string` : soit le contenu du fichier, soit une erreur. Vous devez gérer le résultat - V refuse de compiler un appel dont l'erreur est ignorée :

```v
import os

fn main() {
	path := 'sample.txt'
	os.write_file(path, 'the quick brown fox\njumps over the lazy dog\n') or { panic(err) }
	text := os.read_file(path) or { panic(err) }
	println(text)
}
```
```output
the quick brown fox
jumps over the lazy dog
```

Le bloc `or { ... }` ne s'exécute qu'en cas d'échec, et `err` y est la valeur de l'erreur. `panic(err)` arrête le programme et affiche le message ; un vrai CLI affiche plutôt une ligne aimable et sort, ce que fait l'étape 5.

### Étape 3 : compter lignes, mots et caractères

La version naïve est fausse de deux façons intéressantes. `split('\n')` compte une ligne de trop pour un fichier qui finit par un retour à la ligne, et `split(' ')` traite chaque suite de deux espaces comme un mot vide :

```v
fn main() {
	text := 'the quick brown fox\njumps over the lazy dog\n'
	println(text.split('\n').len)
	println(text.split_into_lines().len)
	println(text.split(' ').len)
	println(text.fields().len)
	println(text.len)
}
```
```output
3
2
8
9
44
```

`split_into_lines()` découpe sur les fins de ligne et n'invente pas de dernière ligne vide. `fields()` découpe sur toute suite d'espaces blancs - espaces, tabulations, retours à la ligne. `len` sur une chaîne est un champ : le nombre d'octets.

Enveloppez les compteurs dans une struct pour que le reste du programme puisse les transmettre comme une seule valeur :

```v
struct Stats {
mut:
	lines int
	words int
	chars int
}

fn count(text string) Stats {
	normalized := text.replace('\r\n', '\n')
	return Stats{
		lines: normalized.split_into_lines().len
		words: normalized.fields().len
		chars: text.len
	}
}

fn main() {
	s := count('one two\nthree\n')
	println('${s.lines} ${s.words} ${s.chars}')
}
```
```output
2 3 14
```

Le `replace` normalise les fins de ligne Windows avant le comptage. Ce n'est pas cosmétique : `split_into_lines()` retire le `\r`, mais `fields()` non, donc un fichier CRLF laisserait un `\r` collé à la fin de chaque mot.

### Étape 4 : plusieurs fichiers, et des erreurs qui n'arrêtent pas l'exécution

Une boucle `for` plus `continue` dans le bloc `or` donne le comportement habituel d'un CLI : signalez le mauvais fichier, gardez les bons :

```v
import os

fn main() {
	os.write_file('a.txt', 'one two\nthree\n') or { panic(err) }
	for path in ['a.txt', 'missing.txt'] {
		text := os.read_file(path) or {
			println('cannot read ${path}')
			continue
		}
		println('${path}: ${text.len} bytes')
	}
}
```
```output
a.txt: 14 bytes
cannot read missing.txt
```

`exit(1)` serait le choix de production pour l'erreur, mais sortir au milieu sauterait les fichiers restants, donc l'outil enregistre l'échec et sort à la fin.

### Étape 5 : stdin et codes de sortie

Sans argument de fichier, un filtre Unix lit l'entrée standard. `os.get_raw_stdin()` renvoie les octets bruts ; `bytestr()` en fait une chaîne. Le bloc est `v no_run` parce qu'il attend la fin de l'entrée - lancez-le avec un pipe, pas interactivement :

```v no_run
import os

fn main() {
	data := os.get_raw_stdin()
	text := data.bytestr()
	println(text.fields().len)
}
```

Une entrée pipée comme `echo 'one two' | wordcount` l'alimente. Notez que `get_raw_stdin` attend la fin de l'entrée - il est fait pour les pipes et les redirections, pas pour une invite. Pour une question interactive, `os.input('name? ')` existe.

Les codes de sortie sont la façon dont un CLI rapporte le succès au shell. `exit(0)` signifie succès, toute valeur non nulle signifie échec, et le shell voit le nombre : `exit(3)` dans un programme V rend `$LASTEXITCODE` (PowerShell) ou `$?` (sh) égal à 3. Le code après `exit` est inatteignable, et le compilateur le signale.

### Étape 6 : les drapeaux

Les vrais outils lisent des options autant que des chemins. Un `match` sur chaque argument suffit pour un petit outil :

```v
struct Options {
mut:
	lines bool
	words bool
	chars bool
	files []string
}

fn parse(args []string) Options {
	mut o := Options{}
	for a in args {
		match a {
			'-l' { o.lines = true }
			'-w' { o.words = true }
			'-c' { o.chars = true }
			else { o.files << a }
		}
	}
	return o
}

fn main() {
	o := parse(['-l', 'a.txt', '-c'])
	println('${o.lines} ${o.words} ${o.chars} ${o.files}')
}
```
```output
true false true ['a.txt']
```

La bibliothèque standard fournit aussi un module `flag` pour des analyseurs à la GNU ; il vaut la peine une fois que la liste d'options dépasse quelques unités.

### Étape 7 : l'outil complet

En assemblant les pièces - arguments, fichiers ou stdin, signalement d'erreur et code de sortie :

```v no_run
import os

struct Stats {
mut:
	lines int
	words int
	chars int
}

fn (mut s Stats) add(text string) {
	normalized := text.replace('\r\n', '\n')
	s.lines += normalized.split_into_lines().len
	s.words += normalized.fields().len
	s.chars += text.len
}

fn count_file(path string, mut total Stats) ! {
	text := os.read_file(path)!
	total.add(text)
}

fn main() {
	paths := os.args[1..]
	mut total := Stats{}
	if paths.len == 0 {
		total.add(os.get_raw_stdin().bytestr())
	} else {
		mut failed := false
		for path in paths {
			count_file(path, mut total) or {
				eprintln('wordcount: ${err}')
				failed = true
				continue
			}
		}
		if failed {
			exit(1)
		}
	}
	println('${total.lines} ${total.words} ${total.chars}')
}
```

Ce bloc est marqué `v no_run` parce qu'il lit stdin quand on le démarre sans argument - l'exécuter dans un harnais de test attendrait une entrée pour toujours. Il est quand même compilé par la CI, et vous pouvez le lancer vous-même :

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln` écrit sur l'erreur standard, donc les lignes d'erreur ne se mêlent jamais aux comptes de la sortie standard - les comptes restent pipables.

## Tester le code de comptage

`assert` est tout le framework de test pour une petite fonction :

```v
fn word_count(text string) int {
	return text.fields().len
}

fn main() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
	println('assertions passed')
}
```
```output
assertions passed
```

Dans un projet, chaque fonction `test_` vit dans un fichier `_test.v` et `v test .` les exécute :

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

Deux détails comptent ici. Le fichier de test doit déclarer `module main` pour voir les fonctions des fichiers voisins dans cette version de V - sans la déclaration, `v test .` signale `unknown function: word_count`. Et un fichier de test n'a pas de `fn main` ; `v test` fournit le lanceur.

```bash
v test .
```

## Pour aller plus loin

**Les octets ne sont pas les caractères.** `text.len` compte les octets UTF-8, donc `'héllo'` fait 6 octets mais 5 caractères. `len_utf8()` compte les points de code :

```v
fn main() {
	s := 'héllo'
	println(s.len)
	println(s.len_utf8())
}
```
```output
6
5
```

Pour un clone de `wc -c`, les octets sont corrects ; pour des « caractères » dans une UI, utilisez `len_utf8()`. Ni l'un ni l'autre ne compte les groupes de graphèmes - un emoji avec un modificateur de teint - c'est pourquoi `graphemes()` existe.

**Fins de ligne.** `split_into_lines()` accepte `\n`, `\r\n` et `\r`, et retire le terminateur. `fields()` ne traite comme espace blanc que l'espace, la tabulation et le retour à la ligne, donc un `\r` égaré reste collé à un mot. Normalisez tôt.

**Diffuser un gros fichier.** `os.read_file` charge tout le fichier en mémoire. Pour un journal de plusieurs gigaoctets, lisez un tampon à la fois :

```v
import os

fn main() {
	path := 'data.txt'
	os.write_file(path, 'abcdefghij') or { panic(err) }
	mut f := os.open(path) or { panic(err) }
	mut total := 0
	mut buf := []u8{len: 4}
	for {
		n := f.read(mut buf) or { break }
		if n == 0 {
			break
		}
		total += n
	}
	f.close()
	println(total)
}
```
```output
10
```

`read` remplit le tampon et renvoie combien d'octets il a lus ; `0` signifie fin de fichier. Le même programme peut compter les lignes en scrutant le tampon pour `\n` sans jamais garder tout le fichier.

**Lire des lignes.** Quand la ligne est l'unité, `os.read_lines` est la forme courte - elle retire les terminateurs de ligne :

```v
import os

fn main() {
	os.write_file('lines.txt', 'alpha\nbeta\n') or { panic(err) }
	lines := os.read_lines('lines.txt') or { panic(err) }
	println(lines.len)
	println(lines[0])
}
```
```output
2
alpha
```

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `text.split('\n').len` | Compte une ligne de plus quand le fichier finit par un retour à la ligne | `text.split_into_lines().len` |
| `text.split(' ').len` | Compte des mots vides pour des espaces, tabulations et retours à la ligne répétés | `text.fields().len` |
| `os.read_file(path)` sans gestionnaire | Erreur de compilation : `os.read_file() returns !string, so it should have either an or {} block, or ! at the end` | Ajoutez `or { ... }` ou `!` |
| `fn main() !` | Erreur de compilation : `function main cannot return values` | Gérez les erreurs dans `main`, ou déplacez la logique dans un auxiliaire qui renvoie `!` |
| Du code après `exit()` | Avertissement : code inatteignable après un appel `@[noreturn]` | Supprimez-le, ou restructurez |
| Gestion d'erreur dans `defer` | Erreur de compilation : propagation d'erreur interdite dans les blocs `defer` | Gérez l'erreur là : `os.rm(path) or {}` |
| Un fichier `_test.v` ne voit pas une fonction voisine | `v test` signale `unknown function` | Déclarez `module main` dans les deux fichiers, ou déplacez le code dans un module nommé |

## Référence

| API | Signature (telle qu'utilisée) | Notes |
|---|---|---|
| `os.args` | `[]string` | `[0]` est l'exécutable |
| `os.read_file(path)` | `!string` | Tout le fichier en mémoire |
| `os.read_lines(path)` | `![]string` | Terminateurs retirés |
| `os.write_file(path, text)` | `!` | Crée ou tronque |
| `os.open(path)` | `!File` | Pour les lectures en flux |
| `os.get_raw_stdin()` | `[]u8` | Octets de l'entrée standard |
| `os.input(prompt)` | `string` | Ligne interactive |
| `exit(code)` | noreturn | Statut de sortie du processus |
| `eprintln(s)` | - | Erreur standard |
| `text.split_into_lines()` | `[]string` | Gère `\n`, `\r\n`, `\r` |
| `text.fields()` | `[]string` | Découpe sur tout espace blanc |
| `text.len` / `text.len_utf8()` | `int` | Octets / points de code |

## Exercices

1. Ajoutez un drapeau `-L` qui n'affiche que la longueur de la plus longue ligne, avec `os.read_lines` et une boucle.
2. Faites que `wordcount` affiche une ligne par fichier avant le total, comme `a.txt: 2 5 24`, et gardez le total général à la fin.
3. Donnez à l'outil un drapeau `--help` qui affiche l'usage et sort avec le code `0`, et faites sortir un drapeau erroné avec le code `2`.

Ensuite, [Chapitre 13 : Fonctionnalités fonctionnelles](ch13-functional-features.md) se tourne vers le versant fonctionnel de V.
