# Hello World

हर V प्रोग्राम कहीं से शुरू होता है। यह पेज पूरी रस्म है, उदाहरण के ज़रिए - गद्य में समझाया गया रूप [Hello, World!](ch01-02-hello-world.md) में देखें।

## सबसे छोटा प्रोग्राम

```v
fn main() {
	println('Hello, World!')
}
```
```output
Hello, World!
```

`main` एंट्री पॉइंट है, और `println` स्टैंडर्ड आउटपुट पर एक लाइन लिखता है।

## लाइन में वैल्यू

स्ट्रिंग इंटरपोलेशन सिंगल कोट्स के अंदर `${...}` इस्तेमाल करता है:

```v
fn main() {
	name := 'V'
	println('Hello, ${name}!')
	println('2 + 3 = ${2 + 3}')
}
```
```output
Hello, V!
2 + 3 = 5
```

## कमेंट्स

```v
// A comment on its own line.
fn main() {
	/* A block comment
	   can span lines. */
	println('still runs') // and one at the end of a line
}
```
```output
still runs
```

## स्टेटमेंट्स क्रम से चलते हैं

ब्रेसेस स्टेटमेंट्स को समूह में रखते हैं, कोई सेमीकोलन नहीं होता, और `main` उन्हें ऊपर से नीचे चलाता है:

```v
fn main() {
	println('first')
	println('second')
}
```
```output
first
second
```

## अगला

[वेरिएबल और टाइप्स](by-example-02-variables-and-types.md) के साथ आगे बढ़ें, या पूरी कहानी के लिए [अध्याय 1: शुरुआत करना](ch01-getting-started.md) पढ़ें।
