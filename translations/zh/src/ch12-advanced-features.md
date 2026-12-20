# 第 12 章：高级特性

V 的大部分内容是普通代码：值、函数、控制流。本章讲
其之上的那一层——程序仍在编译时运行的语言部分。属性告诉编译器
关于声明的信息，`$if` 和 `$for` 决定程序将包含什么，而运算符
重载与编译期反射让类型可以描述自己。用得好，
它们能消除重复，且运行时不花任何代价。


## 本章内容

- [属性](ch12-01-attributes.md)
- [编译期条件](ch12-02-compile-time-conditions.md)
- [编译期循环](ch12-03-compile-time-loops.md)
- [Operator Overloading](ch12-04-operator-overloading.md)

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 在有返回值的函数上写 `@[if debug]` | 编译错误：只有不返回值的函数才能带 `@[if debug]` 标签 | 通过参数返回，或把 `$if` 移进函数体 |
| `$for x in some_array` | 函数体静默地从不运行——`$for` 不是运行时循环 | 对数组使用普通的 `for` |
| `println('${u.$(field.name)}')` | 解析错误：意外的 token `${`，期望名字 | 先读入局部变量：`value := u.$(field.name)` |
| 定义 `>` 或 `!=` | 编译错误：它们由 `==` 和 `<` 自动生成 | 改为定义 `==` 和 `<` |
| 在 `unsafe` 之外调用 `@[unsafe]` 函数 | 警告：必须从 `unsafe` 块调用 | 用 `unsafe { }` 包住调用 |
| `$if sizeof(int) == 1` | 编译错误：无法在编译期求值该条件 | 使用运行时 `if`，或在受支持的 `$if` 中使用 `$compile_error` |

## 参考

### 属性

| 属性 | 效果 |
|---|---|
| `@[deprecated]` | 在使用该声明处警告 |
| `@[deprecated: 'reason']` | 同上，警告中包含原因 |
| `@[inline]` / `@[noinline]` | 请求 C 编译器内联（或不内联）函数 |
| `@[unsafe]` | 把函数标记为不安全；在 `unsafe` 外调用者会收到警告 |
| `@[if flag]` | 只在 `flag` 成立时编译声明；函数必须不返回值 |
| `@[direct_array_access]` | 信任函数中程序员的数组索引，跳过边界检查 |
| `@[heap]` | 始终把结构体分配到堆上（见[第 4 章](ch04-ownership-and-memory.md)） |
| `@[packed]` | 无填充地打包结构体字段（见[第 4 章](ch04-ownership-and-memory.md)） |

### 编译期形式

| 形式 | 含义 |
|---|---|
| `$if cond { } $else { }` | 只编译匹配的分支 |
| `$if flag ? { }` | 根据 `-d flag` 分支 |
| `$if cond { a } $else { b }` | 同上，作为表达式 |
| `$for field in T.fields` | 对结构体字段展开 |
| `$for e in T.values` | 对枚举值展开 |
| `$for v in T.variants` | 对和类型变体展开 |
| `$for m in T.methods` | 对方法展开 |
| `$for a in T.attributes` | 对声明属性展开 |
| `$for part in 'a/b'.split('/')` | 对编译期字符串拆分展开 |
| `$d('name', default)` | 读取 `-d name=value` 的值 |
| `$(field.name)` | 通过反射名访问字段 |
| `$method(args)` | 通过反射名调用方法 |
| `$embed_file(path)` | 在编译期把文件嵌入可执行文件 |
| `$compile_error('msg')` / `$compile_warn('msg')` | 停止 / 警告编译 |

### `$if` 条件

| 条件 | 为真的时机 |
|---|---|
| `windows`、`linux`、`macos` | 为那个操作系统构建 |
| `x64` | 为 64 位目标构建 |
| `debug` | 用 `-g` 构建 |
| `test` | 由 `v test` 构建 |
| `prealloc` | 用 `-prealloc` 构建 |
| `autofree` | 用 `-autofree` 构建 |
| `ownership` | 用 `-ownership` 构建 |
| `gcboehm` | 使用 Boehm 回收器 |
| `vgc` | 使用 V 自己的回收器 |
| `myflag ?` | 用 `-d myflag` 构建 |

### 可以重载的运算符

| 运算符 | 方法形式 | 备注 |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | 会生成复合赋值 |
| `< ==` | `fn (a T) < (b T) bool` | 生成 `> <= >=` 和 `!=` |
| `[]` | `fn (a T) [] (i int) E` | 索引读取 |
| `[]=` | `fn (mut a T) []= (i int, v E)` | 索引写入 |

## 练习

1. 围绕一个函数写一个 `@[deprecated: 'use area2']` 包装，调用它，并阅读警告。
2. 写 `fn sum[T](values []T) T`，用 `$if T is int { ... } $else $if T is f64 { ... }` 让它只对数值 `T` 编译。
3. 添加一个 `validate` 方法，使用 `$for field in Config.fields` 拒绝空字符串，并在一个字段上添加 `@[json: 'name']` 属性，让循环打印它。

## 下一步

[第 13 章：形式化验证与 V](ch13-formal-verification.md)
