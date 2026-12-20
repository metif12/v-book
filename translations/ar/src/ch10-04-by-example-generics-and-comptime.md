# التعميمات ووقت التصريف

اكتب النوع مرة واحدة، أو دع المصرِّف يفرده لك. راجع
[التعميمات](ch10-generics.md) و[الميزات المتقدمة](ch12-advanced-features.md).

## دالة معممة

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

## struct معمم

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

## حلقات وقت التصريف على الحقول

`$for field in T.fields` يفرد الجسم مرة لكل حقل، و
`value := u.$(field.name)` يقرأ حقلاً لا يُعرف اسمه إلا وقت
التصريف:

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

## شروط وقت التصريف

`$if` يُبقي فرعاً واحداً ويحذف الآخر قبل توليد C:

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

## التالي

[الفصل 11: الميزات الوظيفية](ch11-functional-features.md).
