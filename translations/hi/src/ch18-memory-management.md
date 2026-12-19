# अध्याय 18: मेमोरी मैनेजमेंट डीप डाइव

प्रोग्राम की हर वैल्यू कहीं रहती है: किसी फ़ंक्शन के स्टैक फ़्रेम में, या हीप पर जहाँ वह उसे बनाने वाले फ़्रेम से ज़्यादा जी सकती है। बाद में वह हीप मेमोरी
कौन मुक्त करता है - गार्बेज कलेक्टर, कंपाइलर, या आप - यही चुनाव इस अध्याय का विषय है। V का डिफ़ॉल्ट जवाब लगभग हर प्रोग्राम के लिए काफ़ी है; बाकी यह अध्याय उन
स्थितियों के लिए है जहाँ आपको कोई और चुनाव चाहिए।


## In this chapter

- [Stack, Heap and the Collector](ch18-01-stack-heap-and-the-collector.md)
- [Memory Strategies](ch18-02-memory-strategies.md)

## गहराई में जाना

### VGC: V का अपना कलेक्टर

V अपना कलेक्टर भी भेजता है, जो V में लिखा है: `-gc vgc`। यह कॉनकरेंट
तीन-रंगी मार्क-एंड-स्वीप कलेक्टर है, समांतर मार्किंग और साइज़-क्लास
एलोकेशन के साथ, और चूँकि यह V कोड प्लस एक छोटा प्लेटफ़ॉर्म हेडर है, यह
क्रॉस-कंपाइलिंग में भी चलता है। इसे स्पष्ट रूप से चुना जाता है:

```v
fn main() {
    $if vgc ? {
        println('using VGC')
    } $else {
        println('using another mode')
    }
}
```
```output
using another mode
```

Boehm अब भी डिफ़ॉल्ट है; `-gc vgc` ऑप्ट-इन है। उपलब्ध मोड्स
रेफरेंस में सूचीबद्ध हैं।

### ओनरशिप जाँच: `-ownership`

V में Rust से प्रेरित वैकल्पिक ओनरशिप सिस्टम है, जो कंपाइल टाइम पर use-after-move
पकड़ता है। यह डिफ़ॉल्ट रूप से बंद है और `-ownership` से चालू होता है। यह ओन्ड वैल्यूज़ ट्रैक करता है -
`.to_owned()` या `.clone()` से बनी स्ट्रिंग्स, और वे समुच्चय जिनमें ओनिंग फ़ील्ड्स हों - और
किसी के मूव हो जाने के बाद उसका इस्तेमाल रद्द करता है:

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

ओन्ड वैल्यू असाइन करने पर वह मूव होती है; उसे फ़ंक्शन को बाय वैल्यू देना भी मूव करता है।
`.clone()` इसके बजाय स्वतंत्र कॉपी बनाता है, और `&` बिना मूव किए उधार लेता है:

```v
fn length(s &string) int {
    return s.len
}

fn main() {
    s := 'hello'
    n := length(&s)
    println(n)
    println(s)
}
```
```output
5
hello
```

ओनरशिप मोड एक `ownership` कंपाइल-टाइम फ़्लैग परिभाषित करता है, इसलिए कोड ढल सकता है:

```v
fn main() {
    $if ownership ? {
        println('ownership checking on')
    } $else {
        println('ownership checking off')
    }
}
```
```output
ownership checking off
```

यह जाँचकर्ता है, कलेक्टर का विकल्प नहीं: प्रोग्राम `-ownership` और किसी भी GC मोड के साथ बन सकता है। इसे ऐसे प्रोग्राम पर चलाएँ जो पहले से काम करता है, और जो रिपोर्ट हो उसे ठीक करें - या बंद छोड़ दें, जो ज़्यादातर प्रोग्राम करते हैं।

### Struct लेआउट: `sizeof`, पैकिंग और हीप प्लेसमेंट

`sizeof` और `__offsetof` बताते हैं कि कंपाइलर ने किसी टाइप के बारे में क्या तय किया:

