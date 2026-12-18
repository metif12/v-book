# 交叉编译与部署

编译型语言的价值在流水线末端体现：一条命令
产生一个无需安装运行时的二进制文件。本章讲以其他操作系统为目标、
构建发布二进制文件，以及打包产物。

这里一切背后的一个想法：V 为*目标*生成 C，再由 C
工具链链接它。`-os` 和 `-arch` 选择目标；你能否得到
可执行文件，取决于是否有匹配的链接器。

## 基础

### 为宿主机构建

不带标志时，`v file.v` 会在源码旁边写出可执行文件，`-o`
指定位置：

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app` 会创建 `build/` 不是猜测：V 会创建输出路径。

### 选择目标

`-os` 选择操作系统，`-arch` 选择 CPU 架构：

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

持续测试的目标是 `windows`、`linux` 和 `macos`。`v help
build-c` 列出其余目标——`freebsd`、`openbsd`、`android`、`ios`、`haiku`、
`wasm32` 等——但它们支持随时间变化，所以以你自己 `v`
的帮助输出为准。

V 自己的发行版包含原生 Windows ARM64 二进制文件，所以编译器在该平台上
也能原生运行。交叉编译*到*某个架构仍然受下面介绍的宿主工具链规则约束。

实际发生什么取决于宿主。只使用纯 V 的程序在*生成*
代码时不需要目标库，但最终链接仍会为目标运行
C 编译器。在使用默认编译器的 Windows 宿主上，Linux
目标会停在链接阶段：

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

这条消息就是指令。生成 C 并交给了解目标的
工具链：

```bash
v -os linux -o app.c main.v
```

在安装了匹配交叉编译器的宿主上，同样的命令可以
直接链接；`-cc` 选择 C 编译器，而
`VCROSS_COMPILER_NAME` 环境变量在本次会话中覆盖默认的交叉
编译器（帮助中提到 Windows 目标用 `x86_64-w64-mingw32-gcc`，
Linux 目标用 `clang`）。

### `cross` 伪目标

`-os cross` 要求可移植的 C，而不是二进制文件：

```bash
v -os cross -o app.c main.v
```

帮助文本对此说得很精确：V 在生成时不解析依赖目标的
`$if`；它保留每个分支，并把条件作为 C
预处理守卫发出。你可以在生成的文件中看到效果——
`-os linux` 构建只包含 Linux 分支的字面量，而
`-os cross` 构建包含全部。守卫的形状如下：

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

引导用的 `vc/v.c` 就是这样产生的：一个任何平台的
编译器都能完成的 C 文件。

### 平台相关代码

`$if` 是编译期的：只为目标发出匹配的分支。

```v no_run
fn data_dir() string {
	$if windows {
		return 'C:/ProgramData/app'
	} $else $if macos {
		return '/Library/Application Support/app'
	} $else {
		return '/var/lib/app'
	}
}

fn main() {
	println(data_dir())
}
```

该块是 `v no_run`，因为它的输出因平台而异，但这正是重点：
错误平台的分支永远不会被发出，所以交叉构建从不需要在 Linux 上编译注册表调用，
或在 Windows 上编译 `epoll` 调用。

## 深入

### 生产构建

`-prod` 启用 V 的优化，并把大多数警告变成错误：

```bash
v -prod -o app main.v
```

后半部分在实践中才是有用的：普通构建中只是警告的未使用变量
会让生产构建停止，所以 `-prod` 同时充当
质量关卡。修复警告，而不是压制它。

依赖它之前值得知道：

- 编译时间会上升。
- `-prod` 是构建标志，不是运行模式：先构建，再运行二进制文件。
- TinyCC 不是 `-prod` 编译器；V 会停下并说 `tcc is not allowed with
  -prod`。
- 优化后的 C 仍然经过你的 C 编译器。如果工具链本身
  配置有误，错误会是 C 错误，而不是 V 错误。

### 构建时配置

`-d flag=value` 定义一个编译期标志，用 `$d('flag', default)` 读取：

```v
fn version() string {
	return $d('version', 'dev')
}

