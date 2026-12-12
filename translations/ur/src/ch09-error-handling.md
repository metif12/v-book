# باب ۹: خرابی کی عاملہ کاری

V خرابی کی عاملہ کاری کے لیے Option (`?T`) اور Result (`!T`) ٹائپس استعمال کرتا ہے۔

## آپشن ٹائپ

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

## رزلٹ ٹائپ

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

## حسب منشا خرابیاں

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

## خلاصہ

اس باب میں، آپ نے Option، Result، اور حسب منشا خرابیوں کے بارے میں سیکھا۔ اگلے باب میں، ہم جنرکس کو دریافت کریں گے۔
