# Guards and Invariants

`$if` s'exécute pendant la compilation, et `$compile_error` transforme une condition violée en échec de compilation - une forme simple de contrat sur du code générique :

```v
fn describe[T]() string {
	$if T is int {
		return 'integer'
	} $else $if T is string {
		return 'string'
	} $else {
		$compile_error('describe supports only int and string')
		return ''
	}
}

fn main() {
	println(describe[int]())
	println(describe[string]())
}
```
```output
integer
string
```

## Invariants avec assert

`assert` énonce un invariant qui doit tenir là où il est écrit. Il est vérifié à l'exécution (et retiré en compilation `-prod`), donc il documente et attrape des bugs aux frontières - il ne prouve pas l'invariant.

```v
fn average(xs []int) int {
	assert xs.len > 0
	mut total := 0
	for x in xs {
		total += x
	}
	return total / xs.len
}

fn main() {
	println(average([2, 4, 6]))
}
```
```output
4
```

## Vérification de propriété

`v -ownership` est une analyse statique optionnelle qui rejette l'usage d'une valeur après son déplacement - un usage après libération attrapé à la compilation :

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

Voir [Ramasse-miettes](ch04-02-garbage-collection.md) pour les modes.
