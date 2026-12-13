# 第 7 章：模块与包

程序通过拆分来成长。V 用模块做到这一点：模块是一个
共享同一命名空间的 `.v` 文件目录，而 `import` 是一个模块
触达另一个模块的唯一方式。本章讲布局规则、模块对
导入者暴露什么，以及包如何通过 VPM 在机器之间传递。

## 基础

模块就是一个文件夹。项目根目录的 `main.v` 是 `main` 模块，
每个子文件夹都可以是它自己的模块：

```
my_project/
├── v.mod
├── main.v
└── math/
    └── math.v
```

```v ignore
// math/math.v
module math

pub fn add(a int, b int) int {
    return a + b
}
```

```v ignore
// main.v
import math

fn main() {
    println(math.add(2, 3))
}
```

导入名就是文件夹名，而 `pub` 是让 `add` 可以从外部调用的东西。
没有 `pub` 的一切都留在模块内部。

同样的机制也能触达标准库：

```v
import math

fn main() {
    println(math.sqrt(144))
    println(math.min(3, 5))
}
```
```output
12.0
3
```

模块也可以来自 VPM，即 V 的包注册表。`v install` 把
包放进全局模块文件夹，导入看起来完全一样：

```bash
v install PACKAGE
```

## 三个部分

| 页面 | 它回答的问题 |
|---|---|
| [模块系统](ch07-01-module-system.md) | 文件和文件夹如何组织成模块，`import` 如何解析？ |
| [可见性](ch07-02-visibility.md) | 另一个模块能看到和使用什么？ |
| [VPM](ch07-03-vpm.md) | 包如何安装、链接、更新和移除？ |

## 深入

- **模块是命名空间，不是文件。** 目录中的每个 `.v` 文件
  共享该命名空间，所以把一个模块拆成多个文件对导入者来说
  没有任何变化。
- **导入是按文件的。** 同一模块中的两个文件各自都需要自己的
  `import` 才能使用另一个模块。
- **默认是私有的。** 函数、常量、类型和字段在标记 `pub` 之前
  都是隐藏的，而结构体的字段有独立于结构体自身的可见性。
- **包就是模块。** VPM 没有引入第二种依赖；它只是把模块
  放到导入搜索路径能找到的地方。
- **`v.mod` 描述项目。** 它命名项目并列出依赖；
  `v.mod.lock` 记录实际解析出的版本。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 文件夹与 `module` 声明不一致 | `bad module definition` | 让名字一致 |
| 辅助函数在另一个文件时运行 `v run main.v` | `unknown function` | `v run .` |
| 忘记 `pub` | `function ... is private` | 导出它 |
| 导入未安装的包 | `cannot import module ... (not found)` | `v install PACKAGE` |
| 复用标准库模块名 | C 层面的类型冲突 | 选一个唯一的名字 |

## 参考

| 命令 | 用途 |
|---|---|
| `v run .` | 构建并运行当前模块 |
| `v run file.v` | 构建并运行单个文件 |
| `v doc MODULE` | 打印模块的公开 API |
| `v install PACKAGE` | 安装包 |
| `v search TERM` | 搜索 VPM |
| `v mod why MODULE` | 显示模块的导入链 |

## 练习

1. 把一个小程序拆成 `main.v` 加上一个 `tools/` 模块，其中有一个公开
   函数和一个私有辅助函数。
2. 把结构体标记为 `pub`，但让字段保持私有。从另一个模块尝试
   读取字段，然后添加一个为你做这件事的公开方法。
3. 从 VPM 安装一个包并导入它。然后运行 `v list` 和 `v why`，
   看看项目如何知道它。

## 下一步

[模块系统](ch07-01-module-system.md)
