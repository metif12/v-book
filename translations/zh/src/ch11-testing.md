# 第 11 章：测试

V 的测试框架是内置的：一个 `_test.v` 文件、以
`test_` 开头的函数，以及一条命令。没有要安装的测试运行器，没有要选择的断言
库，也没有要接线的测试替身。

## 测试的样子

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

## 测试文件详解

测试文件通常声明与被测代码相同的模块，因此它可以
调用私有函数：

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

有两个函数围绕整个测试套件运行：第一个测试之前的 `testsuite_begin`
和最后一个测试之后的 `testsuite_end`——打开共享 fixture
再关闭它的地方。

测试函数可以返回错误。如果错误从函数中传播出去，
测试就失败，这使得无需对错误类型做断言就能测试失败路径：

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

与你的 `_test.v` 文件相邻的名为 `testdata` 的文件夹会被测试
运行器忽略，所以它可以存放 fixture：要解析的文本文件、故意写坏的 V 源码，
以及测试需要读取的其他任何东西。`@VEXE` 保存编译器的路径，
所以测试可以定位它运行所在的工具链：

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## 运行子集

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only` 接受逗号分隔的 glob 模式列表。没有通配符时，
模式精确匹配测试名；`test_add*` 匹配 `test_add` 和
`test_add_negative`。没有匹配函数的 `_test.v` 文件会被完全
跳过。

`-stats` 按名字报告每个测试、耗时以及做了多少断言：

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```

## 深入

**断言可以继续执行。** 在原型阶段，会中止的断言掩盖了
第一次失败之后的一切。给函数打上
`@[assert_continues]` 标签，每个失败的断言都会打印，函数继续
执行：

```v
@[assert_continues]
fn check(values []int) {
    assert values.len > 2
    assert values[0] == 1
}

fn main() {
    check([1, 2, 3])
    println('all checks done')
}
```
```output
all checks done
```

失败的运行会报告每个断言，而不是在第一个就停下：

```console
FAIL: fn main.check: assert values.len > 2
   left value: values.len = 2
  right value: 2
FAIL: fn main.check: assert values[0] == 0
   left value: values[0] = 1
  right value: 0
```

该属性在测试函数中也有效：带它的失败测试会报告
每个失败的断言，而不只是第一个。

**断言会从生产构建中消失。** 用 `-prod` 编译程序时，每个 `assert`
都会被移除。断言在开发期记录不变量；它们不是验证层。
依赖 assert 拒绝坏输入的程序在生产环境中没有这样的检查。

**`-stats` 按测试统计断言数。** 报告中的计数是该函数中运行过的断言数，
这是快速发现提前返回的测试的方法。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 文件没有命名为 `_test.v` | `v test` 忽略它 | 改名为 `name_test.v` |
| 函数没有以 `test_` 命名 | 它不会运行 | 加上 `test_` 前缀 |
| `v -assert continues` | 未知选项 | 使用 `@[assert_continues]` |
| 在生产环境中依赖 assert | `-prod` 会移除它 | 显式验证 |
| 测试意外返回错误 | 测试以“failed propagation”失败 | 处理它，或对它断言 |
| 没有消息的断言 | 报告只显示表达式 | 加上 `, 'context ${x}'` |

## 参考

| 形式 | 含义 |
|---|---|
| `_test.v` | 标记测试文件的后缀 |
| `fn test_name()` | 测试函数 |
| `assert cond, 'message'` | 检查，失败时中止 |
| `@[assert_continues]` | 报告每次失败并继续 |
| `testsuite_begin` / `testsuite_end` | 在套件之前/之后运行 |
| `testdata/` | 运行器忽略的 fixture 文件夹 |
| `@VEXE` | V 编译器的路径 |
| `v test .` | 运行目录下的每个测试 |
| `v test file_test.v` | 运行一个测试文件 |
| `v -stats test .` | 每个测试的耗时和断言数 |
| `v test . -run-only PAT` | 只运行匹配的测试 |
| `-prod` | 移除所有 assert |

## 练习

1. 为你之前写的函数写一个 `_test.v` 文件，成功路径和失败路径各一个测试。
2. 给一个测试函数打上 `@[assert_continues]`，写三个都会失败的断言，
   并阅读完整报告。
3. 添加一个带 fixture 文件的 `testdata/` 文件夹，并在测试中读取它。
