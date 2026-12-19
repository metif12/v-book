# 第13章：関数型機能

Vは関数型言語ではありませんが、コードを短くする部分だけを借りています：関数は値であり、他の関数に渡せ、書かれたスコープの変数を運べます。

## In this chapter

- [Functions as Values](ch13-01-functions-as-values.md)
- [Closures](ch13-02-closures.md)
- [Array Methods and Sorting](ch13-03-array-methods-and-sorting.md)
- [Function Types](ch13-04-function-types.md)

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| 外側の変数を列挙せずに使う | コンパイルエラー：inherited variableとして明示的に列挙しなければならない | `fn [x] () { ... }`と書く |
| 捕捉が書き戻すと思う | 外側の変数は変わらない | 値を返すか、共有のコンテナを捕捉する |
| `nums.reduce(...)`を呼ぶ | 未知の関数 | ループを使う |
| 比較関数が`&int`ではなく`int`を取る | 型の不一致 | `fn (a &int, b &int) int`を使う |

## リファレンス

| 形 | 意味 |
|---|---|
| `fn (int) int` | 関数の型 |
| `fn (x int) int { ... }` | 無名関数 |
| `fn [x, mut y] () { ... }` | 捕捉付きのクロージャ |
| `arr.map(fn (x T) U { ... })` | 各要素を変換 |
| `arr.filter(fn (x T) bool { ... })` | 一致する要素を残す |
| `arr.any(...)` / `arr.all(...)` | 1つでも／すべて一致するか |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | カスタム順序 |

## 演習

1. `f`を配列にマップする`fn apply_all(xs []int, f fn (int) int) []int`を書いてください。
2. カウンタのクロージャを作り、外側の変数が変わらない理由を説明してください。
3. 文字列の配列を長さ順に`sort_with_compare`でソートしてください。

## 次へ

[第14章：並行性](ch14-concurrency.md)
