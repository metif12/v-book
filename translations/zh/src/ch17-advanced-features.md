# 第 17 章：高级特性

V 的大部分内容是普通代码：值、函数、控制流。本章讲
其之上的那一层——程序仍在编译时运行的语言部分。属性告诉编译器
关于声明的信息，`$if` 和 `$for` 决定程序将包含什么，而运算符
重载与编译期反射让类型可以描述自己。用得好，
它们能消除重复，且运行时不花任何代价。

## 基础

### 属性

属性是用 `@[...]` 写在声明正前方的编译器指令。它只
作用于该声明，多个属性可以用 `;` 组合。

`@[deprecated]` 把条目标记为旧。编译器在它仍被使用的地方发出警告，
参数则补充原因：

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

警告是 stderr 上的编译期消息——程序仍会运行。

`@[inline]` 请求 C 编译器把小函数粘贴到调用处，
消除调用开销，代价是更大的二进制文件：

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

`@[unsafe]` 把函数标记为做危险事情。除非在 `unsafe` 块中调用，
否则调用者会收到警告：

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

### 编译期条件：`$if`

`$if` 是编译器会求值并移除的 `if`。为假的分支根本不会被编译，
所以它甚至可以包含只存在于另一个平台的代码。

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

`debug` 是 `v -g` 设置的标志。`custom ?` 是你自己的标志：`?` 表示
“是否传入了 `-d custom`？”，所以 `v -d custom run main.v` 会翻转该分支。同样的
形式适用于内置标志——`$if windows`、`$if x64`、
`$if prealloc`、`$if ownership`——完整列表在参考部分。

### 编译期循环：`$for`

`$for` 对编译器已知的源中的每一项展开一次函数体。两个
日常来源是编译期字符串的各段和枚举的值：

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

每次迭代都是生成的代码：`segment` 是各自作用域中的字符串字面量，
而 `$if` 对每一个单独决定。

## 深入

### 泛型代码中的 `$if`

在泛型函数内部，类型参数 `T` 在编译期已知，所以
`$if T is ...` 让一个函数对每种类型拥有不同的函数体——没有接口，
没有运行时类型检查：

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

### 用 `$d` 读取 `-d` 的值

`-d` 标志可以携带一个值，`$d('name', default)` 在编译期读取它。
类型跟随默认值：

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` 打印 `level = 3`；没有该标志时使用默认值。

### 依赖构建的属性

`@[if condition]` 只在条件成立时编译声明，这就是只在调试构建中
存在、在发布构建中消失的辅助函数的工作方式：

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

只有不返回任何值的函数才能带 `@[if]`，因为调用者无法
使用一个可能不存在的值。

### 编译期反射

每个结构体都携带编译器可读的元数据：字段的名字和类型，
以及写在它们上面的属性。`$for field in T.fields` 遍历这些
元数据，`$if field.typ is ...` 则收窄它。

```v
struct User {
    id    int    @[json: 'userId'; required]
    name  string
    email string
}

fn main() {
    u := User{id: 1, name: 'Alice', email: 'alice@example.com'}
    $for field in User.fields {
        $if field.typ is string {
            value := u.$(field.name)
            println('${field.name} = ${value}')
        }
        for attr in field.attrs {
            println('  ${field.name} attr: ${attr}')
        }
    }
}
```
```output
id attr: json: 'userId'
  id attr: required
name = Alice
email = alice@example.com
```

`u.$(field.name)` 是按编译期名字访问字段。它只在
字符串插值之外有效——先把它赋给局部变量。

同样的机制可以为每个字段写一次验证代码：

```v
struct Config {
    host    string
    port    int
    timeout f64
}

fn validate_config(c Config) ! {
    $for field in Config.fields {
        $if field.typ is string {
            if c.$(field.name).len == 0 {
                return error('${field.name} must not be empty')
            }
        } $else $if field.typ is int {
            if c.$(field.name) <= 0 {
                return error('${field.name} must be positive')
            }
        }
    }
}

fn main() {
    cfg := Config{
        host: 'localhost'
        port: 8080
        timeout: 30.0
    }
    validate_config(cfg) or {
        println('Config invalid: ${err}')
        return
    }
    println('Config is valid')
}
```
```output
Config is valid
```

这个循环在编译期消失：最终程序包含为三个字段展开的检查，
运行时没有任何查看元数据的东西。

和类型以同样的方式暴露它们的变体：

```v
type Value = int | string

fn main() {
    $for v in Value.variants {
        $if v.typ is int {
            println('int variant')
        } $else {
            println('string variant')
        }
    }
}
```
```output
int variant
string variant
```

方法也可以被反射。`$method()` 调用循环当前正在查看的方法：

```v
struct Calc {}

fn (c Calc) double(n int) int {
    return n * 2
}

fn (c Calc) triple(n int) int {
    return n * 3
}

fn main() {
    c := Calc{}
    $for m in Calc.methods {
        $if m.return_type is int {
            result := c.$method(5)
            println('${m.name}: ${result}')
        }
    }
}
```
```output
double: 10
triple: 15
```

### 运算符重载

V 对运算符重载刻意保守，但允许用户定义类型对一小串
运算符重载。运算符就是名字为运算符的方法：

```v
struct Vec2 {
    x int
    y int
}

fn (a Vec2) + (b Vec2) Vec2 {
    return Vec2{x: a.x + b.x, y: a.y + b.y}
}

fn (a Vec2) - (b Vec2) Vec2 {
    return Vec2{x: a.x - b.x, y: a.y - b.y}
}

fn (a Vec2) * (b Vec2) Vec2 {
    return Vec2{x: a.x * b.x, y: a.y * b.y}
}

fn (a Vec2) str() string {
    return '(${a.x}, ${a.y})'
}

fn main() {
    a := Vec2{x: 10, y: 20}
    b := Vec2{x: 2, y: 4}
    println(a + b)
    println(a - b)
    println(a * b)
    mut c := a
    c += b
    println(c)
}
```
```output
(12, 24)
(8, 16)
(20, 80)
(12, 24)
```

定义 `+` 也会生成 `+=`，定义 `==` 和 `<` 会生成 `!=`、
`>`、`<=` 和 `>=`——这就是为什么那四个不能自己写：

```v
struct Version {
    major int
    minor int
}

fn (a Version) == (b Version) bool {
    return a.major == b.major && a.minor == b.minor
}

fn (a Version) < (b Version) bool {
    if a.major != b.major {
        return a.major < b.major
    }
    return a.minor < b.minor
}

fn main() {
    a := Version{major: 1, minor: 2}
    b := Version{major: 2, minor: 0}
    println(a == b)
    println(a != b)
    println(a < b)
    println(a > b)
    println(a <= b)
    println(a >= b)
}
```
```output
false
true
true
false
true
false
```

索引用 `[]` 重载，通过索引赋值用 `[]=`：

```v
struct Grid {
mut:
    data [][]int
}

fn (g Grid) [] (row int) []int {
    return g.data[row]
}

fn (mut g Grid) []= (row int, value []int) {
    g.data[row] = value
}

fn main() {
    mut g := Grid{
        data: [[1, 2, 3], [4, 5, 6]]
    }
    println(g[1])
    g[0] = [7, 8, 9]
    println(g[0])
}
```
```output
[4, 5, 6]
[7, 8, 9]
```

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
| `@[heap]` | 始终把结构体分配到堆上（见[第 18 章](ch18-memory-management.md)） |
| `@[packed]` | 无填充地打包结构体字段（见[第 18 章](ch18-memory-management.md)） |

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

[第 18 章：内存管理](ch18-memory-management.md)
