# অধ্যায় 11: টেস্টিং

V-এর টেস্ট ফ্রেমওয়ার্ক আগেই আছে: একটি `_test.v` ফাইল, `test_` দিয়ে শুরু হওয়া ফাংশন, আর একটি কমান্ড। ইনস্টল করার টেস্ট রানার নেই, বেছে নেওয়ার assertion লাইব্রেরি নেই, তার দেওয়ার test double নেই।

## একটি টেস্টের আকৃতি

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

## টেস্ট ফাইল বিস্তারিত

টেস্ট ফাইল সাধারণত যে কোড টেস্ট করে তার সাথে একই module ঘোষণা করে, তাই প্রাইভেট ফাংশন কল করতে পারে:

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

পুরো স্যুটের আগে-পরে দুটি ফাংশন চলে: প্রথম টেস্টের আগে `testsuite_begin` আর শেষ টেস্টের পরে `testsuite_end` - ভাগ করা fixture খোলার আর আবার বন্ধ করার জায়গা।

একটি টেস্ট ফাংশন এরর ফেরত দিতে পারে। এররটি ফাংশন থেকে বেরিয়ে গেলে টেস্ট ব্যর্থ হয়, ফলে এররের টাইপে assert না করেই ব্যর্থতার পথ টেস্ট করা যায়:

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

আপনার `_test.v` ফাইলের পাশে `testdata` নামের ফোল্ডার টেস্ট রানার উপেক্ষা করে, তাই সেখানে fixture রাখা যায়: parse করার টেক্সট ফাইল, ইচ্ছাকৃতভাবে ভাঙা V সোর্স, আর টেস্ট যা পড়তে চায় এমন সবকিছু। `@VEXE`-এ কম্পাইলারের পাথ থাকে, তাই টেস্ট যে টুলচেইনের নিচে চলছে তা খুঁজে পেতে পারে:

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## অংশবিশেষ চালানো

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only` কমা-বিভক্ত glob প্যাটার্নের তালিকা নেয়। ওয়াইল্ডকার্ড ছাড়া প্যাটার্ন টেস্টের নামের সাথে হুবহু মেলে; `test_add*` মেলে `test_add` আর `test_add_negative`-এর সাথে। যে `_test.v` ফাইলে মেলা ফাংশন নেই তা পুরোপুরি বাদ পড়ে।

`-stats` প্রতিটি টেস্ট নাম, সময় আর কতগুলো assertion করেছিল তা রিপোর্ট করে:

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```

## আরও গভীরে

**Assert চলতে থাকতে পারে।** প্রোটোটাইপ করার সময় বাতিলকারী assert প্রথম ব্যর্থতার পরের সবকিছু লুকিয়ে রাখে। ফাংশনকে `@[assert_continues]` চিহ্নিত করুন, তাহলে প্রতিটি ব্যর্থ assert প্রিন্ট হবে আর ফাংশন চলবে:

```v
@[assert_continues]
fn check(values []int) {
    assert values.len > 2
    assert values[0] == 1
}

fn main() {
    check([1, 2, 3])
    println('all checks done')
}
```
```output
all checks done
```

ব্যর্থ রান প্রথমটিতে থেমে না গিয়ে প্রতিটি assert রিপোর্ট করে:

```console
FAIL: fn main.check: assert values.len > 2
   left value: values.len = 2
  right value: 2
FAIL: fn main.check: assert values[0] == 0
   left value: values[0] = 1
  right value: 0
```

এই attribute টেস্ট ফাংশনেও কাজ করে: এটি থাকা ব্যর্থ টেস্ট শুধু প্রথমটি নয় প্রতিটি ব্যর্থ assert রিপোর্ট করে।

**প্রোডাকশন বিল্ডে assert অদৃশ্য হয়।** `-prod` দিয়ে কম্পাইল করলে প্রতিটি `assert` সরিয়ে ফেলা হয়। Assert ডেভেলপমেন্টের সময় invariant ডকুমেন্ট করে; তারা ভ্যালিডেশনের স্তর নয়। খারাপ ইনপুট আটকাতে assert-এর উপর নির্ভর করা প্রোগ্রামের প্রোডাকশনে সেই চেক থাকে না।

**`-stats` প্রতি টেস্টে assertion গোনে।** রিপোর্টের সংখ্যা সেই ফাংশনে চলা assert-এর সংখ্যা, যা আগেভাগে রিটার্ন করা টেস্ট দ্রুত ধরার উপায়।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| ফাইলের নাম `_test.v` নয় | `v test` উপেক্ষা করে | `name_test.v` নামে বদলান |
| ফাংশনের নাম `test_` নয় | চলে না | `test_` উপসর্গ দিন |
| `v -assert continues` | অজানা option | `@[assert_continues]` ব্যবহার করুন |
| প্রোডাকশনে assert-এর উপর নির্ভর | `-prod` সরিয়ে দেয় | স্পষ্টভাবে যাচাই করুন |
| দুর্ঘটনাবশত এরর ফেরত দেওয়া টেস্ট | টেস্ট "failed propagation" দিয়ে ব্যর্থ | সামলান, বা তার উপর assert করুন |
| বার্তাহীন assert | রিপোর্ট শুধু এক্সপ্রেশন দেখায় | `, 'context ${x}'` যোগ করুন |

## রেফারেন্স

| রূপ | অর্থ |
|---|---|
| `_test.v` | টেস্ট ফাইল চিহ্নিত করা প্রত্যয় |
| `fn test_name()` | একটি টেস্ট ফাংশন |
| `assert cond, 'message'` | যাচাই করুন, ব্যর্থ হলে বাতিল |
| `@[assert_continues]` | প্রতিটি ব্যর্থতা রিপোর্ট করে চলতে থাকে |
| `testsuite_begin` / `testsuite_end` | স্যুটের আগে/পরে চলে |
| `testdata/` | রানার যে fixture ফোল্ডার উপেক্ষা করে |
| `@VEXE` | V কম্পাইলারের পাথ |
| `v test .` | ডিরেক্টরির নিচের প্রতিটি টেস্ট চালায় |
| `v test file_test.v` | একটি টেস্ট ফাইল চালায় |
| `v -stats test .` | প্রতি টেস্টের সময় আর assertion সংখ্যা |
| `v test . -run-only PAT` | শুধু মেলা টেস্ট চালায় |
| `-prod` | সব assert সরিয়ে দেয় |

## অনুশীলনী

1. আগে লেখা একটি ফাংশনের জন্য `_test.v` ফাইল লিখুন, সফল পথের জন্য একটি টেস্ট আর ব্যর্থতার পথের জন্য একটি।
2. একটি টেস্ট ফাংশন `@[assert_continues]` চিহ্নিত করুন, তিনটি assert দিন যা সবই ব্যর্থ, আর পুরো রিপোর্ট পড়ুন।
3. `assert` থাকা একটি প্রোগ্রাম `-prod` দিয়ে বিল্ড করে নিশ্চিত করুন বাইনারি থেকে assert চলে গেছে।
4. একটি `testdata/` ফোল্ডারে fixture ফাইল রাখুন, আর টেস্ট থেকে তা পড়ুন।
