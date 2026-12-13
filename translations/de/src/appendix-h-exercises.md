# Übungen

Jede Übung nennt das Kapitel, zu dem sie gehört. Versuchen Sie die Aufgabe, bevor Sie die Lösung lesen - die Lösung ist so geschrieben, wie sie in jenem Kapitel geschrieben würde, und die beiden zu vergleichen ist der Punkt.

## Erste Schritte

**1. Hallo mit einer Wendung.** Schreiben Sie ein Programm, das das erste Kommandozeilenargument ausgibt, oder `hello`, wenn es keines gibt. *(Kapitel 1)*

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

**2. Ein Rechteck.** Schreiben Sie ein `Rect`-Struct mit `w` und `h` und den Methoden `area() int` und `is_square() bool`. *(Kapitel 5)*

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

## Häufige Konzepte

**3. FizzBuzz, einmal.** Geben Sie die Zahlen 1 bis 15 aus, wobei Sie Vielfache von 3 durch `fizz`, Vielfache von 5 durch `buzz` und Vielfache beider durch `fizzbuzz` ersetzen. *(Kapitel 3)*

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

**4. Wörter zählen.** Schreiben Sie eine Funktion, die einen Satz nimmt und eine Map von Wort zu Anzahl zurückgibt, Groß-/Kleinschreibung ignorierend. *(Kapitel 8)*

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

## Speicher

**9. Kopie oder geteilt?** Sagen Sie jede Zeile voraus, bevor Sie sie ausführen: Ändert das Ändern der Kopie das Original? *(Kapitel 4)*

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

Ein Struct ist ein Wert: `q` ist eine Kopie. Eine Array-Variable ist ein Header, der auf geteilte Daten zeigt: `other[0] = 99` ist auch durch `arr` sichtbar.

## Module und Typen

**5. Eine Ampel.** Modellieren Sie eine Ampel als Enum mit einer Methode, die den nächsten Zustand zurückgibt, und einer Methode, die sagt, ob es sicher ist, die Straße zu überqueren. *(Kapitel 6)*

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

**6. Ein verknüpftes Optional.** Schreiben Sie eine `?int`-Funktion, die für einen nicht-numerischen String `none` zurückgibt, und rufen Sie sie mit einem Standardwert auf. *(Kapitel 9)*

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

**10. Ein generischer Stack.** Schreiben Sie `Stack[T]` mit `push(item T)` und `pop() ?T` und verwenden Sie ihn dann für `int` und `string`. *(Kapitel 10)*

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

`pop` gibt `?T` zurück, ein leerer Stack ist also `none` - und der `or`-Block am Aufrufort entscheidet, was das bedeutet.

**11. Feldnamen zur Kompilierzeit.** Schreiben Sie eine generische Funktion, die die Namen der Felder eines Structs zurückgibt, mit `$for`. *(Kapitel 17)*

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

`$for` läuft während des Kompilierens, einmal pro Feld, und verschwindet aus dem laufenden Programm.

## Nebenläufigkeit

**7. Parallele Summe.** Summieren Sie die beiden Hälften eines Arrays auf getrennten Threads und kombinieren Sie die Ergebnisse dann über einen Channel. *(Kapitel 14)*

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

## Ein ganzes Programm

**8. Der Wortzähler für die Kommandozeile.** Schreiben Sie ein Werkzeug, das einen Dateinamen nimmt, die Zeilen, Wörter und Zeichen darin zählt und eine Tabelle ausgibt. Es muss eine fehlende Datei ohne Panic behandeln. *(Kapitel 12 und 20)*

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

## Wohin als Nächstes

Die Übungen oben sind absichtlich klein; ein Kapitel des Buchs endet mit drei weiteren, passend zum Thema. Wenn sie leichtfallen, ist der nächste Schritt ein eigenes Projekt: ein Werkzeug, das es geben soll, ein Server, der eine Frage beantwortet, oder eine Portierung eines kleinen Programms aus einer anderen Sprache.