fn main() {
	println('app ${version()}')
}
```
```output
app dev
```

```bash
v -d version=1.4.2 -o app main.v
```

同样的机制驱动 `$if`，包括只在某些构建中存在的标志。
`?` 后缀表示“可能未定义”：

```v
fn main() {
	$if trace ? {
		println('trace on')
	} $else {
		println('trace off')
	}
}
```
```output
trace off
```

普通运行它会打印 `trace off`；`v -d trace run trace.v` 打印
`trace on`。两个预定义标志来自构建模式：`$if prod` 在
`-prod` 构建中为真，`$if debug` 在 `-g` 构建中为真。

### 调试构建与性能分析

`-g` 保留调试信息并设置 `$if debug`，这是放置
昂贵检查的地方：

```v
fn main() {
	$if debug {
		println('checks enabled')
	} $else {
		println('checks disabled')
	}
}
```
```output
checks disabled
```

`v -g` 打印 `checks enabled`；普通构建打印 `checks disabled`。
同样的划分配合 `-profile file.txt` 记录每个函数的耗时——见
[第 22 章](ch22-performance-and-benchmarking.md)。

### 后端

默认后端是 `c`。`v help build` 列出其他后端，它们的
成熟度各不相同：

- `-b native` 不经 C 直接编译为机器码。在 amd64 宿主上它
  仅限于 Linux/amd64：在 Windows 上它会停下并说 `the amd64 backend currently
  supports only linux/amd64`。
- `-b js` 为 Node 之类的 JS 运行时生成 JavaScript。查看 `v help
  build-js` 了解你的构建支持什么——该后端是实验性的，
  并非每个 V 构造都能经受这段旅程。

对于部署，安全的默认值仍是 C 后端：它覆盖 V 支持的每个
平台，二进制文件就是普通的原生可执行文件。

### 交付二进制文件

一个小型 CLI 的发布流水线：

```bash
set -e
v fmt -verify .
v vet .
v -prod -o dist/app-linux-amd64 -os linux -arch amd64 main.v
v -prod -o dist/app-windows-amd64.exe -os windows -arch amd64 main.v
```

文件需要格式化时 `v fmt -verify` 会失败，`v vet` 报告
可疑构造——两者都是好的关卡。为每个二进制文件附上校验和归档，
并给文件起一个用户无需 README 就能安装的名字。

生产环境的 V 二进制文件内部携带 V 运行时；它仍然链接的是
操作系统的 C 库。静态链接连这个依赖也去掉，这是 C 工具链的工作，
由 V 透传：

```bash
v -cflags "-static" -o app main.v
```

`-cflags` 和 `-ldflags` 被原样传给 C 编译器。在基于 musl 的
Linux 上，你还可以用 `-musl` 固定 libc，库代码中的 `$if musl ?`
分支检查的就是它。

### 容器镜像

由于发布二进制文件是自包含的，运行时阶段很简单。多阶段
构建把编译器留在最终镜像之外：

```dockerfile ignore
FROM vlang/v:latest AS build
WORKDIR /src
COPY . .
RUN v -prod -o /out/server main.v

FROM alpine:3.20
COPY --from=build /out/server /usr/local/bin/server
CMD ["server"]
```

### 嵌入资源

一个需要 CSS 文件和 favicon 的服务器，如果这些资源住在
二进制文件内部，交付会更简单。`v bin2v` 把文件变成 V 源码：

```bash
v bin2v -m main -w assets.v static/style.css static/logo.png
```

生成的文件把每个文件保存为常量：

```v ignore
const style_css = [u8(104), 101, ...]!

fn main() {
	println(style_css.bytestr()) // the original bytes as a string
}
```

`bytestr()` 把字节数组变回 `string`。生成的常量
对其模块私有，所以请把它们生成到使用它们的模块中——
通常是 `main`，如上所示。这样二进制文件就没有工作目录的意外：
资源总是在那里。

### 更新工具链

`v up` 把编译器更新到 V 仓库的最新版本，并顺便
检查自带的 TinyCC：

```bash
v up
```

在发布之间运行它，而不是在发布中途——新编译器可能增加
被 `-prod` 构建变成错误的警告。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 没有目标工具链却交叉链接到另一个操作系统 | `linking target linux/amd64 from host windows/amd64 is not supported by the default C compiler` | `-o app.c` 并用目标工具链构建，或在目标上构建 |
| 从 Windows 宿主执行 `-os linux -arch arm64` | 自带的 sysroot 只有 x86_64 运行时文件 | 在目标上或 CI 中为 arm64 构建 |
| 以为 `-os` 会运行二进制文件 | 交叉构建产生一个宿主无法运行的文件 | 在目标（或模拟器）上运行 |
| 用默认 TinyCC 执行 `-prod` | `tcc is not allowed with -prod` | 使用 gcc 或 clang |
| 测试中有依赖平台的输出 | 期望输出因操作系统而异 | 用 `$if` 测试各平台分支并按分支断言 |
| 格式化前就提交 | `v fmt -verify` 使流水线失败 | 运行 `v fmt -w .` |

## 参考

| 标志 / 命令 | 含义 |
|---|---|
| `-o path` | 输出路径；父目录会被创建 |
| `-os <os>` | 目标操作系统 |
| `-os cross` | 可移植 C，所有 `$if` 分支保留为守卫 |
| `-arch <arch>` | 目标 CPU 架构 |
| `-cc <compiler>` | 使用的 C 编译器 |
| `-prod` | 优化构建；大多数警告变成错误 |
| `-g` | 调试构建；设置 `$if debug` |
| `-d flag[=value]` | 编译期定义，用 `$d` 读取 |
| `-gc <mode>` | 垃圾回收器选择；`-gc none` 禁用它 |
| `-cflags <flag>` | 把一个标志传给 C 编译器 |
| `-ldflags <flag>` | 把一个标志传给链接器 |
| `-musl` / `-glibc` | 固定目标 libc |
| `-b <backend>` | `c`（默认）、`native`、`js`…… |
| `v bin2v` | 把文件嵌入为 V 源码 |
| `v up` | 更新 V 编译器 |
| `v fmt -verify .` / `v vet .` | 格式化和 lint 关卡 |

## 练习

1. 从你的机器交叉编译一个面向 Windows 的 “hello, world”，并用
   `file app.exe` 检查二进制类型。
2. 给程序添加一个 `-d version=` 定义，并从 `$d` 打印它。
3. 写一个打印它*编译*时所用操作系统的程序，为两个
   目标构建为 `.c` 输出，并在每个生成的文件中找到所选分支。
