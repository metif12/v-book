# Test Files and Running Tests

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
