# Test Files and Running Tests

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
