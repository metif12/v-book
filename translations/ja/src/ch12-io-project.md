# 第12章：I/Oプロジェクト：CLIツールの構築

コマンドラインツールは本物のプログラムの最小の有用な形です：引数を読み、ファイルを開き、エラーを扱い、出力を書き、シェルが使える終了コードを返します。この章では1つ作ります - `wc`の小さなクローンである`wordcount` - そしてそれでこれまでの章のすべてを一度に練習します。

完成したツールはファイルや標準入力の行数、単語数、文字数を数え、`-l`、`-w`、`-c`フラグを受け付け、あるファイルが無くても続行し、何かが失敗したら非ゼロで終了します。各部分は完全なプログラムとして示すので、読みながらそれぞれを実行できます。

## 作るもの

```
wordcount/
  v.mod
  main.v
```

この規模のツールには1つのファイルで十分です。`main.v`は数える論理、引数のパーサ、`fn main`を持ち、テストファイルは後でその隣に置きます。

## プロジェクトのセットアップ

`v init`がモジュールファイルとhello-worldの`main.v`を作ります：

```bash
mkdir wordcount
cd wordcount
v init
```

プロジェクト名を持つ`v.mod`と、`Hello World!`を表示する`main.v`が書かれます。ここからは`main.v`を自分のコードに置き換え、`v run .`で実行します。

## 基本

### ステップ1：引数を読む

`os.args`はプロセスの引数リストです。添字`0`は実行ファイル自身なので、ユーザーの引数は`1`から始まります：

```v
import os

fn main() {
	if os.args.len < 2 {
		println('usage: wordcount <file>')
		return
	}
	println('counting ${os.args[1]}')
}
```
```output
usage: wordcount <file>
```

引数なしで実行するとusageの行が出ます。`wordcount notes.txt`として実行すると`os.args[1]`は`notes.txt`です。

### ステップ2：ファイルを読む

`os.read_file`は`!string`を返します：ファイルの中身かエラーか。resultを扱わなければなりません - Vはエラーを無視した呼び出しをコンパイルしません：

```v
import os

fn main() {
	path := 'sample.txt'
	os.write_file(path, 'the quick brown fox\njumps over the lazy dog\n') or { panic(err) }
	text := os.read_file(path) or { panic(err) }
	println(text)
}
```
```output
the quick brown fox
jumps over the lazy dog
```

`or { ... }`ブロックは失敗のときだけ走り、その中の`err`がエラーの値です。`panic(err)`はプログラムを止めてメッセージを表示します。本物のCLIは代わりに親切な行を表示して終了し、ステップ5がそうします。

### ステップ3：行数、単語数、文字数を数える

素朴な版は2つの興味深い点で間違っています。`split('\n')`は改行で終わるファイルに余分な行を1つ数え、`split(' ')`は2つのスペースの連なりを空の単語として扱います：

```v
fn main() {
	text := 'the quick brown fox\njumps over the lazy dog\n'
	println(text.split('\n').len)
	println(text.split_into_lines().len)
	println(text.split(' ').len)
	println(text.fields().len)
	println(text.len)
}
```
```output
3
2
8
9
44
```

`split_into_lines()`は行末で分割し、空の最終行を発明しません。`fields()`は空白の連なり - スペース、タブ、改行 - で分割します。文字列の`len`はフィールドです：バイト数。

カウンタをstructで包んで、プログラムの残りが1つの値として持ち運べるようにします：

```v
struct Stats {
mut:
	lines int
	words int
	chars int
}

fn count(text string) Stats {
	normalized := text.replace('\r\n', '\n')
	return Stats{
		lines: normalized.split_into_lines().len
		words: normalized.fields().len
		chars: text.len
	}
}

fn main() {
	s := count('one two\nthree\n')
	println('${s.lines} ${s.words} ${s.chars}')
}
```
```output
2 3 14
```

`replace`は数える前にWindowsの行末を正規化します。見た目だけの話ではありません：`split_into_lines()`は`\r`を剥がしますが、`fields()`は剥がさないので、CRLFのファイルでは各単語の末尾に`\r`が残ってしまいます。

### ステップ4：複数のファイルと、実行を止めないエラー

