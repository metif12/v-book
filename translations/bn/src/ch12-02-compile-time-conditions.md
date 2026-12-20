# কম্পাইল-টাইম শর্ত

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
## জেনেরিক কোডে `$if`

জেনেরিক ফাংশনের ভিতরে টাইপ প্যারামিটার `T` কম্পাইল টাইমে জানা, তাই `$if T is ...` একটি ফাংশনকে প্রতি টাইপে আলাদা বডি দিতে দেয় - কোনো interface নেই, কোনো রান-টাইম টাইপ চেক নেই:

```v
fn describe[T](value T) string {
    $if T is int {
        return 'int: ${value}'
    } $else $if T is string {
        return 'string: ${value}'
    } $else {
        return 'other: ${value}'
    }
}

fn main() {
    println(describe(42))
    println(describe('hi'))
    println(describe(1.5))
}
```
```output
int: 42
string: hi
other: 1.5
```

## `$d` দিয়ে `-d` মান পড়া

`-d` ফ্ল্যাগ একটি মান বহন করতে পারে, আর `$d('name', default)` তা কম্পাইল টাইমে পড়ে। টাইপ ডিফল্ট অনুসরণ করে:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` প্রিন্ট করে `level = 3`; ফ্ল্যাগ ছাড়া ডিফল্ট ব্যবহৃত হয়।

