# Generics e Comptime

Escreva o tipo uma vez, ou deixe o compilador desenrolar para você. Veja
[Generics](ch10-generics.md) e [Recursos Avançados](ch12-advanced-features.md).

## Uma função genérica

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

## Uma struct genérica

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

## Laços em tempo de compilação sobre campos

`$for field in T.fields` desenrola o corpo uma vez por campo, e
`value := u.$(field.name)` lê um campo cujo nome só é conhecido em tempo de
compilação:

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

## Condições em tempo de compilação

`$if` mantém um ramo e remove o outro antes de o C ser gerado:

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

## Próximo

[Capítulo 11: Recursos Funcionais](ch11-functional-features.md).
