# コンパイル時条件

`$if`はコンパイラが評価して取り除く`if`です。偽の分岐はまったくコンパイルされないので、別のプラットフォームにしか存在しないコードを含んでもかまいません。

```v
fn main() {
    $if debug {
        println('debug build')
    } $else {
        println('release build')
    }
    $if custom ? {
        println('custom flag set')
    } $else {
        println('no custom flag')
    }
}
```
```output
release build
no custom flag
```

`debug`は`v -g`が設定するフラグです。`custom ?`は自分自身のフラグです：`?`は「`-d custom`が渡されたか？」を意味するので、`v -d custom run main.v`でその分岐が切り替わります。同じ形は組み込みのフラグ - `$if windows`、`$if x64`、`$if prealloc`、`$if ownership` - にも働き、完全なリストはリファレンスの節にあります。
## ジェネリックコードでの`$if`

ジェネリック関数の中では型パラメータ`T`がコンパイル時に分かるので、`$if T is ...`で1つの関数が型ごとに異なる本体を持てます - インターフェースも、実行時の型チェックもなし：

```v
fn describe[T](value T) string {
    $if T is int {
        return 'int: ${value}'
    } $else $if T is string {
        return 'string: ${value}'
    } $else {
        return 'other: ${value}'
    }
}

fn main() {
    println(describe(42))
    println(describe('hi'))
    println(describe(1.5))
}
```
```output
int: 42
string: hi
other: 1.5
```

## `$d`で`-d`の値を読む

`-d`フラグは値を運べ、`$d('name', default)`がコンパイル時にそれを読みます。型はデフォルトに従います：

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v`は`level = 3`と表示し、フラグがなければデフォルトが使われます。

