# অধ্যায় 13: ফাংশনাল ফিচার

V ফাংশনাল ভাষা নয়, কিন্তু কোড ছোট করে দেওয়া অংশগুলো ধার করে: ফাংশন মান,
সেগুলো অন্য ফাংশনে পাঠানো যায়, আর যেখানে লেখা হয়েছিল সেই স্কোপের ভেরিয়েবল
সাথে বহন করতে পারে।

## ফাংশন মান

ফাংশন টাইপ তার সিগনেচারের মতো লেখা হয় - `fn (int) int` হল "একটি ফাংশন যা
`int` নেয় এবং `int` ফেরত দেয়":

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## অ্যানোনিমাস ফাংশন

ফাংশন লিটারালের নাম থাকে না:

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```

## Closure কপি ধরে

Closure হল এমন ফাংশন যা বাইরের ভেরিয়েবল ব্যবহার করে। V চায় সেগুলো `fn`-এর
পরে বর্গাকার বন্ধনীতে তালিকাভুক্ত থাকুক:

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

Capture হল একটি **কপি**। `inc`-এর নিজের `count` আছে আর সেটিই বাড়ায়,
এজন্যই ১ আর ২ প্রিন্ট করে - অথচ `main`-এর `count` এখনো ০। Capture করে
অবস্থা ফেরত ভাগ করা যায় না।

ফেরত দেওয়া closure তার captured কপি বাঁচিয়ে রাখে:

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```

## অ্যারে মেথড

অ্যারে ফাংশন গ্রহণ করে, যা অন্যথায় লুপে লিখতেন তার বেশিরভাগ ঢেকে দেয়:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    doubled := nums.map(fn (x int) int {
        return x * 2
    })
    println(doubled)
    evens := nums.filter(fn (x int) bool {
        return x % 2 == 0
    })
    println(evens)
    println(nums.any(fn (x int) bool {
        return x > 4
    }))
    println(nums.all(fn (x int) bool {
        return x > 0
    }))
}
```
```output
[2, 4, 6, 8, 10]
[2, 4]
true
true
```

## Comparator দিয়ে সাজানো

`sort()` তুলনাযোগ্য এলিমেন্ট সাজায়; `sort_with_compare` আপনি ঠিক করুন। Comparator pointer পায় আর ঋণাত্মক, শূন্য বা ধনাত্মক ফেরত দেয়:

```v
fn main() {
    mut nums := [3, 1, 2]
    nums.sort()
    println(nums)
    nums.sort_with_compare(fn (a &int, b &int) int {
        return *b - *a
    })
    println(nums)
}
```
```output
[1, 2, 3]
[3, 2, 1]
```

## আরও গভীরে

- অ্যারেতে `reduce` নেই - লুপ বা নিজের helper ব্যবহার করুন।
- Capture তালিকা বাধ্যতামূলক: বাইরের ভেরিয়েবল না লিখে ব্যবহার করা কম্পাইল এরর।
- Capture কপি, তাই অবস্থা ভাগ করতে রেফারেন্সের মতো কিছু (অ্যারে বা ম্যাপ)
  capture করুন বা মেথডসহ struct ব্যবহার করুন।
- ফাংশন টাইপ প্যারামিটার, struct ফিল্ড আর রিটার্ন টাইপ হিসেবে কাজ করে - এভাবেই
  callback গড়া হয়।
- Closure-এর captured মান closure-এর মতোই বাঁচে, এমনকি যেই ফাংশন এটি তৈরি
  করেছিল তা ফেরত আসার পরেও।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| বাইরের ভেরিয়েবল না লিখে ব্যবহার | কম্পাইল এরর: must be explicitly listed as inherited variable | লিখুন `fn [x] () { ... }` |
| Capture ফেরত লিখবে ভাবা | বাইরের ভেরিয়েবল অপরিবর্তিত | মান ফেরত দিন, বা ভাগ করা কন্টেইনার capture করুন |
| `nums.reduce(...)` কল | অজানা ফাংশন | লুপ ব্যবহার করুন |
| Comparator `&int`-এর বদলে `int` নেয় | টাইপমিসম্যাচ | `fn (a &int, b &int) int` ব্যবহার করুন |

## রেফারেন্স

| রূপ | অর্থ |
|---|---|
| `fn (int) int` | একটি ফাংশন টাইপ |
| `fn (x int) int { ... }` | একটি অ্যানোনিমাস ফাংশন |
| `fn [x, mut y] () { ... }` | capture সহ closure |
| `arr.map(fn (x T) U { ... })` | প্রতিটি এলিমেন্ট রূপান্তর |
| `arr.filter(fn (x T) bool { ... })` | মেলা এলিমেন্ট রাখে |
| `arr.any(...)` / `arr.all(...)` | একটি মেলে / সব মেলে কি |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | কাস্টম ক্রম |

## অনুশীলনী

1. `fn apply_all(xs []int, f fn (int) int) []int` লিখুন যা অ্যারের উপর `f` map করে।
2. একটি কাউন্টার closure বানান আর ব্যাখ্যা করুন কেন বাইরের ভেরিয়েবল বদলায় না।
3. `sort_with_compare` দিয়ে স্ট্রিংয়ের অ্যারে দৈর্ঘ্য অনুযায়ী সাজান।

## পরবর্তী

[অধ্যায় 14: কনকারেন্সি](ch14-concurrency.md)
