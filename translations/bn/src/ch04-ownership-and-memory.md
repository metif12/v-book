# অধ্যায় 4: ওনারশিপ এবং মেমোরি

V অনেক ভাষার চেয়ে ভিন্ন পদ্ধতিতে মেমোরি ম্যানেজমেন্ট করে। ম্যানুয়াল মেমোরি ম্যানেজমেন্ট বা শুধুমাত্র গার্বেজ কালেকশনের বদলে, V একাধিক কৌশল অফার করে।

## স্ট্যাক এবং হিপ

V স্বয়ংক্রিয়ভাবে সিদ্ধান্ত নেয় স্ট্যাক নাকি হিপে অ্যালোকেট করতে হবে:

```v
fn main() {
    // Stack-allocated (small, fixed size)
    x := 42
    arr := [1, 2, 3]

    // Heap-allocated (large, dynamic)
    mut big := []int{}
    for i in 0 .. 1000 {
        big << i
    }

    println('${x} ${arr} ${big.len}')
}
```
```output
42 [1, 2, 3] 1000
```

## গার্বেজ কালেকশন

V ডিফল্টভাবে গার্বেজ কালেক্টর ব্যবহার করে। আপনাকে ম্যানুয়ালি মেমোরি ফ্রি করতে হয় না:

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    // Memory is automatically freed when no longer referenced
    println(names.len)
}
```
```output
100
```

## অটোফ্রি

V-তে একটি অটোফ্রি মোড আছে যা ভেরিয়েবল স্কোপ থেকে বের হয়ে গেলে স্বয়ংক্রিয়ভাবে মেমোরি ফ্রি করে:

```bash
v -autofree main.v
```

```v
fn process() {
    mut data := []int{}
    for i in 0 .. 1000 {
        data << i
    }
    // data is automatically freed here
}

fn main() {
    process()
    println('done')
}
```
```output
done
```

## রেফারেন্স

বড় ডেটা কপি এড়াতে রেফারেন্স ব্যবহার করতে পারেন:

```v
fn modify(mut arr []int) {
    arr << 42
}

fn main() {
    mut data := [1, 2, 3]
    modify(mut data)
    println(data)
}
```
```output
[1, 2, 3, 42]
```

## মেমোরি ম্যানেজমেন্ট মোড

| মোড | ফ্ল্যাগ | বিবরণ |
|------|------|-------------|
| GC (ডিফল্ট) | `-gc boehm` | Boehm গার্বেজ কালেক্টর |
| অটোফ্রি | `-autofree` | স্বয়ংক্রিয় মেমোরি ফ্রি |
| কোনোটি নেই | `-gc none` | ম্যানুয়াল মেমোরি ম্যানেজমেন্ট |
| প্রিঅ্যালোক | `-prealloc` | অ্যারেনা অ্যালোকেশন |

## সারসংক্ষেপ

এই অধ্যায়ে আপনি V-এর মেমোরি ম্যানেজমেন্ট বিকল্প সম্পর্কে শিখেছেন। পরবর্তী অধ্যায়ে আমরা struct শিখব।
