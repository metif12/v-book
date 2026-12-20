# একটি টেস্ট লেখা

টেস্ট থাকে এমন ফাইলে যার নাম `_test.v`-তে শেষ হয়, এমন ফাংশনে যা `test_` দিয়ে শুরু হয়:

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

ফাইলটি, বা ডিরেক্টরিটি চালান:

```bash
v math_test.v
v test .
```

`_test.v` ফাইল নিজের প্রোগ্রাম হিসেবে কম্পাইল হয়, তাই সাধারণ বিল্ডে এর কোনো প্রভাব নেই। `v test .` ডিরেক্টরি ট্রি হেঁটে নিচের প্রতিটি `_test.v` ফাইল চালায়।

## Assert কী প্রিন্ট করে

`assert` যাচাই করে তার এক্সপ্রেশন সত্য, আর ব্যর্থ হলে প্রোগ্রাম বাতিল হয়। তুলনার দুই পাশের মান প্রিন্ট হয়, তাই অপ্রত্যাশিত মান নিজের নাম বলে দেয়:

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

এটি পাস করে। ব্যর্থ assert এক্সপ্রেশন, দুটি মান, আর আপনার বার্তা রিপোর্ট করে। `i = 1` নিয়ে `assert i < 1, 'assertion failed for i: ${i}'`-এর জন্য:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

বার্তাটি যেকোনো স্ট্রিং এক্সপ্রেশন, তাই লুপ ভেরিয়েবল ইন্টারপোলেট করতে পারে।
