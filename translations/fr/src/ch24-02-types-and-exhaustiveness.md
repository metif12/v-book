# Types and Exhaustiveness

Un enum plus `match` fait d'un cas manquant une erreur de compilation :

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

Ajoutez une quatrième variante et cette fonction cesse de compiler jusqu'à ce que chaque `match` la traite. C'est une preuve par construction : le compilateur refuse le programme incomplet.

## Des options au lieu de null

Le système de types force le cas manquant à être traité :

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

Il n'y a aucun moyen d'utiliser la valeur sans décider ce que signifie `none`.
