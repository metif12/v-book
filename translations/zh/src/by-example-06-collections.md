# 集合

数组、定长数组、映射和字符串。相关章节是[集合](ch08-collections.md)和[字符串](ch08-03-strings.md)。

## 数组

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

`<<` 追加元素，`[a..b]` 切片，`sort()` 原地排序。

## 定长数组

`[N]T` 的长度写在类型里，它是一个值，而不是引用：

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

## 映射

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

映射的迭代顺序不稳定，所以避免直接打印映射本身。

## 字符串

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

## 构建字符串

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

## 下一步

[错误：Option 与 Result](by-example-07-errors.md)。
