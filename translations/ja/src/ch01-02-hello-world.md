# Hello, World!

すべての本が最初に扱うプログラムです：

```v
fn main() {
    println('Hello, World!')
}
```
```output
Hello, World!
```

`hello.v`として保存し、実行します：

```bash
v run hello.v
```

## このプログラムの構成

- `fn main()` - エントリポイントです。すべての実行ファイルにはちょうど1つの`main`
  関数があり、Vはそこから始まり、戻ると終了します。
- `println(...)` - 引数と改行を出力する組み込み関数。
- `'Hello, World!'` - 文字列リテラル。Vの文字列はシングルクォートで書きます。

## いろいろな実行方法

| コマンド | 動作 |
|---|---|
| `v run hello.v` | メモリ上でコンパイルしてすぐ実行 |
| `v hello.v` | `hello.exe`（Windows）または`hello`をビルド |
| `v -o hello.exe hello.v` | 好きな名前でビルド |
| `v -o hello.c hello.v` | Cで止め、生成されたソースを書き出す |

最後のものは一度見る価値があります：VはCを経由してコンパイルします。`hello.v`はCになり、Cコンパイラが実行ファイルをビルドします。だからVはコンパイルが速く、それでいて小さなネイティブバイナリを生成できるのです。

## stderrへの出力

`println`は標準出力へ、`eprintln`は標準エラー出力へ書きます。診断メッセージは後者に属します：

```v
fn main() {
    println('Hello, World!')
    eprintln('and this goes to stderr')
}
```
```output
Hello, World!
and this goes to stderr
```

どちらの行もターミナルに現れますが、シェルでは別々にリダイレクトできます（`program > out.txt 2> err.txt`）。

## コメント

```v
fn main() {
    // a single-line comment
    /*
    a block comment
       /* it can nest */
    */
    println('Hello, World!') // at the end of a line
}
```
```output
Hello, World!
```

## 小さなバリエーション

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
}
```
```output
Hello, V!
```

`${...}`は任意の式を文字列に補間します。

## よくある間違い

| 間違い | 何が起きるか | 修正 |
|---|---|---|
| `fn main()`がない | リンカにエントリポイントがない | 追加する |
| `fn`なしで`main()`と書く | パースエラー | `fn main() { ... }` |
| 括弧の対応が取れていない | その行を指すパースエラー | `(`と`)`を数える |
| 別のフォルダから`v run`を実行 | ファイルが見つからない | パスを渡すか、先に`cd`する |

## 演習

1. 挨拶を変えて、`v run`で実行してください。
2. `v`でビルドし、できた実行ファイルを実行してください。
3. 自分の名前を標準出力に出し、警告を標準エラー出力に出すプログラムを書いてください。

## 次へ

[Hello, V!](ch01-03-hello-v.md)
