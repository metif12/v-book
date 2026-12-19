# Writing a Test

テストは名前が`_test.v`で終わるファイルに、名前が`test_`で始まる関数として住みます：

```v ignore
// math_test.v
module main

fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

ファイルを、またはディレクトリを実行します：

```bash
v math_test.v
v test .
```

`_test.v`ファイルは独自のプログラムとしてコンパイルされるので、通常のビルドにはまったく影響しません。`v test .`はディレクトリツリーを歩き、その下のすべての`_test.v`ファイルを実行します。

## assertが表示するもの

`assert`は式が真であることをチェックし、失敗するとプログラムは中断します。比較の両辺の値が表示されるので、予期しない値は自分自身を名乗ります：

```v
fn parse_size(text string) int {
    assert text.len > 0, 'the size must not be empty'
    return text.int()
}

fn main() {
    println(parse_size('42'))
    println(parse_size('7'))
}
```
```output
42
7
```

これは通ります。失敗するassertは式、両方の値、そしてあなたのメッセージを報告します。`i = 1`で`assert i < 1, 'assertion failed for i: ${i}'`なら：

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

メッセージは任意の文字列式なので、ループ変数を補間できます。
