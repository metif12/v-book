# 第11章：テスト

Vのテストフレームワークは組み込みです：`_test.v`ファイル、`test_`で始まる関数、そして1つのコマンド。インストールするテストランナーも、選ぶアサーションライブラリも、配線するテストダブルもありません。

## テストの形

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

## テストファイルの詳細

テストファイルはたいていテスト対象のコードと同じモジュールを宣言し、非公開の関数を呼べます：

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

スイート全体の前後で走る関数が2つあります：最初のテストの前の`testsuite_begin`と、最後の後の`testsuite_end` - 共有のフィクスチャを開き、また閉じる場所です。

テスト関数はエラーを返せます。エラーが関数から伝播するとテストは失敗します。これでエラーの型にアサートせずに失敗の経路をテストできます：

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

`_test.v`ファイルの隣の`testdata`という名前のフォルダはテストランナーに無視されるので、フィクスチャを置けます：パースするテキストファイル、わざと壊したVのソース、テストが読む必要のあるその他すべて。`@VEXE`はコンパイラへのパスを保持するので、テストはそれが動くツールチェーンを見つけられます：

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## サブセットの実行

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only`はカンマ区切りのglobパターンのリストを取ります。ワイルドカードがなければパターンはテスト名と正確に一致し、`test_add*`は`test_add`と`test_add_negative`に一致します。一致する関数のない`_test.v`ファイルは完全にスキップされます。

`-stats`は各テストを名前、時間、実行したアサーションの数とともに報告します：

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```

## さらに深く

**assertは続行できる。** 試作中は、中断するassertが最初の失敗以降のすべてを隠します。関数を`@[assert_continues]`で印すると、失敗したすべてのassertが表示され、関数は続行します：

```v
@[assert_continues]
fn check(values []int) {
    assert values.len > 2
    assert values[0] == 1
}

fn main() {
    check([1, 2, 3])
    println('all checks done')
}
```
```output
all checks done
```

失敗する実行は最初の1つで止まる代わりに、各assertを報告します：

```console
FAIL: fn main.check: assert values.len > 2
   left value: values.len = 2
  right value: 2
FAIL: fn main.check: assert values[0] == 0
   left value: values[0] = 1
  right value: 0
```

この属性はテスト関数でも働きます：付けた失敗するテストは、最初だけでなくすべての失敗したassertを報告します。

**assertは本番ビルドから消える。** `-prod`でコンパイルするとすべての`assert`が削除されます。assertは開発中の不変条件をドキュメント化するもので、検証の層ではありません。不正な入力を拒否するためにassertに頼るプログラムは、本番でそのチェックを持ちません。

**`-stats`はテストごとのアサーションを数える。** レポートの数はその関数で走ったassertの数で、早期にreturnするテストを見つける素早い方法です。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| ファイル名が`_test.v`でない | `v test`が無視する | `name_test.v`に名前を変える |
| 関数名が`test_`でない | 実行されない | `test_`を前置する |
| `v -assert continues` | 未知のオプション | `@[assert_continues]`を使う |
| 本番でassertに頼る | `-prod`がそれを削除する | 明示的に検証する |
| テストがうっかりエラーを返す | "failed propagation"でテストが失敗する | 扱うか、それに対してアサートする |
| メッセージのないassert | レポートは式だけを表示する | `, 'context ${x}'`を加える |

## リファレンス

| 形 | 意味 |
|---|---|
| `_test.v` | テストファイルを示す接尾辞 |
| `fn test_name()` | テスト関数 |
| `assert cond, 'message'` | チェックし、失敗時に中断 |
| `@[assert_continues]` | すべての失敗を報告して続行 |
| `testsuite_begin` / `testsuite_end` | スイートの前後に実行 |
| `testdata/` | ランナーに無視されるフィクスチャフォルダ |
| `@VEXE` | Vコンパイラへのパス |
| `v test .` | ディレクトリ下のすべてのテストを実行 |
| `v test file_test.v` | 1つのテストファイルを実行 |
| `v -stats test .` | テストごとの時間とアサーション数 |
| `v test . -run-only PAT` | 一致するテストだけを実行 |
| `-prod` | すべてのassertを削除 |

## 演習

1. 前に書いた関数のために`_test.v`ファイルを書き、成功の経路に1つ、失敗の経路に1つテストを置いてください。
2. テスト関数を`@[assert_continues]`で印し、すべて失敗する3つのassertを与えて、レポート全体を読んでください。
3. `assert`を含むプログラムを`-prod`でビルドし、バイナリからassertが消えたことを確認してください。
4. フィクスチャファイルを持つ`testdata/`フォルダを加え、テストからそれを読んでください。
