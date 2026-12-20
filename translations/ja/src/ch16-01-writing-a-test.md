# テストを書く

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

## 最初のテスト

テストは名前が`_test.v`で終わるファイルに、テスト対象のコードの隣に置きます。各テストは名前が`test_`で始まる関数です：

```v
fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

プロジェクトのルートから実行します：

```bash
v test .
```


## テストの実行

| コマンド | 実行内容 |
|---|---|
| `v test .` | カレントディレクトリ以下のすべての`_test.v`ファイル |
| `v test path/` | そのディレクトリツリー内のすべてのテスト |
| `v path/add_test.v` | 1つのテストファイルを直接（単一の失敗を再現する方法） |


## 失敗を読む

アサーションが失敗すると、Vはファイル、行、関数、式、そして両辺を表示します：

```text
FAIL  [2/2] ... add_test.v
add_test.v:7: fn test_add
   > assert add(-1, 1) == 1
     Left value (len: 1): `0`
    Right value (len: 1): `1`
```

左の値は式が生成した結果（`0`）、右はテストが期待した値（`1`）です。修正はコードか期待値のどちらか - ここではテストが間違っていました：`-1 + 1`は`0`です。


## 成功した実行

```text
---- Testing... ----------------------------------------------------------------
OK      76.210 ms .../add_test.v
--------------------------------------------------------------------------------
Summary for all V _test.v files: 1 passed, 1 total. Elapsed time: 794 ms, on 1 job.
```

時間は実行ごとに変わります。大事なのはサマリー行 - `1 passed, 1 total` - です。


## テストの見つけ方

- ファイル名は`_test.v`で終わる必要があります。
- 関数は`test_`で始まり、引数を取らない必要があります。
- テストファイルは隣のコードと同じモジュールに属するので、ヘルパーはインポートなしで直接呼べます。


## アサーション

`assert`はテストの心臓部です：式をチェックし、偽ならレポートを付けてテストを中断します。

```v
fn test_strings() {
    s := 'V book'
    assert s.contains('book')
    assert s.len == 6
}
```

`bool`になるものは何でもアサートできます：比較、メンバーシップ（`x in arr`）、`is`による型チェック、`bool`を返す関数の呼び出し。

