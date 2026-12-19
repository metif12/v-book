# Writing a Test

测试放在以 `_test.v` 结尾的文件中，写在以
`test_` 开头的函数里：

```v ignore
// math_test.v
module main

fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

运行该文件，或该目录：

```bash
v math_test.v
v test .
```

`_test.v` 文件被当作独立程序编译，所以它完全不影响
正常构建。`v test .` 会遍历目录树，运行其下的每个
`_test.v` 文件。

## assert 会打印什么

`assert` 检查其表达式为真，失败时程序
中止。比较两侧的值会被打印出来，所以意外的
值会自己报出名字：

```v
fn parse_size(text string) int {
    assert text.len > 0, 'the size must not be empty'
    return text.int()
}

fn main() {
    println(parse_size('42'))
    println(parse_size('7'))
}
```
```output
42
7
```

这能通过。失败的 assert 会报告表达式、两边的值和你的
消息。对于 `i = 1` 时的 `assert i < 1, 'assertion failed for i: ${i}'`：

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

消息是任意字符串表达式，所以它可以插值循环变量。
