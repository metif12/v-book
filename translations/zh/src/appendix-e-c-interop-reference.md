# 附录 E：V 与 C 互操作参考

V 通过 C 编译，所以与 C 对话很直接：包含头文件、声明
函数，V 就会生成调用。本附录是快速参考；
完整教程见[第 16 章：C 语言互操作](ch16-c-interop.md)。

一个从第一天就值得遵循的约定：把 `C.` 调用放在名为
`foo.c.v` 的文件中（把 `JS.` 调用放在 `foo.js.v` 中）。这样编译器就知道哪些代码
是后端特定的，`-Wimpure-v` 也能标记逃逸到
普通代码中的互操作调用。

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

[附录 F：翻译](appendix-f-translations.md)
