# Structs परिभाषित करना

Struct संबंधित वैल्यूज़ को एक नाम के नीचे समूहित करता है। यह V का तरीका है किसी ऐसा नया
टाइप बनाने का जो डेटा रखता है, और प्रोग्राम के ज़्यादातर डेटा की शक्ल यही होती है।
यह पेज डिक्लेरेशन को ही कवर करता है: फ़ील्ड्स, लिटरल, डिफ़ॉल्ट, अपडेट
सिंटैक्स, और वे एट्रिब्यूट्स जो बदलते हैं कि struct कैसे बने या बिछे।

## मूल बातें

डिक्लेरेशन फ़ील्ड्स को `name type` के रूप में सूचीबद्ध करता है:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

लिटरल पोज़िशनल भी हो सकता है - वैल्यूज़ डिक्लेरेशन के क्रम में - और खाली
लिटरल हर छोड़ी गई फ़ील्ड को उसके डिफ़ॉल्ट से भर देता है:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

पोज़िशनल लिटरल संक्षिप्त होते हैं, लेकिन फ़ील्ड क्रम बदलने या जुड़ने पर चुपचाप टूट जाते हैं।
एक जोड़ी से लंबी किसी भी चीज़ के लिए नामित फ़ील्ड्स इस्तेमाल करें।

फ़ील्ड्स डिफ़ॉल्ट रूप से इम्यूटेबल होती हैं, `mut` वेरिएबल के ज़रिए भी। किसी
फ़ील्ड को असाइन करने के लिए फ़ील्ड खुद `mut:` के नीचे (या इनलाइन
`mut` के साथ) घोषित होनी चाहिए, और वेरिएबल भी `mut` होना चाहिए:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

## डिफ़ॉल्ट वैल्यूज़

फ़ील्ड डिफ़ॉल्ट डिक्लेरेशन में लिखा जाता है और तब लागू होता है जब कोई लिटरल
उस फ़ील्ड को सेट न करे:

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

डिफ़ॉल्ट न हो तो फ़ील्ड को उसके टाइप की ज़ीरो वैल्यू मिलती है: `0`, `false`, `''`,
`[]int{}` वगैरह। इसलिए `Point{}` कंपाइल होता है, भले ही वह कोई फ़ील्ड नाम न करे।

## ज़रूरी फ़ील्ड्स

`@[required]` वह सुविधा हटा देता है: फ़ील्ड हर लिटरल में सेट होनी चाहिए।

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## नेस्टेड लिटरल

जिस फ़ील्ड का टाइप कोई और struct है उसे एक और लिटरल से भरा जाता है। अंदर की
फ़ील्ड का नाम बाएँ लिखा जाता है, वैल्यू दाएँ:

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt` किसी लिटरल की फ़ील्ड के नाम अलाइन करता है, इसलिए उदाहरणों में
कोलन एक कॉलम में दिखते हैं।

## Struct अपडेट सिंटैक्स

`...u` `u` की हर फ़ील्ड नए लिटरल में कॉपी करता है, फिर उसके बाद लिखी फ़ील्ड्स
उन्हें ओवरराइड कर देती हैं जिन्हें आप बदलना चाहते हैं:

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

यह V का विकल्प है वैकल्पिक कंस्ट्रक्टर आर्ग्युमेंट्स का: सोर्स struct
उबाऊ फ़ील्ड्स देता है, और कॉल साइट सिर्फ़ वही नाम लेती है जो बदलता है।

## आखिरी में struct आर्ग्युमेंट

`@[params]` चिह्नित struct को आखिरी लिटरल के रूप में पास किया जा सकता है, जिसका नाम और
ब्रेसेस छोड़ दिए जाते हैं:

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

`@[params]` के बिना आखिरी कॉल को कम से कम एक फ़ील्ड चाहिए:
`make_button(text: '')`। V भाषा में जोड़े बिना नामित और वैकल्पिक आर्ग्युमेंट्स ऐसे ही पाता है।

## रेफरेंस लिटरल और अनाम structs

`&T{...}` एक struct वैल्यू बनाता है और उसका रेफरेंस देता है; फ़ील्ड एक्सेस
वैसा ही दिखता है:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

Struct को नाम की ज़रूरत नहीं होती जब वह एक ही बार इस्तेमाल हो, जैसे
पैरामीटर या फ़ील्ड टाइप के रूप में:

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

एक-बार की शक्लों के लिए वे सुविधाजनक हैं; जब शक्ल दोबारा इस्तेमाल हो, उसे नाम दे दें।

## अगला

[मेथड्स](ch05-02-methods.md)
