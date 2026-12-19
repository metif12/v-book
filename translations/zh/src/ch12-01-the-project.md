# The Project

```
wordcount/
  v.mod
  main.v
```

对这种规模的工具来说，一个文件就够了。`main.v` 包含计数逻辑、
参数解析器和 `fn main`；稍后会在旁边放一个测试文件。

## 项目设置

`v init` 创建模块文件和 hello-world 版的 `main.v`：

```bash
mkdir wordcount
cd wordcount
v init
```

它会写一个带项目名的 `v.mod`，以及一个打印
`Hello World!` 的 `main.v`。从这里开始，我们用自己写的代码替换 `main.v`，
并用 `v run .` 运行它。
