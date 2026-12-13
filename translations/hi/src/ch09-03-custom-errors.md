# कस्टम एरर

V का एरर टाइप इंटरफ़ेस `IError` है: जिसके पास `msg() string` और
`code() int` हो वह एरर है। लाइब्रेरी एक वाक्य के बजाय डेटा ले जाने वाला
संरचित एरर लौटा सकती है, और कॉलर संदेश से मिलान किए बिना तय कर सकता है कि किसी खास फ़ेलियर का क्या मतलब है।

## मूल बातें

जो भी टाइप दोनों मेथड्स इम्प्लीमेंट करता है वह एरर है:

```v
struct ValidationError {
    field   string
    message string
}

fn (e ValidationError) msg() string {
    return 'invalid ${e.field}: ${e.message}'
}

fn (e ValidationError) code() int {
    return 100
}

fn validate_age(age int) ! {
    if age < 0 {
        return ValidationError{
            field:   'age'
            message: 'must not be negative'
        }
    }
}

fn main() {
    validate_age(-1) or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
100: invalid age: must not be negative
```

जो फ़ंक्शन फ़ेल हो सकता है वह result लौटाता है: बिना सफलता वैल्यू के result के लिए `!`,
या जो एक ले जाए उसके लिए `!T`।

## एरर का डेटा पढ़ना

कस्टम एरर एक साधारण struct वैल्यू है जो `!` फ़ंक्शन से लौटाई जाती है। इसलिए कि
यह struct है, कॉलर टाइप जाँच के बाद उसकी फ़ील्ड्स पढ़ सकता है:

```v
struct RangeError {
    value int
    max   int
}

fn (e RangeError) msg() string {
    return '${e.value} is above ${e.max}'
}

fn (e RangeError) code() int {
    return 422
}

fn check(n int) !int {
    if n > 10 {
        return RangeError{
            value: n
            max:   10
        }
    }
    return n
}

fn main() {
    check(12) or {
        if err is RangeError {
            println('bad value: ${err.value}, max ${err.max}')
        }
    }
}
```
```output
bad value: 12, max 10
```

`err is RangeError` डायनामिक टाइप जाँचता है और ब्रांच के अंदर `err` को उसी में खोल देता है।

## एरर टाइप पर मैच करना

`match` `is` का बहु-मार्गी रूप है:

```v
struct NotFoundError {
    key string
}

fn (e NotFoundError) msg() string {
    return 'missing ${e.key}'
}

fn (e NotFoundError) code() int {
    return 300
}

struct LockedError {
    until i64
}

fn (e LockedError) msg() string {
    return 'locked until ${e.until}'
}

fn (e LockedError) code() int {
    return 301
}

fn lookup(k string) !string {
    if k == 'locked' {
        return LockedError{until: 5}
    }
    return NotFoundError{
        key: k
    }
}

fn main() {
    lookup('cache') or {
        match err {
            NotFoundError {
                println('missing ${err.key}')
            }
            LockedError {
                println('locked until ${err.until}')
            }
            else {
                println(err.msg())
            }
        }
    }
}
```
```output
missing cache
```

Sum type पर `match` के विपरीत, कंपाइलर नहीं जानता कि फ़ंक्शन कौन-कौन से एरर टाइप लौटा सकता है -
`err` एक `IError` इंटरफ़ेस है। `else` के बिना `match` बिना मिले एरर के लिए चुपचाप कुछ नहीं करता,
इसलिए `else` हमेशा लिखें:

```v
struct AError {
    x int
}

fn (e AError) msg() string {
    return 'A'
}

fn (e AError) code() int {
    return 1
}

struct BError {
    y string
}

fn (e BError) msg() string {
    return 'B'
}

fn (e BError) code() int {
    return 2
}

fn make(n int) !int {
    if n == 0 {
        return AError{x: 1}
    }
    return BError{y: 'b'}
}

fn main() {
    make(1) or {
        match err {
            AError {
                println('A ${err.x}')
            }
        }
        println('after match')
    }
}
```
```output
after match
```

सिर्फ़ `after match` प्रिंट होता है: `BError` किसी आर्म से नहीं मिला और कोई एरर
रिपोर्ट नहीं हुआ।

## कस्टम एरर आगे फैलाना

`or { return err }` एरर को बिना बदले, टाइप सहित आगे भेजता है:

```v
struct MenuError {
    missing string
}

fn (e MenuError) msg() string {
    return 'no such dish: ${e.missing}'
}

fn (e MenuError) code() int {
    return 200
}

fn order(dish string) !string {
    if dish == 'pizza' {
        return 'one pizza'
    }
    return MenuError{
        missing: dish
    }
}

fn order_for_table(table string, dish string) !string {
    ordered := order(dish) or { return err }
    return 'table ${table}: ${ordered}'
}

fn main() {
    ok := order_for_table('4', 'pizza') or { 'failed' }
    bad := order_for_table('4', 'soup') or { err.msg() }
    println('${ok} / ${bad}')
}
```
```output
table 4: one pizza / no such dish: soup
```

