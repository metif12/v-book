# VPM

VPM 是 V 的包注册表，与之对话的工具随编译器一起提供。无需
安装其他东西：`v install`、`v search`、`v update`
等都是 `v` 的子命令。一个包就是一个模块，所以使用它
看起来就像导入标准库模块。

## 基础

### 安装

```bash
v install PACKAGE
```

包会被下载到 VMODULES——全局模块文件夹。运行
`v env` 查看它究竟在哪里；在 Windows 上它位于用户配置目录下
（`...\.vmodules`），而 `VMODULES` 环境变量会覆盖它。

安装后，按名字导入模块：

```v ignore
import mypackage

fn main() {
    println(mypackage.hello())
}
```

源码中不出现任何路径。V 通过模块搜索
路径解析名字：先是项目文件夹，然后是 `vlib`，最后是 VMODULES。

### 搜索

```bash
v search json
```

`v search` 查询注册表并打印匹配的包。目录
一直在变，所以安装前先搜索，而不要相信你记得的名字。

### 管理已安装的内容

```bash
v list                 # everything installed
v outdated             # installed modules that have newer versions
v show PACKAGE         # details of a package on VPM
v update PACKAGE       # update one
v update               # update all
v upgrade              # upgrade all outdated modules
v remove PACKAGE       # uninstall one
```

在项目中运行时，`v update` 和 `v remove` 还会重写项目的 `v.mod.lock`，
从而让锁文件与已安装的内容保持一致。

### v.mod 中的依赖

项目在 `v.mod` 中记录它需要的东西：

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

把包列在那里之后，不带参数的 `v install` 会安装全部：

```bash
v install
```

依赖字符串可以是版本或版本范围，而清单能表达的还不止要安装什么：

```v ignore
Module {
    dependencies: ['vsl@^0.1.47', 'nedpals.args@>=0.4.0 <0.6.0']
    dev_dependencies: ['markdown'] // needed by this project, not by its users
    min_v: '0.5.3'                 // refuse to resolve on an older V
}
```

VPM 会挑选满足所有要求的带标签发布版本，当它们冲突时会回溯到
更旧的发布版本。根清单中的 `dependency_overrides` 可以强制整个依赖图
使用某一个包的版本。

解析出的提交记录在 `v.mod.lock` 中，与 `v.mod` 相邻。当你希望项目的
每个检出都使用相同的依赖版本构建时，请提交锁文件。

## 深入

### 本地安装

`v install --local` 把包放进项目自己的模块文件夹——即
包含 `v.mod` 的那个——而不是 VMODULES：

```bash
v install --local PACKAGE
```

这保持项目自包含，并让依赖成为
检出的一部分。`--locked` 拒绝以不同于 `v.mod.lock` 的方式
解析依赖，这通常是 CI 想要的。

使用版本范围的项目有更精确的更新方式：`v update -p PACKAGE --precise REF`
在检查所有约束的同时选择一个确切的 ref，而 `v update --latest`
会把直接依赖放宽为插入符（caret）范围，以匹配可解析到的最新稳定
版本。`v install --frozen` 使用锁文件但不写入它。想弄清
*为什么*选择了某个版本，`v why PACKAGE` 会显示每个父级的约束，
`v mod graph` 则打印带版本的依赖边。

### 链接正在开发的模块

你正在编辑的模块不是被安装，而是被链接。`v link` 把
当前项目符号链接到 VMODULES，使用其 `v.mod` 的 `name` 字段：

```bash
cd mymodule
v link
# now other projects can `import mymodule`
v unlink
```

这是同时开发库和使用者的工作流：
编辑库，运行使用者，立即看到变化。

### 这个模块为什么在这里？

两个命令从不同来源回答相似的问题：

```bash
v mod why mymodule    # the import chain that brings it into the build
v mod graph           # dependency edges declared in v.mod
v why                 # the v.mod dependency graph
```

`v mod why` 读取实际的 `import` 语句，所以它解释的是构建。
`v why` 读取 `v.mod` 清单，从不访问网络，解释的是
声明的依赖——包括那些已经没有任何东西导入的依赖。

### 版本范围与其他来源

```bash
v install vsl@^0.1.47            # a version range
v install --git https://example.com/foo.git
v install --once PACKAGE        # only if not already installed
```

范围会选择满足所有要求的标签，必要时在发布版本之间回溯。
解析失败时会先打印需求链，然后才改动任何已安装的内容。

### 运行工具

一个包可以是程序而不是库：

```bash
v tool            # list the tool modules that can be seen
v tool greet      # build and run the module named greet
```

`v tool NAME` 像导入一样解析名字，所以同样的查找
规则适用。它从模块搜索路径构建并运行代码——这与你
安装一个包时已经给出的信任相同。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 导入未安装的模块 | `cannot import module "nosuchmodule" (not found)` | `v install PACKAGE` |
| 直接编辑 VMODULES 中的文件 | 你的改动会在下次更新时消失，也不在版本控制中 | 在文件夹中开发并用 `v link` 链接它 |
| 忘记在 `v.mod` 中列出依赖 | 另一台机器无法复现构建 | 把它加入 `dependencies` 并提交 `v.mod.lock` |
| 以为 `v why` 会读取导入 | 它只读取 `v.mod` 清单 | 使用 `v mod why` |
| 在项目中运行 `v update` 却忽略锁文件差异 | `v.mod.lock` 随更新而改变 | 审阅并提交锁文件的变更 |
| 假设某个包名可用 | 注册表会变化；名字可能已被占用 | 先 `v search` |

## 参考

| 命令 | 用途 |
|---|---|
| `v install PACKAGE` | 把一个包安装到 VMODULES |
| `v install` | 安装 `v.mod` 中的所有内容 |
| `v install --local PACKAGE` | 安装到项目文件夹 |
| `v search TERM` | 搜索 VPM |
| `v list` | 列出已安装的包 |
| `v outdated` | 列出有更新的包 |
| `v show PACKAGE` | 显示包的详细信息 |
| `v update [PACKAGE]` | 更新一个或全部 |
| `v upgrade` | 升级所有过时的模块 |
| `v remove [PACKAGE]` | 移除一个或全部 |
| `v link` / `v unlink` | 在 VMODULES 中添加 / 移除当前项目 |
| `v mod why MODULE` | 显示模块的导入链 |
| `v why` | 显示 `v.mod` 依赖图 |
| `v tool [NAME]` | 列出或运行工具模块 |
| `v env` | 打印 VMODULES、VROOT 及相关路径 |

## 练习

1. 对你关心的主题运行 `v search`，安装一个包，并在一个临时项目中
   导入它。
2. 向 `v.mod` 添加一个依赖，然后运行不带参数的 `v install`，检查
   `v.mod.lock` 是否出现。
3. 创建一个小模块，用 `v link` 把它链接进 VMODULES，从第二个
   项目使用它，然后 `v unlink` 并观察导入失败。

## 下一步

[第 8 章：集合](ch08-collections.md)
