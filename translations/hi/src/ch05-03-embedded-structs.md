# एम्बेडेड Structs

एम्बेडिंग किसी struct को बिना फ़ील्ड नाम के दूसरे के अंदर रखती है। अंदर वाले
struct की फ़ील्ड्स और मेथड्स बाहर वाले में प्रमोट हो जाते हैं, और V "है एक" संबंध
इनहेरिटेंस के बिना ऐसे ही व्यक्त करता है: एक `Circle` में एक `Point` है
और एक radius है, और वह point की फ़ील्ड्स सीधे इस्तेमाल कर सकता है।

## वैल्यू एम्बेड करना

बाहरी struct के अंदर एक लाइन पर अकेला टाइप नाम लिखें:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        Name: Name{
            first: 'Ada'
            last:  'Lovelace'
        }
        age:   36
    }
    // Promoted fields: they are read as if they were declared on Person.
    println('${p.first} ${p.last}, ${p.age}')
    println(p.Name.first)
}
```
```output
Ada Lovelace, 36
Ada
```

एम्बेडेड फ़ील्ड अपना टाइप नाम रखती है, इसलिए स्पष्ट रूप के तौर पर `p.Name.first` हमेशा उपलब्ध है।
प्रमोशन ही वह चीज़ है जो आपको `p.first` लिखने देती है।

## प्रमोट की गई फ़ील्ड्स इनिशियलाइज़ करना

लिटरल अंदर का struct हाथ से बनाने के बजाय प्रमोट किए नाम सीधे सेट कर सकता है:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        first: 'Ada'
        last:  'Lovelace'
        age:   36
    }
    println(p)
}
```
```output
Person{
    Name: Name{
        first: 'Ada'
        last: 'Lovelace'
    }
    age: 36
}
```

दोनों शैलियाँ मान्य हैं; स्पष्ट `Name: Name{...}` रूप ज़्यादा साफ़ है जब
कई एम्बेडेड structs एक ही फ़ील्ड नाम साझा करते हैं।

## मेथड्स के लिए एम्बेडिंग

एम्बेड करने का आम कारण मेथड प्रमोशन है। एक छोटा दोबारा इस्तेमाल योग्य टाइप अपना
व्यवहार साथ लाता है:

```v
struct Timestamp {
    created_at i64
}

fn (t Timestamp) age_seconds(now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(note.age_seconds(160))
    println(note.text)
}
```
```output
60
buy milk
```

`Note` के पास अपना `text` है और `Timestamp` से `age_seconds`, बिना
कुछ घोषित किए।

## नाम टकराव सुलझाना

जब दो एम्बेडेड टाइप्स एक ही नाम उजागर करते हैं, तो रेफरेंस असंदिग्ध हो जाता है और
कंपाइलर उसे रद्द कर देता है:

```v ignore
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.value) // error: ambiguous field `value`
}
```

समाधान है इस्तेमाल की जगह पर स्पष्ट होना:

```v
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.Alpha.value)
    println(o.Beta.value)
}
```
```output
from Alpha
from Beta
```

बाहरी struct पर खुद घोषित फ़ील्ड एक ही नाम वाली अकेली एम्बेडेड फ़ील्ड पर
भारी पड़ती है:

```v
struct Base {
    value string = 'base'
}

struct Outer {
    Base
    value string = 'outer'
}

fn main() {
    o := Outer{}
    println(o.value)
    println(o.Base.value)
}
```
```output
outer
base
```

## गहराई में जाना

### बाहरी मेथड प्रमोट किए मेथड को ओवरराइड करता है

अगर बाहरी टाइप किसी एम्बेडेड टाइप के मेथड के समान नाम वाला मेथड घोषित करता है, तो सीधे कॉल्स के लिए
बाहरी वाला जीतता है। एम्बेडेड मेथड फ़ील्ड नाम से
पहुँचा जा सकता रहता है:

```v
struct Base {
mut:
    n int
}

fn (mut b Base) bump() {
    b.n++
}

fn (b Base) describe() string {
    return 'Base(${b.n})'
}

struct Child {
    Base
    name string
}

fn (c Child) describe() string {
    return 'Child ${c.name} / ${c.Base.describe()}'
}

fn main() {
    mut c := Child{
        Base: Base{n: 1}
        name: 'x'
    }
    c.bump()
    println(c.n)
    println(c.describe())
    println(c.Base.describe())
}
```
```output
2
Child x / Base(2)
Base(2)
```

