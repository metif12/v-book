# Testing the Tool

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
