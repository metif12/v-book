# Genéricos y Comptime

Escribe el tipo una vez, o deja que el compilador lo desenrolle por ti. Consulta [Genéricos](ch10-generics.md) y [Características Avanzadas](ch12-advanced-features.md).

## Una función genérica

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

## Un struct genérico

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

## Bucles en tiempo de compilación sobre campos

`$for field in T.fields` desenrolla el cuerpo una vez por campo, y `value := u.$(field.name)` lee un campo cuyo nombre solo se conoce en tiempo de compilación:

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

## Condiciones en tiempo de compilación

`$if` conserva una rama y elimina la otra antes de que se genere C:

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

## Siguiente

[Capítulo 11: Características Funcionales](ch11-functional-features.md).
