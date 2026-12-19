# Chapitre 12 : Projet E/S : Créer un outil CLI

Un outil en ligne de commande est la plus petite forme utile d'un vrai programme : il lit des arguments, ouvre des fichiers, gère des erreurs, écrit une sortie, et renvoie un code de sortie sur lequel le shell peut agir. Ce chapitre en construit un - `wordcount`, un petit clone de `wc` - et s'en sert pour pratiquer en même temps tout ce qui précède.

L'outil fini compte les lignes, les mots et les caractères dans des fichiers ou sur l'entrée standard, accepte les drapeaux `-l`, `-w` et `-c`, continue quand un fichier manque, et sort avec un code non nul quand quelque chose a échoué. Chaque pièce est montrée comme un programme complet, donc vous pouvez exécuter chacune au fil de la lecture.

## In this chapter

- [The Project](ch12-01-the-project.md)
- [Reading Input](ch12-02-reading-input.md)
- [Counting and Multiple Files](ch12-03-counting-and-multiple-files.md)
- [Flags and the Complete Tool](ch12-04-flags-and-the-complete-tool.md)
- [Testing the Tool](ch12-05-testing-the-tool.md)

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
