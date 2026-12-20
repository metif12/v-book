# कंपाइल-टाइम शर्तें

`$if` वह `if` है जिसे कंपाइलर मूल्यांकित करके हटा देता है। जो ब्रांच झूठी है वह
कंपाइल ही नहीं होती, इसलिए उसमें ऐसा कोड भी हो सकता है जो सिर्फ़
दूसरे प्लेटफ़ॉर्म पर मौजूद है।

```v
fn main() {
    $if debug {
        println('debug build')
    } $else {
        println('release build')
    }
    $if custom ? {
        println('custom flag set')
    } $else {
        println('no custom flag')
    }
}
```
```output
release build
no custom flag
```

`debug` वह फ़्लैग है जो `v -g` सेट करता है। `custom ?` आपका अपना फ़्लैग है: `?` का मतलब
"क्या `-d custom` दिया गया?", इसलिए `v -d custom run main.v` उस ब्रांच को पलट देता है। वही
रूप बिल्ट-इन फ़्लैगों पर चलता है - `$if windows`, `$if x64`,
`$if prealloc`, `$if ownership` - और पूरी सूची रेफरेंस सेक्शन में है।
## जेनरिक कोड में `$if`

जेनरिक फ़ंक्शन के अंदर टाइप पैरामीटर `T` कंपाइल टाइम पर ज्ञात है, इसलिए
`$if T is ...` एक फ़ंक्शन को हर टाइप के लिए अलग बॉडी रखने देता है - न इंटरफ़ेस,
न रन-टाइम टाइप जाँच:

```v
fn describe[T](value T) string {
    $if T is int {
        return 'int: ${value}'
    } $else $if T is string {
        return 'string: ${value}'
    } $else {
        return 'other: ${value}'
    }
}

fn main() {
    println(describe(42))
    println(describe('hi'))
    println(describe(1.5))
}
```
```output
int: 42
string: hi
other: 1.5
```

## `$d` से `-d` वैल्यू पढ़ना

`-d` फ़्लैग कोई वैल्यू ले जा सकता है, और `$d('name', default)` उसे कंपाइल
टाइम पर पढ़ता है। टाइप डिफ़ॉल्ट का पालन करता है:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` `level = 3` प्रिंट करता है; बिना फ़्लैग डिफ़ॉल्ट
इस्तेमाल होता है।

