# Enums

Enum तय सेट की नामित वैल्यूज़ वाला टाइप है। यह कॉन्स्टेंट्स के सेट को ऐसे टाइप में
बदल देता है जिसे कंपाइलर जाँच सके, इसलिए जो फ़ंक्शन `Color` लेता है उसे कोई
weekday नहीं दिया जा सकता। हर वेरिएंट के पीछे एक इंटीजर वैल्यू होती है, जिससे enums सस्ते, हैशेबल और
कन्वर्ट करने में आसान हो जाते हैं।

## Enum घोषित करना

```v
enum Direction {
    up
    down
    left
    right
}

fn turn(d Direction) Direction {
    return match d {
        .up { .right }
        .right { .down }
        .down { .left }
        .left { .up }
    }
}

fn main() {
    mut steps := Direction.up
    println(steps)
    steps = turn(steps)
    println(steps)
    println(int(steps))
}
```
```output
up
right
3
```

`match` ब्रांच के अंदर `.up` का मतलब `Direction.up` है - टाइप तो मैच की जा रही वैल्यू से
पहले से पता है। यह छोटा रूप असाइनमेंट्स में भी चलता है जब लक्ष्य टाइप पता हो
(`steps = .left`)।

## वैल्यूज़ और कन्वर्ज़न

डिफ़ॉल्ट रूप से पहला वेरिएंट `0` है और हर अगला एक ज़्यादा, इसलिए enum
`int` में कन्वर्ट होता है:

```v
enum HttpStatus {
    ok        = 200
    not_found = 404
    failure   = 500
}

fn main() {
    println(int(HttpStatus.ok))
    println(HttpStatus.not_found)
    println(int(HttpStatus.not_found))
}
```
```output
200
not_found
404
```

स्पष्ट वैल्यू के बाद गिनती उसी से आगे चलती है:

```v
enum Code {
    a = -1
    b
    c = 10
    d
}

fn main() {
    println('${int(Code.a)} ${int(Code.b)} ${int(Code.c)} ${int(Code.d)}')
}
```
```output
-1 0 10 11
```

`b` `0` है (`-1` के एक बाद) और `d` `11` है (`10` के एक बाद)।

`E.from(n)` उलटी दिशा में जाता है और result लौटाता है, क्योंकि हर इंटीजर
कोई वेरिएंट नहीं होता:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.from(1) or {
        println('bad value')
        return
    }
    println(c)
    fallback := Color.from(9) or { Color.red }
    println(fallback)
}
```
```output
green
red
```

`from` रेंज से बाहर के नंबर पर `invalid value` के साथ फ़ेल होता है।

## `str()` और कस्टम नाम

`str()` वेरिएंट का आइडेंटिफ़ायर स्ट्रिंग के रूप में लौटाता है, और `println` उसे इस्तेमाल करता है:

```v
enum Theme {
    light
    dark
}

fn main() {
    println(Theme.light)
    println(Theme.dark.str())
}
```
```output
light
dark
```

अपना `str()` मेथड परिभाषित करना उस डिफ़ॉल्ट को बदल देता है:

```v
enum Color {
    red
    green
    blue
}

fn (c Color) str() string {
    return match c {
        .red { 'RED' }
        .green { 'GREEN' }
        .blue { 'BLUE' }
    }
}

fn main() {
    println(Color.red)
    println('${Color.green}')
}
```
```output
RED
GREEN
```

## अंडरलाइंग इंटीजर टाइप्स

डिफ़ॉल्ट रूप से अंडरलाइंग टाइप `int` है। `as` कोई संकरा टाइप चुनता है, जो
वैल्यू का साइज़ घटा देता है:

```v
enum Small as u8 {
    a
    b
    c
}

fn main() {
    println(sizeof(Small))
    println(int(Small.c))
    println(Small.b)
}
```
```output
1
2
b
```

## फ़्लैग enums

`@[flag]` वेरिएंट्स को बिट फ़्लैग बना देता है - वैल्यूज़ `1`, `2`, `4`, ... - इसलिए वे
`|` से जुड़ते हैं और `&` या `.has()` से जाँचे जाते हैं:

```v
@[flag]
enum Permission {
    read
    write
    exec
}

fn main() {
    p := Permission.read | Permission.exec
    println(p)
    println(p.has(.read))
    println(p.has(.write))
    println(int(p))
}
```
```output
Permission{.read | .exec}
true
false
5
```

फ़्लैग ऐसे ऑप्शन सेट्स के लिए आदर्श हैं जो एक इंटीजर में सफ़र करते हैं।

## मैप कीज़ के रूप में enums

Enums हैशेबल हैं, इसलिए मैप कीज़ के रूप में अच्छे चलते हैं - स्थितियों की टेबल, या हर
ऑप्शन के लिए एक लेबल:

```v
enum Theme {
    light
    dark
}

