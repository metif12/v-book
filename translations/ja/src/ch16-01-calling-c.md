# Calling C

```v
#flag linux -lm
#include <math.h>

fn C.sqrt(f64) f64

fn main() {
	println(C.sqrt(16.0))
}
```
```output
4.0
```

3つの行が仕事をします：

- `#include <math.h>`は生成されたCに貼り付けられ、Cコンパイラが本物の宣言を見ます。
- `fn C.sqrt(f64) f64`は呼ぶ関数だけをVの型で再宣言します。Vはヘッダをパースしないので、この行を書くまで`sqrt`について何も知りません。本体は不要です - 実装はCライブラリにあります。
- `#flag linux -lm`はLinuxのみでCリンカに`-lm`を渡します。`sqrt`はそこで数学ライブラリに住んでいるからです。Windowsではこの行は無視され、プログラムはそれでもビルドされます。

`C.`の宣言ではパラメータ名は任意です。重要なのは型だけです。

## Cの文字列リテラル

テキストを取るC関数はふつう`char*`を取ります。Vでは`c'...'`でCの文字列リテラルを書きます - これはゼロ終端のC文字列で、Vの文字列ではありません：

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	C.puts(c'Hello, World!')
}
```
```output
Hello, World!
```

`byteptr`は生のバイトへのポインタ - `puts`がC文字列引数に受け入れる型です。`c'...'`は普通のVの文字列と違い、**補間しません**：

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	name := 'V'
	println(name)
	C.puts(c'hello ${name}')
}
```
```output
V
hello ${name}
```

文字通りのテキスト`hello ${name}`を表示します。先にV側で文字列を組み立ててから、そのC表現を渡してください。

## Vの文字列をCに渡す

Vの文字列はゼロ終端で、その`str`フィールドが背後の`char*`です。パラメータを`charptr`（または`&char`）で宣言し、`s.str`を渡します：

```v
#include <string.h>

fn C.strlen(charptr) uint

fn main() {
	s := 'hello'
	println(s.len)
	println(C.strlen(charptr(s.str)))
	println(C.strlen(c'world'))
}
```
```output
5
5
5
```

戻り値には`uint`がCの`size_t`に合います。Cがそのポインタを使う間、Vの文字列は生きていなければなりません - ここでは呼び出しが`s`のスコープを外れる前に返るので保証されています。

逆方向では、`cstring_to_vstring`がC文字列をVの文字列にコピーします。ポインタが有効で終端されていることをVがチェックできないので、unsafeです：

```v
#include <stdlib.h>

fn C.getenv(&char) &char

fn main() {
	p := C.getenv(c'PATH')
	if p == unsafe { nil } {
		println('PATH is not set')
		return
	}
	s := unsafe { cstring_to_vstring(p) }
	println(s.len > 0)
}
```
```output
true
```

## 可変長引数のC関数

`printf`とその一族はフォーマットと可変個の引数を取ります。Vはそれらを`...voidptr`で宣言し、フォーマットのパラメータは`const_format &char`で宣言して`const`を失わないようにします：

```v
#include <stdio.h>

fn C.printf(const_format &char, ...voidptr) int

fn main() {
	name := 'V'
	C.printf(c'hello %s\n', name.str)
	C.printf(c'number %d\n', 42)
}
```
```output
hello V
number 42
```

Vの文字列には`name.str`、数値には値そのものを渡します。Cコンパイラはフォーマットと引数を照合できません - 間違った`%`指定子はVのエラーではなく未定義の動作です。
