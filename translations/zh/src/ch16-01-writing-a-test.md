# 编写测试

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

## 你的第一个测试

测试放在以 `_test.v` 结尾的文件中，与被测代码相邻，每个测试都是一个以 `test_` 开头的函数：

```v
fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

从项目根目录运行：

```bash
v test .
```


## 运行测试

| 命令 | 运行内容 |
|---|---|
| `v test .` | 当前目录下的每个 `_test.v` 文件 |
| `v test path/` | 该目录树中的每个测试 |
| `v path/add_test.v` | 直接运行单个测试文件（复现单个失败的方式） |


## 阅读失败报告

当断言失败时，V 会显示文件、行号、函数、表达式以及两边的值：

```text
FAIL  [2/2] ... add_test.v
add_test.v:7: fn test_add
   > assert add(-1, 1) == 1
     Left value (len: 1): `0`
    Right value (len: 1): `1`
```

左边的值是表达式产生的结果（`0`）；右边是测试期望的值（`1`）。修复方式要么是改代码，要么是改期望——这里是测试写错了：`-1 + 1` 就是 `0`。


## 一次通过的运行

```text
---- Testing... ----------------------------------------------------------------
OK      76.210 ms .../add_test.v
--------------------------------------------------------------------------------
Summary for all V _test.v files: 1 passed, 1 total. Elapsed time: 794 ms, on 1 job.
```

耗时每次运行都会变化；重要的是汇总行——`1 passed, 1 total`。


## 测试是如何被找到的

- 文件名必须以 `_test.v` 结尾。
- 函数必须以 `test_` 开头，且不接受参数。
- 测试文件与旁边的代码属于同一个模块，因此辅助函数可以直接调用，无需导入。


## 断言

`assert` 是测试的核心：它检查一个表达式，在表达式为假时中止测试并给出报告。

```v
fn test_strings() {
    s := 'V book'
    assert s.contains('book')
    assert s.len == 6
}
```

任何 `bool` 值都可以断言：比较、成员判断（`x in arr`）、`is` 类型检查、返回 `bool` 的函数调用。