`c.bump()` प्रमोट किया मेथड है, `c.describe()` `Child` का है, और
`c.Base.describe()` एम्बेडेड वाला।

### मॉड्यूल्स के पार, एक्सपोर्ट किए सदस्य प्रमोट होते हैं

दूसरे मॉड्यूल के `pub` struct को एम्बेड करने पर उसकी `pub` फ़ील्ड्स और
`pub` मेथड्स प्रमोट हो जाते हैं, इसलिए बाहरी टाइप उन्हें अपने जैसे इस्तेमाल कर सकता है:

```v ignore
// in module geo
pub struct Name {
pub:
    first string
}

pub fn (n Name) full() string {
    return n.first
}

// in main
import geo

struct Person {
    geo.Name
    age int
}

fn main() {
    p := Person{
        Name: geo.Name{first: 'Ada'}
        age:  36
    }
    println(p.first)    // promoted pub field
    println(p.full())   // promoted pub method
}
```

### एम्बेडिंग इनहेरिटेंस नहीं है

एम्बेडेड struct किसी struct के अंदर एक वैल्यू है, बेस क्लास नहीं। कोई
वर्चुअल डिस्पैच नहीं है: एम्बेडेड वैल्यू पर मेथड कॉल उस वैल्यू का अपना
मेथड चलाता है। और जहाँ `Timestamp` चाहिए वहाँ `Note` नहीं पास हो सकता - इसके बजाय
`note.Timestamp` दें:

```v
struct Timestamp {
    created_at i64
}

fn age(t Timestamp, now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(age(note.Timestamp, 160))
}
```
```output
60
```

अगर आपको पॉलीमॉर्फिज़्म चाहिए - एक फ़ंक्शन कई टाइप्स ले - तो इसके बजाय इंटरफ़ेस
या sum type इस्तेमाल करें; देखें
[अध्याय 6](ch06-enums-and-sum-types.md)।

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| दो एम्बेडेड `value` फ़ील्ड्स के साथ `o.value` | `` ambiguous field `value` `` | क्वालिफ़ाई करें: `o.Alpha.value` |
| प्रमोट फ़ील्ड्स को सबटाइप मानना | `Note` कोई `Timestamp` नहीं है | `note.Timestamp` दें |
| एम्बेडेड struct इनिशियलाइज़ करना भूल जाना | उसे अपनी ज़ीरो वैल्यू मिलती है | `Name: Name{...}` या प्रमोट फ़ील्ड्स सेट करें |
| यह मानना कि बाहरी मेथड वर्चुअली ओवरराइड होता है | बाहरी मेथड बस नाम से जीतता है | अंदर वाले के लिए `c.Base.describe()` कॉल करें |

## रेफरेंस

| रूप | अर्थ |
|---|---|
| `struct Outer { Inner }` | `Inner` को वैल्यू के रूप में एम्बेड करें |
| `Outer{Inner: Inner{...}}` | एम्बेडेड वैल्यू स्पष्ट रूप से इनिशियलाइज़ करें |
| `Outer{field: ...}` | प्रमोट फ़ील्ड्स सीधे इनिशियलाइज़ करें |
| `o.field` | प्रमोट फ़ील्ड एक्सेस |
| `o.Inner.field` | स्पष्ट फ़ील्ड एक्सेस |
| `o.method()` | प्रमोट या ओवरराइड मेथड कॉल |
| `o.Inner.method()` | एम्बेडेड टाइप का मेथड स्पष्ट रूप से कॉल करें |

## एक्सरसाइज़

1. एक `Rect` को `Frame` में एम्बेड करें और `Frame` पर प्रमोट किया मेथड दिखाएँ।
2. दो structs लिखें जो दोनों `Timestamp` एम्बेड करते हों, और हर एक पर `age_seconds` कॉल करें।
3. जान-बूझकर एक नाम टकराव बनाएँ और कॉल साइट पर स्पष्ट होकर उसे ठीक करें।

## अगला

[एक्सेस मॉडिफायर](ch05-04-access-modifiers.md)
