# Testing the Tool

小さな関数には`assert`がテストフレームワークのすべてです：

```v
fn word_count(text string) int {
	return text.fields().len
}

fn main() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
	println('assertions passed')
}
```
```output
assertions passed
```

プロジェクトでは各`test_`関数が`_test.v`ファイルに住み、`v test .`がそれらを実行します：

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

ここで2つの詳細が重要です。このVのバージョンでは、テストファイルは兄弟ファイルの関数を見るために`module main`を宣言しなければなりません - 宣言がなければ`v test .`は`unknown function: word_count`と報告します。そしてテストファイルには`fn main`がありません。`v test`がランナーを供給します。

```bash
v test .
```
