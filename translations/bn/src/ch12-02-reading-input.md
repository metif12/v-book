# Reading Input

### ধাপ ১: আর্গুমেন্ট পড়া

`os.args` প্রসেসের আর্গুমেন্ট তালিকা। ইনডেক্স `0` হল এক্সিকিউটেবল নিজে, তাই ব্যবহারকারীর আর্গুমেন্ট শুরু হয় `1` থেকে:

```v
import os

fn main() {
	if os.args.len < 2 {
		println('usage: wordcount <file>')
		return
	}
	println('counting ${os.args[1]}')
}
```
```output
usage: wordcount <file>
```

আর্গুমেন্ট ছাড়া চালালে usage লাইন পাবেন। `wordcount notes.txt` হিসেবে চালালে `os.args[1]` হল `notes.txt`।

### ধাপ ২: একটি ফাইল পড়া

`os.read_file` একটি `!string` ফেরত দেয়: হয় ফাইলের বিষয়বস্তু নয়তো এরর। Result সামলাতেই হবে - এরর উপেক্ষা করা কল V কম্পাইল করতে অস্বীকার করে:

```v
import os

fn main() {
	path := 'sample.txt'
	os.write_file(path, 'the quick brown fox\njumps over the lazy dog\n') or { panic(err) }
	text := os.read_file(path) or { panic(err) }
	println(text)
}
```
```output
the quick brown fox
jumps over the lazy dog
```

`or { ... }` ব্লক শুধু ব্যর্থতায় চলে, আর এর ভিতরে `err` হল এরর মান। `panic(err)` প্রোগ্রাম থামিয়ে বার্তা প্রিন্ট করে; আসল CLI বদলে বন্ধুত্বপূর্ণ একটি লাইন প্রিন্ট করে বেরিয়ে যায়, যা ধাপ ৫ করে।
