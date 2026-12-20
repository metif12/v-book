# Guard'lar ve değişmezler

`$if` derleme sırasında çalışır ve `$compile_error` ihlal edilen bir koşulu derleme hatasına çevirir - generic kod üzerinde basit bir sözleşme biçimi:

```v
fn describe[T]() string {
	$if T is int {
		return 'integer'
	} $else $if T is string {
		return 'string'
	} $else {
		$compile_error('describe supports only int and string')
		return ''
	}
}

fn main() {
	println(describe[int]())
	println(describe[string]())
}
```
```output
integer
string
```

## assert ile değişmezler

`assert`, yazıldığı yerde geçerli olması gereken bir değişmez belirtir. Çalışma zamanında kontrol edilir (ve `-prod` derlemelerinde kaldırılır), yani hataları belgeler ve sınırlarda yakalar - değişmezi kanıtlamaz.

```v
fn average(xs []int) int {
	assert xs.len > 0
	mut total := 0
	for x in xs {
		total += x
	}
	return total / xs.len
}

fn main() {
	println(average([2, 4, 6]))
}
```
```output
4
```

## Sahiplik denetimi

`v -ownership`, bir değerin taşınmasından sonra kullanılmasını reddeden isteğe bağlı bir statik analizdir - derleme zamanında yakalanan bir use-after-free:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

Modlar için [Çöp Toplama](ch04-02-garbage-collection.md) sayfasına bakın.
