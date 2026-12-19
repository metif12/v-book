# Types and Exhaustiveness

Un enum più `match` rende un caso mancante un errore di compilazione:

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

Aggiungi una quarta variante e questa funzione smette di compilare finché ogni `match`
non la gestisce. È una prova per costruzione: il compilatore rifiuta il
programma incompleto.

## Option invece di null

Il sistema di tipi forza la gestione del caso mancante:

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

Non c'è modo di usare il valore senza decidere cosa significa `none`.
