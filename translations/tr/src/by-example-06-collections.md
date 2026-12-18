# Koleksiyonlar

Diziler, sabit diziler, map'ler ve string'ler. İlgili bölümler [Koleksiyonlar](ch08-collections.md) ve [String'ler](ch08-03-strings.md).

## Diziler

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

`<<` ekler, `[a..b]` dilimler ve `sort()` yerinde sıralar.

## Sabit boyutlu diziler

`[N]T` uzunluğunu tipinde taşır ve bir referans değil, bir değerdir:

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

## Map'ler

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

Map yineleme sırası kararlı değildir, bu yüzden bir map'in kendisini yazdırmaktan kaçının.

## String'ler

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

## Bir string inşa etmek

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

## Sonraki

[Hatalar: Option ve Result](by-example-07-errors.md).
