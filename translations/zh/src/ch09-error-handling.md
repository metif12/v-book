# 第 9 章：错误处理

V 使用 Option（`?T`）和 Result（`!T`）类型进行错误处理。

## Option 类型

```v
struct User {
    id   int
    name string
}

fn find_user(id int) ?User {
    if id == 0 {
        return none
    }
    return User{id: id, name: 'Alice'}
}

fn main() {
    user := find_user(0) or {
        println('User not found')
        return
    }
    println(user.name)
}
```
```output
User not found
```

## Result 类型

```v
fn parse_number(s string) !int {
    return s.int()
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

## 自定义错误

```v
struct MyError {
    msg string
}

fn (e MyError) msg() string {
    return e.msg
}

fn fail() !int {
    return error(MyError{msg: 'something went wrong'}.msg())
}

fn main() {
    result := fail() or {
        println(err.msg())
        return
    }
    println(result)
}
```
```output
something went wrong
```

## 小结

在本章中，你学习了 Option、Result 和自定义错误。在下一章中，我们将探讨泛型。
