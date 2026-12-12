# कस्टम एरर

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

## अगला

[अध्याय 10: जेनरिक्स](ch10-generics.md)
