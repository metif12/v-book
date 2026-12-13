# কমেন্ট

কোড একবার নিজেকে ব্যাখ্যা করে, যিনি লিখছেন তার কাছে। কমেন্ট পরে আবার ব্যাখ্যা করে, যিনি ঠান্ডা মাথায় পড়ছেন তার কাছে। V-এর কমেন্ট সিনট্যাক্স ন্যূনতম, আর নিচের রীতি-নীতিগুলোই স্ট্যান্ডার্ড লাইব্রেরি অনুসরণ করে।

## লাইন কমেন্ট

`//` এমন একটি কমেন্ট শুরু করে যা লাইনের শেষ পর্যন্ত চলে:

```v
fn main() {
	// The discount applies to orders over the threshold.
	threshold := 100
	order := 120
	if order > threshold {
		println('Discount applies')
	}
}
```
```output
Discount applies
```

V-তে ব্লক কমেন্ট নেই। যে কমেন্ট চার লাইন লম্বা হবে সেটি ইশারা দেয় কোডটির নাম বদলানো দরকার, বা ব্যাখ্যাটি README-তে থাকা উচিত।

## ডকুমেন্টেশন কমেন্ট

একটি ঘোষণার ঠিক উপরে রাখা `//` কমেন্ট হল তার ডকুমেন্টেশন। `v doc` আর `v missdoc` এটি পড়ে, আর এডিটর হোভারে যেটি দেখায় সেটিই এটি:

```v
// norm returns the Euclidean length of a point.
fn norm(x f64, y f64) f64 {
	return (x * x + y * y) ** 0.5
}

fn main() {
	println(norm(3, 4))
	assert norm(3, 4) == 5.0
}
```
```output
5.0
```

ডক কমেন্ট শুরু হয় যে জিনিসের ডকুমেন্টেশন করছে তার নাম দিয়ে, তৃতীয় পুরুষ বর্তমান কালে: "returns", "Return" নয়। এরা বলে কলার কী পায়, ফাংশনের ভেতরে কীভাবে কাজ করে তা নয়।

একটি module-এর একটি ডকুমেন্টেশন কমেন্ট থাকে, ফাইলের উপরে, `module` লাইনের পরে:

```v
// Package shapes is this chapter's example, and it computes areas.
module main

// area returns the area of a circle of radius r.
fn area(r f64) f64 {
	return 3.14159 * r * r
}

fn main() {
	println('${area(2):.2f}')
}
```
```output
12.57
```

module কমেন্টটি `module` লাইনের আর প্রথম ঘোষণার মাঝে বসে, আর কোনো একটি ফাংশনের বদলে পুরো module-কে বর্ণনা করে।

> **নোট**
> `module main` ফাইলে `fn main`-এর উপরের ডক কমেন্টটি হল প্রোগ্রামের নিজের বর্ণনা, তাই এটি এক বাক্যেই রাখুন।

## অসম্পূর্ণ কাজ চিহ্নিত করা

`TODO` বা `FIXME` কমেন্ট পরের পাঠকের জন্য একটি নোট, আর এডিটর তা আন্ডারলাইন করে:

```v
fn main() {
	// TODO: move this constant into the config module.
	limit := 50
	// FIXME: overflow for very large batches.
	mut total := 0
	for i in 1 .. limit {
		total += i
	}
	println(total)
}
```
```output
1225
```

সেগুলো যে লাইন বর্ণনা করে তার পাশে রাখুন, আর একটি কারণ দিন — "TODO: support negative widths (#42)" একটি কাজ, "TODO" একটি সাজসজ্জা।

## যে কমেন্ট নিজের জায়গা অর্জন করে

কাজের কমেন্ট বলে কেন, কারণ কোড আগেই বলে দেয় কী:

```v
fn main() {
	// A retry delay that grows with the attempt keeps the service from
	// hammering a dependency that is already struggling.
	for attempt in 1 .. 5 {
		delay_ms := 100 * (1 << (attempt - 1))
		println('attempt ${attempt} waits ${delay_ms} ms')
	}
}
```
```output
attempt 1 waits 100 ms
attempt 2 waits 200 ms
attempt 3 waits 400 ms
attempt 4 waits 800 ms
```

পরের পাঠক দেখতে পান যে বিলম্ব প্রতিবার দ্বিগুণ হয়। তিনি দেখতে পান না যে এটি ইচ্ছাকৃত।

## অনুশীলনী

1. কোড আবার বলে দেয় এমন একটি কমেন্ট (`i++ // increment i`) নিয়ে মুছুন। কোড আবার বলে এমন কিছু না থাকা পর্যন্ত পুনরাবৃত্তি করুন।
2. আগে লেখা একটি ফাংশনের জন্য `v doc` যে স্টাইলে আশা করে সেভাবে একটি ডক কমেন্ট লিখুন।
3. আপনার নিজের একটি module-এ `v doc` চালান আর যাচাই করুন প্রতিটি এক্সপোর্ট করা ঘোষণার কমেন্ট আছে কি না।
