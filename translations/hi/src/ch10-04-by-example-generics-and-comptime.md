# जेनरिक्स और कंपाइल-टाइम

टाइप एक बार लिखें, या कंपाइलर से उसे आपके लिए अनरोल करने दें। देखें [जेनरिक्स](ch10-generics.md) और [एडवांस्ड फ़ीचर्स](ch12-advanced-features.md)।

## एक जेनरिक फ़ंक्शन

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

## एक जेनरिक struct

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

## फ़ील्ड्स पर कंपाइल-टाइम लूप्स

`$for field in T.fields` बॉडी को हर फ़ील्ड के लिए एक बार अनरोल करता है, और `value := u.$(field.name)` ऐसी फ़ील्ड पढ़ता है जिसका नाम सिर्फ़ कंपाइल टाइम पर पता होता है:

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

## कंपाइल-टाइम शर्तें

`$if` एक ब्रांच रखता है और दूसरी को C जनरेट होने से पहले हटा देता है:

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

## अगला

[अध्याय 11: फ़ंक्शनल फ़ीचर्स](ch11-functional-features.md)।
