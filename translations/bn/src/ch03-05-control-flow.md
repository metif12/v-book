# কন্ট্রোল ফ্লো

প্রোগ্রাম সিদ্ধান্ত নেয় আর পুনরাবৃত্তি করে। V-তে তার জন্য তিনটি হাতিয়ার: `if`, `for`, আর
`match` (যার আলাদা পৃষ্ঠা আছে
[enum এবং sum type](ch06-enums-and-sum-types.md)-এ)।

## If

শর্তটি অবশ্যই `bool` হতে হবে, ব্রেস সবসময় লাগে, আর C-সদৃশ ভাষার বন্ধনী
ঐচ্ছিক:

```v
fn main() {
    age := 25
    if age >= 18 {
        println('Adult')
    } else if age >= 13 {
        println('Teenager')
    } else {
        println('Minor')
    }
}
```
```output
Adult
```

কোনো truthiness নেই: `if 1 {` বা `if 'text' {` কম্পাইল হয় না। স্পষ্টভাবে
তুলনা করুন - `if items.len {`-এর বদলে `if items.len > 0 {`।

## If এক্সপ্রেশন হিসেবে

একটি `if` মান উৎপন্ন করে, তাই এটি ভেরিয়েবল আরম্ভ করতে পারে বা অন্য
এক্সপ্রেশনের ভেতরে বসতে পারে:

```v
fn main() {
    age := 25
    category := if age >= 18 { 'adult' } else { 'minor' }
    println(category)
    println(if age % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
adult
odd
```

দুটি শাখাকেই একই টাইপ উৎপন্ন করতে হবে।

## For

V-তে একটি লুপ কীওয়ার্ড, `for`, কয়েকটি আকারে:

| আকার | যা উপর ইটারেট করে |
|---|---|
| `for {}` | অনন্তকাল - `break` দিয়ে বেরোন |
| `for i := 0; i < n; i++ {}` | C-স্টাইল কাউন্টার |
| `for i in 0 .. n {}` | একটি রেঞ্জ, `n` বাদ |
| `for x in arr {}` | অ্যারের মান |
| `for i, x in arr {}` | অ্যারের ইনডেক্স আর মান |
| `for k, v in m {}` | ম্যাপের কী আর মান |

```v
fn main() {
    for i in 0 .. 3 {
        println(i)
    }
    fruits := ['apple', 'banana']
    for i, fruit in fruits {
        println('${i}: ${fruit}')
    }
    m := {'a': 1}
    for k, v in m {
        println('${k}=${v}')
    }
}
```
```output
0
1
2
0: apple
1: banana
a=1
```

`0 .. 3` হল `0, 1, 2`: উপরের সীমা অন্তর্ভুক্ত নয়।

নিজের নিয়ন্ত্রণে থাকা কাউন্টার দরকার হলে C-স্টাইল রূপটি আছে:

```v
fn main() {
    for i := 0; i < 3; i++ {
        println(i)
    }
}
```
```output
0
1
2
```

## Break আর continue

`break` লুপ ছাড়ে, `continue` পরের ইটারেশনে ঝাঁপ দেয়:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    mut total := 0
    for n in nums {
        if n == 4 {
            break
        }
        if n % 2 == 0 {
            continue
        }
        total += n
    }
    println(total)
}
```
```output
4
```

এটি ১ আর ৩ যোগ করে, তারপর ৪-এ থামে: মোট ৪।

`break` সহ একটি অনন্ত লুপ "যতক্ষণ না" লেখার একটি স্বাভাবিক উপায়:

```v
fn main() {
    mut guard := 0
    for {
        guard++
        if guard == 2 {
            break
        }
    }
    println(guard)
}
```
```output
2
```

## Match

`match` মান দিয়ে একটি শাখা বাছে আর enum-এর উপর exhaustiveness যাচাই করা হয়:

```v
fn main() {
    color := 'blue'
    match color {
        'red' { println('Red!') }
        'blue' { println('Blue!') }
        else { println('Other color') }
    }
}
```
```output
Blue!
```

প্যাটার্নে রেঞ্জ, টাইপ আর sum type-এর জন্য দেখুন
[প্যাটার্ন ম্যাচিং](ch06-03-pattern-matching.md)।

## `in` অপারেটর

`in` অ্যারেতে সদস্যপদ বা ম্যাপে কী আছে কি না পরীক্ষা করে:

```v
fn main() {
    x := 3
    println(x in [1, 2, 3])
    ages := {'ada': 36}
    println('ada' in ages)
    println('bob' in ages)
}
```
```output
true
true
false
```

## আরও গভীরে

- `a > b` সহ রেঞ্জ `a .. b` শূন্যবার চলে, ফলে `for i in 0 .. n`
  `n == 0`-এর জন্য নিরাপদ।
- ম্যাপ ইটারেশনের ক্রম নিশ্চিত নয়। ক্রম গুরুত্বপূর্ণ হলে কীগুলো সাজান।
- `for x in arr` প্রতিটি এলিমেন্ট `x`-এ কপি করে। অ্যারে নিজে বদলাতে হলে
  তাতে ইনডেক্স করুন (`for i in 0 .. arr.len { ... arr[i] ... }`) বা `mut`
  এলিমেন্ট রূপ ব্যবহার করুন - বিস্তারিত আছে [কালেকশন](ch08-collections.md)-এ।

## সাধারণ ভুল

| ভুল | কেন | সমাধান |
|---|---|---|
| সংখ্যা দিয়ে `if x {` | V-তে truthiness নেই | `if x != 0 {` |
| `if x = 1 {` | `=` অ্যাসাইন করে; শর্তে bool দরকার | `if x == 1 {` |
| `0 .. 5`-এ ৫ থাকবে ভাবা | শেষ সীমা অন্তর্ভুক্ত নয় | `0 .. 6` ব্যবহার করুন |
| ম্যাপ ক্রমের উপর নির্ভর করা | ইটারেশনের ক্রম বদলাতে পারে | কীগুলো সাজান |

## অনুশীলনী

1. রেঞ্জ লুপ দিয়ে ০ থেকে ২০ পর্যন্ত জোড় সংখ্যাগুলো প্রিন্ট করুন।
2. `break` ব্যবহার করে অ্যারেতে ৭ দিয়ে বিভাজ্য প্রথম সংখ্যাটি খুঁজুন।
3. একটি C-স্টাইল লুপ রেঞ্জ লুপ হিসেবে আবার লিখুন, আর ব্যাখ্যা করুন কখন C-স্টাইল রূপটি এখনো দরকার।

## পরবর্তী

[ভেরিয়েবল এবং টাইপ](ch03-06-by-example-variables-and-types.md)
