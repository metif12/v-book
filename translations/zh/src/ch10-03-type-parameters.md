# Type Parameters

V 没有约束语法：`fn sum[T: int]` 是语法错误。相反，`T`
能做你用其实例化它的那些类型所支持的任何事情：

- 运算符：`>` 适用于 `int`、`f64` 和 `string`，所以 `max[T]` 对
  它们有效。没有 `>` 的结构体在实例化时失败。
- 方法：如果每个用来调用的类型都有某个方法，泛型函数就可以
  在 `T` 上调用它：

```v
struct User {
    name string
}

fn (u User) hello() string {
    return 'hi ${u.name}'
}

fn greet[T](x T) string {
    return x.hello()
}

fn main() {
    println(greet(User{name: 'V'}))
}
```
```output
hi V
```

- 转换与反射：`T(0)` 转换一个字面量（对于数值类型），
  而 `T.name` 在编译期就是该类型的名字：

```v
fn sum[T](items []T) T {
    mut total := T(0)
    for item in items {
        total += item
    }
    return total
}

fn describe[T](x T) string {
    return '${T.name}: ${x}'
}

fn main() {
    println(sum([1, 2, 3]))
    println(sum([1.0, 2.0, 3.0]))
    println(describe(1))
    println(describe('hi'))
}
```
```output
6
6.0
int: 1
string: hi
```

- 编译期分支：`$if T is int` 按每次实例化解析：

```v
fn kind[T](x T) string {
    $if T is int {
        return 'int ${x}'
    } $else $if T is string {
        return 'string ${x}'
    } $else {
        return 'other'
    }
}

fn main() {
    println(kind(1))
    println(kind('hi'))
    println(kind(1.5))
}
```
```output
int 1
string hi
other
```
