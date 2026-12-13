# অধ্যায় 18: মেমোরি ম্যানেজমেন্ট গভীরে

প্রোগ্রামের প্রতিটি মান কোথাও থাকে: ফাংশনের স্ট্যাক ফ্রেমে, বা হিপে যেখানে এটি তৈরি করা ফ্রেমের চেয়ে বেশি বাঁচতে পারে। পরে হিপ মেমোরি কে মুক্ত করবে - গার্বেজ কালেক্টর, কম্পাইলার, নাকি আপনি - এই অধ্যায় সেই পছন্দ নিয়ে। V-এর ডিফল্ট উত্তর প্রায় প্রতিটি প্রোগ্রামের জন্য কাজ করে; বাকি অধ্যায় সেই ক্ষেত্রগুলোর জন্য যেখানে আরেকটি দরকার।

## মূল বিষয়

### স্ট্যাক আর হিপ

লোকাল স্কেলার আর ছোট struct স্ট্যাকে থাকে। এরা সস্তা: একটি বরাদ্দ করা মানে স্ট্যাক pointer সরানো, আর ফাংশন ফেরত এলে মুক্তি স্বয়ংক্রিয়ভাবে ঘটে।

হিপ মেমোরি আলাদা। এটি চাহিদা অনুযায়ী বরাদ্দ হয়, pointer দিয়ে ভাগ হয়, আর আলাদাভাবে মুক্ত হয়। স্ট্রিং, অ্যারে আর ম্যাপ হিপ-সমর্থিত, আর যে struct-এর ঠিকানা ফাংশন ছাড়িয়ে যায় কম্পাইলার তা হিপে উন্নীত করে।

এজন্যই দুই দলের জন্য কপি আলাদা আচরণ করে:

```v
struct Point {
mut:
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    mut b := a
    b.x = 99
    println('a.x = ${a.x}, b.x = ${b.x}')

    mut xs := [1, 2, 3]
    mut ys := xs
    ys[0] = 99
    println(xs)
    println(ys)
}
```
```output
a.x = 1, b.x = 99
[99, 2, 3]
[99, 2, 3]
```

struct একটি মান: `b := a` তা কপি করে, তাই `a` অক্ষত। অ্যারে ভেরিয়েবল ভাগ করা বাফারের দিকে পয়েন্ট করা ছোট হেডার: `ys := xs` হেডার কপি করে, তাই দুই নামই একই এলিমেন্ট দেখে। স্বাধীন অ্যারে চাইলে `.clone()` ব্যবহার করুন।

### ডিফল্ট গার্বেজ কালেক্টর

