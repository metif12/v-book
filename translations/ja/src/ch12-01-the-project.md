# The Project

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
