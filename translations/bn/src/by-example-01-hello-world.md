# হ্যালো, ওয়ার্ল্ড!

প্রতিটি V প্রোগ্রাম কোথাও না কোথাও শুরু হয়। এই পৃষ্ঠাটি পুরো আচার-অনুষ্ঠানটাই উদাহরণে দেখায় - গদ্যের জন্য [হ্যালো, ওয়ার্ল্ড!](ch01-02-hello-world.md) দেখুন।

## সবচেয়ে ছোট প্রোগ্রাম

```v
fn main() {
	println('Hello, World!')
}
```
```output
Hello, World!
```

`main` হল এন্ট্রি পয়েন্ট, আর `println` স্ট্যান্ডার্ড আউটপুটে একটি লাইন লেখে।

## লাইনের ভেতরের মান

স্ট্রিং ইন্টারপোলেশন সিঙ্গেল কোটের ভেতরে `${...}` ব্যবহার করে:

```v
fn main() {
	name := 'V'
	println('Hello, ${name}!')
	println('2 + 3 = ${2 + 3}')
}
```
```output
Hello, V!
2 + 3 = 5
```

## কমেন্ট

```v
// A comment on its own line.
fn main() {
	/* A block comment
	   can span lines. */
	println('still runs') // and one at the end of a line
}
```
```output
still runs
```

## স্টেটমেন্ট ক্রমে চলে

ব্রেস স্টেটমেন্টগুলো দলবদ্ধ করে, সেমিকোলন নেই, আর `main` সেগুলো উপর থেকে নিচে চালায়:

```v
fn main() {
	println('first')
	println('second')
}
```
```output
first
second
```

## পরবর্তী

[ভেরিয়েবল এবং টাইপ](by-example-02-variables-and-types.md) দিয়ে এগিয়ে যান, বা পুরো গল্পের জন্য [অধ্যায় 1: শুরু করা](ch01-getting-started.md) পড়ুন।
