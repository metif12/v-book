# पैटर्न मैचिंग

`match` V की बहु-मार्गी ब्रांच है। यह किसी वैल्यू की पैटर्न की सूची से
तुलना करता है, पहली फिट होने वाली ब्रांच चलाता है, और - कई भाषाओं के `switch` के विपरीत -
यह एक एक्सप्रेशन है, इसलिए पूरा निर्माण वैल्यू दे सकता है।
यह नंबरों, स्ट्रिंग्स, रून्स, enums, optionals और sum types पर चलता है, जिससे यह
[अध्याय 6](ch06-enums-and-sum-types.md) का स्वाभाविक साथी बन जाता है।

## मूल बातें

हर ब्रांच एक पैटर्न है जिसके बाद एक ब्लॉक। `else` वह पकड़ता है जो किसी पैटर्न से
नहीं मिला:

```v
fn grade(n int) string {
    return match n {
        0, 1, 2 { 'low' }
        3...5 { 'mid' }
        6...100 { 'high' }
        else { 'other' }
    }
}

fn main() {
    for n in [0, 4, 6, 101] {
        println('${n}: ${grade(n)}')
    }
}
```
```output
0: low
4: mid
6: high
101: other
```

कॉमा एक ब्रांच के लिए कई वैल्यूज़ सूचीबद्ध करते हैं, और `a...b` एक समावेशी रेंज है:
`3...5` `3`, `4` और `5` से मेल खाता है। `else` ब्रांच वे वैल्यूज़ पकड़ती है जिन्हें पैटर्न
कवर नहीं करते - इसके बिना, बिना मिला `int` चुपचाप ज़ीरो वैल्यू दे देता है।

यही रूप स्ट्रिंग्स पर चलता है, और मिली ब्रांच का आखिरी एक्सप्रेशन
पूरे `match` की वैल्यू होता है:

```v
fn shell(os_name string) string {
    return match os_name {
        'windows' { 'PowerShell' }
        'linux' { 'bash' }
        else { 'unknown' }
    }
}

fn main() {
    println(shell('windows'))
    println(shell('linux'))
    println(shell('plan9'))
}
```
```output
PowerShell
bash
unknown
```

## शर्तों पर मैचिंग

`true` पर मैच करना `match` को `if - else if - else` श्रृंखला में बदल देता है:

```v
fn size(n int) string {
    return match true {
        n > 10 { 'big' }
        n > 3 { 'medium' }
        else { 'small' }
    }
}

fn main() {
    println(size(20))
    println(size(5))
    println(size(1))
}
```
```output
big
medium
small
```

गार्डेड ब्रांच लिखने का यही मुहावरेदार तरीका है - हर ब्रांच में एक शर्त,
प्राथमिकता के क्रम में।

## Enums

Enum के लिए, `.variant` `Enum.variant` का छोटा रूप है, और ब्रांचें
स्टेट मशीन जैसी पढ़ी जाती हैं:

```v
enum Direction {
    north
    south
    east
    west
}

fn turn(d Direction) string {
    return match d {
        .north { 'turning north' }
        .south { 'turning south' }
        .east { 'turning east' }
        .west { 'turning west' }
    }
}

fn main() {
    println(turn(.north))
    println(turn(.west))
}
```
```output
turning north
turning west
```

## Sum types

Sum type पर मैच करना वेरिएंट टाइप्स के नाम लेता है। ब्रांच के अंदर वैल्यू उस
टाइप तक संकुचित हो जाती है:

```v
type Shape = Circle | Rect

struct Circle {
    radius f64
}

struct Rect {
    w f64
    h f64
}

fn area(s Shape) f64 {
    return match s {
        Circle {
            c := s
            3.14 * c.radius * c.radius
        }
        Rect { s.w * s.h }
    }
}

fn main() {
    println(area(Circle{radius: 2.0}))
    println(area(Rect{w: 2.0, h: 3.0}))
}
```
```output
12.56
6.0
```

यहाँ कोई `else` नहीं है, और कंपाइलर लागू करता है कि हर वेरिएंट
कवर हो: छूटी ब्रांच एरर है, और बेकार `else` भी एरर है।

## Optionals

वैकल्पिक वैल्यू `none` पर मैच होती है; बाकी सब `else` में जाता है:

```v
fn maybe(n int) ?int {
    if n > 0 {
        return n
    }
    return none
}

fn main() {
    o := maybe(3)
    match o {
        none { println('none') }
        else { println('some value') }
    }
    if v := maybe(5) {
        println('unwrapped ${v}')
    } else {
        println('none')
    }
}
```
```output
some value
unwrapped 5
```

`else` ब्रांच के अंदर `o` अब भी `?int` है - वैल्यू इस्तेमाल करने के लिए उसे
`if v := o { ... }` या `or` से खोलें।

## गहराई में जाना

### रेंज समावेशी होती हैं और तीन बिंदु लेती हैं

