# Дженерики и время компиляции

Напишите тип один раз - или позвольте компилятору развернуть его за вас. См.
[Дженерики](ch10-generics.md) и [Продвинутые возможности](ch12-advanced-features.md).

## Дженерик-функция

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

## Дженерик-структура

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

## Циклы времени компиляции по полям

`$for field in T.fields` разворачивает тело по одному разу на каждое поле, а
`value := u.$(field.name)` читает поле, имя которого известно только во время
компиляции:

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

## Условия времени компиляции

`$if` оставляет одну ветвь и удаляет другую ещё до генерации C:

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

## Далее

[Глава 11: Функциональные возможности](ch11-functional-features.md).
