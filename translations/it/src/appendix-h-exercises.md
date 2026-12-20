# Esercizi

Ogni esercizio nomina il capitolo a cui appartiene. Prova il problema prima di leggere la soluzione — la soluzione è scritta come la si scriverebbe in quel capitolo, e confrontare le due è il punto.

## Per iniziare

**1. Hello con un tocco in più.** Scrivi un programma che stampa il primo argomento della riga di comando, o `hello` quando non ce n'è. *(Capitolo 1)*

```v
import os

fn main() {
	name := if os.args.len > 1 { os.args[1] } else { 'hello' }
	println(name)
	assert name in ['hello', 'world']
}
```
```output
hello
```

**2. Un rettangolo.** Scrivi una struct `Rect` con `w` e `h`, e i metodi `area() int` e `is_square() bool`. *(Capitolo 5)*

```v
struct Rect {
	w int
	h int
}

fn (r Rect) area() int {
	return r.w * r.h
}

fn (r Rect) is_square() bool {
	return r.w == r.h
}

fn main() {
	square := Rect{
		w: 3
		h: 3
	}
	wide := Rect{
		w: 4
		h: 2
	}
	assert square.is_square()
	assert !wide.is_square()
	assert wide.area() == 8
}
```

## Concetti comuni

**3. FizzBuzz, una volta.** Stampa i numeri da 1 a 15, sostituendo i multipli di 3 con `fizz`, i multipli di 5 con `buzz`, e i multipli di entrambi con `fizzbuzz`. *(Capitolo 3)*

```v
fn main() {
	mut out := []string{}
	for i in 1 .. 16 {
		out << if i % 15 == 0 {
			'fizzbuzz'
		} else if i % 3 == 0 {
			'fizz'
		} else if i % 5 == 0 {
			'buzz'
		} else {
			i.str()
		}
	}
	println(out.join(' '))
	assert out[2] == 'fizz'
	assert out[14] == 'fizzbuzz'
}
```
```output
1 2 fizz 4 buzz fizz 7 8 fizz buzz 11 fizz 13 14 fizzbuzz
```

**4. Conta le parole.** Scrivi una funzione che prende una frase e restituisce una mappa da parola a conteggio, ignorando maiuscole e minuscole. *(Capitolo 8)*

```v
import strings

fn word_counts(sentence string) map[string]int {
	mut counts := map[string]int{}
	for word in sentence.split(' ') {
		key := word.trim_string_right('!').to_lower()
		if key != '' {
			counts[key]++
		}
	}
	return counts
}

fn main() {
	counts := word_counts('The cat the Cat!')
	assert counts['the'] == 2
	assert counts['cat'] == 2
	assert counts.len == 2
}
```

## Memoria

**9. Copia o condivisione?** Prevedi ogni riga prima di eseguirla: cambiare la copia cambia l'originale? *(Capitolo 4)*

```v
struct Point {
mut:
	x int
}

fn main() {
	p := Point{x: 1}
	mut q := p
	q.x = 2
	println('${p.x} ${q.x}')
	mut arr := [1, 2]
	mut other := arr
	other[0] = 99
	println(arr)
	println(other)
}
```
```output
1 2
[99, 2]
[99, 2]
```

Una struct è un valore: `q` è una copia. Una variabile array è un header che punta a dati condivisi: `other[0] = 99` è visibile anche attraverso `arr`.

## Moduli e tipi

**5. Un semaforo.** Modella un semaforo come enum con un metodo che restituisce lo stato successivo, e un metodo che dice se è sicuro attraversare. *(Capitolo 6)*

```v
enum Light {
	red
	green
	amber
}

fn (l Light) next() Light {
	return match l {
		.red   { .green }
		.green { .amber }
		.amber { .red }
	}
}

fn (l Light) safe() bool {
	return l == .green
}

fn main() {
	mut l := Light.red
	assert !l.safe()
	l = l.next()
	assert l.safe()
	assert l.next() == .amber
}
```

