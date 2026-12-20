# कलेक्शन

ऐरे, फ़िक्स्ड ऐरे, मैप और स्ट्रिंग। अध्याय हैं [कलेक्शन](ch08-collections.md) और [स्ट्रिंग](ch08-03-strings.md)।

## ऐरे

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

`<<` जोड़ता है, `[a..b]` स्लाइस बनाता है, और `sort()` मौके पर ही क्रम लगाता है।

## फ़िक्स्ड-साइज़ ऐरे

एक `[N]T` की लंबाई टाइप में होती है और वह एक वैल्यू है, रेफरेंस नहीं:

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

## मैप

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

मैप का इटरेशन क्रम स्थिर नहीं है, इसलिए मैप को खुद प्रिंट करने से बचें।

## स्ट्रिंग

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

## स्ट्रिंग बनाना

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

## अगला

[अध्याय 9: एरर हैंडलिंग](ch09-error-handling.md)।
