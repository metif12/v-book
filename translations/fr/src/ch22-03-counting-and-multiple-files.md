# Compter et plusieurs fichiers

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

## Étape 4 : plusieurs fichiers, et des erreurs qui n'arrêtent pas l'exécution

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

## Étape 5 : stdin et codes de sortie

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
