# 第12章：I/Oプロジェクト：CLIツールの構築

コマンドラインツールは本物のプログラムの最小の有用な形です：引数を読み、ファイルを開き、エラーを扱い、出力を書き、シェルが使える終了コードを返します。この章では1つ作ります - `wc`の小さなクローンである`wordcount` - そしてそれでこれまでの章のすべてを一度に練習します。

完成したツールはファイルや標準入力の行数、単語数、文字数を数え、`-l`、`-w`、`-c`フラグを受け付け、あるファイルが無くても続行し、何かが失敗したら非ゼロで終了します。各部分は完全なプログラムとして示すので、読みながらそれぞれを実行できます。

## In this chapter

- [The Project](ch12-01-the-project.md)
- [Reading Input](ch12-02-reading-input.md)
- [Counting and Multiple Files](ch12-03-counting-and-multiple-files.md)
- [Flags and the Complete Tool](ch12-04-flags-and-the-complete-tool.md)
- [Testing the Tool](ch12-05-testing-the-tool.md)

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
