# Sum Types

Sum type वह टाइप है जो दूसरे टाइप्स के तय सेट में से ठीक एक रखता है। यह
V का जवाब है "यह वैल्यू या तो circle है या rectangle" के लिए, बिना
इंटरफ़ेस या बिना टाइप के ब्लॉब का सहारा लिए: कंपाइलर हर
संभव वेरिएंट जानता है, और एक `match` हर एक को सही फ़ील्ड्स के साथ संभाल सकता है।

## मूल बातें

Sum type को `type Name = A | B | C` से घोषित करें:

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
    c := Circle{radius: 5.0}
    r := Rectangle{width: 10.0, height: 20.0}
    println(area(c))
    println(area(r))
}
```
```output
78.5
200.0
```

जहाँ `Shape` चाहिए वहाँ `Circle` देना अपने आप कन्वर्ट हो जाता है। `Circle` ब्रांच के अंदर
कंपाइलर `s` को `Circle` में संकुचित करता है, इसलिए `s.radius` मान्य है।
कन्वर्ज़न स्पष्ट भी हो सकता है: `Shape(c)`।

## `is` और `as`

`is` वेरिएंट जाँचता है, और `if` के अंदर टाइप संकुचित करता है:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn describe(s Shape) string {
    if s is Circle {
        return 'circle with radius ${s.radius}'
    }
    return 'rectangle'
}

fn main() {
    println(describe(Circle{radius: 2.0}))
    println(describe(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
circle with radius 2.0
rectangle
```

`as` sum वैल्यू को वेरिएंट में बदलता है जब आप पहले से जानते हैं कि कौन सा है:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    s := Shape(Circle{radius: 2.0})
    if s is Circle {
        c := s as Circle
        println(c.radius)
    }
}
```
```output
2.0
```

गलत वेरिएंट पर `as` कास्ट कंपाइल एरर नहीं, रनटाइम पैनिक है।
पैनिक पढ़ता है `as cast: cannot cast main.Rectangle to main.Circle`। `match` या `is` जाँच को प्राथमिकता दें।

## एक ब्रांच में कई वेरिएंट

ब्रांच एक से ज़्यादा टाइप सूचीबद्ध कर सकती है जब उन्हें एक ही तरह संभाला जाता है:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn kind(s Shape) string {
    return match s {
        Circle, Rectangle { 'shape' }
    }
}

fn main() {
    println(kind(Circle{radius: 1.0}))
    println(kind(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
shape
shape
```

ब्रांच एक वेरिएंट तक संकुचित नहीं होती, इसलिए उसके अंदर
वेरिएंट-विशिष्ट फ़ील्ड्स नहीं पढ़ी जा सकतीं।

## Sum type पर मेथड्स

मेथड्स किसी भी और टाइप की तरह sum type से जुड़ते हैं, और हर एक
`self` पर match करता है:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn (s Shape) area() f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn (s Shape) str() string {
    return match s {
        Circle { 'circle(${s.radius})' }
        Rectangle { 'rect(${s.width}x${s.height})' }
    }
}

fn main() {
    shapes := [Shape(Circle{radius: 1.0}), Shape(Rectangle{width: 2.0, height: 3.0})]
    for s in shapes {
        println('${s} area=${s.area()}')
    }
}
```
```output
circle(1.0) area=3.14
rect(2.0x3.0) area=6.0
```

## प्रिमिटिव्स और ऐरे बतौर वेरिएंट

वेरिएंट्स structs होने ही चाहिए - कोई भी टाइप चलता है, जिसमें प्रिमिटिव्स,
ऐरे और रेफरेंसेस भी हैं:

```v
type Value = int | string | []int

fn show(v Value) string {
    return match v {
        int { 'int ${v}' }
        string { 'string ${v}' }
        []int { 'ints ${v}' }
    }
}

