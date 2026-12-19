# Counting and Multiple Files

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

## ステップ4：複数のファイルと、実行を止めないエラー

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

## ステップ5：stdinと終了コード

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
