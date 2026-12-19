# 第 11 章：测试

V 的测试框架是内置的：一个 `_test.v` 文件、以
`test_` 开头的函数，以及一条命令。没有要安装的测试运行器，没有要选择的断言
库，也没有要接线的测试替身。

## In this chapter

- [Writing a Test](ch11-01-writing-a-test.md)
- [Test Files and Running Tests](ch11-02-test-files-and-running-tests.md)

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