`for`ループと`or`ブロックの`continue`で普通のCLIの振る舞いになります：悪いファイルを報告し、良いものは続ける：

```v
import os

fn main() {
	os.write_file('a.txt', 'one two\nthree\n') or { panic(err) }
	for path in ['a.txt', 'missing.txt'] {
		text := os.read_file(path) or {
			println('cannot read ${path}')
			continue
		}
		println('${path}: ${text.len} bytes')
	}
}
```
```output
a.txt: 14 bytes
cannot read missing.txt
```

エラーには`exit(1)`が本番向けの選択ですが、途中で終了すると残りのファイルを飛ばしてしまうので、ツールは失敗を記録して最後に終了します。

### ステップ5：stdinと終了コード

ファイル引数がなければ、Unixのフィルタは標準入力を読みます。`os.get_raw_stdin()`は生のバイトを返し、`bytestr()`がそれらを文字列にします。入力の終わりを待つので、このブロックは`v no_run`です - 対話的にではなくパイプで実行してください：

```v no_run
import os

fn main() {
	data := os.get_raw_stdin()
	text := data.bytestr()
	println(text.fields().len)
}
```

`echo 'one two' | wordcount`のようなパイプ入力がそれを供給します。`get_raw_stdin`は入力の終わりを待つことに注意してください - プロンプトではなく、パイプやリダイレクトのためのものです。対話的な問いには代わりに`os.input('name? ')`があります。

終了コードはCLIがシェルに成功を報告する方法です。`exit(0)`は成功、非ゼロの値は失敗を意味し、シェルはその数を見ます：Vプログラムの`exit(3)`は`$LASTEXITCODE`（PowerShell）や`$?`（sh）を3にします。`exit`の後のコードは到達不能で、コンパイラがそれを警告します。

### ステップ6：フラグ

本物のツールはパスだけでなくオプションも読みます。各引数に対する`match`で小さなツールには十分です：

```v
struct Options {
mut:
	lines bool
	words bool
	chars bool
	files []string
}

fn parse(args []string) Options {
	mut o := Options{}
	for a in args {
		match a {
			'-l' { o.lines = true }
			'-w' { o.words = true }
			'-c' { o.chars = true }
			else { o.files << a }
		}
	}
	return o
}

fn main() {
	o := parse(['-l', 'a.txt', '-c'])
	println('${o.lines} ${o.words} ${o.chars} ${o.files}')
}
```
```output
true false true ['a.txt']
```

標準ライブラリにはGNU風のパーサのための`flag`モジュールもあります。オプションのリストが片手を超えたら使う価値があります。

### ステップ7：完成したツール

部品を組み合わせます - 引数、ファイルかstdin、エラーの報告、終了コード：

```v no_run
import os

struct Stats {
mut:
	lines int
	words int
	chars int
}

fn (mut s Stats) add(text string) {
	normalized := text.replace('\r\n', '\n')
	s.lines += normalized.split_into_lines().len
	s.words += normalized.fields().len
	s.chars += text.len
}

fn count_file(path string, mut total Stats) ! {
	text := os.read_file(path)!
	total.add(text)
}

fn main() {
	paths := os.args[1..]
	mut total := Stats{}
	if paths.len == 0 {
		total.add(os.get_raw_stdin().bytestr())
	} else {
		mut failed := false
		for path in paths {
			count_file(path, mut total) or {
				eprintln('wordcount: ${err}')
				failed = true
				continue
			}
		}
		if failed {
			exit(1)
		}
	}
	println('${total.lines} ${total.words} ${total.chars}')
}
```

このブロックは引数なしで起動するとstdinを読むので`v no_run`で印されています - テストハーネスの中で実行すると入力待ちで永遠に止まってしまいます。それでもCIでコンパイルされ、自分で実行できます：

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln`は標準エラー出力へ書くので、エラーの行が標準出力のカウントと混ざりません - カウントはパイプ可能なままです。

## 数えるコードをテストする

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

## さらに深く

**バイトは文字ではない。** `text.len`はUTF-8のバイトを数えるので、`'héllo'`は6バイトですが5文字です。`len_utf8()`はコードポイントを数えます：

```v
fn main() {
	s := 'héllo'
	println(s.len)
	println(s.len_utf8())
}
```
```output
6
5
```

`wc -c`のクローンにはバイトが正しく、UIの「文字」には`len_utf8()`を使ってください。どちらも書記素クラスタは数えません - 肌の色の修飾子付きの絵文字は複数のコードポイントです - `graphemes()`が存在するのはそのためです。

**行末。** `split_into_lines()`は`\n`、`\r\n`、`\r`を受け付け、終端を捨てます。`fields()`はスペース、タブ、改行だけを空白として扱うので、迷い込んだ`\r`は単語に貼り付いたままです。早めに正規化してください。

**大きなファイルをストリーミングする。** `os.read_file`はファイル全体をメモリに載せます。数ギガバイトのログには、バッファずつ読みます：

```v
import os