ডিফল্টভাবে V একটি গার্বেজ কালেক্টর নিয়ে আসে: যেখানে আর কিছু পয়েন্ট করে না এমন হিপ মেমোরি আপনার হয়ে ফিরিয়ে নেওয়া হয়। স্বাভাবিকভাবে বরাদ্দ করুন আর কখনো `free` কল করবেন না:

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    println(names.len)
}
```
```output
100
```

ডিফল্ট কালেক্টর হল Boehm-Demers-Weiser কালেক্টর (`-gc boehm`)। এটি যা প্রোগ্রাম এখনো পৌঁছাতে পারে তা ট্রেস করে বাকিটা ফিরিয়ে নেয়: যেখানে কিছু পয়েন্ট করে না সেই মেমোরি মুক্ত হয়, আর যা এখনো পৌঁছানো যায় তা রাখা হয়, যদিও কঠোরভাবে প্রয়োজনের চেয়ে একটু বেশি সময় রাখা হয়।

কালেক্টরকে জিজ্ঞাসা করতে পারেন সে কী করছে। `gc_heap_usage()` একটি `GCHeapUsage` struct দেয় আর `gc_memory_use()` ব্যবহৃত বাইট দেয়:

```v
fn main() {
    mut data := []int{len: 1000, init: 1}
    data << 2
    usage := gc_heap_usage()
    println(usage.heap_size > 0)
    println(usage.total_bytes > 0)
    println(gc_memory_use() > 0)
    gc_collect()
    println(data.len)
}
```
```output
true
true
true
1001
```

একই প্রোগ্রাম `-gc none` দিয়ে কম্পাইল করলে তিনবার `false` প্রিন্ট করে: কালেক্টর ছাড়া জানানোর কিছু নেই।

### কালেক্টর বন্ধ করা: `-gc none`

`-gc none` কালেক্টর সম্পূর্ণ বন্ধ করে। আপনি মুক্ত না করা বা প্রসেস এক্সিট না করা পর্যন্ত মেমোরি বরাদ্দ থাকে:

```v
fn main() {
    mut data := []int{len: 1000, init: 0}
    for i in 0 .. 1000 {
        data[i] = i * 2
    }
    println(data[500])
    unsafe {
        data.free()
    }
}
```
```output
1000
```

স্বল্পস্থায়ী টুলের জন্য - কম্পাইলার, কনভার্টার, স্ক্রিপ্ট - এটি প্রায়ই লাভ: ট্রেসিং নেই, বিরতি নেই, আর এক্সিটে অপারেটিং সিস্টেম সব ফিরিয়ে নেয়। দীর্ঘকাল চলা প্রোগ্রামের জন্য সাবধানে মুক্ত না করলে এটি লিক।

`free()` pointer আর বিল্ট-ইন কন্টেইনারে কাজ করে। এটি `unsafe` ব্লকের জিনিস - বাইরে কল করলে কম্পাইলার সতর্ক করে:

```bash
v -gc none main.v
```

### Autofree

`-autofree`-এ কম্পাইলার মানের আয়ু শেষ হলে `free` কল বসায়, ফলে কম অবজেক্ট কালেক্টর পর্যন্ত পৌঁছায়:

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data
}

fn main() {
    result := build(4)
    println(result)
}

// v -autofree main.v
```
```output
[0, 1, 2, 3]
```

কম্পাইলার যা মৃত প্রমাণ করতে পারে তা মুক্ত করে বাকিটা GC-র জন্য রাখে, তাই autofree কালেক্টর সরানো কোনো সুইচ নয় - এটি পরিপূরক। এটি এখনো কাজ-চলমান হিসেবে চিহ্নিত; ডিফল্ট কালেক্টরই নিরাপদ পছন্দ। `-manualfree` বসানো free বন্ধ করে, প্রতি বিল্ডে বা `@[manualfree]` দিয়ে প্রতি ফাংশনে।

### Arena allocation: `-prealloc`

`-prealloc` বড় arena থেকে বরাদ্দ করে আর সেগুলো একসাথে মুক্ত করে। এটি স্বল্পস্থায়ী, সিঙ্গেল-থ্রেডেড, ব্যাচ-ধরনের প্রোগ্রামের জন্য - `-gc none`-এর মতো একই জায়গা, ম্যানুয়াল free ছাড়া:

```v
fn main() {
    $if prealloc {
        println('arena allocation')
    } $else {
        println('default allocation')
    }
}
```
```output
default allocation
```

`v -prealloc run main.v` প্রিন্ট করে `arena allocation`। `$if prealloc` শর্ত লাইব্রেরি কোডকে মোডের সাথে খাপ খাইতে দেয়।

প্রোগ্রামের ভিতরে স্কোপড arena-র জন্য `arena` module import করুন। থ্রেডে arena push করা থাকলে সেই থ্রেডের বরাদ্দ সেখান থেকেই আসে আর একসাথে মুক্তি পায়:

```v
import arena

fn main() {
    mut a := arena.new()
    mut results := []string{}
    for i in 0 .. 3 {
        a.push()
        s := 'iteration ${i}: ' + 'x'.repeat(i)
        a.pop()
        results << s.clone()
        a.reset()
    }
    a.free()
    println(results)
}
```
```output
['iteration 0: ', 'iteration 1: x', 'iteration 2: xx']
```

