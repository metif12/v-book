# Chapter 25: The Standard Library

The modules that ship with V, grouped by what they are for. Everything here is part of `vlib`: it is already installed, works offline, and builds on every platform V supports. Each module is a section, and the chapters that teach one in depth are linked from it.

## In this chapter

- [JSON 与数据格式](ch25-01-json-and-data-formats.md)
- [Terminals and Logging](ch25-02-terminals-and-logging.md)
- [Time and Randomness](ch25-03-time-and-randomness.md)
- [Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md)
- [Data Structures](ch25-05-data-structures.md)
- [Everyday Modules](ch25-06-everyday-modules.md)
- [Concurrency, Network and Tooling](ch25-07-concurrency-network-and-tooling.md)
## 导入

| 形式 | 导入内容 |
|---|---|
| `import os` | 整个模块 |
| `import net.http` | 一个子模块 |
| `import os as system` | 以别名导入 |
| `import os { input }` | 仅特定符号 |

常量必须始终带模块前缀书写（即使做了选择性导入，也要写 `math.pi`）。

```v
import strings

fn main() {
    mut sb := strings.new_builder(16)
    sb.write_string('hello')
    sb.write_string(', world')
    println(sb.str())
}
```
```output
hello, world
```

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.pi)
}
```
```output
4.0
3.141592653589793
```

## 核心语言与运行时

| 模块 | 它是什么 |
|---|---|
| `builtin` | 始终可用：`println`、数组、映射、字符串 |
| `runtime` | 运行时内部实现 |
| `arrays` | 数组算法的辅助函数 |
| `maps` | 映射的辅助函数 |
| `strings` | 字符串构建与辅助函数 |
| `strconv` | 字符串与数字之间的转换 |
| `math` | 常量与数值函数 |
| `time` | 日期、时长、格式化 |
| `rand` | 随机数 |
| `semver` | 语义化版本 |
| `uuid` | UUID |
| `cmp` | 比较辅助函数 |
| `bytes` | 字节缓冲区辅助函数 |
| `bitfield` | 位字段 |
| `datatypes` | 泛型容器（集合、栈、队列） |
| `sync` | `Mutex`、`RwMutex`、`WaitGroup`、`Once`、`Pool`、`arc`（`Arc`、`Weak`、`Atomic`） |
| `pool` | 对象池 |
| `arena`、`dlmalloc` | 分配器 |
| `coroutines`、`goroutines` | 协程辅助函数 |
| `eventbus` | 发布/订阅 |
| `context` | 请求上下文、截止时间、取消 |
| `metrics`、`trace` | 可观测性 |
| `benchmark` | 测量时间 |

## 操作系统、I/O 与终端

| 模块 | 它是什么 |
|---|---|
| `os` | 文件、目录、进程、环境 |
| `io` | 读取器、写入器、缓冲流 |
| `flag` | 命令行标志 |
| `log` | 日志 |
| `term` | 终端颜色与控制 |
| `readline` | 交互式行输入 |
| `clipboard` | 系统剪贴板 |
| `path` | 路径操作 |
| `mime` | MIME 类型 |
| `config` | 配置辅助函数 |
| `debug` | 调试辅助函数 |
| `dl` | 加载动态库 |

## 数据格式与文本

| 模块 | 它是什么 |
|---|---|
| `json2` | JSON 编码与解码 |
| `toml`、`yaml` | 配置格式 |
| `regex` | 正则表达式 |
| `encoding.base64`、`encoding.hex`、`encoding.csv`、`encoding.xml`、`encoding.protobuf`、`encoding.utf8` | 编码器与解码器 |
| `hash` | 哈希辅助函数 |
| `archive`、`compress` | 归档与压缩 |

## Web、网络与数据库

| 模块 | 它是什么 |
|---|---|
| `net.http` | HTTP 客户端与服务器（HTTP/2；使用 `-d http3` 时支持 HTTP/3 客户端） |
| `net.websocket`、`net.ssl`、`net.urllib`、`net.html` | 相关网络组件 |
| `veb` | 本书使用的 Web 框架 |
| `fasthttp` | 底层 HTTP 原语 |
| `mcp` | Model Context Protocol（0.5.2 新增；`v mcp` 通过它提供编译器服务） |
| `ratelimit` | 限流 |
| `db`、`orm` | 数据库访问与 ORM |

## 密码学

| 模块 | 它是什么 |
|---|---|
| `crypto.sha256`、`crypto.sha512`、`crypto.md5`…… | 哈希 |
| `crypto.aes`、`crypto.chacha20`…… | 密码 |
| `crypto.rand` | 密码学随机数 |
| `crypto.x509` | 证书 |

## 平台与图形

| 模块 | 它是什么 |
|---|---|
| `js` | JS 后端的 JavaScript API 封装 |
| `wasm` | WebAssembly 辅助函数 |
| `ios`、`macos` | 不依赖 Objective-C 的 Apple 平台 API（0.5.2 新增） |
| `gg` | 2D 图形 |
| `sokol`、`fontstash`、`stbi` | 窗口、字体、图像 |
| `ncurses` | 终端 UI |
| `simd` | 定长 SIMD 向量类型 |

## `x` - 其他一切

`vlib/x/` 存放随 V 发布的社区和实验性模块。它们以相同方式导入
（`import x.foo`），且可能比标准模块更自由地变化。

## 查找模块

1. 按任务从这张地图开始：文件 → `os`，JSON → `json2`，HTTP → `net.http`。
2. 浏览 `vlib/<module>/` 查看源码及其 `*_test.v` 示例。
3. 到 `https://modules.vlang.io/` 查阅完整 API。

## 练习

1. 用 `+` 而不是 builder 重写 `strings` 示例，并解释哪一个避免了重复复制。
2. 选择性导入 `math` 并打印 `sqrt(2)`。

