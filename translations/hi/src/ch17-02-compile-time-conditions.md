# Compile-time Conditions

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
