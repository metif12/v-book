# v fmtによるフォーマット

ツールが強制するようになれば、フォーマットはもうスタイルではありません。`v fmt`はVファイルを正規の形に書き換え、Vのツールチェーンはすべてのファイルがその形であることを期待します：コンパイラ、`v vet`、標準ライブラリがすべてそれに合意しています。

## 実行する

`v fmt`はファイルかディレクトリを読み、フォーマット済みのソースを標準出力に書きます。ファイルを変更するには`-w`を渡します：

```bash
cat main.v | v fmt          # from stdin, to stdout
v fmt main.v                # the formatted source on stdout
v fmt -w main.v             # rewrite the file
v fmt -w .                  # every V file in this directory and below
v fmt -diff main.v          # show what would change
```

何も触らずにチェックするには - CIジョブが欲しがる形 - `-verify`、またはより手早い`-c`を使います：

```bash
v fmt -verify .
```

ドキュメントは、保存のたびに`v fmt -w`が走るようにエディタを設定することを勧めています。実行は安く、ふつう30ミリ秒未満なので、待つものはありません。

## 何を直すか

インデントはタブ、二項演算子の前後にはスペース、カンマの後ろにはスペース1つ、宣言の間には空行。チェックに失敗するファイルは、他の誰かが読めないファイルです：

```v
struct Config {
mut:
	debug bool
	path  string
}

fn describe(c Config) string {
	return 'debug=${c.debug} path=${c.path}'
}

fn main() {
	c := Config{
		debug: true
		path:  '/tmp/app'
	}
	println(describe(c))
	assert describe(c) == 'debug=true path=/tmp/app'
}
```
```output
debug=true path=/tmp/app
```

## Vが強制するスタイル

- インデントはタブです。
- フィールドの整列は`v fmt`に任せます：同じstructの連続した行が揃います。
- 短い関数は、本体全体が1つの文で100桁に収まるなら、波括弧を同じ行に残せます：
  `fn add(a int, b int) int { return a + b }`。
- 文字列リテラルはシングルクォートでもダブルクォートでもかまいません。中にシングルクォートを含む文字列はダブルクォートを使います。
- インポートはグループ化します：標準ライブラリが先、次にサードパーティ。

```v
fn shout(s string) string {
	return s.to_upper()
}

fn main() {
	println(shout('hello formats'))
}
```
```output
HELLO FORMATS
```

決して触れてほしくないブロック - 手で並べた表、意図的な空白を含む文字列 - はコメントで囲みます：

```v ignore
// vfmt off

some code   that keeps   its shape

// vfmt on
```

`v vet`は別のコマンドです：疑わしい構文 - 隠された変数、使われていない結果 - を報告し、形ではなく正しさに関わります。

## v vet

`v vet`はコンパイラ自身の静的チェックをファイルやディレクトリに対して実行します：

```bash
v vet .
```

`v vet`は`v test`の前に走らせるチェックです。コンパイラが無視してよい種類の間違いを捕まえてくれるからです。

## エディタ連携

ほとんどのエディタは1つの設定で保存時にフォーマットします。探すべき設定は`v fmt -w`です。大事なルールはどこでも同じです：手でフォーマットせず、プルリクエストを開く前に`v fmt -verify .`を実行すること。

## 演習

1. タブとスペースが混ざったファイルを用意し、`v fmt -w`を実行してから結果を`git diff`してください。
2. 自分のプロジェクトで`v fmt -verify .`を実行し、出力に注目してください。
3. ブロックを`// vfmt off`と`// vfmt on`で囲み、`v fmt -w`を実行して、ブロックが形を保ったことを確認してください。
4. 使われていない変数があるファイルに`v vet`を実行し、何と言うか読んでください。
