# نوشتن یک تست

یک تست در فایلی زندگی می‌کند که نامش به `_test.v` ختم می‌شود، در تابعی که نامش با `test_` شروع می‌شود:

```v ignore
// math_test.v
module main

fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

فایل، یا پوشه را اجرا کنید:

```bash
v math_test.v
v test .
```

فایل `_test.v` به عنوان برنامه مستقل خودش کامپایل می‌شود، بنابراین اصلاً بر ساخت معمولی اثر ندارد. `v test .` درخت پوشه را می‌پیماید و هر فایل `_test.v` زیر آن را اجرا می‌کند.

## assert چه چاپ می‌کند

یک `assert` بررسی می‌کند که عبارت آن درست است، و وقتی شکست بخورد برنامه متوقف می‌شود. مقادیر هر طرف مقایسه چاپ می‌شوند، بنابراین مقدار غیرمنتظره خودش را نام می‌برد:

```v
fn parse_size(text string) int {
    assert text.len > 0, 'the size must not be empty'
    return text.int()
}

fn main() {
    println(parse_size('42'))
    println(parse_size('7'))
}
```
```output
42
7
```

این موفق می‌شود. assert شکست‌خورده عبارت، هر دو مقدار و پیام شما را گزارش می‌دهد. برای `assert i < 1, 'assertion failed for i: ${i}'` با `i = 1`:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

پیام هر عبارت رشته‌ای است، پس می‌تواند متغیر حلقه را درون‌یابی کند.
