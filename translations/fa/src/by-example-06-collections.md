# مجموعه‌ها

آرایه‌ها، آرایه‌های ثابت، نقشه‌ها و رشته‌ها. فصل‌های مربوطه [مجموعه‌ها](ch08-collections.md) و [رشته‌ها](ch08-03-strings.md) هستند.

## آرایه‌ها

```v
fn main() {
	mut nums := [3, 1, 2]
	nums << 4
	nums.sort()
	println(nums)
	println(nums.len)
	println(nums[0])
	println(nums[1..3])
}
```
```output
[1, 2, 3, 4]
4
1
[2, 3]
```

`<<` اضافه می‌کند، `[a..b]` برش می‌دهد، و `sort()` در جا مرتب می‌کند.

## آرایه‌های با اندازه ثابت

یک `[N]T` طولش را در نوع دارد و یک مقدار است، نه یک مرجع:

```v
fn main() {
	grid := [3]int{}
	println(grid.len)
	println(grid)
}
```
```output
3
[0, 0, 0]
```

## نقشه‌ها

```v
fn main() {
	mut ages := map[string]int{}
	ages['ada'] = 36
	ages['linus'] = 56
	println(ages['ada'])
	println('linus' in ages)
	ages.delete('linus')
	println(ages.len)
}
```
```output
36
true
1
```

ترتیب پیمایش نقشه پایدار نیست، پس از چاپ خود نقشه پرهیز کنید.

## رشته‌ها

```v
fn main() {
	s := 'Hello, V'
	println(s.len)
	println(s.to_upper())
	println(s.contains('V'))
	println(s.split(', '))
	println(s.replace('V', 'World'))
}
```
```output
8
HELLO, V
true
['Hello', 'V']
Hello, World
```

## ساختن یک رشته

```v
import strings

fn main() {
	mut sb := strings.new_builder(16)
	for word in ['V', 'is', 'fast'] {
		sb.write_string(word)
		sb.write_string(' ')
	}
	println(sb.str().trim_space())
}
```
```output
V is fast
```

## بعدی

[خطاها: Option و Result](by-example-07-errors.md).
