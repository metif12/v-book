# Guards und Invarianten

`$if` läuft während des Kompilierens, und `$compile_error` macht aus einer verletzten Bedingung einen Build-Fehler - eine einfache Form eines Vertrags auf generischem Code:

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

## Invarianten mit assert

`assert` stellt eine Invariante auf, die an ihrer Stelle gelten muss. Sie wird zur Laufzeit geprüft (und in `-prod`-Builds entfernt), sie dokumentiert also und fängt Bugs an Grenzen - sie beweist die Invariante nicht.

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

## Ownership-Prüfung

`v -ownership` ist eine optionale statische Analyse, die die Verwendung eines Werts nach seinem Move ablehnt - ein Use-after-free, gefangen zur Kompilierzeit:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

Siehe [Garbage Collection](ch04-02-garbage-collection.md) für die Modi.
