# 第11章：テスト

Vのテストフレームワークは組み込みです：`_test.v`ファイル、`test_`で始まる関数、そして1つのコマンド。インストールするテストランナーも、選ぶアサーションライブラリも、配線するテストダブルもありません。

## In this chapter

- [Writing a Test](ch11-01-writing-a-test.md)
- [Test Files and Running Tests](ch11-02-test-files-and-running-tests.md)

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
