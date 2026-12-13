# 安装

V 通过从源码构建来安装。V 仓库自带完成构建的脚本，产物是一个无需安装运行时的单一可执行文件。本章遵循 [V 仓库](https://github.com/vlang/v#installing-v-from-source)中的官方说明。

## 你需要什么

- 一个 C 工具链：`make` 会为你下载 Tiny C Compiler，所以通常有可用的 `git` 和一个 shell 就够了。在 Ubuntu 和 Debian 上，你可能需要先安装构建工具：

```bash
sudo apt install git build-essential make
```

- 在 Windows 上，用 `makev.bat` 代替 `make`——在 CMD 中直接运行，在 PowerShell 中运行 `./makev.bat`。`makev.bat -msvc` 会用 Visual Studio 构建。
- 在 FreeBSD、OpenBSD、NetBSD、DragonFly 和 Solaris 上，安装 GNU `make` 并以 `gmake` 运行。

## 安装 V

推荐的方法，在 Linux、macOS、Windows、各 BSD 和 WSL 上都一样：

```bash
git clone --depth=1 https://github.com/vlang/v
cd v
make
```

这需要几秒钟。完成后，该目录中的 `v` 可执行文件就是编译器，而 `[path to V repo]` 可以位于任何位置。

运行第一个示例，编译器就证明了自己：

```bash
./v run examples/hello_world.v
```

在 Windows 上，CMD 中运行 `v run examples/hello_world.v`，PowerShell 中运行 `.\v run examples/hello_world.v`。

> **注意**
> 从源码构建是 V 文档推荐的方法，也是总能得到可用编译器的方法。发行版的包——`pkg`，暂且不论 `gmake`——可能滞后，人们遇到的问题几乎总是来自过时的包，而不是源码构建。

## 把 V 放到 PATH 上

每次都输入完整路径很麻烦，所以把 V 放到 PATH 上。V 自带一个命令：`v symlink`。

在 Unix 上，它会在 `/usr/local/bin` 中创建一个 `v` 符号链接：

```bash
sudo ./v symlink
```

其他目录也可以：`./v symlink ~/.local/bin`。

在 Windows 上，以管理员身份打开 shell，`cd` 到 V 目录，然后运行：

```bat
v symlink
```

之后重启你的 shell 和编辑器，让它们都读到新的 PATH。无需再次运行 `v symlink`——经过 `v up` 和重启后，V 仍然在 PATH 上。只有在你移动了 V 仓库时才需要重新运行。

## 检查是否成功

```bash
v version
```

```console
V 0.5.3
```

`v version` 打印版本号并退出。如果它打印了版本号，说明编译器和 C 工具链都能正常工作。

想要更严格的检查，`v self` 会用刚构建的编译器编译编译器本身：

```bash
v self
```

## 更新 V

V 更新频繁。`v up` 拉取最新源码并就地重新构建，同时也会刷新内置的 TCC 二进制文件：

```bash
v up
```

之后无需修改 PATH——符号链接仍然指向同一个可执行文件。

## 出问题时

V 团队维护着一个 [Installation Issues](https://github.com/vlang/v/discussions/categories/installation-issues) 讨论板。发帖前先按你的操作系统搜索，并附上 `v doctor` 的输出，它会打印维护者需要的编译器版本、git 状态和 C 工具链信息。

## 练习

1. 从源码安装 V，运行 `v version`，然后运行 `v up` 再运行一次。
2. 运行 `sudo ./v symlink`（Windows 上是 `v symlink`），重启 shell，并确认从你的主目录也能使用 `v`。
3. 构建一个示例，`v examples/word_counter/word_counter.v`，并用它的示例文件运行它。
