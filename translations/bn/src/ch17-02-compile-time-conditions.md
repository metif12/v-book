# Compile-time Conditions

`$if` হল এমন `if` যা কম্পাইলার মূল্যায়ন করে সরিয়ে দেয়। যে শাখা মিথ্যা তা একেবারেই কম্পাইল হয় না, তাই সেখানে এমন কোডও থাকতে পারে যা শুধু অন্য প্ল্যাটফর্মে বিদ্যমান।

```v
fn main() {
    $if debug {
        println('debug build')
    } $else {
        println('release build')
    }
    $if custom ? {
        println('custom flag set')
    } $else {
        println('no custom flag')
    }
}
```
```output
release build
no custom flag
```

`debug` হল `v -g`-এর সেট করা ফ্ল্যাগ। `custom ?` আপনার নিজের ফ্ল্যাগ: `?` মানে "`-d custom` দেওয়া হয়েছিল কি?", তাই `v -d custom run main.v` সেই শাখা উল্টে দেয়। একই রূপ বিল্ট-ইন ফ্ল্যাগেও কাজ করে - `$if windows`, `$if x64`, `$if prealloc`, `$if ownership` - আর সম্পূর্ণ তালিকা রেফারেন্স অংশে।
