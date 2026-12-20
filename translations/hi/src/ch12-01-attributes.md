# एट्रिब्यूट

एट्रिब्यूट कंपाइलर के लिए निर्देश है, जो `@[...]` में किसी
डिक्लेरेशन से ठीक पहले लिखा जाता है। यह सिर्फ़ उसी डिक्लेरेशन पर लागू होता है, और कई को `;` से जोड़ा जा सकता है।

`@[deprecated]` किसी चीज़ को पुराना चिह्नित करता है। जहाँ भी वह अब भी इस्तेमाल हो, कंपाइलर चेतावनी देता है, और आर्ग्युमेंट कारण जोड़ देता है:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

चेतावनियाँ stderr पर कंपाइल-टाइम संदेश हैं - प्रोग्राम फिर भी चलता है।

`@[inline]` C कंपाइलर से कहता है कि छोटे फ़ंक्शन को उसकी कॉल साइटों पर चिपका दे,
जिससे कॉल का ओवरहेड हटता है पर बाइनरी बड़ी होती है:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` किसी फ़ंक्शन को खतरनाक काम करने वाला चिह्नित करता है। कॉलरों को
चेतावनी मिलती है जब तक वे इसे `unsafe` ब्लॉक के अंदर न कॉल करें:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```
## बिल्ड पर निर्भर एट्रिब्यूट्स

`@[if condition]` किसी डिक्लेरेशन को तभी कंपाइल करता है जब शर्त पूरी हो, और इसी तरह
डिबग-केवल हेल्पर डिबग बिल्ड्स में रहता है और रिलीज़ बिल्ड्स में गायब हो जाता है:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

सिर्फ़ वे फ़ंक्शन `@[if]` रख सकते हैं जो कुछ नहीं लौटाते, क्योंकि कॉलर ऐसी वैल्यू
इस्तेमाल नहीं कर सकता जो शायद मौजूद न हो।

