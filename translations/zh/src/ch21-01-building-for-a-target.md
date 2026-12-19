# Building for a Target

不带标志时，`v file.v` 会在源码旁边写出可执行文件，`-o`
指定位置：

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app` 会创建 `build/` 不是猜测：V 会创建输出路径。

## 选择目标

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
