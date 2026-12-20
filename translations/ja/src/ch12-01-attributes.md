# アトリビュート

属性は宣言の直前に`@[...]`で書くコンパイラへの指示です。その宣言にだけ適用され、いくつかは`;`で組み合わせられます。

`@[deprecated]`は項目を古いものとして印します。まだ使われている場所ではどこでもコンパイラが警告し、引数が理由を加えます：

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

警告はstderrへのコンパイル時のメッセージです - プログラムはそれでも実行されます。

`@[inline]`は小さな関数をその呼び出し地点に貼り付けるようCコンパイラに頼み、バイナリが大きくなる代わりに呼び出しのオーバーヘッドを取り除きます：

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]`は危険なことをする関数として印します。呼び出し側が`unsafe`ブロックの中で呼ばない限り警告されます：

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```
## ビルドに依存する属性

`@[if condition]`は条件が成り立つときだけ宣言をコンパイルし、デバッグ専用のヘルパーがデバッグビルドに存在しリリースビルドで消える仕組みになります：

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

`@[if]`を付けられるのは何も返さない関数だけです。存在しないかもしれない値を呼び出し側が使えないからです。

