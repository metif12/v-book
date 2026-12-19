# अध्याय 17: एडवांस्ड फ़ीचर्स

V का ज़्यादातर हिस्सा साधारण कोड है: वैल्यूज़, फ़ंक्शन, कंट्रोल फ़्लो। यह अध्याय
उसके ऊपर की परत के बारे में है - भाषा के वे हिस्से जो तब चलते हैं जब प्रोग्राम अभी कंपाइल हो रहा होता है। एट्रिब्यूट्स कंपाइलर को किसी
डिक्लेरेशन के बारे में कुछ बताते हैं, `$if` और `$for` तय करते हैं कि प्रोग्राम में क्या होगा, और
ऑपरेटर ओवरलोडिंग व कंपाइल-टाइम रिफ़्लेक्शन किसी टाइप को खुद को बताने देते हैं। ठीक से इस्तेमाल करें तो
वे दोहराव हटा देते हैं और रन टाइम पर कुछ खर्च नहीं करते।


## In this chapter

- [Attributes](ch17-01-attributes.md)
- [Compile-time Conditions](ch17-02-compile-time-conditions.md)
- [Compile-time Loops](ch17-03-compile-time-loops.md)

## गहराई में जाना

### जेनरिक कोड में `$if`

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

### `$d` से `-d` वैल्यू पढ़ना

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

### बिल्ड पर निर्भर एट्रिब्यूट्स

`@[if condition]` किसी डिक्लेरेशन को तभी कंपाइल करता है जब शर्त पूरी हो, और इसी तरह
डिबग-केवल हेल्पर डिबग बिल्ड्स में रहता है और रिलीज़ बिल्ड्स में गायब हो जाता है:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

सिर्फ़ वे फ़ंक्शन `@[if]` रख सकते हैं जो कुछ नहीं लौटाते, क्योंकि कॉलर ऐसी वैल्यू
इस्तेमाल नहीं कर सकता जो शायद मौजूद न हो।

### कंपाइल-टाइम रिफ़्लेक्शन

हर struct में मेटाडेटा होता है जिसे कंपाइलर पढ़ सकता है: उसकी
फ़ील्ड्स के नाम और टाइप्स, और उन पर लिखे एट्रिब्यूट्स। `$for field in T.fields` उस
मेटाडेटा पर चलता है, और `$if field.typ is ...` उसे संकुचित करता है।

```v
struct User {
    id    int    @[json: 'userId'; required]
    name  string
    email string
}

fn main() {
    u := User{id: 1, name: 'Alice', email: 'alice@example.com'}
    $for field in User.fields {
        $if field.typ is string {
            value := u.$(field.name)
            println('${field.name} = ${value}')
        }
        for attr in field.attrs {
            println('  ${field.name} attr: ${attr}')
        }
    }
}
```
```output
id attr: json: 'userId'
  id attr: required
name = Alice
email = alice@example.com
```

`u.$(field.name)` कंपाइल-टाइम नाम से फ़ील्ड एक्सेस है। यह सिर्फ़
स्ट्रिंग इंटरपोलेशन के बाहर चलता है - पहले इसे किसी लोकल में असाइन करें।

यही तंत्र हर फ़ील्ड के लिए एक बार वैलिडेशन कोड लिख देता है:

```v
struct Config {
    host    string
    port    int
    timeout f64
}

fn validate_config(c Config) ! {
    $for field in Config.fields {
        $if field.typ is string {
            if c.$(field.name).len == 0 {
                return error('${field.name} must not be empty')
            }
        } $else $if field.typ is int {
            if c.$(field.name) <= 0 {
                return error('${field.name} must be positive')
            }
        }
    }
}

fn main() {
    cfg := Config{
        host: 'localhost'
        port: 8080
        timeout: 30.0
    }
    validate_config(cfg) or {
        println('Config invalid: ${err}')
        return
    }
    println('Config is valid')
}
```
```output
Config is valid
```

लूप कंपाइल टाइम पर गायब हो जाता है: तैयार प्रोग्राम में तीनों फ़ील्ड्स के लिए खोली गई जाँचें होती हैं, और रन टाइम पर मेटाडेटा देखने वाला कुछ नहीं।

Sum types भी अपने वेरिएंट इसी तरह उजागर करते हैं:

```v
type Value = int | string

fn main() {
    $for v in Value.variants {
        $if v.typ is int {
            println('int variant')
        } $else {
            println('string variant')
        }
    }
}
```
```output
int variant
string variant
```

मेथड्स पर भी रिफ़्लेक्शन हो सकता है। `$method()` उस मेथड को कॉल करता है जिसे लूप
अभी देख रहा है:

