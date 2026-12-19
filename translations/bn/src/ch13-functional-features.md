# অধ্যায় 13: ফাংশনাল ফিচার

V ফাংশনাল ভাষা নয়, কিন্তু কোড ছোট করে দেওয়া অংশগুলো ধার করে: ফাংশন মান,
সেগুলো অন্য ফাংশনে পাঠানো যায়, আর যেখানে লেখা হয়েছিল সেই স্কোপের ভেরিয়েবল
সাথে বহন করতে পারে।

## In this chapter

- [Functions as Values](ch13-01-functions-as-values.md)
- [Closures](ch13-02-closures.md)
- [Array Methods and Sorting](ch13-03-array-methods-and-sorting.md)
- [Function Types](ch13-04-function-types.md)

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
