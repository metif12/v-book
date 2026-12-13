# Result Type

Result वह वैल्यू है जो फ़ेलियर ले जा सकती है: `!T` या तो एक `T` है या एक एरर।
एक्सेप्शन के विपरीत, एरर एक साधारण वैल्यू है जो कॉलर को लौटाई जाती है, इसलिए
कोई स्टैक नहीं खोलता और आपके कोड से आगे कुछ नहीं फेंका जाता। कंपाइलर
आपसे इसे देखवाता है।

## मूल बातें

`!T` लौटाने वाला फ़ंक्शन या तो वैल्यू लौटाता है या एरर:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

`or` ब्लॉक फ़ेलियर पर चलता है। यहाँ फ़ेलियर ब्रांच प्रिंट करके लौट जाती है, इसलिए
सफलता का रास्ता `n` सीधे इस्तेमाल कर सकता है।

## एरर वैल्यू

`or` ब्लॉक के अंदर फ़ेलियर `err` के रूप में उपलब्ध है, एक `IError` जिसमें
संदेश और एक संख्यात्मक कोड होता है:

```v
fn fail() !int {
    return error_with_code('quota exceeded', 429)
}

fn main() {
    fail() or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
429: quota exceeded
```

`error('message')` कोड 0 वाला एरर बनाता है; `error_with_code` दोनों सेट करता है।
स्टैंडर्ड लाइब्रेरी से आने वाले एरर्स अक्सर कोड भी रखते हैं - गायब फ़ाइल के लिए `os`
एरर का कोड 2 होता है।

एक असली फ़ेलियर का रास्ता, पार्सर के बनाए संदेश के साथ:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('4x') or {
        println('Failed to parse: ${err.msg()}')
        -1
    }
    println(n)
}
```
```output
Failed to parse: strconv.atoi: parsing "4x": invalid radix 10 character
-1
```

## फ़ेलियर संभालना

`or` ब्लॉक फ़ॉलबैक वैल्यू बना सकता है:

```v
import strconv

fn parse(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    println(parse('7') or { 0 })
    println(parse('x') or { -1 })
    x := parse('8') or { panic(err) }
    println(x)
}
```
```output
7
-1
8
```

यह फ़ंक्शन से बाहर भी निकल सकता है: `or { return err }` फ़ेलियर को बिना बदले आगे भेजता
है, और `or { panic(err) }` रोक देता है।

`if` गार्ड सफलता पर खोलता है, और उसकी `else` ब्रांच के पास `err` होता है:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn main() {
    if age := check_age(30) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
    if age := check_age(-1) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 30
bad: age cannot be negative
```

## आगे फैलाना

किसी कॉल के बाद `!` एरर को आपके कॉलर तक लौटा देता है:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age)!
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    println(enter(-1) or { 'denied' })
}
```
```output
welcome, 30
denied
```

`or { return err }` वही काम स्पष्ट रूप से करता है, और तब का मुहावरा है जब
बीच में कुछ कोड चलाना हो:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age) or { return err }
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    enter(-1) or { println('top: ${err.msg()}') }
}
```
```output
welcome, 30
top: age cannot be negative
```

## गहराई में जाना

**Result कोई वैल्यू नहीं भी ले जा सकती।** अकेला `!` मतलब "फ़ेल हो सकता है, सफलता पर
कुछ नहीं" - किसी वैलिडेशन या लिखने की शक्ल:

```v
fn check(ok bool) ! {
    if !ok {
        return error('check failed')
    }
}

fn main() {
    check(true) or { println('unreachable') }
    check(false) or { println('caught ${err.msg()}') }
}
```
```output
caught check failed
```

**Result कई वैल्यूज़ ले जा सकती है।** `!(int, int)` एक जोड़ी या एरर है,
और `or` एक जोड़ी देता है:

