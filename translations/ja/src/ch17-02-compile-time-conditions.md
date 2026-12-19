# Compile-time Conditions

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