`reset()` তার মেমোরি পুনরায় ব্যবহারের আগে `clone()` প্রতিটি ফলাফল arena থেকে বাইরে কপি করে। `-gc none` দিয়ে বানানো দীর্ঘকাল চলা প্রোগ্রামে arena মেমোরি সীমিত রাখে।

## আরও গভীরে

### VGC: V-এর নিজের কালেক্টর

V নিজের কালেক্টরও দেয়, V-তে লেখা: `-gc vgc`। এটি concurrent tri-color mark-and-sweep কালেক্টর, সমান্তরাল marking আর size-class allocation সহ, আর যেহেতু এটি V কোড প্লাস একটি ছোট প্ল্যাটফর্ম হেডার, তাই ক্রস-কম্পাইল করার সময়ও কাজ করে। এটি স্পষ্টভাবে বেছে নিতে হয়:

```v
fn main() {
    $if vgc ? {
        println('using VGC')
    } $else {
        println('using another mode')
    }
}
```
```output
using another mode
```

Boehm এখনো ডিফল্ট; `-gc vgc` ঐচ্ছিক। পাওয়া মোডগুলো রেফারেন্সে তালিকাভুক্ত।

### Ownership checking: `-ownership`

V-তে Rust-অনুপ্রাণিত ঐচ্ছিক ownership সিস্টেম আছে, যা কম্পাইল টাইমে use-after-move ধরে। এটি ডিফল্টে বন্ধ আর `-ownership` দিয়ে চালু হয়। এটি মালিকানাধীন মান অনুসরণ করে - `.to_owned()` বা `.clone()` দিয়ে তৈরি স্ট্রিং, আর মালিকানা-ফিল্ডসহ aggregate - আর সরানোর পর ব্যবহার প্রত্যাখ্যান করে:

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

মালিকানাধীন মান অ্যাসাইন করলে তা সরানো হয়; ফাংশনে মান হিসেবে পাঠালেও সরানো হয়। `.clone()` বদলে স্বাধীন কপি বানায়, আর `&` সরানো ছাড়াই ধার নেয়:

```v
fn length(s &string) int {
    return s.len
}

fn main() {
    s := 'hello'
    n := length(&s)
    println(n)
    println(s)
}
```
```output
5
hello
```

Ownership মোড একটি `ownership` কম্পাইল-টাইম ফ্ল্যাগ সংজ্ঞায়িত করে, তাই কোড খাপ খাইতে পারে:

```v
fn main() {
    $if ownership ? {
        println('ownership checking on')
    } $else {
        println('ownership checking off')
    }
}
```
```output
ownership checking off
```

এটি একটি চেকার, কালেক্টরের বিকল্প নয়: প্রোগ্রাম `-ownership` আর যেকোনো GC মোড দিয়ে বিল্ড করা যায়। আগে থেকে কাজ করা প্রোগ্রামে চালান, আর যা রিপোর্ট করে ঠিক করুন - বা বন্ধ রাখুন, যা বেশিরভাগ প্রোগ্রাম করে।

### Struct লেআউট: `sizeof`, packing আর heap placement

`sizeof` আর `__offsetof` প্রকাশ করে টাইপ সম্পর্কে কম্পাইলার কী ঠিক করেছে:

```v
struct Mixed {
    a u8
    b int
    c f64
}

fn main() {
    println(sizeof(int))
    println(sizeof(u8))
    println(sizeof(bool))
    println(sizeof(f64))
    println(sizeof(string))
    println(sizeof([]int))
    println(sizeof(Mixed))
    println(__offsetof(Mixed, a))
    println(__offsetof(Mixed, b))
    println(__offsetof(Mixed, c))
}
```
```output
8
1
1
8
24
48
24
0
8
16
```

এই সংখ্যাগুলো 64-বিট বিল্ডের জন্য। Struct প্যাড করা হয় যাতে প্রতিটি ফিল্ড সারিবদ্ধ offset-এ শুরু হয় - এজন্যই `Mixed` তার ফিল্ডগুলোর যোগফলের চেয়ে বড়। আকার গতির চেয়ে গুরুত্বপূর্ণ হলে `@[packed]` প্যাডিং সরায়:

