# Guards and Invariants

`$if` कंपाइल होते समय चलता है, और `$compile_error` टूटी शर्त को
बिल्ड फ़ेलियर बना देता है - जेनरिक कोड पर कॉन्ट्रैक्ट का एक सरल रूप:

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

## assert के साथ इनवेरिएंट

`assert` एक इनवेरिएंट बताता है जो जहाँ लिखा है वहाँ पूरा होना चाहिए। यह रन टाइम पर
जाँचा जाता है (और `-prod` बिल्ड्स में हटा दिया जाता है), इसलिए यह डॉक्युमेंट करता है और सीमाओं पर बग पकड़ता है - यह इनवेरिएंट साबित नहीं करता।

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

## ओनरशिप जाँच

`v -ownership` एक ऑप्ट-इन स्टैटिक एनालिसिस है जो किसी वैल्यू के मूव हो जाने के बाद उसके
इस्तेमाल को रद्द करता है - use-after-free जो कंपाइल टाइम पर पकड़ा गया:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

मोड्स के लिए [गार्बेज कलेक्शन](ch04-02-garbage-collection.md) देखें।
