# एक्सरसाइज़

हर एक्सरसाइज़ उस अध्याय का नाम बताती है जिसकी वह है। समाधान पढ़ने से पहले समस्या आज़माएँ — समाधान उसी तरह लिखा है जैसे उस अध्याय में लिखा जाता, और दोनों की तुलना करना ही मकसद है।

## शुरुआत करना

**1. मोड़ के साथ Hello.** एक प्रोग्राम लिखें जो पहला कमांड-लाइन आर्ग्युमेंट प्रिंट करे, या जब कोई न हो तो `hello`। *(अध्याय 1)*

```v
import os

fn main() {
	name := if os.args.len > 1 { os.args[1] } else { 'hello' }
	println(name)
	assert name in ['hello', 'world']
}
```
```output
hello
```

**2. एक rectangle.** `w` और `h` वाला एक `Rect` struct लिखें, और मेथड्स `area() int` तथा `is_square() bool`। *(अध्याय 5)*

```v
struct Rect {
	w int
	h int
}

fn (r Rect) area() int {
	return r.w * r.h
}

fn (r Rect) is_square() bool {
	return r.w == r.h
}

fn main() {
	square := Rect{
		w: 3
		h: 3
	}
	wide := Rect{
		w: 4
		h: 2
	}
	assert square.is_square()
	assert !wide.is_square()
	assert wide.area() == 8
}
```

## सामान्य अवधारणाएँ

**3. FizzBuzz, एक बार.** 1 से 15 तक नंबर प्रिंट करें, 3 के गुणजों को `fizz`, 5 के गुणजों को `buzz`, और दोनों के गुणजों को `fizzbuzz` से बदलें। *(अध्याय 3)*

```v
fn main() {
	mut out := []string{}
	for i in 1 .. 16 {
		out << if i % 15 == 0 {
			'fizzbuzz'
		} else if i % 3 == 0 {
			'fizz'
		} else if i % 5 == 0 {
			'buzz'
		} else {
			i.str()
		}
	}
	println(out.join(' '))
	assert out[2] == 'fizz'
	assert out[14] == 'fizzbuzz'
}
```
```output
1 2 fizz 4 buzz fizz 7 8 fizz buzz 11 fizz 13 14 fizzbuzz
```

**4. शब्द गिनें.** एक फ़ंक्शन लिखें जो वाक्य ले और केस अनदेखा करते हुए शब्द से गिनती तक का मैप लौटाए। *(अध्याय 8)*

```v
import strings

fn word_counts(sentence string) map[string]int {
	mut counts := map[string]int{}
	for word in sentence.split(' ') {
		key := word.trim_string_right('!').to_lower()
		if key != '' {
			counts[key]++
		}
	}
	return counts
}

fn main() {
	counts := word_counts('The cat the Cat!')
	assert counts['the'] == 2
	assert counts['cat'] == 2
	assert counts.len == 2
}
```

## मेमोरी

**9. कॉपी या साझा?** चलाने से पहले हर लाइन का अनुमान लगाएँ: क्या कॉपी बदलने से मूल बदलता है? *(अध्याय 4)*

```v
struct Point {
mut:
	x int
}

fn main() {
	p := Point{x: 1}
	mut q := p
	q.x = 2
	println('${p.x} ${q.x}')
	mut arr := [1, 2]
	mut other := arr
	other[0] = 99
	println(arr)
	println(other)
}
```
```output
1 2
[99, 2]
[99, 2]
```

Struct एक वैल्यू है: `q` एक कॉपी है। ऐरे वेरिएबल साझा डेटा की ओर इशारा करने वाला हेडर है: `other[0] = 99` `arr` से भी दिखता है।

## मॉड्यूल और टाइप्स

**5. एक ट्रैफ़िक लाइट.** ट्रैफ़िक लाइट को enum के रूप में मॉडल करें, जिसमें अगली स्थिति लौटाने वाला मेथड हो, और एक मेथड जो बताए कि पार करना सुरक्षित है या नहीं। *(अध्याय 6)*

```v
enum Light {
	red
	green
	amber
}

fn (l Light) next() Light {
	return match l {
		.red   { .green }
		.green { .amber }
		.amber { .red }
	}
}

fn (l Light) safe() bool {
	return l == .green
}

fn main() {
	mut l := Light.red
	assert !l.safe()
	l = l.next()
	assert l.safe()
	assert l.next() == .amber
}
```

**6. एक जुड़ा option.** एक `?int` फ़ंक्शन लिखें जो गैर-संख्यात्मक स्ट्रिंग के लिए `none` लौटाए, और उसे डिफ़ॉल्ट के साथ कॉल करें। *(अध्याय 9)*

