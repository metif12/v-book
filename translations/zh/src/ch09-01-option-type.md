# Option 类型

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

## 解包

```v
fn main() {
    x := ?int(42)
    y := x or { 0 }
    println(y)
}
```
```output
42
```

## 下一步

[Result 类型](ch09-02-result-type.md)
