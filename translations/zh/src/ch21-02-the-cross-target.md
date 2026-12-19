# The cross Target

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
