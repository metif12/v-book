# 第 15 章：C 语言互操作

V 编译为 C，这使得 C 互操作异常直接：包含一个 C
头文件，在 V 侧重新声明你需要的函数，然后调用它们。同一扇
门是双向的——标记为 `@[export]` 的 V 函数可以被 C 链接。本章
涵盖调用 C、被 C 调用，以及决定边界是否安全
的类型和内存规则。

尽可能把 `C.` 调用留在名为 `foo.c.v` 的文件中：该后缀告诉
编译器（和读者）这个文件是后端特定的，并让
`-Wimpure-v` 标记逃逸到普通代码中的互操作。


## 本章内容

- [调用 C](ch15-01-calling-c.md)
- [回调](ch15-02-callbacks.md)
- [从 C 调用 V](ch15-03-calling-v-from-c.md)
- [内联汇编](ch15-04-inline-assembly.md)

## 深入

### C 结构体

C 结构体重新声明为 `struct C.Name`。你只需要用到的字段，
但它们的类型和顺序必须与 C 定义一致。C 的 `int` 是 32 位，所以
字段类型是 `i32`——V 自己的 `int` 在 64 位目标上是 64 位：

```v
#include <time.h>

struct C.tm {
	tm_sec  i32
	tm_min  i32
	tm_hour i32
	tm_mday i32
	tm_mon  i32
	tm_year i32
}

fn C.gmtime(&i64) &C.tm

fn main() {
	t := i64(0)
	tm := C.gmtime(&t)
	println('${tm.tm_year + 1900}-${tm.tm_mon + 1}-${tm.tm_mday}')
}
```
```output
1970-1-1
```

纪元是固定时间戳，所以输出不依赖今天的日期。
`C.gmtime` 返回指针，V 会自动解引用字段。

当 C 类型是匿名结构体的 typedef 时，加上 `@[typedef]`。像 `FILE` 这样的不透明
句柄只需要名字——不需要字段——因为 V 只接触指针：

```v ignore
#include <stdio.h>

@[typedef]
struct C.FILE {}

fn C.fopen(const_filename &char, const_mode &char) &C.FILE
fn C.fclose(stream &C.FILE) int
```

### 指令与标志

| 指令 | 效果 |
|---|---|
| `#include "file.h"` | 把头文件粘贴进生成的 C |
| `#include <file.h>` | 同上，用于系统头文件 |
| `#flag -lm` | 把一个标志传给 C 编译器/链接器 |
| `#flag -I/path` | 添加包含目录 |
| `#flag -L/path` | 添加库目录 |
| `#flag linux -lm` | 只在目标为 Linux 时应用该标志 |

每个标志单独一行。`#include` 只影响 C 侧：对于你调用的每个东西，
V 仍然需要 `fn C.` 声明。

### 跨边界的类型

| C | V |
|---|---|
| `int`（结构体字段） | `i32` |
| `int`（函数签名） | `int` |
| `unsigned` / `size_t` | `uint` |
| `float` / `double` | `f32` / `f64` |
| `char*` | `charptr` 或 `&char` |
| `const char*` | `const_name &char` |
| `void*` | `voidptr` |
| `T*` | `&T` |
| 函数指针 | `fn (...) ...` |

`C.int` 不是你能在 V 表达式中使用的类型——`C.int(42)` 会报
未知的 C 函数。请使用 V 自己的类型；上面的映射就是 C
侧将看到的东西。

### `unsafe` 与内存

指针转换以及通过 C 指针读取需要 `unsafe`：

```v ignore
raw := voidptr(0)
ip := unsafe { &int(raw) }   // treat a voidptr as &int
val := unsafe { *ip }        // read through it
```

保持其正确的规则：

- 传给 C 的指针必须在 C 使用它期间保持有效。不要让
  持有它的 V 值离开作用域，也不要让 GC 移动它。
- 存储在 V 中的 C 指针不得比它指向的 C 对象活得更久。
- 让每个 `unsafe` 块保持小，并注释为什么转换是有效的。

### 把 C 翻译成 V

`v translate` 把 C 源码转换成 V：

```bash
v translate myheader.h
```

