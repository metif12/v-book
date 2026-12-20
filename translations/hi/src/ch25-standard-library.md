# Chapter 25: The Standard Library

The modules that ship with V, grouped by what they are for. Everything here is part of `vlib`: it is already installed, works offline, and builds on every platform V supports. Each module is a section, and the chapters that teach one in depth are linked from it.

## In this chapter

- [JSON और डेटा फ़ॉर्मेट](ch25-01-json-and-data-formats.md)
- [Terminals and Logging](ch25-02-terminals-and-logging.md)
- [Time and Randomness](ch25-03-time-and-randomness.md)
- [Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md)
- [Data Structures](ch25-05-data-structures.md)
- [Everyday Modules](ch25-06-everyday-modules.md)
- [Concurrency, Network and Tooling](ch25-07-concurrency-network-and-tooling.md)
## इम्पोर्ट करना

| रूप | क्या इम्पोर्ट करता है |
|---|---|
| `import os` | पूरा मॉड्यूल |
| `import net.http` | एक सबमॉड्यूल |
| `import os as system` | एलियास के नीचे |
| `import os { input }` | सिर्फ़ कुछ खास सिंबल |

कॉन्स्टेंट्स हमेशा अपने मॉड्यूल उपसर्ग के साथ लिखे जाने चाहिए (`math.pi`, चुनिंदा इम्पोर्ट के बाद भी)।