```v
struct Calc {}

fn (c Calc) double(n int) int {
    return n * 2
}

fn (c Calc) triple(n int) int {
    return n * 3
}

fn main() {
    c := Calc{}
    $for m in Calc.methods {
        $if m.return_type is int {
            result := c.$method(5)
            println('${m.name}: ${result}')
        }
    }
}
```
```output
double: 10
triple: 15
```

### ऑपरेटर ओवरलोडिंग

V ऑपरेटर ओवरलोडिंग के बारे में जान-बूझकर रूढ़िवादी है, लेकिन यूज़र-परिभाषित टाइप्स पर कुछ चुनिंदा ऑपरेटर्स के लिए
इसे अनुमति देता है। ऑपरेटर वह मेथड है जिसका नाम वही ऑपरेटर है:

```v
struct Vec2 {
    x int
    y int
}

fn (a Vec2) + (b Vec2) Vec2 {
    return Vec2{x: a.x + b.x, y: a.y + b.y}
}

fn (a Vec2) - (b Vec2) Vec2 {
    return Vec2{x: a.x - b.x, y: a.y - b.y}
}

fn (a Vec2) * (b Vec2) Vec2 {
    return Vec2{x: a.x * b.x, y: a.y * b.y}
}

fn (a Vec2) str() string {
    return '(${a.x}, ${a.y})'
}

fn main() {
    a := Vec2{x: 10, y: 20}
    b := Vec2{x: 2, y: 4}
    println(a + b)
    println(a - b)
    println(a * b)
    mut c := a
    c += b
    println(c)
}
```
```output
(12, 24)
(8, 16)
(20, 80)
(12, 24)
```

`+` परिभाषित करना `+=` भी बना देता है, और `==` तथा `<` परिभाषित करना `!=`,
`>`, `<=` और `>=` बना देता है - इसलिए वे चार खुद नहीं लिखे जा सकते:

```v
struct Version {
    major int
    minor int
}

fn (a Version) == (b Version) bool {
    return a.major == b.major && a.minor == b.minor
}

fn (a Version) < (b Version) bool {
    if a.major != b.major {
        return a.major < b.major
    }
    return a.minor < b.minor
}

fn main() {
    a := Version{major: 1, minor: 2}
    b := Version{major: 2, minor: 0}
    println(a == b)
    println(a != b)
    println(a < b)
    println(a > b)
    println(a <= b)
    println(a >= b)
}
```
```output
false
true
true
false
true
false
```

इंडेक्सिंग `[]` से ओवरलोड होती है, और इंडेक्स से असाइनमेंट `[]=` से:

```v
struct Grid {
mut:
    data [][]int
}

fn (g Grid) [] (row int) []int {
    return g.data[row]
}

fn (mut g Grid) []= (row int, value []int) {
    g.data[row] = value
}

fn main() {
    mut g := Grid{
        data: [[1, 2, 3], [4, 5, 6]]
    }
    println(g[1])
    g[0] = [7, 8, 9]
    println(g[0])
}
```
```output
[4, 5, 6]
[7, 8, 9]
```

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| वैल्यू लौटाने वाले फ़ंक्शन पर `@[if debug]` | कंपाइल एरर: सिर्फ़ वे फ़ंक्शन जो वैल्यू नहीं लौटाते, `@[if debug]` टैग रख सकते हैं | पैरामीटर से लौटाएँ, या `$if` बॉडी में ले जाएँ |
| `$for x in some_array` | बॉडी चुपचाप कभी नहीं चलती - `$for` रन-टाइम लूप नहीं है | ऐरे के लिए सामान्य `for` इस्तेमाल करें |
| `println('${u.$(field.name)}')` | पार्स एरर: unexpected token `${`, expecting name | इसे लोकल में पढ़ें: `value := u.$(field.name)` |
| `>` या `!=` परिभाषित करना | कंपाइल एरर: वे `==` और `<` से अपने आप बनते हैं | इसके बजाय `==` और `<` परिभाषित करें |
| `unsafe` के बाहर `@[unsafe]` फ़ंक्शन कॉल करना | चेतावनी: must be called from an `unsafe` block | कॉल को `unsafe { }` में लपेटें |
| `$if sizeof(int) == 1` | कंपाइल एरर: cannot evaluate the condition at compile time | रन-टाइम `if` इस्तेमाल करें, या समर्थित `$if` के अंदर `$compile_error` |

## रेफरेंस

### एट्रिब्यूट्स