fn main() {
    labels := {
        Theme.light: 'Light'
        Theme.dark:  'Dark'
    }
    println(labels[Theme.dark])
    println(labels[Theme.light])
}
```
```output
Dark
Light
```

## गहराई में जाना

### वैल्यूज़ अलग-अलग होनी चाहिए

एक ही वैल्यू वाले दो वेरिएंट कंपाइल एरर हैं:

```v ignore
enum Dup {
    x = 1
    y = 1 // error: enum value `1` already exists
}
```

जब डुप्लिकेट जान-बूझकर हों - जैसे एक ही स्थिति के एलियास - तो कंपाइलर `@[_allow_multiple_values]`
सुझाता है, लेकिन इसे कम इस्तेमाल करें, क्योंकि `str()` और `from()` डुप्लिकेट्स में से सिर्फ़ एक का नाम ले सकते हैं।

### सिर्फ़ बराबरी परिभाषित है

`==` और `!=` enums पर चलते हैं; क्रम नहीं:

```v ignore
enum Color {
    red
    green
}

fn main() {
    println(Color.red < Color.green) // error: only `==` and `!=` are defined on `enum`
}
```

जब तुलना या अंकगणित चाहिए तो `int()` से कन्वर्ट करें।

### इंटीजर को enum में कास्ट करना असुरक्षित है

`E.from(n)` जाँचा जाता है; कच्चा कास्ट नहीं, और V चाहता है कि आप यह कहें:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := unsafe { Color(2) }
    println(c)
}
```
```output
blue
```

### Enum matches एक्सहॉस्टिवनेस के लिए नहीं जाँचे जाते

Sum type पर match के विपरीत, enum पर match को हर
वेरिएंट कवर करना ज़रूरी नहीं। अगर वैल्यू किसी ब्रांच में न आए, तो नतीजा अपरिभाषित है - अक्सर ज़ीरो
वैल्यू, कभी-कभी उससे बुरा। हमेशा हर वेरिएंट कवर करें, या `else` जोड़ें।

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| एक ही वैल्यू वाले दो वेरिएंट | `` enum value `1` already exists `` | हर एक को अलग वैल्यू दें, या `@[_allow_multiple_values]` से अनुमति दें |
| `Color.red < Color.green` | `` only `==` and `!=` are defined on `enum` `` | `int(a) < int(b)` की तुलना करें |
| `unsafe` के बिना `Color(2)` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | `Color.from(2)` इस्तेमाल करें |
| enum पर गैर-एक्सहॉस्टिव `match` | कंपाइल हो जाता है; बिना मिली वैल्यू अपरिभाषित नतीजा देती है | हर वेरिएंट सूचीबद्ध करें या `else` जोड़ें |
| `str()` से कस्टम लेबल की उम्मीद | यह आइडेंटिफ़ायर लौटाता है जब तक आप ओवरराइड न करें | `fn (e E) str() string` परिभाषित करें |

## रेफरेंस

| रूप | अर्थ |
|---|---|
| `enum E { a b c }` | वैल्यू `0`, `1`, `2` वाले वेरिएंट |
| `enum E { a = 10 b }` | स्पष्ट और जारी वैल्यूज़ |
| `enum E as u8` | संकरा अंडरलाइंग इंटीजर टाइप |
| `@[flag] enum E` | बिट फ़्लैग: `1`, `2`, `4`, ... |
| `E.a` / `.a` | क्वालिफ़ाइड / छोटा वेरिएंट रूप |
| `int(e)` | अंडरलाइंग इंटीजर |
| `e.str()` | वेरिएंट का नाम, या आपका ओवरराइड |
| `E.from(n)` | इंटीजर से `!E` |
| `unsafe { E(n) }` | इंटीजर से बिना जाँच कास्ट |

## एक्सरसाइज़

1. ट्रैफ़िक लाइट को ऐसे enum के रूप में मॉडल करें जिसमें `next()` मेथड red, green, yellow घुमाता हो।
2. हफ़्ते के दिनों के लिए enum लिखें जिसमें `is_weekend() bool` मेथड हो।
3. Permissions के `@[flag]` enum को `read`, `write`, `exec` वैल्यूज़ दें; दो को जोड़ें और हर एक को `has()` से जाँचें।

## अगला

[Sum Types](ch06-02-sum-types.md)
