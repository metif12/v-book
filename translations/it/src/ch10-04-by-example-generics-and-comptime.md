# Generics e Comptime

Scrivi il tipo una volta, o lascia che il compilatore lo srotoli per te. Vedi
[Generics](ch10-generics.md) e [Funzionalità Avanzate](ch12-advanced-features.md).

## Una funzione generica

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

## Una struct generica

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

## Cicli a tempo di compilazione sui campi

`$for field in T.fields` srotola il corpo una volta per campo, e
`value := u.$(field.name)` legge un campo il cui nome è noto solo a tempo di
compilazione:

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

## Condizioni a tempo di compilazione

`$if` tiene un ramo e rimuove l'altro prima che venga generato il C:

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

## Avanti

[Capitolo 11: Funzionalità Funzionali](ch11-functional-features.md).
