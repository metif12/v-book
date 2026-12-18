# 컬렉션

배열, 고정 배열, 맵, 문자열. 관련 장은 [컬렉션](ch08-collections.md)과 [문자열](ch08-03-strings.md)입니다.

## 배열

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

`<<`는 덧붙이고, `[a..b]`는 슬라이스하며, `sort()`는 제자리에서 정렬합니다.

## 고정 크기 배열

`[N]T`는 타입에 길이를 담고 있고, 참조가 아니라 값입니다:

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

## 맵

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

맵의 반복 순서는 안정적이지 않으므로, 맵 자체를 출력하는 것은 피하세요.

## 문자열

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

## 문자열 만들기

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

## 다음

[에러: Option과 Result](by-example-07-errors.md).