```v
@[packed]
struct Packed {
    a u8
    b int
}

struct Normal {
    a u8
    b int
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Normal))
}
```
```output
9
16
```

`@[heap]` উল্টো দিক: কম্পাইলারকে struct সবসময় হিপে রাখতে বলে, যা তখন গুরুত্বপূর্ণ যখন তার রেফারেন্স তৈরি করা ফাংশনের চেয়ে বেশি বাঁচতে হবে:

```v
@[heap]
struct Node {
mut:
    value int
}

fn make_node(value int) &Node {
    return &Node{value: value}
}

fn main() {
    node := make_node(7)
    println(node.value)
}
```
```output
7
```

### Struct of arrays: `@[soa]`

ফিল্ডে ফিল্ডে স্ক্যান করা ডেটার জন্য - particle, entity, টেবিলের কলাম - struct-এর অ্যারে ক্যাশ নষ্ট করে: প্রতিটি এলিমেন্ট তার সব ফিল্ড টেনে নেয়। `@[soa]` C backend-কে struct-এর জন্য সঙ্গী struct-of-arrays টাইপ জেনারেট করায়: প্রতি ফিল্ডে একটি অ্যারে, সাথে `len` আর `cap`, `_new`, `_push`, `_get`, `_free` আর সংশ্লিষ্ট helper। সঙ্গীটি C-স্তরের টাইপ, তাই C ইন্টরপ দিয়ে পৌঁছাতে হয়:

```v
@[soa]
struct Particle {
    id   int
    name string
}

@[typedef]
struct C.Particle_SOA {
    len  int
    cap  int
    id   &int
    name &string
}

fn C.Particle_SOA_new(int, int) C.Particle_SOA
fn C.Particle_SOA_push(&C.Particle_SOA, Particle)
fn C.Particle_SOA_get(C.Particle_SOA, int) Particle
fn C.Particle_SOA_free(&C.Particle_SOA)

fn main() {
    mut soa := C.Particle_SOA_new(0, 2)
    for i in 0 .. 5 {
        C.Particle_SOA_push(&soa, Particle{id: i * 10, name: 'p' + i.str()})
    }
    last := C.Particle_SOA_get(soa, 4)
    println('${soa.len}:${soa.cap}:${last.id}:${last.name}')
    C.Particle_SOA_free(&soa)
    println('${soa.len}:${soa.cap}')
}
```
```output
5:8:40:p4
0:0
```

প্রতিটি `id` হাঁটলে শুধু `id` অ্যারেই হাত পড়ে - লেআউটের মূল কথাই এটিই।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `byte` ব্যবহার | `byte(65)` হল `unknown function: byte` | `u8` ব্যবহার করুন; `sizeof(u8) == 1` |
| দীর্ঘকাল চলা প্রোগ্রামে `-gc none` | মেমোরি সীমাহীন বাড়ে | কালেক্টর রাখুন, `-autofree` ব্যবহার করুন, বা ম্যানুয়ালি মুক্ত করুন |
| সার্ভারে `-prealloc` | Arena একসাথে মুক্ত হয়, প্রতি রিকোয়েস্টে নয় | কালেক্টর বা `arena` স্কোপড arena ব্যবহার করুন |
| `-ownership`-এ একই owned স্ট্রিং দুইবার পাঠানো | কম্পাইল এরর: use of moved value | `.clone()` করুন বা `&s` পাঠান |
| `free()`-এর পরে মান ব্যবহার | অনির্ধারিত আচরণ - মেমোরি পুনরায় ব্যবহৃত হতে পারে | শুধু যা আর ব্যবহার করেন না তা মুক্ত করুন |
| `[]int` অ্যাসাইনমেন্ট কপি করবে ভাবা | দুটি নামই বাফার ভাগ করে | `.clone()` কল করুন |
| ঠিকানা স্থিতিশীল ভেবে প্রিন্ট করা | রান আর বিল্ডের মাঝে বদলায় | প্রিন্ট করা ঠিকানা কখনো তুলনা করবেন না |

