# The Build and the Assertion

একক সবচেয়ে বড় লাভ সাধারণত রিলিজ বিল্ড:

```bash
v -prod -o bench bench.v
```

দ্বিতীয়, ছোট নব হল গার্বেজ কালেক্টর, `-gc` দিয়ে বেছে নেওয়া। ডিফল্ট Boehm তার স্ট্যান্ডার্ড মোডে; `v help build-c` রূপগুলো তালিকাভুক্ত করে:

| মোড | Help যা বলে |
|---|---|
| (ডিফল্ট) `-gc boehm` | ডিফল্ট গার্বেজ কালেক্টর |
| `-gc boehm_full` / `boehm_full_opt` | পূর্ণ সংগ্রহ, ঐচ্ছিকভাবে অপ্টিমাইজড |
| `-gc boehm_incr` / `boehm_incr_opt` | ইনক্রিমেন্টাল/জেনারেশনাল, ঐচ্ছিকভাবে অপ্টিমাইজড |
| `-gc boehm_leak` | লিক ডিটেকশন মোড, ডিবাগিংয়ের জন্য |
| `-gc none` | একেবারেই গার্বেজ কালেক্টর নেই |

কোডের একটি লাইনও না ছুঁয়ে, সেই ক্রমে թվগুলো তুলনা করুন:

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

## একটি assertion রাখুন

যে বেঞ্চমার্ক দ্রুত ভুল উত্তর হিসাব করে তা মূল্যহীন। দুটি ইমপ্লিমেন্টেশন তুলনা করা প্রতিটি উদাহরণ `assert` দিয়ে শেষ হয়:

```v
import strings

fn main() {
	mut slow := ''
	mut fast := strings.new_builder(64)
	for i in 0 .. 100 {
		slow += '${i},'
		fast.write_string('${i},')
	}
	assert slow == fast.str()
	println('both produce ${slow.len} chars')
}
```
```output
both produce 290 chars
```
