# کلکشنز

ارےز، فکسڈ ارےز، میپس اور اسٹرنگز۔ ابواب
[کلکشنز](ch08-collections.md) اور [اسٹرنگز](ch08-03-strings.md) ہیں۔

## ارےز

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

`<<` جوڑتا ہے، `[a..b]` سلائس کرتا ہے، اور `sort()` جگہ پر ترتیب دیتا ہے۔

## مقررہ سائز کے ارےز

`[N]T` کی لمبائی قسم میں ہوتی ہے اور یہ ایک قدر ہے، حوالہ نہیں:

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

## میپس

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

میپ کی تکرار کی ترتیب مستحکم نہیں، اس لیے میپ کو خود پرنٹ کرنے سے بچیں۔

## اسٹرنگز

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

## اسٹرنگ بنانا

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

## اگلا

[خرابیاں: Option اور Result](by-example-07-errors.md)۔
