# コメント

コードは書いた本人のために一度説明します。コメントは後になって、何も知らない読み手のためにそれを説明し直します。Vのコメント構文は最小限で、以下の慣習は標準ライブラリが従っているものです。

## 行コメント

`//`は行末まで続くコメントを始めます：

```v
fn main() {
	// The discount applies to orders over the threshold.
	threshold := 100
	order := 120
	if order > threshold {
		println('Discount applies')
	}
}
```
```output
Discount applies
```

Vにブロックコメントはありません。4行にもなるコメントは、コードの名前を変えるべきか、説明はREADMEに属するかのヒントです。

## ドキュメンテーションコメント

宣言のすぐ上に置いた`//`コメントはそのドキュメントになります。`v doc`と`v missdoc`がこれを読み、エディタがホバー時に表示するのもこれです：

```v
// norm returns the Euclidean length of a point.
fn norm(x f64, y f64) f64 {
	return (x * x + y * y) ** 0.5
}

fn main() {
	println(norm(3, 4))
	assert norm(3, 4) == 5.0
}
```
```output
5.0
```

ドキュメントコメントは、ドキュメントするものの名前で始まり、三人称現在形で書きます：「returns」であり、「Return」ではありません。関数が内部でどう動くかではなく、呼び出し側が何を得るかを説明します。

モジュールにはドキュメントコメントが1つあり、`module`行の後のファイル先頭に置きます：

```v
// Package shapes is this chapter's example, and it computes areas.
module main

// area returns the area of a circle of radius r.
fn area(r f64) f64 {
	return 3.14159 * r * r
}

fn main() {
	println('${area(2):.2f}')
}
```
```output
12.57
```

モジュールコメントは`module`行と最初の宣言の間に置き、特定の関数ではなくモジュール全体を説明します。

> **注意**
> `module main`のファイルでは、`fn main`の上のドキュメントコメントがプログラム自体の説明になるので、1文に留めてください。

## 未完成の作業に印を付ける

`TODO`や`FIXME`のコメントは次の読み手へのメモで、エディタが下線を引きます：

```v
fn main() {
	// TODO: move this constant into the config module.
	limit := 50
	// FIXME: overflow for very large batches.
	mut total := 0
	for i in 1 .. limit {
		total += i
	}
	println(total)
}
```
```output
1225
```

説明する行の隣に置き、理由を添えてください — 「TODO: support negative widths (#42)」はタスクで、「TODO」は飾りです。

## 価値あるコメント

役に立つコメントは理由を言います。コードがすでに何を言っているかは示しているからです：

```v
fn main() {
	// A retry delay that grows with the attempt keeps the service from
	// hammering a dependency that is already struggling.
	for attempt in 1 .. 5 {
		delay_ms := 100 * (1 << (attempt - 1))
		println('attempt ${attempt} waits ${delay_ms} ms')
	}
}
```
```output
attempt 1 waits 100 ms
attempt 2 waits 200 ms
attempt 3 waits 400 ms
attempt 4 waits 800 ms
```

次の読み手は遅延が倍になることが分かります。それが意図的だということは分かりません。

## 演習

1. コードを繰り返すだけのコメント（`i++ // increment i`）を取り、削除してください。何もコードを繰り返さなくなるまで続けてください。
2. 前に書いた関数のために、`v doc`が期待するスタイルでドキュメントコメントを書いてください。
3. 自分が持っているモジュールに`v doc`を実行し、エクスポートされたすべての宣言にコメントがあるか確認してください。
