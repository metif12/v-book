# Generics und Comptime

Schreiben Sie den Typ einmal - oder lassen Sie ihn vom Compiler entrollen.
Siehe [Generics](ch10-generics.md) und
[Fortgeschrittene Merkmale](ch12-advanced-features.md).

## Eine generische Funktion

```v
fn first[T](items []T) T {
	return items[0]
}

fn main() {
	println(first([1, 2, 3]))
	println(first(['a', 'b']))
}
```
```output
1
a
```

## Ein generisches Struct

```v
struct Box[T] {
	value T
}

fn (b Box[T]) get() T {
	return b.value
}

fn main() {
	b := Box[int]{ value: 42 }
	println(b.get())
}
```
```output
42
```

## Kompilierzeit-Schleifen über Felder

`$for field in T.fields` entrollt den Rumpf einmal pro Feld, und
`value := u.$(field.name)` liest ein Feld, dessen Name erst zur Kompilierzeit
bekannt ist:

```v
struct User {
	name  string
	admin bool
}

fn describe(u User) {
	$for field in User.fields {
		value := u.$(field.name)
		println('${field.name} = ${value}')
	}
}

fn main() {
	describe(User{ name: 'Ada', admin: true })
}
```
```output
name = Ada
admin = true
```

## Kompilierzeit-Bedingungen

`$if` behält einen Zweig und entfernt den anderen, bevor C erzeugt wird:

```v
fn main() {
	$if debug {
		println('debug build')
	} $else {
		println('release build')
	}
}
```
```output
release build
```

## Weiter

[Kapitel 11: Funktionale Merkmale](ch11-functional-features.md).