它依赖外部的 C2V 工具，V 首次使用时会把该工具下载到 `~/.vmodules/c2v`。
结果只是一个起点：翻译出来的代码通常需要清理，
而且 V 特有的类型（`string` 而不是 `char*`）必须手工采用。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| `C.int(42)` | 编译错误：未知的 C 函数 | 使用 `i32(42)` 或 `int(42)` |
| `c'hello ${name}'` | 文本被原样处理 | 构建 V 字符串，传 `.str` |
| 没有 `fn C.` 声明 | 编译错误：未知函数 | 用 V 类型声明 C 函数 |
| 缺少 `#include` | C 编译器错误，而不是 V 错误 | 加上头文件 |
| Linux 上缺少 `-lm` | `sqrt`、`sin` 等的链接错误 | `#flag linux -lm` |
| 重新声明的 C 结构体中使用 `int` 字段 | 64 位上的大小和布局错误 | 使用 `i32` |
| 在所有者死亡后读取 C 指针 | 未定义行为 | 让所有者保持存活 |
| 在 `unsafe` 外调用 `cstring_to_vstring(p)` | 编译器关于不安全调用的警告 | 用 `unsafe { }` 包住 |

## 参考

| 形式 | 含义 |
|---|---|
| `#include <x.h>` | 包含一个 C 头文件 |
| `#flag -lm` | 传递一个编译器/链接器标志 |
| `fn C.name(args) ret` | 声明一个 C 函数 |
| `c'text'` | C 字符串字面量（无插值） |
| `s.str` | V 字符串背后的 `char*` |
| `unsafe { cstring_to_vstring(p) }` | 把 C 字符串复制为 V 字符串 |
| `struct C.Name { ... }` | 重新声明一个 C 结构体 |
| `@[typedef] struct C.Name {}` | 重新声明一个 typedef 的 C 结构体 |
| `@[export: 'name']` | 把 V 函数导出给 C |
| `voidptr` / `byteptr` / `charptr` | 无类型 / 字节 / 文本指针 |
| `v -shared -o lib.so file.v` | 构建共享库 |
| `v -o out.c file.v` | 输出 C 而不是编译 |
| `v translate file.c` | 把 C 翻译为 V（需要 C2V） |

## 练习

1. 声明并调用 `<stdlib.h>` 中 C 的 `abs`（用于 `int`），然后调用 `<math.h>` 中 C 的 `fabs`（用于 `f64`）。
2. 写一个 V 函数 `fn clamp(x int, lo int, hi int) int`，把它导出为 `v_clamp`，并构建为共享库。用 `objdump -p lib.dll | findstr v_clamp`（Unix 上用 `nm`）检查符号。
3. 用 `qsort` 和 V 回调在 C 中排序字符串数组。提示：元素是 `&char` 指针，回调用 `C.strcmp` 比较两个 `&&char` 值。

## 包含头文件与传递标志

```v ignore
#include "myheader.h"
#flag -lm
#flag -I/path/to/include
#flag -L/path/to/lib
```

`#include` 把 C 头文件粘贴进生成的 C。`#flag` 为该模块向
C 编译器传递一个标志——库（`-l`）、包含路径（`-I`）和
库路径（`-L`）。

## 声明 C 函数

C 函数的声明像 V 函数，但名字中带 `C.` 且没有函数体：

```v ignore
fn C.my_c_function(int) int
fn C.sqrt(f64) f64
```

下面是一个能运行的例子：

```v
#flag -lm
#include "math.h"

fn C.sqrt(f64) f64

fn main() {
    println(C.sqrt(16.0))
}
```
```output
4.0
```

## 跨边界的类型

| C | V |
|---|---|
| `int` | `int` |
| `float` | `f32` |
| `double` | `f64` |
| `void*` | `voidptr` |
| `T*` | `&T` |

C 字符串字面量写作 `c'text'`。

## 把 V 函数导出给 C

```v ignore
@[export: 'my_v_function']
fn my_v_function(x int) int {
	return x * 2
}
```

C 侧看到一个名为 `my_v_function` 的函数。

## 内存规则

- 交给 C 的 V 指针在 C 持有它期间不得被释放或移动。
- V 对象离开作用域后，C 不得继续保留该指针。
- 让每个 `unsafe` 块尽可能小，并用注释说明为什么它
  是可靠的。

## 构建

```bash
v main.v                      # default C backend
v -cc gcc main.v              # choose the C compiler
v -cflags "-O2" main.v        # extra C compiler flags
v -shared -o libmylib.so mylib.v   # build a shared library
```

## 参考

| 形式 | 含义 |
|---|---|
| `#include "x.h"` | 包含一个 C 头文件 |
| `#flag -lm` | 向 C 编译器传递一个标志 |
| `fn C.f(int) int` | 声明一个 C 函数 |
| `c'text'` | C 字符串字面量 |
| `@[export: 'name']` | 以 C 名字导出 V 函数 |
| `voidptr` | 无类型 C 指针 |
| `unsafe { ... }` | 编译器无法检查的指针操作 |

## 下一步

[第 16 章：测试](ch16-testing.md)
