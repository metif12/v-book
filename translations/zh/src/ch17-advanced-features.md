# 第 17 章：高级特性

## 属性

属性是放在声明之前的元数据注解。它们控制编译器行为、优化提示和 API 生命周期。

### [deprecated]

将函数或类型标记为已弃用。使用该条目时编译器会发出警告。

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use new_add instead']
fn old_multiply(a int, b int) int {
    return a * b
}
```
### [inline]

提示编译器在调用处内联函数，消除调用开销。最适合小型、频繁调用的函数。

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    result := square(5)
    println(result)
}
```
```output
25
```
### [unsafe]

将函数标记为不安全，允许它在调用者未被标记为不安全的情况下使用 `unsafe` 块。

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    val := read_pointer(&x)
    println(val)
}
```
```output
42
```
### [if]

编译时条件编译。仅在条件为 true 时包含该块。

```v
$if debug {
    println('Debug mode enabled')
} $else {
    println('Release mode')
}
```
```output
Release mode
```
## 编译时代码

V 提供多种在编译期间执行的编译时结构，支持元编程和零成本抽象。

### $if

在编译时求值条件。支持平台检测、架构检查和自定义标志。

```v
$if windows {
    const os_name = 'Windows'
} $else $if macos {
    const os_name = 'macOS'
} $else $if linux {
    const os_name = 'Linux'
} $else {
    const os_name = 'Unknown'
}

fn main() {
    println('Running on ${os_name}')
}
```
```output
Running on Windows
```
### $for

在编译时遍历数组、结构体字段或范围。适用于生成重复代码。

```v
const platforms = ['windows', 'linux', 'macos']

fn is_platform(name string) bool {
    return name in platforms
}

fn main() {
    println(is_platform('windows'))
    println(is_platform('linux'))
    println(is_platform('macos'))
    println(is_platform('freebsd'))
}
```
```output
true
true
true
false
```
### $assert

编译时断言，如果条件为 false 则中止编译。

```v ignore
$assert sizeof(int) > 0

fn main() {
    println('Assertions passed')
}
```
## 运算符重载

V 允许为用户定义类型定义运算符的自定义行为。每个运算符映射到具有特定签名的方法。

### 算术运算符

```v
struct Vec2 {
    x f64
    y f64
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

fn (a Vec2) / (b Vec2) Vec2 {
    return Vec2{x: a.x / b.x, y: a.y / b.y}
}

fn main() {
    a := Vec2{x: 10, y: 20}
    b := Vec2{x: 2, y: 4}
    sum := a + b
    diff := a - b
    prod := a * b
    quot := a / b
    println('Sum: ${sum.x}, ${sum.y}')
    println('Diff: ${diff.x}, ${diff.y}')
    println('Prod: ${prod.x}, ${prod.y}')
    println('Quot: ${quot.x}, ${quot.y}')
}
```
```output
Sum: 12.0, 24.0
Diff: 8.0, 16.0
Prod: 20.0, 80.0
Quot: 5.0, 5.0
```
### 比较运算符

```v
struct Money {
    amount   f64
    currency string
}

fn (a Money) == (b Money) bool {
    return a.amount == b.amount && a.currency == b.currency
}

fn main() {
    a := Money{amount: 10.0, currency: 'USD'}
    b := Money{amount: 10.0, currency: 'USD'}
    c := Money{amount: 20.0, currency: 'USD'}
    println(a == b)
    println(a == c)
}
```
```output
true
false
```
### 索引运算符

```v
struct Grid {
    data [][]int
}

fn (g Grid) row_count() int {
    return g.data.len
}

fn (g Grid) get(row int, col int) int {
    return g.data[row][col]
}

fn main() {
    g := Grid{
        data: [[1, 2, 3], [4, 5, 6], [7, 8, 9]]
    }
    println(g.row_count())
    println(g.get(1, 2))
}
```
```output
3
6
```
## 编译时反射

V 的 `$for` 结构可以在编译时遍历结构体字段，实现自动序列化、验证等功能。

### 遍历结构体字段

```v
struct User {
    id    int
    name  string
    email string
    age   int
}

fn main() {
    u := User{
        id: 1
        name: 'Alice'
        email: 'alice@example.com'
        age: 30
    }
    $for field in User.fields {
        $if field.typ is string {
            println('${field.name} is a string field')
        } $else $if field.typ is int {
            println('${field.name} is an int field')
        }
    }
    println('${u.name} is ${u.age} years old')
}
```
```output
id is an int field
name is a string field
email is a string field
age is an int field
Alice is 30 years old
```
### 生成验证代码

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
## 小结

在本章中，你学习了属性、编译时代码、运算符重载和编译时反射。这些特性支持强大的元编程模式和对编译的精细控制。在下一章，我们将深入探讨内存管理。
