# Flags and the Complete Tool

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

## Étape 7 : l'outil complet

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
