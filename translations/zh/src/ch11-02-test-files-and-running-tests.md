# Test Files and Running Tests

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
