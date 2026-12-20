# মেমরি স্ট্র্যাটেজি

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

## Autofree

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

## Arena allocation: `-prealloc`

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