**6. Un option concatenato.** Scrivi una funzione `?int` che restituisce `none` per una stringa non numerica, e chiamala con un default. *(Capitolo 9)*

```v
fn parse(text string) ?int {
	if text.len == 0 {
		return none
	}
	for c in text {
		if c < `0` || c > `9` {
			return none
		}
	}
	return text.int()
}

fn main() {
	ok := parse('42') or { -1 }
	bad := parse('4x') or { -1 }
	empty := parse('') or { -1 }
	println('${ok} ${bad} ${empty}')
	assert ok == 42
	assert bad == -1
	assert empty == -1
}
```
```output
42 -1 -1
```

**10. Uno stack generico.** Scrivi `Stack[T]` con `push(item T)` e `pop() ?T`, poi usalo per `int` e `string`. *(Capitolo 10)*

```v
struct Stack[T] {
mut:
	items []T
}

fn (mut s Stack[T]) push(item T) {
	s.items << item
}

fn (mut s Stack[T]) pop() ?T {
	if s.items.len == 0 {
		return none
	}
	last := s.items[s.items.len - 1]
	s.items = s.items[..s.items.len - 1]
	return last
}

fn main() {
	mut ints := Stack[int]{}
	ints.push(1)
	ints.push(2)
	println(ints.pop() or { -1 })
	println(ints.pop() or { -1 })
	println(ints.pop() or { -1 })
	mut words := Stack[string]{}
	words.push('V')
	println(words.pop() or { '' })
}
```
```output
2
1
-1
V
```

`pop` restituisce `?T`, quindi uno stack vuoto è `none` - e il blocco `or` al punto di chiamata decide cosa significa.

**11. Nomi dei campi a tempo di compilazione.** Scrivi una funzione generica che restituisce i nomi dei campi di una struct, usando `$for`. *(Capitolo 12)*

```v
struct User {
	name string
	age  int
	seen bool
}

fn field_names[T]() []string {
	mut names := []string{}
	$for field in T.fields {
		names << field.name
	}
	return names
}

fn main() {
	println(field_names[User]())
}
```
```output
['name', 'age', 'seen']
```

`$for` gira durante la compilazione, una volta per campo, e sparisce dal programma in esecuzione.

## Concorrenza

**7. Somma parallela.** Somma le due metà di un array su thread separati, poi combina i risultati con un canale. *(Capitolo 14)*

```v
fn sum(part []int, ch chan int) {
	mut total := 0
	for v in part {
		total += v
	}
	ch <- total
}

fn main() {
	ch := chan int{}
	for part in [[1, 2, 3], [4, 5, 6]] {
		spawn sum(part, ch)
	}
	total := <-ch + <-ch
	println('total ${total}')
	assert total == 21
}
```
```output
total 21
```

## Un programma intero

**8. Il contatore di parole da riga di comando.** Scrivi uno strumento che prende un nome di file, conta le righe, le parole e i caratteri al suo interno, e stampa una tabella. Deve gestire un file mancante senza andare in panic. *(Capitoli 12 e 20)*

```v
import os

struct Stats {
mut:
	lines int
	words int
	chars int
}

fn stats_of(text string) Stats {
	mut s := Stats{}
	for line in text.split_into_lines() {
		s.lines++
		s.words += line.split(' ').filter(it != '').len
		s.chars += line.len + 1
	}
	return s
}

fn main() {
	path := 'stats.txt'
	os.write_file(path, 'one two\nthree\n') or { panic(err) }
	text := os.read_file(path) or { panic(err) }
	s := stats_of(text)
	println('lines ${s.lines} words ${s.words} chars ${s.chars}')
	assert s.lines == 2
	assert s.words == 3
	assert s.chars == 14
}
```
```output
lines 2 words 3 chars 14
```

## Dove andare dopo

Gli esercizi sopra sono deliberatamente piccoli; un capitolo del libro termina con altri tre, dimensionati sull'argomento. Quando sono facili, il prossimo passo è un progetto tuo: uno strumento che vorresti esistesse, un server che risponde a una domanda, o un port di un piccolo programma da un altro linguaggio.