## गहराई में जाना

**`code()` ज़रूरी है।** सिर्फ़ `msg()` वाला struct एरर नहीं है। उसे
`IError` में कास्ट करने पर सटीक संदेश मिलता है - "`M` doesn't implement method `code` of
interface `IError`" - जबकि `!T` फ़ंक्शन से लौटाने पर सिर्फ़ यह कहता है कि इसे
result टाइप के रूप में इस्तेमाल नहीं किया जा सकता। खाली `Error` struct एम्बेड करना
0 का `code()` दे देता है:

```v
struct ParseError {
    Error
    text string
}

fn (e ParseError) msg() string {
    return 'cannot parse "${e.text}"'
}

fn parse(s string) !int {
    if s == '' {
        return ParseError{text: s}
    }
    return s.int()
}

fn main() {
    parse('') or {
        println('${err.msg()} code=${err.code()}')
    }
}
```
```output
cannot parse "" code=0
```

**`str()` `msg()` नहीं है।** `IError.str()` संदेश लौटाता है और कोड सकारात्मक होने पर उसे भी जोड़ देता है:

```v
struct QuotaError {
    used int
}

fn (e QuotaError) msg() string {
    return 'quota exceeded'
}

fn (e QuotaError) code() int {
    return 429
}

fn upload() !int {
    return QuotaError{
        used: 10
    }
}

fn main() {
    upload() or {
        println('msg: ${err.msg()}')
        println('str: ${err.str()}')
    }
}
```
```output
msg: quota exceeded
str: quota exceeded; code: 429
```

**`error()` खाली `Error` नहीं, `MessageError` लौटाता है।**
`error('plain')` का कोड 0 है, और उसके लिए `err is Error` झूठा है:

```v
fn main() {
    e := error('plain')
    println(e.msg())
    println(e.code())
    println(e is Error)
}
```
```output
plain
0
false
```

**एरर एक enum ले जा सकता है।** कोड किसी फ़ील्ड से निकाला जा सकता है, जो
संख्यात्मक कोड और संरचित डेटा को तालमेल में रखता है:

```v
enum Stage {
    parse
    validate
}

struct PipelineError {
    stage Stage
    text  string
}

fn (e PipelineError) msg() string {
    return '${e.stage}: ${e.text}'
}

fn (e PipelineError) code() int {
    return int(e.stage) + 1
}

fn run(s string) !int {
    if s == '' {
        return PipelineError{
            stage: .parse
            text:  'empty input'
        }
    }
    return 1
}

fn main() {
    run('') or {
        println('${err.code()}: ${err.msg()}')
        if err is PipelineError {
            println('stage=${err.stage}')
        }
    }
}
```
```output
1: parse: empty input
stage=parse
```

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| सिर्फ़ `msg()` वाला struct | कंपाइल एरर: यह `code()` इम्प्लीमेंट नहीं करता | `code()` जोड़ें, या `Error` एम्बेड करें |
| `else` के बिना `match err` | बिना मिले एरर्स चुपचाप अनदेखे रह जाते हैं | हमेशा `else` जोड़ें |
| `err` को ठोस टाइप मानना | यह एक `IError` है | `err is T` या `match` इस्तेमाल करें |
| डेटा को `error('...')` में चपटा करना | संरचना खो जाती है | Struct लौटाएँ |
| `str()` के `msg()` के बराबर होने की उम्मीद | `str()` कोड जोड़ता है | `msg()` इस्तेमाल करें |

## रेफरेंस

| रूप | अर्थ |
|---|---|
| `IError` | एरर इंटरफ़ेस: `msg() string`, `code() int` |
| `error('message')` | कोड 0 वाला `MessageError` |
| `error_with_code('message', code)` | कोड वाला `MessageError` |
| `err.msg()`, `err.code()`, `err.str()` | एरर का संदेश, कोड, और प्रदर्शन रूप |
| `err is T` | टाइप जाँच; ब्रांच के अंदर `err` एक `T` है |
| `match err { T { } else { } }` | एरर टाइप पर डिस्पैच |
| `struct E { Error }` | डिफ़ॉल्ट `code()` विरासत में लें |

## एक्सरसाइज़

1. एक `ConfigError` लिखें जो गायब config फ़ाइल का पाथ रखे, और उसे
   `load_config(path string) !` फ़ंक्शन से लौटाएँ।
2. `fn safe_div(a int, b int) ?int` और दो कॉल साइट लिखें: एक जो
   आगे फैलाए, एक जो डिफ़ॉल्ट डाल दे।
3. एक `!string` फ़ंक्शन को `?string` में बदलें और नोट करें कि हर कॉल साइट पर क्या बदला।
