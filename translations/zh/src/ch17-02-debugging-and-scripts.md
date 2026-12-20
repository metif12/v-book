# 调试与脚本

V ships a small debugger. Put `$dbg` where you want to stop, run the program, and a REPL opens with the scope ready:

```v no_run
fn main() {
	for i in 0 .. 3 {
		$dbg
		println(i)
	}
}
```

Commands include `scope`, `p <var>`, `w`/`u` to watch and unwatch, `l` to list source, `bt` for a backtrace, `c` to continue and `q` to quit. For C-level debugging, build with `-g` (V source locations) or `-cg` (C locations) and open the binary in `gdb` or `lldb`.

## Vsh scripts

A `.vsh` file is a V script: it runs without a separate compile step, and `os` is imported for you, so `mkdir()` works unqualified:

```bash
#!/usr/bin/env -S v
mkdir('build')!
execute('ls')
```

`v script.vsh` runs it, and on Unix-like systems `chmod +x` plus the shebang makes it directly executable. The book's own `tools/*.vsh` gates are written this way.

#### 诊断：v doctor 与 v env

`v doctor` 打印 bug 报告需要的细节：编译器版本、git
状态、环境，以及它找到的 C 工具链。它还会标记不属于
`v` 可执行文件的 `vlib`，或不在 V 构建所用提交上的检出。

```bash
v doctor
```

`v env` 打印编译器使用的设置，每行一项，并附带变量未设置时
V 会回退到的值——`VEXE`、`VROOT`、`VOS`、
`VARCH`、`VMODULES`、`VTMP`。给一个名字就只得到它的值，这正是
shell 替换需要的，而 `-json` 把全部作为一个对象给出：

```bash
v env
v env VMODULES
v env -json
```

## Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.
## 覆盖率

覆盖率分两步：用 `-coverage` 编译、运行，然后读取
计数器。

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

两次运行之间删除覆盖率目录：计数器是追加写入的，所以
残留的旧目录会报告已经不存在的覆盖率。有时需要
`-no-skip-unused`，让只能通过反射到达的函数被编译进来并计入。

## 缩小编译器错误

`v reduce` 把一个失败的程序最小化为仍能
复现错误的最小源码：

```bash
v reduce -m 'unknown function' bad.v
```

不带 `-m` 时，它只寻找 C 编译错误，所以检查器错误需要
把文本传进去。结果落在当前文件夹的 `rpdc_<file>.v` 中。
把它与 `v bug` 搭配使用，后者会在 GitHub 上打开一个预填的 issue，
这样报告携带的是最小复现器，而不是你碰巧在编辑的文件。

## 计时与重复

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

当你想知道两条命令哪个实际更便宜时，`v time` 就是答案。
`v repeat` 多次运行一条命令并报告均值和离散度，
`-w` 用于预热运行，`-s` 用于序列，`-m`/`-f` 用于 CI 的回归限制。
`v retry` 用于不稳定的网络调用或被占用的端口；`-r` 和 `-t` 改变其
限制，命令前的 `--` 让它自己的标志不被 V 的解析器处理。

## 性能分析

性能分析是一个构建标志，而不是命令。`-profile` 对
程序插桩，在它退出时写出一份报告，`-prof` 是更短的拼写：

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

报告有五列：调用次数、总时间、独占时间、平均
时间以及函数名。独占时间列展示程序实际把时间花在哪里，
也是应当排序的那一列：

```bash
sort -n -k3 profile.txt | tail
```

有用的搭档：

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

对于快速测量，程序内部的秒表通常就够了——
[性能与基准测试](ch19-performance-and-benchmarking.md)中有这个模式。

