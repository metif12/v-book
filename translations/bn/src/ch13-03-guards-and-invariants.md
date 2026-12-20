# গার্ড ও ইনভ্যারিয়েন্ট

`$if` কম্পাইলের সময় চলে, আর `$compile_error` লঙ্ঘিত শর্তকে বিল্ড ব্যর্থতায় বদলায় - জেনেরিক কোডে চুক্তির সরল রূপ:

```v
fn describe[T]() string {
	$if T is int {
		return 'integer'
	} $else $if T is string {
		return 'string'
	} $else {
		$compile_error('describe supports only int and string')
		return ''
	}
}

fn main() {
	println(describe[int]())
	println(describe[string]())
}
```
```output
integer
string
```

## assert দিয়ে invariant

`assert` এমন invariant বলে যা যেখানে লেখা সেখানে সত্য হতে হবে। এটি রান টাইমে যাচাই হয় (এবং `-prod` বিল্ডে সরানো হয়), তাই এটি সীমানায় বাগ ডকুমেন্ট করে ও ধরে - invariant প্রমাণ করে না।

```v
fn average(xs []int) int {
	assert xs.len > 0
	mut total := 0
	for x in xs {
		total += x
	}
	return total / xs.len
}

fn main() {
	println(average([2, 4, 6]))
}
```
```output
4
```

## Ownership checking

`v -ownership` ঐচ্ছিক স্ট্যাটিক বিশ্লেষণ যা মান সরানোর পরে ব্যবহার প্রত্যাখ্যান করে - কম্পাইল টাইমে ধরা use-after-free:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

মোডগুলোর জন্য [গার্বেজ কালেকশন](ch04-02-garbage-collection.md) দেখুন।
