# Reading Input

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