## রেফারেন্স

### কালেক্টর আর মেমোরি ফ্ল্যাগ

| ফ্ল্যাগ | প্রভাব |
|---|---|
| (ডিফল্ট) / `-gc boehm` | Boehm কনসার্ভেটিভ কালেক্টর |
| `-gc boehm_full`, `-gc boehm_incr` | পূর্ণ / ইনক্রিমেন্টাল-জেনারেশনাল সংগ্রহ |
| `-gc boehm_full_opt`, `-gc boehm_incr_opt` | ওই দুটির অপ্টিমাইজড রূপ |
| `-gc boehm_leak` | `gc_check_leaks()`-এর জন্য লিক-ডিটেকশন মোড |
| `-gc none` | কালেক্টর নেই; ম্যানুয়ালি মুক্ত করুন বা OS পরিষ্কার করুক |
| `-gc vgc` | V-এর নিজের concurrent mark-and-sweep কালেক্টর |
| `-autofree` | মান মরে যেখানে free বসায় |
| `-manualfree` | সেগুলো বসায় না |
| `-prealloc` | স্বল্পস্থায়ী ব্যাচ প্রোগ্রামের জন্য arena allocation |
| `-ownership` | কম্পাইল-টাইম move/borrow চেকিং |
| `-race` | রেস ডিটেক্টর; কোনো GC আর `-prealloc` ব্যবহার করে না |

### Allocation attribute

| Attribute | প্রভাব |
|---|---|
| `@[heap]` | struct সবসময় হিপে রাখে |
| `@[packed]` | ফিল্ডের মাঝের প্যাডিং সরায় |
| `@[soa]` | struct-of-arrays সঙ্গী টাইপ জেনারেট করে |

### রানটাইম ফাংশন

| ফাংশন | অর্থ |
|---|---|
| `gc_collect()` | এখনই একটি সংগ্রহ চালায় (কালেক্টর থাকলে) |
| `gc_heap_usage()` | `GCHeapUsage{heap_size, free_bytes, total_bytes, unmapped_bytes, bytes_since_gc}` |
| `gc_memory_use()` | এখন ব্যবহৃত বরাদ্দ ব্লকের বাইট |
| `gc_check_leaks()` | `-gc boehm_leak`-এ লিক রিপোর্ট করে; নয়তো কিছুই না |
| `free(ptr)` | pointer মুক্ত করে (`unsafe`-এ) |
| `container.free()` | অ্যারে, ম্যাপ বা স্ট্রিং মুক্ত করে (`unsafe`-এ) |

### কম্পাইল-টাইম শর্ত

| শর্ত | সত্য যখন |
|---|---|
| `prealloc` | `-prealloc` দিয়ে বিল্ড |
| `autofree` | `-autofree` দিয়ে বিল্ড |
| `ownership ?` | `-ownership` দিয়ে বিল্ড |
| `gcboehm` | Boehm ব্যবহার |
| `vgc ?` | VGC ব্যবহার |

## অনুশীলনী

1. Heap-usage উদাহরণটি ডিফল্ট GC আর `-gc none` দিয়ে চালান, আর প্রতিটি বুলিয়ান ব্যাখ্যা করুন।
2. স্ট্রিং ফিল্ডওয়ালা একটি struct লিখুন, `-ownership`-এ তা দুবার মান হিসেবে ফাংশনে পাঠান, এরর পড়ুন, তারপর `&` প্যারামিটার দিয়ে ঠিক করুন।
3. `u8` আর একটি `int` ধরে রাখা struct-এ `@[packed]` যোগ করুন, আর এটি সহ ও ছাড়া `sizeof` তুলনা করুন।

## পরবর্তী

[অধ্যায় 19: টুলিং](ch19-tooling.md)
