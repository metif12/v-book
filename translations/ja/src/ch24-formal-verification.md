# 第24章：形式検証とV

## 形式検証とは

テストは、試したケースで性質が成り立つことを示します。形式検証は、プログラムを数学的な対象として推論することで、**すべての**実行で成り立つことを示します。普通の材料は、仕様（事前条件、事後条件、不変条件）、プログラムの意味論のモデル、そして仕様が従うことを証明するツールです - 型チェッカ、モデル検査器、SMTソルバ、証明支援系など。

## Vの立ち位置

Vには**形式検証器がありません**：`requires`/`ensures`の契約も、ループ不変条件も、SMT統合も、証明支援系もありません。あるのは、コンパイル時にバグのクラス全体を排除する一連のチェックです - 証明を書かずに得られる軽量な検証です：

| 保証 | 仕組み |
|---|---|
| すべての値に型がある | 静的型付け、暗黙の変換なし |
| nullの参照外しがない | `?T`のoption |
| 失敗が扱われる | `!T`のresult |
| 閉じた集合が扱われる | sum型と網羅的な`match` |
| move後の使用がない（任意） | `-ownership` |
| 型固有のコードが妥当 | `$compile_error`付きの`$if` |
| 境界での不変条件 | `assert`とテスト |

## 網羅性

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

## コンパイル時のガード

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

## 検証を意識して設計する

- **不正な状態を表現できなくする。** 互いに矛盾しうるフラグだらけのstructより、sum型を優先する。
- **境界で検証し、その後は型を信頼する。** 入力を一度、間違えようのない型へパースする。
- **信じていることをアサートする。** 決して発火しない`assert`はドキュメントで、発火するものは早く見つかったバグ。
- **例だけでなく性質をテストする。** 「すべてのリストで、2回ソートするのは1回と同じ」は1つのサンプルより多くを捕まえる。
- **持っているチェッカをオンにする**（`-ownership`、並行テストには`-race`）。

## 今のVが証明できないこと

- 関数の契約とループ不変条件。
- 整数オーバーフローがないこと - 演算は静かにラップする。
- データレースの不存在 - `-race`は実行時にレースを検出するのであって、無いことを証明するのではない。
- 停止性。

## リファレンス

| 欲しいもの | Vが与えるもの |
|---|---|
| enumのすべての値についての性質 | 網羅的な`match` |
| nullクラッシュなし | `?T` |
| 扱われるエラー | `!T` |
| コンパイル時の事前条件 | `$if` + `$compile_error` |
| 実行時の不変条件 | `assert` |
| 静的にチェックされるmove | `-ownership` |
| テスト中に見つかるレース | `-race` |

## 演習

1. 3つの図形のenumへの`match`を書き、4つ目のバリアントを加えてください - コンパイラのエラーを読んでください。
2. `$else`の分岐で`$compile_error`を呼ぶジェネリック関数を書き、`bool`でインスタンス化しようとしてください。
3. 最大値を計算する関数に`assert`を加え、どの入力がそれを壊すか説明してください。

## 次へ

[付録A：キーワード](appendix-a-keywords.md)