fn main() {
	path := 'data.txt'
	os.write_file(path, 'abcdefghij') or { panic(err) }
	mut f := os.open(path) or { panic(err) }
	mut total := 0
	mut buf := []u8{len: 4}
	for {
		n := f.read(mut buf) or { break }
		if n == 0 {
			break
		}
		total += n
	}
	f.close()
	println(total)
}
```
```output
10
```

`read`はバッファを埋めて、読んだバイト数を返します。`0`はファイルの終わりです。同じプログラムで、ファイル全体を保持せずにバッファを`\n`で走査して行を数えることもできます。

**行を読む。** 行が単位なら、`os.read_lines`が短い形です - 行の終端を剥がします：

```v
import os

fn main() {
	os.write_file('lines.txt', 'alpha\nbeta\n') or { panic(err) }
	lines := os.read_lines('lines.txt') or { panic(err) }
	println(lines.len)
	println(lines[0])
}
```
```output
2
alpha
```

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `text.split('\n').len` | ファイルが改行で終わると行を1つ余分に数える | `text.split_into_lines().len` |
| `text.split(' ').len` | 連続するスペース、タブ、改行で空の単語を数える | `text.fields().len` |
| ハンドラなしの`os.read_file(path)` | コンパイルエラー：`os.read_file() returns !string, so it should have either an or {} block, or ! at the end` | `or { ... }`か`!`を加える |
| `fn main() !` | コンパイルエラー：`function main cannot return values` | `main`の中でエラーを扱うか、ロジックを`!`を返すヘルパーへ移す |
| `exit()`の後のコード | 警告：`@[noreturn]`呼び出しの後に到達不能なコード | 削除するか、構造を変える |
| `defer`でのエラー処理 | コンパイルエラー：`defer`ブロック内ではエラーの伝播は許されない | そこでエラーを扱う：`os.rm(path) or {}` |
| `_test.v`ファイルが兄弟関数を見られない | `v test`が`unknown function`と報告 | 両方のファイルで`module main`を宣言するか、コードを名前付きモジュールへ移す |

## リファレンス

| API | シグネチャ（使う形） | 備考 |
|---|---|---|
| `os.args` | `[]string` | `[0]`は実行ファイル |
| `os.read_file(path)` | `!string` | ファイル全体をメモリへ |
| `os.read_lines(path)` | `![]string` | 終端は剥がされる |
| `os.write_file(path, text)` | `!` | 作成または切り詰め |
| `os.open(path)` | `!File` | ストリーミング読み取り用 |
| `os.get_raw_stdin()` | `[]u8` | 標準入力からのバイト |
| `os.input(prompt)` | `string` | 対話的な1行 |
| `exit(code)` | noreturn | プロセスの終了状態 |
| `eprintln(s)` | - | 標準エラー出力 |
| `text.split_into_lines()` | `[]string` | `\n`、`\r\n`、`\r`を扱う |
| `text.fields()` | `[]string` | 任意の空白で分割 |
| `text.len` / `text.len_utf8()` | `int` | バイト／コードポイント |

## 演習

1. `os.read_lines`とループを使って、最長の行の長さだけを表示する`-L`フラグを加えてください。
2. `wordcount`が合計の前にファイルごとの行を`a.txt: 2 5 24`のように表示し、総合計は最後に残すようにしてください。
3. ツールに、usageを表示してコード`0`で終了する`--help`フラグを与え、間違ったフラグはコード`2`で終了するようにしてください。

次は、[第13章：関数型機能](ch13-functional-features.md)がVの関数的な側面に目を向けます。
