# मैप

मैप की/वैल्यू जोड़ों का कलेक्शन है: हर की एक बार आती है, और की खोजते समय मैप में चाहे कितनी भी एंट्रीज़ हों, खोज तेज़ रहती है। टाइप है
`map[K]V`, जहाँ `K` की टाइप है और `V` वैल्यू टाइप।

मैप सही औज़ार हैं जब आप चीज़ें गिन रहे हों, समूह बना रहे हों, या किसी चीज़ को नाम के नीचे याद रख रहे हों। इनका इटरेशन क्रम एक ब्यौरा है जिस पर आपको निर्भर नहीं बनना चाहिए, और यही एक तथ्य इनके बारे में बाकी सब चीज़ों से मिलाकर ज़्यादा बग पैदा करता है।

## मूल बातें

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Grace'] = 45
    println(ages['Ada'])
    println(ages.len)
    println(ages['Nobody'])
}
```
```output
36
2
0
```

पहली लाइन एक खाली मैप बनाती है। असाइनमेंट डालता या बदलता है, `.len`
एंट्रीज़ गिनता है, और कभी न सेट की गई की पढ़ने पर `V` की ज़ीरो वैल्यू मिलती है - यहाँ `0`। यह आखिरी व्यवहार जान-बूझकर है: इसी से काउंटर बिना पहले जाँच किए `m[k]++` लिखा जा सकता है।

लिटरल एक ही एक्सप्रेशन में मैप भरता है:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    println(prices['book'])
    println(prices.len)
}
```
```output
12
2
```

### क्या की मौजूद थी?

ज़ीरो वैल्यू के कारण छूटी की और संग्रहीत ज़ीरो में फ़र्क नहीं पड़ता। जब यह मायने रखे, तो `in` से सदस्यता जाँचें, या `or` से पढ़ें:

```v
fn main() {
    ages := {
        'Ada': 36
    }
    println('Ada' in ages)
    println('Alan' in ages)
    println(ages['Alan'] or { -1 })
    println(ages['Ada']!)
}
```
```output
true
false
-1
36
```

`ages['Alan']!` पैनिक करेगा - `V panic: map key does not exist` - क्योंकि `!`
मान लेता है कि की मौजूद है। जब न होना सामान्य हो तो `or` इस्तेमाल करें, और `!` सिर्फ़ तब जब न होना ऐसा बग हो जिसकी खबर आपको चाहिए।

### लिखना

लिखने के लिए `mut` चाहिए। मौजूदा की में असाइन करना उसकी वैल्यू बदल देता है:

```v
fn main() {
    mut capitals := map[string]string{}
    capitals['france'] = 'paris'
    capitals['france'] = 'PARIS'
    println(capitals['france'])

    mut counts := map[string]int{}
    counts['a']++
    counts['a']++
    println(counts['a'])
}
```
```output
PARIS
2
```

### इटरेट करना

मैप इटरेशन एक की और एक वैल्यू देता है। दोनों घोषित करनी पड़ती हैं - जो न चाहिए उसके लिए `_` इस्तेमाल करें:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut total := 0
    for _, price in prices {
        total += price
    }
    println(total)
}
```
```output
14
```

`for v in m` कंपाइल एरर है: `declare a key and a value variable when
ranging a map`.

**इटरेशन क्रम पर निर्भर न हों।** V के डॉक्स अभी इंसर्शन क्रम बताते हैं, लेकिन उस गारंटी को स्पष्ट रूप से बदला जा सकता है, इसलिए कभी भी इस पर लॉजिक न बनाएँ कि कौन सी की पहले आती है। जब आउटपुट स्थिर चाहिए, तो कीज़ इकट्ठा करके सॉर्ट करें:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut keys := prices.keys()
    keys.sort()
    for key in keys {
        println('${key}: ${prices[key]}')
    }
}
```
```output
book: 12
pencil: 2
```

### हटाना और खाली करना

```v
fn main() {
    mut cache := map[string]int{}
    for i in 0 .. 4 {
        cache['k${i}'] = i
    }
    assert cache.len == 4
    cache.delete('k1')
    assert cache.len == 3
    assert 'k1' !in cache
    cache.clear()
    assert cache.len == 0
}
```