`1...5` `1` से `5` तक मैच करता है। बहिष्कृत रूप `1..5` रद्द होता है:

```v ignore
fn main() {
    n := 3
    println(match n {
        1..5 { 'in' } // error: match only supports inclusive (`...`) ranges
        else { 'out' }
    })
}
```

रेंज `int` और `rune` पर चलती हैं (और उन टाइप्स के कॉन्स्टेंट्स पर):

```v
fn classify(c rune) string {
    return match c {
        `a`...`z` { 'lower' }
        `A`...`Z` { 'upper' }
        `0`...`9` { 'digit' }
        else { 'other' }
    }
}

fn main() {
    for c in [`q`, `Q`, `5`, `!`] {
        println('${c} ${classify(c)}')
    }
}
```
```output
q lower
Q upper
5 digit
! other
```

### Enum matches नहीं जाँचे जाते, sum-type matches जाँचे जाते हैं

Enum पर `match` तब भी कंपाइल होता है जब कोई वेरिएंट छूटा हो। अगर वह वेरिएंट
रनटाइम पर आ जाए, तो एक्सप्रेशन अपरिभाषित नतीजा देता है - एक रन में खाली
स्ट्रिंग, दूसरे में क्रैश। हमेशा हर वेरिएंट सूचीबद्ध करें या
`else` जोड़ें।

Sum type पर `match` कंपाइल टाइम पर जाँचा जाता है, इसलिए enums की वह सुरक्षित आदत वहाँ
बेकार है - और सब कवर होने पर `else` मना है।

### ऐरे कंटेंट से मैच होते हैं

पैटर्न ऐरे हो सकता है, और यह एलिमेंट दर एलिमेंट तुलना करता है:

```v
fn main() {
    a := [1, 2]
    b := [1, 2]
    match a {
        b { println('same contents') }
        else { println('different') }
    }
    match [1, 2] {
        [1, 3] { println('wrong') }
        [1, 2] { println('right') }
        else { println('else') }
    }
}
```
```output
same contents
right
```

### पैटर्न क्या नहीं हो सकता

- Struct लिटरल: `Point{x: 1, y: 2}` match ब्रांच में सिंटैक्स एरर है।
  इसके बजाय किसी फ़ील्ड पर मैच करें, या `if` इस्तेमाल करें।
- Option के अंदर की वैल्यू: `match o { 5 { ... } }` इस संदेश के साथ रद्द होता है
  `` match expression with Option type only checks against `none` ``। पहले
  खोलें।
- Results के लिए `ok` / `err` ब्रांचें: V में ऐसे पैटर्न नहीं हैं। `!T` को
  `or { ... }` या `!` से संभालें।

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| ब्रांच में `1..5` | `` match only supports inclusive (`...`) ranges `` | `1...5` लिखें |
| `else` के बिना enum वेरिएंट छूटा | कंपाइल हो जाता है; रनटाइम पर अपरिभाषित नतीजा | हर वेरिएंट कवर करें या `else` जोड़ें |
| Sum-type वेरिएंट छूटा | `` match must be exhaustive `` | ब्रांच जोड़ें |
| एक्सहॉस्टिव sum-type match पर `else` | `` match expression is exhaustive, `else` is unnecessary `` | `else` हटाएँ |
| option को वैल्यू के विरुद्ध मैच करना | `` only checks against `none` `` | `if v := o` से खोलें |
| match में `ok` / `err` | `` undefined ident: `ok` `` | `or { ... }` या `!` इस्तेमाल करें |
| पैटर्न के रूप में `Point{x: 1}` | `` invalid expression: unexpected token `{` `` | `p.x` पर मैच करें, या `if` इस्तेमाल करें |

## रेफरेंस

| पैटर्न | किससे मेल खाता है |
|---|---|
| `5` | एक सटीक वैल्यू |
| `1, 2` | कई वैल्यूज़ में से कोई |
| `1...5` | एक समावेशी रेंज |
| `'text'` | एक स्ट्रिंग |
| `.variant` | एक enum वेरिएंट |
| `Type { ... }` | एक sum-type वेरिएंट, संकुचित |
| `none` | एक खाली option |
| `else` | जो ऊपर किसी से नहीं मिला |
| `match true { cond { ... } }` | बूलियन शर्तें |

## एक्सरसाइज़

1. रेंज इस्तेमाल करते हुए `fn season(month int) string` लिखें, अमान्य महीनों के लिए `else` के साथ।
2. `?string` पर मैच करें: खाली केस के लिए `none` प्रिंट करें और वरना वैल्यू खोलें।
3. `Shape` को एक `Square` वेरिएंट से बढ़ाएँ और उसे `area` तथा एक नए `match` दोनों में संभालें जिसमें `else` न हो।

## अगला

[Structs, Enums और Match](ch06-04-by-example-structs-and-enums.md)