```v
fn parse(text string) ?int {
	if text.len == 0 {
		return none
	}
	for c in text {
		if c < `0` || c > `9` {
			return none
		}
	}
	return text.int()
}

fn main() {
	ok := parse('42') or { -1 }
	bad := parse('4x') or { -1 }
	empty := parse('') or { -1 }
	println('${ok} ${bad} ${empty}')
	assert ok == 42
	assert bad == -1
	assert empty == -1
}
```
```output
42 -1 -1
```

**10. एक जेनरिक stack.** `Stack[T]` लिखें जिसमें `push(item T)` और `pop() ?T` हों, फिर उसे `int` और `string` के लिए इस्तेमाल करें। *(अध्याय 10)*

```v
struct Stack[T] {
mut:
	items []T
}

fn (mut s Stack[T]) push(item T) {
	s.items << item
}

fn (mut s Stack[T]) pop() ?T {
	if s.items.len == 0 {
		return none
	}
	last := s.items[s.items.len - 1]
	s.items = s.items[..s.items.len - 1]
	return last
}

fn main() {
	mut ints := Stack[int]{}
	ints.push(1)
	ints.push(2)
	println(ints.pop() or { -1 })
	println(ints.pop() or { -1 })
	println(ints.pop() or { -1 })
	mut words := Stack[string]{}
	words.push('V')
	println(words.pop() or { '' })
}
```
```output
2
1
-1
V
```

`pop` `?T` लौटाता है, इसलिए खाली stack `none` है - और कॉल साइट का `or` ब्लॉक तय करता है कि इसका क्या मतलब है।

**11. कंपाइल टाइम पर फ़ील्ड नाम।** एक जेनरिक फ़ंक्शन लिखें जो `$for` इस्तेमाल करके struct की फ़ील्ड्स के नाम लौटाए। *(अध्याय 12)*

```v
struct User {
	name string
	age  int
	seen bool
}

fn field_names[T]() []string {
	mut names := []string{}
	$for field in T.fields {
		names << field.name
	}
	return names
}

fn main() {
	println(field_names[User]())
}
```
```output
['name', 'age', 'seen']
```

`$for` कंपाइल होते समय चलता है, हर फ़ील्ड के लिए एक बार, और चलते प्रोग्राम से गायब हो जाता है।

## कॉनकरेंसी

**7. समांतर योग।** ऐरे के दो आधों को अलग थ्रेड्स पर जोड़ें, फिर नतीजे एक चैनल से मिलाएँ। *(अध्याय 14)*

```v
fn sum(part []int, ch chan int) {
	mut total := 0
	for v in part {
		total += v
	}
	ch <- total
}

fn main() {
	ch := chan int{}
	for part in [[1, 2, 3], [4, 5, 6]] {
		spawn sum(part, ch)
	}
	total := <-ch + <-ch
	println('total ${total}')
	assert total == 21
}
```
```output
total 21
```

## एक पूरा प्रोग्राम

**8. कमांड-लाइन वर्ड काउंटर।** एक टूल लिखें जो फ़ाइल नाम ले, उसमें की लाइनें, शब्द और अक्षर गिने, और एक टेबल प्रिंट करे। इसे बिना पैनिक हुए न मौजूद फ़ाइल संभालनी चाहिए। *(अध्याय 22 और 20)*

```v
import os

struct Stats {
mut:
	lines int
	words int
	chars int
}

fn stats_of(text string) Stats {
	mut s := Stats{}
	for line in text.split_into_lines() {
		s.lines++
		s.words += line.split(' ').filter(it != '').len
		s.chars += line.len + 1
	}
	return s
}

fn main() {
	path := 'stats.txt'
	os.write_file(path, 'one two\nthree\n') or { panic(err) }
	text := os.read_file(path) or { panic(err) }
	s := stats_of(text)
	println('lines ${s.lines} words ${s.words} chars ${s.chars}')
	assert s.lines == 2
	assert s.words == 3
	assert s.chars == 14
}
```
```output
lines 2 words 3 chars 14
```

## अब कहाँ जाएँ

ऊपर की एक्सरसाइज़ें जान-बूझकर छोटी हैं; पुस्तक का हर अध्याय तीन और के साथ खत्म होता है, विषय के हिसाब से नापी हुई। जब ये आसान लगें, अगला कदम आपका अपना प्रोजेक्ट है: कोई ऐसा टूल जिसे आप देखना चाहते हैं, कोई सर्वर जो किसी सवाल का जवाब दे, या किसी छोटे प्रोग्राम को दूसरी भाषा से पोर्ट करना।
