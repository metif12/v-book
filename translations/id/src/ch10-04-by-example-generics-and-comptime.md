# Generics dan Comptime

Tulis tipenya sekali, atau biarkan kompiler membuka gulungannya untuk Anda. Lihat [Generics](ch10-generics.md) dan [Fitur Lanjutan](ch12-advanced-features.md).

## Fungsi generik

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

## Struct generik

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

## Loop compile-time atas field

`$for field in T.fields` membuka gulungan body sekali per field, dan `value := u.$(field.name)` membaca field yang namanya baru diketahui saat compile time:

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

## Kondisi compile-time

`$if` mempertahankan satu cabang dan menghapus cabang lainnya sebelum C dihasilkan:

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

## Berikutnya

[Bab 11: Fitur Fungsional](ch11-functional-features.md).
