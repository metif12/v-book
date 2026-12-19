# Hello, V!

थोड़ा और रोचक प्रोग्राम:

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
    println('${name} is a great language.')
}
```
```output
Hello, V!
V is a great language.
```

इसे `hello.v` नाम से सेव करें और चलाएँ:

```bash
v run hello.v
```

```text
Hello, V!
V is a great language.
```

## स्ट्रिंग इंटरपोलेशन

सिंगल-कोट स्ट्रिंग के अंदर `${expr}` एक्सप्रेशन को मूल्यांकित करता है और
उसके नतीजे को टेक्स्ट में बदल देता है:

```v
fn main() {
    a := 42
    b := 3.14
    println('a = ${a}, b = ${b}')
    println('a + 10 = ${a + 10}')
}
```
```output
a = 42, b = 3.14
a + 10 = 52
```

कोई भी एक्सप्रेशन चलता है, सिर्फ़ नाम नहीं: अंकगणित, फ़ंक्शन कॉल, फ़ील्ड
एक्सेस।

सादे वेरिएबल के लिए ब्रेसेस छोड़े जा सकते हैं:

```v
fn main() {
    name := 'V'
    println('Hello, $name!')
    println('Hello, ${name.to_upper()}!')
}
```
```output
Hello, $name!
Hello, V!
```

`$name` `${name}` का छोटा रूप है; इससे जटिल कुछ भी हो तो ब्रेसेस चाहिए।

## इंटरपोलेशन कन्वर्ट करता है; `+` नहीं

`+` चाहता है कि दोनों तरफ़ एक ही टाइप हो, इसलिए किसी नंबर को स्ट्रिंग से नहीं जोड़ा जा सकता:

```v ignore
fn main() {
    n := 1
    println('n = ' + n) // does not compile: string + int
}
```

इंटरपोलेशन ही समाधान है - यह किसी भी चीज़ को कन्वर्ट करता है:

```v
fn main() {
    n := 1
    println('n = ${n}')
}
```
```output
n = 1
```

## वेरिएबल

`:=` एक वेरिएबल घोषित करता है और उसे इनिशियलाइज़ करता है। टाइप अनुमान से निकलता है:

```v
fn main() {
    name := 'V'
    version := 0.5
    is_awesome := true
    println('${name} v${version} is awesome: ${is_awesome}')
}
```
```output
V v0.5 is awesome: true
```

वेरिएबल डिफ़ॉल्ट रूप से इम्यूटेबल होते हैं - `mut` के लिए
[वेरिएबल और म्यूटेबिलिटी](ch03-01-variables.md) देखें।

## इंटरपोलेशन `str()` को कॉल करता है

किसी struct के लिए, `${value}` उसकी `str()` मेथड इस्तेमाल करता है जब वह मौजूद हो:

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 1, y: 2}
    println('point: ${p}')
}
```
```output
point: (1, 2)
```

इसी तरह कस्टम टाइप्स खुद को अच्छी तरह प्रिंट करते हैं - देखें
[मेथड्स](ch05-02-methods.md)।

## अगला

[अध्याय 2: प्रोजेक्ट बनाना](ch02-building-a-project.md)
