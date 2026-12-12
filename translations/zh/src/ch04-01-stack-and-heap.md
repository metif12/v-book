# 栈与堆

V 自动决定是在栈上还是堆上分配内存：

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
## 栈

- 快速的分配和释放
- 编译时固定大小
- 作用域结束时自动释放

## 堆

- 动态大小
- 较慢的分配
- 由 GC 或自动释放管理

## 下一步

[垃圾回收](ch04-02-garbage-collection.md)
