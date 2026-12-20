# वेरिएबल और टाइप्स

`:=` घोषित करता है, `mut` बदलाव की अनुमति देता है, और टाइप अनुमान से तय होता है। गद्य [वेरिएबल और म्यूटेबिलिटी](ch03-01-variables.md) और [डेटा टाइप्स](ch03-02-data-types.md) में है।

## घोषित करना और बदलना

```v
fn main() {
	language := 'V'
	mut year := 2019
	year = 2026
	println('${language} ${year}')
}
```
```output
V 2026
```

जिस वेरिएबल को `mut` घोषित नहीं किया गया, उसे नया मान देने पर कंपाइल एरर आता है, रनटाइम एरर नहीं।

## टाइप्स अनुमान से तय होते हैं, और पूछे भी जा सकते हैं

```v
fn main() {
	n := 42
	pi := 3.14
	ok := true
	letter := `V`
	println(typeof(n))
	println(typeof(pi))
	println(typeof(ok))
	println(typeof(letter))
}
```
```output
int
f64
bool
rune
```

## कन्वर्ज़न स्पष्ट होते हैं

```v
fn main() {
	n := 42
	wide := i64(n)
	small := u8(n)
	as_float := f64(n)
	println(wide)
	println(small)
	println(as_float)
}
```
```output
42
42
42.0
```

## कॉन्स्टेंट्स

```v
const max_retries = 3

fn main() {
	println(max_retries)
}
```
```output
3
```

## फ़िक्स्ड-विड्थ इंटीजर्स

```v
fn main() {
	a := i8(127)
	b := u16(65535)
	c := i64(9_000_000_000)
	println('${a} ${b} ${c}')
}
```
```output
127 65535 9000000000
```

## अगला

[कंट्रोल फ़्लो](ch03-07-by-example-flow-of-control.md)।
