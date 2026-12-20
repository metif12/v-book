# कंपाइल-टाइम लूप

`$for` अपने बॉडी को हर उस आइटम के लिए एक बार खोलता है जिसे कंपाइलर जानता है। दो
रोज़मर्रा के स्रोत हैं कंपाइल-टाइम स्ट्रिंग के सेगमेंट और enum की वैल्यूज़:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

हर इटरेशन जनरेट किया कोड है: `segment` अपने स्कोप में एक स्ट्रिंग लिटरल है, और `$if`
हर एक के लिए अलग से तय होता है।
## कंपाइल-टाइम रिफ़्लेक्शन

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

