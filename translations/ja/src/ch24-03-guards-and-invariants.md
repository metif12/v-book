# Guards and Invariants

`$if`はコンパイル中に走り、`$compile_error`は破られた条件をビルドの失敗に変えます - ジェネリックコードへの単純な契約の形です：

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

## assertによる不変条件

`assert`は、書かれた場所で成り立たねばならない不変条件を述べます。実行時にチェックされ（`-prod`ビルドでは削除され）、境界でのバグを文書化して捕まえます - 不変条件を証明するものではありません。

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

## 所有権チェック

`v -ownership`はオプトインの静的解析で、moveされた後の値の使用を拒否します - コンパイル時に捕まえるuse-after-freeです：

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

モードについては[ガベージコレクション](ch04-02-garbage-collection.md)を参照してください。
