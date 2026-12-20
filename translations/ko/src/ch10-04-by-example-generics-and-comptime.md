# 제네릭과 컴프타임

타입을 한 번만 쓰거나, 컴파일러가 대신 펼치게 하세요. [제네릭](ch10-generics.md)과 [고급 기능](ch12-advanced-features.md)을 참고하세요.

## 제네릭 함수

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

## 제네릭 struct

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

## 필드에 대한 컴프타임 반복

`$for field in T.fields`는 필드마다 본문을 한 번씩 펼치고, `value := u.$(field.name)`은 이름이 컴프타임에만 알려진 필드를 읽습니다:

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

## 컴프타임 조건

`$if`는 C가 생성되기 전에 한 분기를 남기고 다른 분기를 제거합니다:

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

## 다음

[Chapter 11: 함수형 기능](ch11-functional-features.md).
