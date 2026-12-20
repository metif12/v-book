# Typen und Vollständigkeit

Ein Enum plus `match` macht aus einem fehlenden Fall einen Kompilierfehler:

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

Fügen Sie eine vierte Variante hinzu, und diese Funktion kompiliert nicht mehr, bis jeder `match` sie behandelt. Das ist ein Beweis durch Konstruktion: Der Compiler lehnt das unvollständige Programm ab.

## Options statt null

Das Typsystem erzwingt, dass der fehlende Fall behandelt wird:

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

Es gibt keinen Weg, den Wert zu verwenden, ohne zu entscheiden, was `none` bedeutet.