```v
fn pair(s string) !(int, int) {
    parts := s.split('-')
    if parts.len != 2 {
        return error('need two parts')
    }
    return parts[0].int(), parts[1].int()
}

fn main() {
    a, b := pair('3-4') or { 0, 0 }
    println('${a} ${b}')
    c, d := pair('bad') or { -1, -1 }
    println('${c} ${d}')
}
```
```output
3 4
-1 -1
```

**`main` result नहीं लौटा सकता।** `fn main() !` कंपाइल एरर है: `main`
वैल्यू नहीं लौटा सकता। फ़ेलियर `main` के अंदर संभालें।

**`?` और `!` एक-दूसरे के बदले नहीं हैं।** result कॉल पर `?` इस्तेमाल करना
डेप्रिकेटेड है - कंपाइलर कहता है "propagating a Result like an Option is
deprecated, use `r(n)!`"। option कॉल पर `!` कंपाइल एरर है ("to
propagate a Result, the call must also return a Result type")।

**Channels बंद होने पर फ़ेलियर बता सकते हैं।** `ch.close(error('...'))` चैनल में
एरर रखता है; बफ़र खाली होने पर उससे पढ़ने पर `or`
ब्लॉक उस एरर के साथ `err` में चलता है:

```v
fn main() {
    ch := chan int{cap: 1}
    ch <- 7
    ch.close(error('producer stopped'))
    println(<-ch or { -1 })
    x := <-ch or {
        println('err: ${err.msg()}')
        -2
    }
    println(x)
}
```
```output
7
err: producer stopped
-2
```

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| `x := f()` जब `f` `!T` लौटाता है | कंपाइल एरर: कॉल के पास `or` ब्लॉक या `!` होना चाहिए | `or { ... }` या `!` जोड़ें |
| Statement के रूप में result छोड़ देना | चेतावनी: इसमें `or` ब्लॉक या `!` होना चाहिए | उसे संभालें |
| Result पर `r()?` | डेप्रिकेशन एरर | `r()!` |
| Option पर `o()!` | कंपाइल एरर: कॉल को Result लौटाना चाहिए | `o()?` या `or` |
| `fn main() !` | कंपाइल एरर: `main` वैल्यू नहीं लौटा सकता | एरर `main` में संभालें |
| `or`/`else` के बाहर `err` इस्तेमाल करना | अनिर्दिष्ट नाम | कोड ब्लॉक के अंदर ले जाएँ |
| `!T` कॉल के लिए बिना वैल्यू वाला `or` ब्लॉक | कंपाइल एरर: ब्लॉक को `T` देना चाहिए | वैल्यू लौटाएँ, या `return`/`panic` |

## रेफरेंस

| रूप | अर्थ |
|---|---|
| `!T` | एक `T` या एक `IError` |
| `!` | फ़ेल हो सकता है, कोई सफलता वैल्यू नहीं |
| `error('message')` | कोड 0 वाला एरर |
| `error_with_code('message', code)` | कोड वाला एरर |
| `x or { fallback }` | खोलें, या फ़ॉलबैक इस्तेमाल करें |
| `x or { return err }` | खोलें, या आगे फैलाएँ |
| `x or { panic(err) }` | खोलें, या रोक दें |
| `x!` | एरर फैलाएँ (कॉलर `!T` लौटाता है) |
| `if x := f() { } else { }` | खोलें; `else` में `err` उपलब्ध है |
| `err.msg()`, `err.code()` | एरर का संदेश और कोड |
| `!(A, B)` | कई वैल्यूज़ वाला result |

## एक्सरसाइज़

1. `safe_div(a int, b int) !int` लिखें जो `b == 0` होने पर
   `error('division by zero')` लौटाए। इसे एक बार डिफ़ॉल्ट से और एक बार `return err` से संभालें।
2. एक `!(int, int)` फ़ंक्शन लिखें और उसे `or` ब्लॉक में डिस्ट्रक्चर करें।
3. एक चैनल खोलें, उसे `error('stopped')` से बंद करें, और receive के `or` ब्लॉक से
   संदेश प्रिंट करें।

## अगला

[कस्टम एरर](ch09-03-custom-errors.md)
