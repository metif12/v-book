# अध्याय 6: Enums और Sum Types

"किसी तय सेट में से एक" के लिए दो टाइप। Enum तय सेट के नामित
कॉन्स्टेंट्स में से एक है - कोई रंग, कोई स्थिति, कोई दिशा। Sum type तय सेट के
*टाइप्स* में से एक है - ऐसी शक्ल जो या तो circle है या rectangle, ऐसी वैल्यू
जो या तो int है या string। दोनों जाँचे गए टाइप्स हैं, और दोनों स्वाभाविक रूप से `match` के साथ जुड़ते हैं,
V का पैटर्न-मैचिंग निर्माण।

## Enums

Enum वेरिएंट्स का एक सेट घोषित करता है। हर वेरिएंट की एक इंटीजर वैल्यू होती है, और
कंपाइलर जाँचता है कि enum टाइप की वैल्यू उन्हीं में से एक है:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.blue
    println(c)
    println(int(c))
    match c {
        .red { println('warm') }
        .green { println('cool') }
        .blue { println('cool') }
    }
}
```
```output
blue
2
cool
```

`match` ब्रांच के अंदर `.red` `Color.red` का छोटा रूप है। Enums स्पष्ट वैल्यूज़ भी
रख सकते हैं (`ok = 200`), संकरा इंटीजर आधार इस्तेमाल कर सकते हैं
(`enum Code as u8`), `@[flag]` के साथ बिट फ़्लैग बन सकते हैं, और `int` में-से
कन्वर्ट हो सकते हैं। यह सब [Enums](ch06-01-enums.md) पर है।

## Sum types

Sum type मौजूदा टाइप्स के यूनियन का नाम है:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    println(area(Circle{radius: 5.0}))
    println(area(Rectangle{width: 10.0, height: 20.0}))
}
```
```output
78.5
200.0
```

`Circle` ब्रांच के अंदर कंपाइलर जानता है कि `s` एक `Circle` है, इसलिए
`s.radius` मान्य है। यही संकुचन मुद्दा है: match हर वेरिएंट संभालता है,
और हर ब्रांच सही टाइप देखती है। पूरी कहानी, जिसमें `is` जाँचें और `as` कास्ट भी हैं,
[Sum Types](ch06-02-sum-types.md) पर है।

## पैटर्न मैचिंग

`match` किसी वैल्यू की ब्रांचों से तुलना करता है और पहली फिट होने वाली चलाता है। यह
एक एक्सप्रेशन भी है, इसलिए वैल्यू दे सकता है:

```v
fn describe(x ?int) string {
    if v := x {
        return 'value: ${v}'
    }
    return 'no value'
}

fn main() {
    println(describe(42))
    println(describe(none))
}
```
```output
value: 42
no value
```

`if v := x` optional को सिर्फ़ तब खोलता है जब उसमें वैल्यू हो - कई
पैटर्न रूपों में से एक, जो [पैटर्न मैचिंग](ch06-03-pattern-matching.md) में कवर हैं।

## गहराई में जाना: एक्सहॉस्टिवनेस एक जैसी नहीं है

Sum type पर match को हर वेरिएंट कवर करना चाहिए, वरना कंपाइलर उसे रद्द कर देता है। Enum पर
match उसी तरह *नहीं* जाँचा जाता: कोई वेरिएंट छोड़ देना कंपाइल हो जाता है,
और बिना मिली वैल्यू का नतीजा अपरिभाषित होता है। हमेशा हर enum वेरिएंट सूचीबद्ध करें, या `else` जोड़ें। यह
असमानता छूटना आसान है और याद रखने लायक है; इसे
[पैटर्न मैचिंग](ch06-03-pattern-matching.md) पर दिखाया गया है।

## इस अध्याय में

| पेज | क्या कवर करता है |
|---|---|
| [Enums](ch06-01-enums.md) | वेरिएंट्स, वैल्यूज़, `from`, फ़्लैग, अंडरलाइंग टाइप्स |
| [Sum Types](ch06-02-sum-types.md) | टाइप्स के यूनियन, `is`, `as`, मेथड्स, एक्सहॉस्टिवनेस |
| [पैटर्न मैचिंग](ch06-03-pattern-matching.md) | `match` के रूप, रेंज, optionals, `match true` से गार्ड्स |
| [Structs, Enums और Match](ch06-04-by-example-structs-and-enums.md) | |

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| `else` के बिना enum पर `match` और एक वेरिएंट छूटा | कंपाइल हो जाता है; बिना मिली वैल्यू अपरिभाषित नतीजा देती है | हर वेरिएंट कवर करें या `else` जोड़ें |
| `else` के बिना sum type पर `match` और एक वेरिएंट छूटा | `` match must be exhaustive `` | ब्रांच जोड़ें, या `else` |
| `Circle` ब्रांच के बाहर `s.radius` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | पहले `match` या `is` से संकुचित करें |
| int से `Color(2)` कास्ट | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | `Color.from(2)` इस्तेमाल करें |
| option पर वैल्यू के विरुद्ध `match` | `` only checks against none `` | पहले खोलें: `if v := x { ... }` |

## एक्सरसाइज़

1. एक ट्रैफ़िक लाइट को `next()` मेथड वाले enum के रूप में मॉडल करें, और उस पर match करें।
2. `type Expr = int | string` परिभाषित करें और `describe(e Expr) string` लिखें।
3. एक enum पर ऐसा match लिखें जो एक वेरिएंट छोड़ दे, फिर `else` जोड़ें और अंतर समझाएँ।

## अगला

[अध्याय 7: मॉड्यूल और पैकेज](ch07-modules-and-packages.md)
