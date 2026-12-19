# Types and Exhaustiveness

enumと`match`を組み合わせると、欠けたケースがコンパイルエラーになります：

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

4つ目のバリアントを加えると、すべての`match`がそれを扱うまでこの関数はコンパイルできなくなります。これは構成による証明です：コンパイラが不完全なプログラムを拒否するのです。

## nullの代わりのOption

型システムが欠けたケースを扱うことを強制します：

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

`none`が何を意味するか決めずにこの値を使う方法はありません。
