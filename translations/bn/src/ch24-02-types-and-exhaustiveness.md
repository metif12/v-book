# Types and Exhaustiveness

একটি enum আর `match` মিসিং কেসকে কম্পাইল এরর বানায়:

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

চতুর্থ ভ্যারিয়েন্ট যোগ করুন, ফাংশনটি কম্পাইল হওয়া বন্ধ করবে যতক্ষণ প্রতিটি `match` তা না সামলায়। এটি গঠন দিয়ে প্রমাণ: কম্পাইলার অসম্পূর্ণ প্রোগ্রাম প্রত্যাখ্যান করে।

## Null-এর বদলে option

টাইপ সিস্টেম মিসিং কেস সামলাতে বাধ্য করে:

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

`none` মানে কী তা ঠিক না করে মানটি ব্যবহারের কোনো উপায় নেই।