fn main() {
    println(show(1))
    println(show('hi'))
    println(show([1, 2]))
}
```
```output
int 1
string hi
ints [1, 2]
```

## गहराई में जाना

### Matches एक्सहॉस्टिव होने चाहिए

हर sum-type वेरिएंट को `match` में आना चाहिए, वरना कंपाइलर उसे रद्द कर देता है:

```v ignore
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { s.radius } // error: match must be exhaustive (add `Rectangle` or `else`)
    }
}
```

एक बार हर वेरिएंट कवर हो जाए, तो `else` जोड़ना खुद एरर है: कंपाइलर
कहता है कि match एक्सहॉस्टिव है और `else` बेकार है। `else` सिर्फ़ तब इस्तेमाल करें जब
कोई वेरिएंट सचमुच बिना संभाला हो।

### बराबरी और प्रिंटिंग

Sum वैल्यूज़ `==` और `!=` से तुलना होती हैं जब उनके पेलोड्स होते हैं, और sum type के रूप में
वेरिएंट लपेटकर प्रिंट होती हैं:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    a := Shape(Circle{radius: 1.0})
    b := Shape(Circle{radius: 1.0})
    c := Shape(Rectangle{width: 1.0, height: 2.0})
    println(a == b)
    println(a == c)
    println(a)
}
```
```output
true
false
Shape(Circle{
    radius: 1.0
})
```

### एक-टाइप `type` डिक्लेरेशन एक अलग टाइप है

`type One = Circle` एलियास नहीं है: यह एक नया नामित टाइप है जिसका एकमात्र वेरिएंट
`Circle` है, और यह `One(Circle{...})` के रूप में प्रिंट होता है।

### Sum types रेफरेंसेस रख सकते हैं

वेरिएंट रेफरेंस हो सकता है, जो रिकर्सिव संरचना को उसके चाइल्ड कॉपी करने से
रोकता है:

```v
type Node = &Leaf | &Branch

struct Leaf {
    value int
}

struct Branch {
    left  int
    right int
}

fn main() {
    l := &Leaf{value: 1}
    n := Node(l)
    println(n is &Leaf)
    println(match n {
        &Leaf { n.value }
        &Branch { n.left + n.right }
    })
}
```
```output
true
1
```

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| `match` में कोई वेरिएंट छूटा | `` match must be exhaustive `` | ब्रांच या `else` जोड़ें |
| सब वेरिएंट कवर होने पर `else` | `` match expression is exhaustive, `else` is unnecessary `` | `else` हटाएँ |
| बिना संकुचन के `s.radius` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | `Circle` ब्रांच या `if s is Circle` इस्तेमाल करें |
| `Rectangle` पर `s as Circle` | रनटाइम पैनिक: `as cast: cannot cast ...` | पहले `is` से जाँचें, या `match` इस्तेमाल करें |
| `none` को वेरिएंट के रूप में जोड़ना | `` named sum type cannot have none as its variant `` | वैकल्पिक sum type के लिए `?Shape` इस्तेमाल करें |
| इंटरफ़ेस के डायनामिक डिस्पैच की उम्मीद | Sum type ठोस टाइप्स का बंद सेट है | खुली पॉलीमॉर्फिज़्म के लिए इंटरफ़ेस इस्तेमाल करें |

## रेफरेंस

| रूप | अर्थ |
|---|---|
| `type S = A ...` | Sum type घोषित करें; वेरिएंट `|` से अलग होते हैं |
| `S(a)` | वेरिएंट को sum type में बदलें |
| `match s { A { ... } B { ... } }` | हर वेरिएंट संभालें, संकुचित होकर |
| `s is A` | वेरिएंट जाँचें; `if` के अंदर संकुचित करता है |
| `s as A` | वेरिएंट में बदलें; गलत होने पर पैनिक |

## एक्सरसाइज़

1. `type Expr = int | string` परिभाषित करें, फिर `match` के साथ `describe(e Expr) string` लिखें।
2. `Shape` में एक `Square` वेरिएंट और एक `perimeter()` मेथड जोड़ें जो हर वेरिएंट संभाले।
3. एक बार गलत वेरिएंट पर `as` कॉल करें, पैनिक पढ़ें, फिर उसे `is` से दोबारा लिखें।

## अगला

[पैटर्न मैचिंग](ch06-03-pattern-matching.md)
