# Exercices

Chaque exercice nomme le chapitre dont il relève. Essayez le problème avant de lire la solution — la solution est écrite comme elle le serait dans ce chapitre, et comparer les deux est le but.

## Premiers pas

**1. Hello avec une variante.** Écrivez un programme qui affiche le premier argument de la ligne de commande, ou `hello` quand il n'y en a pas. *(Chapitre 1)*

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

**2. Un rectangle.** Écrivez une struct `Rect` avec `w` et `h`, et les méthodes `area() int` et `is_square() bool`. *(Chapitre 5)*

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

## Concepts courants

**3. FizzBuzz, une fois.** Affichez les nombres de 1 à 15, en remplaçant les multiples de 3 par `fizz`, les multiples de 5 par `buzz`, et les multiples des deux par `fizzbuzz`. *(Chapitre 3)*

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

**4. Comptez les mots.** Écrivez une fonction qui prend une phrase et renvoie une map mot vers compte, en ignorant la casse. *(Chapitre 8)*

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

## Mémoire

**9. Copie ou partage ?** Prédisez chaque ligne avant de l'exécuter : modifier la copie modifie-t-il l'original ? *(Chapitre 4)*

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

Une struct est une valeur : `q` est une copie. Une variable tableau est un en-tête pointant vers des données partagées : `other[0] = 99` est visible aussi à travers `arr`.

## Modules et types

**5. Un feu de circulation.** Modélisez un feu de circulation comme un enum avec une méthode qui renvoie l'état suivant, et une méthode qui dit s'il est sûr de traverser. *(Chapitre 6)*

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

**6. Une option liée.** Écrivez une fonction `?int` qui renvoie `none` pour une chaîne non numérique, et appelez-la avec une valeur par défaut. *(Chapitre 9)*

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

**10. Une pile générique.** Écrivez `Stack[T]` avec `push(item T)` et `pop() ?T`, puis utilisez-la pour `int` et `string`. *(Chapitre 10)*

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

`pop` renvoie `?T`, donc une pile vide est `none` - et le bloc `or` au site d'appel décide ce que cela signifie.

**11. Noms de champs à la compilation.** Écrivez une fonction générique qui renvoie les noms des champs d'une struct, avec `$for`. *(Chapitre 12)*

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

`$for` s'exécute pendant la compilation, une fois par champ, et disparaît du programme en cours d'exécution.

## Concurrence

**7. Somme parallèle.** Additionnez les deux moitiés d'un tableau sur des threads séparés, puis combinez les résultats avec un canal. *(Chapitre 14)*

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

## Un programme complet

**8. Le compteur de mots en ligne de commande.** Écrivez un outil qui prend un nom de fichier, compte ses lignes, mots et caractères, et affiche un tableau. Il doit gérer un fichier manquant sans paniquer. *(Chapitres 12 et 20)*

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

## Où aller ensuite

Les exercices ci-dessus sont délibérément petits ; chaque chapitre du livre se termine par trois autres, dimensionnés au sujet. Quand ils deviennent faciles, l'étape suivante est un projet à vous : un outil que vous voulez voir exister, un serveur qui répond à une question, ou le portage d'un petit programme depuis un autre langage.
