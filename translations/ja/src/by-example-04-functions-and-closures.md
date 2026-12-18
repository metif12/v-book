# 関数とクロージャ

関数は`fn name(args) return_type { ... }`です。詳細は[関数](ch03-03-functions.md)と[関数型機能](ch13-functional-features.md)にあります。

## 関数

```v
fn add(a int, b int) int {
	return a + b
}

fn main() {
	println(add(2, 3))
}
```
```output
5
```

## 引数を変更する

引数は`mut`を付けない限り不変で、呼び出し側が呼び出しに`mut`を付けます：

```v
fn double(mut nums []int) {
	for i in 0 .. nums.len {
		nums[i] *= 2
	}
}

fn main() {
	mut nums := [1, 2, 3]
	double(mut nums)
	println(nums)
}
```
```output
[2, 4, 6]
```

## 複数の値を返す

1つの値では足りないときはstructを返します：

```v
struct Div {
	quotient  int
	remainder int
}

fn divide(a int, b int) Div {
	return Div{ quotient: a / b, remainder: a % b }
}

fn main() {
	d := divide(17, 5)
	println('${d.quotient} remainder ${d.remainder}')
}
```
```output
3 remainder 2
```

## クロージャ

クロージャは取り込むものを列挙し、取り込みはコピーです：

```v
fn make_counter() fn () int {
	mut count := 0
	return fn [mut count] () int {
		count++
		return count
	}
}

fn main() {
	counter := make_counter()
	println(counter())
	println(counter())
}
```
```output
1
2
```

## 値としての関数

```v
fn apply(f fn (int) int, n int) int {
	return f(n)
}

fn square(n int) int {
	return n * n
}

fn main() {
	println(apply(square, 5))
	println(apply(fn (n int) int { return n + 1 }, 5))
}
```
```output
25
6
```

## 次へ

[struct、enum、match](by-example-05-structs-and-enums.md)。