```v
struct Mixed {
    a u8
    b int
    c f64
}

fn main() {
    println(sizeof(int))
    println(sizeof(u8))
    println(sizeof(bool))
    println(sizeof(f64))
    println(sizeof(string))
    println(sizeof([]int))
    println(sizeof(Mixed))
    println(__offsetof(Mixed, a))
    println(__offsetof(Mixed, b))
    println(__offsetof(Mixed, c))
}
```
```output
8
1
1
8
24
48
24
0
8
16
```

ये नंबर 64-बिट बिल्ड के हैं। Struct में पैडिंग होती है ताकि हर फ़ील्ड अलाइन्ड ऑफ़सेट पर शुरू हो - इसीलिए `Mixed` अपनी फ़ील्ड्स के जोड़ से बड़ा है।
`@[packed]` पैडिंग हटा देता है जब साइज़ गति से ज़्यादा मायने रखे:

```v
@[packed]
struct Packed {
    a u8
    b int
}

struct Normal {
    a u8
    b int
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Normal))
}
```
```output
9
16
```

`@[heap]` दूसरी दिशा है: यह कंपाइलर से कहता है कि struct हमेशा हीप पर एलोकेट करे,
जो तब मायने रखता है जब उसका रेफरेंस उसे बनाने वाले फ़ंक्शन से ज़्यादा जीना हो:

```v
@[heap]
struct Node {
mut:
    value int
}

fn make_node(value int) &Node {
    return &Node{value: value}
}

fn main() {
    node := make_node(7)
    println(node.value)
}
```
```output
7
```

### Struct of arrays: `@[soa]`

उस डेटा के लिए जो फ़ील्ड दर फ़ील्ड स्कैन होता है - पार्टिकल्स, एंटिटीज़, टेबल के कॉलम - structs का ऐरे कैश बरबाद करता है: हर एलिमेंट अपनी सारी फ़ील्ड्स साथ घसीटता है।
`@[soa]` C बैकएंड से किसी struct के लिए साथी struct-of-arrays टाइप बनवाता है: हर फ़ील्ड के लिए एक ऐरे, साथ में `len` और `cap`, और
`_new`, `_push`, `_get`, `_free` व जुड़े हेल्पर्स। साथी टाइप C-स्तर का है, इसलिए आप उस तक C इंटरॉप से पहुँचते हैं:

```v
@[soa]
struct Particle {
    id   int
    name string
}

@[typedef]
struct C.Particle_SOA {
    len  int
    cap  int
    id   &int
    name &string
}

fn C.Particle_SOA_new(int, int) C.Particle_SOA
fn C.Particle_SOA_push(&C.Particle_SOA, Particle)
fn C.Particle_SOA_get(C.Particle_SOA, int) Particle
fn C.Particle_SOA_free(&C.Particle_SOA)

fn main() {
    mut soa := C.Particle_SOA_new(0, 2)
    for i in 0 .. 5 {
        C.Particle_SOA_push(&soa, Particle{id: i * 10, name: 'p' + i.str()})
    }
    last := C.Particle_SOA_get(soa, 4)
    println('${soa.len}:${soa.cap}:${last.id}:${last.name}')
    C.Particle_SOA_free(&soa)
    println('${soa.len}:${soa.cap}')
}
```
```output
5:8:40:p4
0:0
```

हर `id` पर चलने से सिर्फ़ `id` ऐरे छूता है - यही लेआउट का मकसद है।

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| `byte` इस्तेमाल करना | `byte(65)` है `unknown function: byte` | `u8` इस्तेमाल करें; `sizeof(u8) == 1` |
| लंबे समय तक चलने वाले प्रोग्राम में `-gc none` | मेमोरी बेलगाम बढ़ती है | कलेक्टर रखें, `-autofree` इस्तेमाल करें, या हाथ से मुक्त करें |
| सर्वर में `-prealloc` | एरिनाज़ थोक में मुक्त होते हैं, हर रिक्वेस्ट पर नहीं | कलेक्टर या `arena` स्कोप्ड एरिनाज़ इस्तेमाल करें |
| `-ownership` के साथ ओन्ड स्ट्रिंग दो बार देना | कंपाइल एरर: use of moved value | `.clone()` करें या `&s` दें |
| `free()` के बाद वैल्यू इस्तेमाल करना | अपरिभाषित व्यवहार - मेमोरी दोबारा इस्तेमाल हो सकती है | सिर्फ़ वह मुक्त करें जो अब इस्तेमाल न हो |
| `[]int` असाइनमेंट से कॉपी होने की उम्मीद | दोनों नाम बफ़र साझा करते हैं | `.clone()` कॉल करें |
| एड्रेस को स्थिर मानकर प्रिंट करना | वह रन और बिल्ड के बीच बदलता है | प्रिंट किए एड्रेसों की कभी तुलना न करें |

