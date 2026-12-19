# Guards and Invariants

`$if` gira durante la compilazione, e `$compile_error` trasforma una condizione violata
in un fallimento di build - una semplice forma di contratto su codice generico:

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

## Invarianti con assert

`assert` afferma un invariante che deve valere dove è scritto. È controllato
a runtime (e rimosso nelle build `-prod`), quindi documenta e intercetta bug
ai confini - non dimostra l'invariante.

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

## Controllo dell'ownership

`v -ownership` è un'analisi statica opt-in che rifiuta l'uso di un valore dopo che
è stato spostato - un use-after-free intercettato a tempo di compilazione:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

Vedi [Garbage Collection](ch04-02-garbage-collection.md) per le modalità.
