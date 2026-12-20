# टाइप्स और एक्सहॉस्टिवनेस

Enum और `match` मिलकर छूटे केस को कंपाइल एरर बना देते हैं:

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

चौथा वेरिएंट जोड़ें और यह फ़ंक्शन तब तक कंपाइल होना बंद कर देता है जब तक हर `match`
उसे संभाल न ले। यह निर्माण से प्रमाण है: कंपाइलर अधूरा प्रोग्राम रद्द कर देता है।

## null के बजाय Options

टाइप सिस्टम छूटे केस को संभालने पर मजबूर करता है:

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

वैल्यू इस्तेमाल करने का कोई तरीका ऐसा नहीं जिसमें तय न करना पड़े कि `none` का क्या मतलब है।
