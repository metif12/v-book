# Closures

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
