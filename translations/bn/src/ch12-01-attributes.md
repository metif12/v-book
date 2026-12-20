# অ্যাট্রিবিউট

Attribute হল `@[...]`-এ লেখা কম্পাইলারের নির্দেশ, ঘোষণার ঠিক আগে। এটি শুধু সেই ঘোষণায় প্রযোজ্য, আর `;` দিয়ে কয়েকটি জোড়া লাগানো যায়।

`@[deprecated]` কোনো আইটেমকে পুরনো চিহ্নিত করে। যেখানেই এখনো ব্যবহার হয় সেখানে কম্পাইলার ওয়ার্নিং দেয়, আর আর্গুমেন্ট কারণ যোগ করে:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

ওয়ার্নিংগুলো stderr-এ কম্পাইল-টাইম বার্তা - প্রোগ্রাম তবুও চলে।

`@[inline]` C কম্পাইলারকে ছোট ফাংশন তার কল-জায়গায় পেস্ট করতে বলে, কলের overhead সরিয়ে বড় বাইনারির বিনিময়ে:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` ফাংশনকে বিপজ্জনক কাজ করা হিসেবে চিহ্নিত করে। `unsafe` ব্লকের ভিতরে না কল করলে কলারদের সতর্ক করা হয়:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```
## বিল্ডের উপর নির্ভর করা attribute

`@[if condition]` শর্ত সত্য হলে তবেই ঘোষণা কম্পাইল করে, এভাবেই debug-only helper ডিবাগ বিল্ডে থাকে আর রিলিজ বিল্ডে মিলিয়ে যায়:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

শুধু রিটার্ন মানহীন ফাংশন `@[if]` বহন করতে পারে, কারণ কলার এমন মান ব্যবহার করতে পারে না যা হয়তো নেই।

