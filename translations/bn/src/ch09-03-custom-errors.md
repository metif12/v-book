# কাস্টম এরর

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

## পরবর্তী

[অধ্যায় 10: জেনেরিক্স](ch10-generics.md)
