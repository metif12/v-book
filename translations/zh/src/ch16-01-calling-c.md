# Calling C

```v
#flag linux -lm
#include <math.h>

fn C.sqrt(f64) f64

fn main() {
	println(C.sqrt(16.0))
}
```
```output
4.0
```

三行完成工作：

- `#include <math.h>` 被粘贴进生成的 C，所以 C 编译器看到
  真正的声明。
- `fn C.sqrt(f64) f64` 只用 V 类型重新声明你调用的那个函数。V
  不解析头文件，所以在你写这一行之前它对 `sqrt` 一无所知。它不需要
  函数体——实现在 C 库中。
- `#flag linux -lm` 只在 Linux 上把 `-lm` 传给 C 链接器，因为那里 `sqrt`
  位于数学库中。在 Windows 上该行被忽略，程序
  仍能构建。

`C.` 声明中的参数名是可选的；只有类型重要。

## C 字符串字面量

接受文本的 C 函数通常接受 `char*`。在 V 中，用 `c'...'` 写 C 字符串
字面量——它是零结尾的 C 字符串，不是 V 字符串：

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	C.puts(c'Hello, World!')
}
```
```output
Hello, World!
```

`byteptr` 是指向原始字节的指针——`puts` 为其 C
字符串参数接受的类型。与普通 V 字符串不同，`c'...'` **不**做插值：

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	name := 'V'
	println(name)
	C.puts(c'hello ${name}')
}
```
```output
V
hello ${name}
```

它打印字面文本 `hello ${name}`。先在 V 侧构建字符串，
再传递它的 C 表示。

## 把 V 字符串传给 C

V 字符串是零结尾的，它的 `str` 字段就是底层的 `char*`。
把参数声明为 `charptr`（或 `&char`）并传 `s.str`：

```v
#include <string.h>

fn C.strlen(charptr) uint

fn main() {
	s := 'hello'
	println(s.len)
	println(C.strlen(charptr(s.str)))
	println(C.strlen(c'world'))
}
```
```output
5
5
5
```

`uint` 对应 C 的 `size_t` 作为返回值类型。C 使用该指针期间 V 字符串必须保持存活
——这里是有保证的，因为调用在 `s` 离开作用域之前就返回了。

反过来，`cstring_to_vstring` 把 C 字符串复制成 V
字符串。它是不安全的，因为 V 无法检查指针是否有效或
已终止：

```v
#include <stdlib.h>

fn C.getenv(&char) &char

fn main() {
	p := C.getenv(c'PATH')
	if p == unsafe { nil } {
		println('PATH is not set')
		return
	}
	s := unsafe { cstring_to_vstring(p) }
	println(s.len > 0)
}
```
```output
true
```

## 可变参数的 C 函数

`printf` 及其家族接受一个格式串加可变数量的参数。V
把它们声明为 `...voidptr`，把格式参数声明为 `const_format &char`
以免丢失 `const`：

```v
#include <stdio.h>

fn C.printf(const_format &char, ...voidptr) int

fn main() {
	name := 'V'
	C.printf(c'hello %s\n', name.str)
	C.printf(c'number %d\n', 42)
}
```
```output
hello V
number 42
```

V 字符串传 `name.str`，数字传值本身。C 编译器
无法检查格式串与参数是否匹配——错误的 `%` 说明符是
未定义行为，而不是 V 错误。