```v
import strings

fn main() {
    mut sb := strings.new_builder(16)
    sb.write_string('hello')
    sb.write_string(', world')
    println(sb.str())
}
```
```output
hello, world
```

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.pi)
}
```
```output
4.0
3.141592653589793
```

## मुख्य भाषा और रनटाइम

| मॉड्यूल | क्या है |
|---|---|
| `builtin` | हमेशा उपलब्ध: `println`, ऐरे, मैप, स्ट्रिंग्स |
| `runtime` | रनटाइम के अंदरूनी हिस्से |
| `arrays` | ऐरे एल्गोरिदम के हेल्पर्स |
| `maps` | मैप के हेल्पर्स |
| `strings` | स्ट्रिंग बनाना और हेल्पर्स |
| `strconv` | स्ट्रिंग्स और नंबरों के बीच कन्वर्ज़न |
| `math` | कॉन्स्टेंट्स और संख्यात्मक फ़ंक्शन |
| `time` | तारीखें, अवधियाँ, फॉर्मेटिंग |
| `rand` | रैंडम नंबर |
| `semver` | सिमेंटिक वर्ज़न |
| `uuid` | UUIDs |
| `cmp` | तुलना के हेल्पर्स |
| `bytes` | बाइट-बफ़र हेल्पर्स |
| `bitfield` | बिट फ़ील्ड्स |
| `datatypes` | जेनरिक कंटेनर (सेट, स्टैक, क्यू) |
| `sync` | `Mutex`, `RwMutex`, `WaitGroup`, `Once`, `Pool`, `arc` (`Arc`, `Weak`, `Atomic`) |
| `pool` | ऑब्जेक्ट पूल |
| `arena`, `dlmalloc` | एलोकेटर्स |
| `coroutines`, `goroutines` | कोरूटीन हेल्पर्स |
| `eventbus` | पब्लिश/सब्सक्राइब |
| `context` | रिक्वेस्ट कॉन्टेक्स्ट, डेडलाइन, कैंसलेशन |
| `metrics`, `trace` | ऑब्ज़र्वेबिलिटी |
| `benchmark` | समय नापना |

## OS, I/O और टर्मिनल

| मॉड्यूल | क्या है |
|---|---|
| `os` | फ़ाइलें, डायरेक्टरीज़, प्रोसेस, एनवायरनमेंट |
| `io` | रीडर्स, राइटर्स, बफ़र्ड स्ट्रीम |
| `flag` | कमांड-लाइन फ़्लैग |
| `log` | लॉगिंग |
| `term` | टर्मिनल रंग और नियंत्रण |
| `readline` | इंटरैक्टिव लाइन इनपुट |
| `clipboard` | सिस्टम क्लिपबोर्ड |
| `path` | पाथ संभालना |
| `mime` | MIME टाइप्स |
| `config` | कॉन्फ़िगरेशन हेल्पर्स |
| `debug` | डिबगिंग हेल्पर्स |
| `dl` | डायनामिक लाइब्रेरीज़ लोड करना |

## डेटा फ़ॉर्मेट और टेक्स्ट

| मॉड्यूल | क्या है |
|---|---|
| `json2` | JSON एन्कोडिंग और डिकोडिंग |
| `toml`, `yaml` | कॉन्फ़िगरेशन फ़ॉर्मेट |
| `regex` | रेगुलर एक्सप्रेशन |
| `encoding.base64`, `encoding.hex`, `encoding.csv`, `encoding.xml`, `encoding.protobuf`, `encoding.utf8` | एनकोडर और डिकोडर |
| `hash` | हैशिंग हेल्पर्स |
| `archive`, `compress` | आर्काइव और कम्प्रेशन |

## वेब, नेटवर्क और डेटाबेस

| मॉड्यूल | क्या है |
|---|---|
| `net.http` | HTTP क्लाइंट और सर्वर (HTTP/2; `-d http3` के साथ HTTP/3 क्लाइंट) |
| `net.websocket`, `net.ssl`, `net.urllib`, `net.html` | जुड़े नेटवर्क हिस्से |
| `veb` | इस पुस्तक में इस्तेमाल हुआ वेब फ्रेमवर्क |
| `fasthttp` | लो-लेवल HTTP प्रिमिटिव्स |
| `mcp` | Model Context Protocol (0.5.2 में नया; `v mcp` इसके ज़रिए कंपाइलर सर्व करता है) |
| `ratelimit` | रेट लिमिटिंग |
| `db`, `orm` | डेटाबेस एक्सेस और ORM |

## क्रिप्टोग्राफ़ी

| मॉड्यूल | क्या है |
|---|---|
| `crypto.sha256`, `crypto.sha512`, `crypto.md5`, ... | हैशेस |
| `crypto.aes`, `crypto.chacha20`... | साइफ़र्स |
| `crypto.rand` | क्रिप्टोग्राफ़िक रैंडमनेस |
| `crypto.x509` | सर्टिफ़िकेट्स |

## प्लेटफ़ॉर्म और ग्राफ़िक्स

| मॉड्यूल | क्या है |
|---|---|
| `js` | JS बैकएंड के लिए JavaScript API रैपर |
| `wasm` | WebAssembly हेल्पर्स |
| `ios`, `macos` | Objective-C के बिना Apple प्लेटफ़ॉर्म APIs (0.5.2 में नया) |
| `gg` | 2D ग्राफ़िक्स |
| `sokol`, `fontstash`, `stbi` | विंडोइंग, फ़ॉन्ट, इमेजें |
| `ncurses` | टर्मिनल UI |
| `simd` | फ़िक्स्ड-साइज़ SIMD वेक्टर टाइप्स |

## `x` - बाकी सब

`vlib/x/` में समुदाय और प्रयोगात्मक मॉड्यूल हैं जो V के साथ आते हैं। वे भी उसी
तरह इम्पोर्ट होते हैं (`import x.foo`) और स्टैंडर्ड मॉड्यूल्स से ज़्यादा स्वतंत्र रूप से बदल सकते हैं।

## मॉड्यूल खोजना

1. इस नक्शे से काम के हिसाब से शुरू करें: फ़ाइलें → `os`, JSON → `json2`, HTTP → `net.http`.
2. सोर्स और उसके `*_test.v` उदाहरणों के लिए `vlib/<module>/` देखें।
3. पूरे API के लिए `https://modules.vlang.io/` देखें।

## एक्सरसाइज़

1. `strings` का उदाहरण बिल्डर के बजाय `+` से दोबारा लिखें, और समझाएँ कौन बार-बार कॉपी करने से बचता है।
2. `math` को चुनिंदा रूप से इम्पोर्ट करें और `sqrt(2)` प्रिंट करें।