| एट्रिब्यूट | असर |
|---|---|
| `@[deprecated]` | जहाँ डिक्लेरेशन इस्तेमाल हो वहाँ चेतावनी दें |
| `@[deprecated: 'reason']` | वही, चेतावनी में कारण के साथ |
| `@[inline]` / `@[noinline]` | C कंपाइलर से फ़ंक्शन इनलाइन करने (या न करने) को कहें |
| `@[unsafe]` | फ़ंक्शन को असुरक्षित चिह्नित करें; `unsafe` के बाहर कॉलरों को चेतावनी |
| `@[if flag]` | डिक्लेरेशन सिर्फ़ तब कंपाइल करें जब `flag` पूरी हो; फ़ंक्शन को कुछ नहीं लौटाना चाहिए |
| `@[direct_array_access]` | फ़ंक्शन में प्रोग्रामर के ऐरे इंडेक्स पर भरोसा करें, बाउंड्स जाँच छोड़कर |
| `@[heap]` | struct को हमेशा हीप पर एलोकेट करें (देखें [अध्याय 18](ch18-memory-management.md)) |
| `@[packed]` | struct फ़ील्ड्स बिना पैडिंग के पैक करें (देखें [अध्याय 18](ch18-memory-management.md)) |

### कंपाइल-टाइम रूप

| रूप | अर्थ |
|---|---|
| `$if cond { } $else { }` | सिर्फ़ मिलती ब्रांच कंपाइल करें |
| `$if flag ? { }` | `-d flag` पर ब्रांच |
| `$if cond { a } $else { b }` | वही, एक्सप्रेशन के रूप में |
| `$for field in T.fields` | struct फ़ील्ड्स पर खोलें |
| `$for e in T.values` | enum वैल्यूज़ पर खोलें |
| `$for v in T.variants` | sum type वेरिएंट्स पर खोलें |
| `$for m in T.methods` | मेथड्स पर खोलें |
| `$for a in T.attributes` | डिक्लेरेशन एट्रिब्यूट्स पर खोलें |
| `$for part in 'a/b'.split('/')` | कंपाइल-टाइम स्ट्रिंग स्प्लिट पर खोलें |
| `$d('name', default)` | `-d name=value` की वैल्यू पढ़ें |
| `$(field.name)` | रिफ़्लेक्ट किए नाम से फ़ील्ड एक्सेस करें |
| `$method(args)` | रिफ़्लेक्ट किए नाम से मेथड कॉल करें |
| `$embed_file(path)` | कंपाइल टाइम पर फ़ाइल को एक्ज़ीक्यूटेबल में एम्बेड करें |
| `$compile_error('msg')` / `$compile_warn('msg')` | कंपाइलेशन रोकें / चेतावनी दें |

### `$if` शर्तें

| शर्त | कब सच |
|---|---|
| `windows`, `linux`, `macos` | उस OS के लिए बिल्ड |
| `x64` | 64-बिट टार्गेट के लिए बिल्ड |
| `debug` | `-g` के साथ बिल्ड |
| `test` | `v test` से बिल्ड |
| `prealloc` | `-prealloc` के साथ बिल्ड |
| `autofree` | `-autofree` के साथ बिल्ड |
| `ownership` | `-ownership` के साथ बिल्ड |
| `gcboehm` | Boehm कलेक्टर का उपयोग |
| `vgc` | V के अपने कलेक्टर का उपयोग |
| `myflag ?` | `-d myflag` के साथ बिल्ड |

### जो ऑपरेटर्स ओवरलोड कर सकते हैं

| ऑपरेटर | मेथड रूप | नोट्स |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | संयुक्त असाइनमेंट बन जाता है |
| `< ==` | `fn (a T) < (b T) bool` | `> <= >=` और `!=` बनाते हैं |
| `[]` | `fn (a T) [] (i int) E` | इंडेक्स पढ़ना |
| `[]=` | `fn (mut a T) []= (i int, v E)` | इंडेक्स लिखना |

## एक्सरसाइज़

1. किसी फ़ंक्शन के चारों ओर `@[deprecated: 'use area2']` रैपर लिखें, उसे कॉल करें, और चेतावनी पढ़ें।
2. `fn sum[T](values []T) T` लिखें जो `$if T is int { ... } $else $if T is f64 { ... }` से सिर्फ़ संख्यात्मक `T` के लिए कंपाइल हो।
3. एक `validate` मेथड जोड़ें जो `$for field in Config.fields` से खाली स्ट्रिंग्स रद्द करे, और एक फ़ील्ड पर `@[json: 'name']` एट्रिब्यूट जिसे लूप प्रिंट करे।

## अगला

[अध्याय 18: मेमोरी मैनेजमेंट](ch18-memory-management.md)
