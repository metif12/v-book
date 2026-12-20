# 附录 A：关键字

这 48 个词被 V 编译器保留——你不能把它们用作变量、函数或类型名。其他一切，包括 `string` 和 `map` 这样的词，都是普通标识符或内建类型名。

| 关键字 | 含义 |
|---|---|
| `as` | 导入别名：`import os as system` |
| `asm` | 内联汇编 |
| `assert` | 在运行时检查条件 |
| `atomic` | 声明并发访问的原子变量 |
| `break` | 离开循环或 `match` |
| `const` | 编译期常量 |
| `continue` | 跳到下一次循环迭代 |
| `defer` | 函数返回时运行 |
| `dump` | 打印表达式及其值（调试） |
| `else` | 备选分支 |
| `enum` | 枚举声明 |
| `false` | 布尔假 |
| `fn` | 函数或方法声明 |
| `for` | 循环 |
| `global` | `__global` 字段区段 / 全局访问 |
| `go` | 在新的 goroutine 中启动函数 |
| `goto` | 跳转到标签 |
| `if` | 条件 |
| `import` | 把模块带入文件 |
| `in` | 成员测试 |
| `interface` | 接口声明 |
| `is` | 类型测试：`x is Type` |
| `isreftype` | 编译期的 `$isreftype(...)` 检查 |
| `likely` | 分支提示：通常为真 |
| `lock` | 为写入锁定 `shared` 对象 |
| `match` | 模式匹配 |
| `module` | 模块声明 |
| `mut` | 允许修改 |
| `nil` | 空指针 |
| `none` | 缺失的 option 值 |
| `offsetof` | 编译期的 `__offsetof(Struct, field)` |
| `or` | 处理 option 或 result 失败 |
| `pub` | 从模块导出 |
| `return` | 离开函数，可选地带一个值 |
| `rlock` | 为读取锁定 `shared` 对象 |
| `select` | 等待多个 channel 操作 |
| `shared` | goroutine 之间共享的数据 |
| `sizeof` | 类型的大小（字节） |
| `spawn` | 启动并发工作（较旧的形式；当前是 `go`） |
| `static` | 静态变量——仅用于翻译后的或 `unsafe` 代码 |
| `struct` | 结构体声明 |
| `true` | 布尔真 |
| `type` | 类型声明或别名 |
| `typeof` | `typeof(x)` - 编译期一个值的类型 |
| `union` | 联合声明 |
| `unlikely` | 分支提示：很少为真 |
| `unsafe` | 退出安全检查 |
| `volatile` | 硬件或其他代码可能改变的内存 |

## 值得了解的几组

- **可变性与可见性：** `mut`、`pub`、`const`。
- **控制流：** `if`、`else`、`for`、`match`、`break`、`continue`、`return`、`goto`、`defer`。
- **并发：** `go`、`spawn`、`shared`、`atomic`、`lock`、`rlock`、`select`。
- **类型：** `struct`、`enum`、`union`、`interface`、`type`、`fn`、`module`、`import`、`pub`。
- **底层逃生口：** `unsafe`、`asm`、`volatile`、`static`、`global`。
- **编译期：** `sizeof`、`typeof`、`offsetof`、`isreftype`、`likely`、`unlikely`。

## 不是关键字：`$` 形式

编译期构造以 `$` 开头，不是保留字：`$if`、`$else`、`$for`、`$d`、`$embed_file`、`$env`、`$tmpl`、`$isreftype`、`$offsetof`。它们在[第 12 章：高级特性](ch12-advanced-features.md)中有文档。

## 下一步

[附录 B：运算符](appendix-b-operators.md)
