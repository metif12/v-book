# Reading Input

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
