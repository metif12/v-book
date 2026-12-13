# Option Type

Option वह वैल्यू है जो अनुपस्थित हो सकती है: `?T` या तो एक `T` है या `none`। V में
`null` नहीं है, इसलिए "यहाँ कुछ नहीं है" एक ऐसा टाइप है जिसे संभालना कंपाइलर आपसे करवाता है।
जो मैप लुकअप न मिले या जो खोज कुछ न पाए वह option लौटाती है।

## मूल बातें

`?T` लौटाने वाला फ़ंक्शन या तो वैल्यू लौटाता है या `none`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { -1 })
    println(half(7) or { -1 })
    println(half(10))
}
```
```output
5
-1
Option(5)
```

`or` ब्लॉक सिर्फ़ तभी चलता है जब नतीजा `none` हो, और उसका आखिरी एक्सप्रेशन
फ़ॉलबैक है। Option को सीधे प्रिंट करने पर उसका रैपर दिखता है: `Option(5)`।

## Option बनाना

किसी भी एक्सप्रेशन को कास्ट से option बनाया जा सकता है, और कई स्टैंडर्ड
ऑपरेशन पहले से option लौटाते हैं - जैसे मैप लुकअप:

```v
fn main() {
    a := ?int(42)
    b := ?int(none)
    println(a or { 0 })
    println(b or { 8080 })
    m := {
        'v': 1
    }
    println(m['v'] or { 0 })
    println(m['missing'] or { 0 })
}
```
```output
42
8080
1
0
```

Struct फ़ील्ड भी optional हो सकती है, और config "सेट नहीं है" ऐसे ही बताता है:

```v
struct Config {
mut:
    port ?int
}

fn main() {
    mut c := Config{}
    println(c.port or { 80 })
    c.port = 8080
    println(c.port or { 80 })
    c.port = none
    println(c.port or { 80 })
}
```
```output
80
8080
80
```

## अनरैपिंग

चार रूप ज़्यादातर कोड कवर कर देते हैं। पहला है डिफ़ॉल्ट:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { 0 })
    println(half(8) or { panic('no half') })
}
```
```output
5
4
```

दूसरा फ़ंक्शन से बाहर निकलता है - `main` में `or { return }`, किसी और option
फ़ंक्शन में `or { return none }`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn quarter(n int) ?int {
    h := half(n) or { return none }
    return h / 2
}

fn main() {
    println(quarter(8) or { -1 })
    println(quarter(7) or { -1 })
}
```
```output
2
-1
```

तीसरा है `if` गार्ड, जो सिर्फ़ अपनी सफलता ब्रांच में खोलता है:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    if x := half(10) {
        println('half is ${x}')
    } else {
        println('no half')
    }
    if x := half(7) {
        println('half is ${x}')
    } else {
        println('no half')
    }
}
```
```output
half is 5
no half
```

चौथा `?` से `none` को कॉलर तक फैलाता है:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

`?` सिर्फ़ ऐसे फ़ंक्शन में मान्य है जो खुद option लौटाता हो।

## गहराई में जाना

**`or` को वैल्यू टाइप देना चाहिए, या बाहर निकलना चाहिए।** `x or { none }` कंपाइल
एरर है: ब्लॉक को `int` देना चाहिए, `none` नहीं। जब फैलाना हो तो `or { return none }`
लिखें।

**Option बूलियन नहीं है।** `if x` जहाँ `x` `?int` है, "non-bool
type `?int` used as if condition" के साथ फ़ेल होता है। `if x != none`, `if` गार्ड, या `or` इस्तेमाल करें।

**`if x != none` सिर्फ़ ब्रांच के अंदर खोलता है।** बाहर `x` फिर option है:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    if x != none {
        println(x + 1)
    }
    println(x)
}
```
```output
6
Option(5)
```

पहली लाइन `6` प्रिंट करती है; दूसरी `Option(5)`, क्योंकि जाँच ने
वेरिएबल नहीं बदला।

**`match` भी नहीं खोलता।** `none` आर्म चलता है, लेकिन `else` ब्रांच के पास
अब भी option आता है:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    match x {
        none { println('none') }
        else { println('some ${x}') }
    }
}
```
```output
some Option(5)
```

यह `some Option(5)` प्रिंट करता है। जब खुली हुई वैल्यू चाहिए तो `or` या `if` गार्ड को प्राथमिकता दें।

**Options वैल्यू से तुलना होते हैं।** `==` और `!=` एक ही टाइप के दो options के बीच
और `none` के साथ चलते हैं:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    a := half(10)
    b := half(10)
    c := half(8)
    println(a == b)
    println(a == c)
    println(a == none)
}
```
```output
true
false
false
```

**`?` और `!` एक-दूसरे के बदले नहीं हैं।** `?` सिर्फ़ option फैलाता है; result
कॉल पर यह डेप्रिकेटेड है ("propagating a Result like an Option is
deprecated, use `r(n)!`")। option कॉल पर `!` कंपाइल एरर है।

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| `x := f()` जब `f` `?T` लौटाता है | कंपाइल एरर: कॉल के पास `or` ब्लॉक या `?` होना चाहिए | `or { ... }` जोड़ें या आगे फैलाएँ |
| `if x` जहाँ `x` `?int` है | कंपाइल एरर: गैर-bool टाइप | `if x != none` या `if` गार्ड |
| `or { none }` | कंपाइल एरर: ब्लॉक को `T` देना चाहिए | `or { return none }` |
| option फ़ंक्शन पर `f()!` | कंपाइल एरर: `!` Results फैलाता है | `f()?` या `or` |
| result फ़ंक्शन पर `r()?` | डेप्रिकेशन एरर | `r()!` |
| `if x != none` के बाद `x` को `int` की तरह इस्तेमाल करना | यह अब भी option है | इस्तेमाल ब्रांच के अंदर रखें |
| मानना कि `match` का `else` खोलता है | उसके पास अब भी option है | `or` या गार्ड इस्तेमाल करें |

## रेफरेंस

| रूप | अर्थ |
|---|---|
| `?T` | एक `T` या `none` |
| `none` | अनुपस्थित वैल्यू |
| `?int(x)` | स्पष्ट option वैल्यू |
| `x or { fallback }` | खोलें, या फ़ॉलबैक इस्तेमाल करें |
| `x or { return none }` | खोलें, या आगे फैलाएँ |
| `x or { panic('message') }` | खोलें, या रोक दें |
| `x?` | `none` फैलाएँ (कॉलर `?T` लौटाता है) |
| `if x := f() { } else { }` | सफलता ब्रांच में खोलें |
| `if x != none { }` | जाँचें, ब्रांच के अंदर खुला हुआ |
| `m[key]` | मैप लुकअप, पहले से option |
| `x == y`, `x == none` | Option बराबरी |

## एक्सरसाइज़

1. `first_even(items []int) ?int` लिखें जो पहला सम नंबर लौटाए, या
   `none`। इसे एक बार डिफ़ॉल्ट के साथ और एक बार `?` फैलाव के साथ कॉल करें।
2. किसी struct को एक optional फ़ील्ड दें। उसे `or` से पढ़ें, `none` असाइन करें, फिर से पढ़ें,
   और दोनों आउटपुट समझाएँ।
3. किसी `!int` फ़ंक्शन के अंदर से `?int` फ़ंक्शन कॉल करें। एरर पढ़ें, फिर
   उसे एक `or` ब्लॉक से ठीक करें जो एरर लौटाता हो।

## अगला

[Result Type](ch09-02-result-type.md)
