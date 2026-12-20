# Struct Internals

## प्रिंट करना और तुलना

`println` struct को फ़ील्ड दर फ़ील्ड प्रिंट करता है, और एक ही टाइप के दो structs
`==` से तुलना होते हैं:

```v
struct Point {
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    b := Point{x: 1, y: 2}
    println(a)
    println(a == b)
    println(a == Point{x: 1, y: 3})
}
```
```output
Point{
    x: 1
    y: 2
}
true
false
```

`str()` मेथड वाला struct उसी के ज़रिए प्रिंट होता है - देखें
[मेथड्स](ch05-02-methods.md)।

## गहराई में जाना

### Struct असाइनमेंट फ़ील्ड्स कॉपी करता है, उनके पीछे का डेटा नहीं

Structs वैल्यू टाइप्स हैं: `b := a` हर फ़ील्ड कॉपी करता है। स्केलर फ़ील्ड्स के लिए यह
पूरी कॉपी है, लेकिन ऐरे, मैप और स्ट्रिंग फ़ील्ड्स हेडर हैं जो
साझा डेटा की ओर इशारा करते हैं, इसलिए कॉपी उसी बफ़र का एलियास बन जाती है:

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
    println(h2.inner.n)
    println(h2.items)
}
```
```output
1
[99, 2]
99
[99, 2]
```

`h.inner.n` `1` ही रहता है, लेकिन `h.items` भी बदल जाता है। जब कॉपी स्वतंत्र होनी चाहिए तो
ऐरे फ़ील्ड क्लोन करें: `h2.items = h.items.clone()`।

### लेआउट और एट्रिब्यूट्स

Struct फ़ील्ड्स अलाइनमेंट के लिए पैड की जाती हैं, जो आम तौर पर वही है जो आप चाहते हैं और
कभी-कभी वह है जिससे बचना ज़रूरी है जब struct C में जाता है:

```v
@[packed]
struct Packed {
    a u8
    b u32
}

struct Unpacked {
    a u8
    b u32
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Unpacked))
}
```
```output
5
8
```

`@[packed]` पैडिंग हटा देता है (यहाँ `8` के बजाय `5` बाइट)। इसे बाइनरी फ़ॉर्मेट्स और
C इंटरॉप के लिए इस्तेमाल करें, जहाँ लेआउट कॉन्ट्रैक्ट का हिस्सा है।

एक बाइट की फ़ील्ड `u8` लिखी जाती है: मौजूदा V में `byte` कोई टाइप नहीं है, इसलिए
`b byte` अनजाने टाइप के एरर से फ़ेल होता है।

फ़ील्ड का नाम कोई कीवर्ड जैसे `type` भी हो सकता है - फ़ील्ड
स्थिति में यह मान्य है:

```v
struct Employee {
    type string
    name string
}

fn main() {
    e := Employee{
        type: 'FTE'
        name: 'John'
    }
    println(e.type)
}
```
```output
FTE
```

### `@[noinit]`

Struct पर `@[noinit]` उसके मॉड्यूल के बाहर से हर लिटरल रोक देता है, इसलिए वैल्यू पाने का
एकमात्र तरीका कोई फ़ैक्टरी फ़ंक्शन है। लाइब्रेरी निर्माण के दौरान
इनवेरिएंट ऐसे लागू करती है:

```v ignore
// in module sample
@[noinit]
pub struct Info {
pub:
    data string
}

pub fn new_info(data string) Info {
    return Info{data: data}
}

// in another module
import sample

fn main() {
    // info := sample.Info{data: 'x'} // error: declared with @[noinit]
    info := sample.new_info('x')
    println(info.data)
}
```

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| `x int` घोषित फ़ील्ड पर `p.x = 5` | `` field `x` of struct `Point` is immutable `` | फ़ील्ड को `mut:` के नीचे और वेरिएबल को `mut` घोषित करें |
| `@[required]` चिह्नित फ़ील्ड छोड़ देना | `` field `Request.id` must be initialized `` | उसे लिटरल में सेट करें |
| फ़ील्ड क्रम बदलने के बाद पोज़िशनल लिटरल | वैल्यूज़ गलत फ़ील्ड्स में जाती हैं, या टाइप एरर | नामित फ़ील्ड्स इस्तेमाल करें |
| यह मानना कि struct कॉपी ऐरे की गहरी कॉपी करती है | दोनों कॉपियाँ ऐरे बफ़र साझा करती हैं | फ़ील्ड स्पष्ट रूप से क्लोन करें |
| `@[params]` फ़ंक्शन को बिना फ़ील्ड कॉल करना | सिर्फ़ `@[params]` के साथ चलता है; वरना `` expected 1 argument, but got 0 `` | एट्रिब्यूट जोड़ें या एक फ़ील्ड दें |
| `@[packed]` को मुफ़्त मानना | लेआउट ठीक फ़ील्ड साइज़ का होता है, बिना अलाइनमेंट पैडिंग | इसे सिर्फ़ लेआउट-संवेदनशील डेटा पर इस्तेमाल करें |

## रेफरेंस

| रूप | अर्थ |
|---|---|
| `T{field: value}` | नामित लिटरल |
| `T{value1, value2}` | पोज़िशनल लिटरल, डिक्लेरेशन क्रम |
| `T{}` | हर फ़ील्ड अपने डिफ़ॉल्ट या ज़ीरो वैल्यू पर |
| `&T{...}` | struct वैल्यू का रेफरेंस; एक्सप्रेशन का टाइप `&T` है |
| `...other` | `other` की हर फ़ील्ड कॉपी करें, फिर ओवरराइड करें |
| `@[required]` | फ़ील्ड हर लिटरल में सेट होनी चाहिए |
| `@[params]` | आखिरी struct आर्ग्युमेंट छोड़ा जा सकता है |
| `@[noinit]` | घोषित करने वाले मॉड्यूल के बाहर कोई लिटरल नहीं |
| `@[packed]` | फ़ील्ड्स के बीच कोई पैडिंग नहीं |
| `struct { ... }` | अनाम struct टाइप |

## एक्सरसाइज़

1. `width` और `height` वाला एक rectangle मॉडल करें, उसे `1` का डिफ़ॉल्ट दें, और एक फ़ील्ड में भिन्न होने वाले दो इंस्टेंस प्रिंट करें।
2. अपडेट सिंटैक्स से `fn birthday(u User) User` लिखें, फिर पुराना और नया user प्रिंट करें।
3. एक फ़ील्ड को `@[required]` चिह्नित करें, पुष्टि करें कि खाली लिटरल फ़ेल होता है, फिर एक मान्य लिटरल बनाएँ।

## Next

[अध्याय 6: Enums और Sum Types](ch06-enums-and-sum-types.md)
