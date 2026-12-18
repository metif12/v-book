# المجموعات

المصفوفات، والمصفوفات الثابتة، والخرائط، والنصوص. الفصلان هما
[المجموعات](ch08-collections.md) و[النصوص](ch08-03-strings.md).

## المصفوفات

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

`<<` تضيف، و`[a..b]` تقتطع، و`sort()` ترتب في المكان.

## المصفوفات ثابتة الحجم

النوع `[N]T` طوله في النوع وهو قيمة، لا مرجع:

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

## الخرائط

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

ترتيب المرور على الخريطة غير مستقر، لذا تجنّب طباعة الخريطة نفسها.

## النصوص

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

## بناء نص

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

## التالي

[الأخطاء: Option وResult](by-example-07-errors.md).
