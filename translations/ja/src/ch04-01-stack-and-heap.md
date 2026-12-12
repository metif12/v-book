# スタックとヒープ

Vはスタックとヒープのどちらに割り当てるかを自動的に決定します：

```v
fn main() {
    // Stack-allocated (small, fixed size)
    x := 42
    arr := [1, 2, 3]

    // Heap-allocated (large, dynamic)
    mut big := []int{}
    for i in 0 .. 1000 {
        big << i
    }

    println('${x} ${arr} ${big.len}')
}
```
```output
42 [1, 2, 3] 1000
```
## スタック

- 高速な割り当てと解放
- コンパイル時に固定サイズ
- スコープ終了時に自動的に解放

## ヒープ

- 動的サイズ
- 割り当てが遅い
- GCまたはautofreeで管理

## 次へ

[ガベージコレクション](ch04-02-garbage-collection.md)