## रेफरेंस

### कलेक्टर और मेमोरी फ़्लैग

| फ़्लैग | असर |
|---|---|
| (डिफ़ॉल्ट) / `-gc boehm` | Boehm कंज़र्वेटिव कलेक्टर |
| `-gc boehm_full`, `-gc boehm_incr` | फ़ुल / इंक्रीमेंटल-जेनरेशनल कलेक्शन |
| `-gc boehm_full_opt`, `-gc boehm_incr_opt` | उन दोनों के ऑप्टिमाइज़्ड रूप |
| `-gc boehm_leak` | `gc_check_leaks()` के लिए लीक-डिटेक्शन मोड |
| `-gc none` | कोई कलेक्टर नहीं; हाथ से मुक्त करें या OS को साफ़ करने दें |
| `-gc vgc` | V का अपना कॉनकरेंट मार्क-एंड-स्वीप कलेक्टर |
| `-autofree` | जहाँ वैल्यू मरें वहाँ free डालें |
| `-manualfree` | उन्हें न डालें |
| `-prealloc` | अल्पजीवी बैच प्रोग्रामों के लिए एरिना एलोकेशन |
| `-ownership` | कंपाइल-टाइम मूव/बॉरो जाँच |
| `-race` | रेस डिटेक्टर; कोई GC और कोई `-prealloc` नहीं |

### एलोकेशन एट्रिब्यूट्स

| एट्रिब्यूट | असर |
|---|---|
| `@[heap]` | struct हमेशा हीप पर एलोकेट करें |
| `@[packed]` | फ़ील्ड्स के बीच पैडिंग हटाएँ |
| `@[soa]` | struct-of-arrays साथी टाइप बनाएँ |

### रनटाइम फ़ंक्शन

| फ़ंक्शन | अर्थ |
|---|---|
| `gc_collect()` | अभी एक कलेक्शन चलाएँ (अगर कलेक्टर हो) |
| `gc_heap_usage()` | `GCHeapUsage{heap_size, free_bytes, total_bytes, unmapped_bytes, bytes_since_gc}` |
| `gc_memory_use()` | अभी इस्तेमाल में एलोकेट किए ब्लॉकों के बाइट |
| `gc_check_leaks()` | `-gc boehm_leak` के नीचे लीक रिपोर्ट करें; वरना कुछ नहीं |
| `free(ptr)` | पॉइंटर मुक्त करें (`unsafe` में) |
| `container.free()` | ऐरे, मैप या स्ट्रिंग मुक्त करें (`unsafe` में) |

### कंपाइल-टाइम शर्तें

| शर्त | कब सच |
|---|---|
| `prealloc` | `-prealloc` के साथ बिल्ड |
| `autofree` | `-autofree` के साथ बिल्ड |
| `ownership ?` | `-ownership` के साथ बिल्ड |
| `gcboehm` | Boehm का उपयोग |
| `vgc ?` | VGC का उपयोग |

## एक्सरसाइज़

1. हीप-यूसेज का उदाहरण डिफ़ॉल्ट GC से और `-gc none` से चलाएँ, और हर बूलियन समझाएँ।
2. स्ट्रिंग फ़ील्ड वाला struct लिखें, `-ownership` के नीचे उसे फ़ंक्शन को दो बार बाय वैल्यू दें, एरर पढ़ें, फिर `&` पैरामीटर से ठीक करें।
3. `u8` और `int` रखने वाले struct में `@[packed]` जोड़ें, और इसके साथ और बिना `sizeof` की तुलना करें।

## अगला

[अध्याय 19: टूलिंग](ch19-tooling.md)