## किसी भी टाइप की वैल्यूज़

मैप की वैल्यू खुद एक कलेक्शन हो सकती है, और समूहन व गिनती आम तौर पर ऐसे ही लिखी जाती है:

```v
fn main() {
    mut words := map[string][]int{}
    words['a'] << 1
    words['a'] << 2
    println(words['a'])
    println(words.len)
}
```
```output
[1, 2]
1
```

छूटी की पर `words['a']` खाली ऐरे पढ़ी जाती है, और `<<` फिर उसे भर देता है -
एंट्री लिखने से बनती है। नेस्टेड मैप लिखने में वैसा ही व्यवहार करते हैं:

```v
fn main() {
    mut m := map[string]map[string]int{}
    m['a']['b'] = 1
    println(m['a']['b'])
    println(m.len)
}
```
```output
1
1
```

छूटी नेस्टेड की पढ़ने पर फिर भी ज़ीरो वैल्यू मिलती है, इसलिए
`m['missing']['x']` `0` है; अंदर वाला मैप सिर्फ़ लिखने से बनता है।

## मैप रेफरेंस हैं

मैप वेरिएबल साझा डेटा की ओर इशारा करता है, और V 0.5.3 आपको असाइनमेंट से वह रेफरेंस कॉपी नहीं करने देता:

```v ignore
fn main() {
    m := {
        'a': 1
    }
    n := m // error: cannot copy map: call `move` or `clone` method (or use a reference)
}
```

स्वतंत्र कॉपी के लिए `.clone()` इस्तेमाल करें, या मैप किसी फ़ंक्शन को दें:

```v
fn add(mut m map[string]int) {
    m['x'] = 1
}

fn main() {
    mut m := map[string]int{}
    add(mut m)
    println(m.len)
    mut c := m.clone()
    c['y'] = 2
    println(m.len)
    println(c.len)
}
```
```output
1
1
2
```

Struct में रखा मैप उसके साथ साझा होता है जो फ़ील्ड पढ़ता है:

```v
struct Registry {
mut:
    counts map[string]int
}

fn (mut r Registry) add(word string) {
    r.counts[word]++
}

fn main() {
    mut r := Registry{}
    r.add('the')
    r.add('the')
    r.add('cat')
    println(r.counts['the'])
    println(r.counts.len)
}
```
```output
2
2
```

## कीज़

समर्थित की टाइप्स में स्ट्रिंग्स, इंटीजर्स, बूलियन, रून्स, enums और
फ़्लोट्स शामिल हैं:

```v
enum Color {
    red
    green
}

fn main() {
    mut by_color := map[Color]int{}
    by_color[.red] = 1
    println(by_color[.red])

    mut by_rune := map[rune]int{}
    by_rune[`a`] = 2
    println(by_rune[`a`])

    mut by_bool := map[bool]string{}
    by_bool[true] = 'yes'
    println(by_bool[true])

    mut by_float := map[f64]int{}
    by_float[1.5] = 3
    println(by_float[1.5])
}
```
```output
1
2
yes
3
```

Struct समर्थित की टाइप नहीं है:
`map key type 'Key' not supported`। ऐरे 0.5.3 में की के रूप में स्वीकार होते हैं, लेकिन
वे कंटेंट के बजाय आइडेंटिटी से हैश होते हैं - `[1, 2]` के नीचे संग्रहीत करके एक नए `[1, 2]` लिटरल से तलाश करने पर एंट्री नहीं मिलती। इसके बजाय स्ट्रिंग, इंटीजर या
enum की इस्तेमाल करें।

## गहराई में जाना

- **क्रम एक ब्यौरा है जिस पर निर्भर नहीं होना चाहिए।** आज यह इंसर्शन का पालन करता है,
  लेकिन डॉक्स उसे बदलने की अनुमति देते हैं; किसी भी क्रम को संयोग मानें।
- **`keys()` और `values()` मैप के इटरेशन क्रम का पालन करते हैं**, जिस पर आपको
  निर्भर नहीं होना चाहिए; आउटपुट के लिए इस्तेमाल करने से पहले उन्हें सॉर्ट करें।
