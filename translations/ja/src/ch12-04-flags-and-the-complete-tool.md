# Flags and the Complete Tool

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

## ステップ7：完成したツール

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
