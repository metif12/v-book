# Hello World

すべてのVプログラムには始まりがあります。このページはその儀式のすべてを例で示します - 文章の説明は[Hello, World!](ch01-02-hello-world.md)を参照してください。

## 最小のプログラム

```v
fn main() {
	println('Hello, World!')
}
```
```output
Hello, World!
```

`main`はエントリポイントで、`println`は標準出力へ1行書き込みます。

## 行の中の値

文字列の補間は、シングルクォートの中で`${...}`を使います：

```v
fn main() {
	name := 'V'
	println('Hello, ${name}!')
	println('2 + 3 = ${2 + 3}')
}
```
```output
Hello, V!
2 + 3 = 5
```

## コメント

```v
// A comment on its own line.
fn main() {
	/* A block comment
	   can span lines. */
	println('still runs') // and one at the end of a line
}
```
```output
still runs
```

## 文は順番に実行される

波かっこが文をまとめ、セミコロンはなく、`main`はそれらを上から下へ実行します：

```v
fn main() {
	println('first')
	println('second')
}
```
```output
first
second
```

## 次へ

[変数と型](by-example-02-variables-and-types.md)へ進むか、全体の話は[第1章：はじめに](ch01-getting-started.md)を読んでください。