- **बराबरी कंटेंट की तुलना करती है।** `m == n` तब सच है जब दोनों मैप की कीज़ और वैल्यूज़
  एक जैसी हों, नेस्टेड वैल्यूज़ सहित:

  ```v
  fn main() {
      a := {
          'x': 1
      }
      b := {
          'x': 1
      }
      c := {
          'x': 2
      }
      println(a == b)
      println(a == c)
  }
  ```
```output
true
false
```

- **इटरेट करते समय हटाना या डालना** आसानी से गड़बड़ हो जाता है। पहले
  कीज़ इकट्ठा करें, फिर हटाएँ या अपडेट करें।
- **`for k, mut v in m` वैल्यूज़ को जगह पर बदलता है**, जो मैप को
  सामान्य करने के लिए सुविधाजनक है:

  ```v
  fn main() {
      mut m := {
          'a': 1
      }
      for _, mut v in m {
          v += 10
      }
      println(m['a'])
  }
  ```
```output
11
```

- **मैप लुकअप हैश लुकअप है।** औसत कीमत एंट्रीज़ की संख्या के साथ नहीं बढ़ती, इसलिए सदस्यता के लिए मैप ऐरे स्कैन करने से बेहतर है।

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| `for v in m` | `declare a key and a value variable when ranging a map` | `for k, v in m` या `for _, v in m` |
| `n := m` | `cannot copy map: call move or clone method` | `m.clone()`, या इसे किसी फ़ंक्शन को दें |
| मैप के इटरेशन क्रम पर निर्भर होना | डॉक्स क्रम बदलने की अनुमति देते हैं | पहले कीज़ सॉर्ट करें |
| छूटी की को एरर मानना | आपको ज़ीरो वैल्यू मिलती है, या `!` के साथ पैनिक | `in` या `or` इस्तेमाल करें |
| `m['missing']!` | `V panic: map key does not exist` | `or { ... }` इस्तेमाल करें |
| की के रूप में struct | `map key type 'Key' not supported` | स्ट्रिंग या enum इस्तेमाल करें |
| ऐरे को की बनाकर कंटेंट बराबरी की उम्मीद | लुकअप आइडेंटिटी से होता है; नया लिटरल नहीं मिलता | स्ट्रिंग की इस्तेमाल करें |
| `mut` के बिना मैप में लिखना | `` `m` is immutable, declare it with `mut` to make it mutable `` | `mut m := ...` |

## रेफरेंस

| रूप | अर्थ |
|---|---|
| `map[K]V{}` | खाली मैप |
| `{'a': 1, 'b': 2}` | लिटरल (टाइप अनुमानित) |
| `m[k]` | पढ़ें, न मिलने पर ज़ीरो वैल्यू |
| `m[k] = v` | डालें या बदलें (`mut` चाहिए) |
| `m[k]++` | बढ़ाएँ, ज़ीरो से शुरू करके |
| `k in m`, `k !in m` | सदस्यता |
| `m[k] or { default }` | फ़ॉलबैक के साथ पढ़ें |
| `m[k]!` | पढ़ें, न मिलने पर पैनिक |
| `m.len` | एंट्रीज़ की संख्या |
| `m.delete(k)`, `m.clear()` | एक / सब हटाएँ |
| `m.keys()`, `m.values()` | कीज़ / वैल्यूज़ (क्रम पर निर्भर न हों) |
| `m.clone()` | स्वतंत्र कॉपी |
| `m == n` | कंटेंट बराबरी |
| `for k, v in m`, `for k, mut v in m` | इटरेट करें (क्रम पर निर्भर न हों) |

## एक्सरसाइज़

1. `fn invert(m map[string]int) map[int]string` लिखें।
2. एक फ़ंक्शन लिखें जो स्ट्रिंग्स के स्लाइस में सबसे आम शब्द बताए।
3. अनुमान लगाएँ कि `map[[]int]bool` क्या करता है जब आप एक ऐरे के नीचे संग्रहीत करें और
   बराबर लिटरल से तलाश करें, फिर इसे जाँचें और नतीजा समझाएँ।

## अगला

[स्ट्रिंग](ch08-03-strings.md)
