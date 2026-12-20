# Génériques et code à la compilation

Écrivez le type une fois, ou laissez le compilateur le dérouler pour vous. Voir [Génériques](ch10-generics.md) et [Fonctionnalités avancées](ch12-advanced-features.md).

## Une fonction générique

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

## Une struct générique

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

## Boucles à la compilation sur les champs

`$for field in T.fields` déroule le corps une fois par champ, et `value := u.$(field.name)` lit un champ dont le nom n'est connu qu'à la compilation :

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

## Conditions à la compilation

`$if` garde une branche et retire l'autre avant que le C soit généré :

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

## Suivant

[Chapitre 11 : Fonctionnalités fonctionnelles](ch11-functional-features.md).
