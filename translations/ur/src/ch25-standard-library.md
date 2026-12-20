# Chapter 25: The Standard Library

The modules that ship with V, grouped by what they are for. Everything here is part of `vlib`: it is already installed, works offline, and builds on every platform V supports. Each module is a section, and the chapters that teach one in depth are linked from it.

## In this chapter

- [JSON اور ڈیٹا فارمیٹس](ch25-01-json-and-data-formats.md)
- [Terminals and Logging](ch25-02-terminals-and-logging.md)
- [Time and Randomness](ch25-03-time-and-randomness.md)
- [Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md)
- [Data Structures](ch25-05-data-structures.md)
- [Everyday Modules](ch25-06-everyday-modules.md)
- [Concurrency, Network and Tooling](ch25-07-concurrency-network-and-tooling.md)
## امپورٹ کرنا

| شکل | کیا امپورٹ کرتی ہے |
|---|---|
| `import os` | پورا ماڈیول |
| `import net.http` | ایک ذیلی ماڈیول |
| `import os as system` | ایلیاس کے تحت |
| `import os { input }` | صرف مخصوص علامات |

کانسٹنٹس ہمیشہ اپنے ماڈیول سابقے کے ساتھ لکھے جاتے ہیں (`math.pi`، انتخابی امپورٹ کے بعد بھی)۔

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

## بنیادی زبان اور رن ٹائم

| ماڈیول | کیا ہے |
|---|---|
| `builtin` | ہمیشہ دستیاب: `println`، ارےز، میپس، اسٹرنگز |
| `runtime` | رن ٹائم کے اندرونی حصے |
| `arrays` | ارے الگورتھم کے مددگار |
| `maps` | میپس کے مددگار |
| `strings` | اسٹرنگ بنانا اور مددگار |
| `strconv` | اسٹرنگز اور اعداد کے درمیان کنورژنز |
| `math` | کانسٹنٹس اور عددی فنکشنز |
| `time` | تاریخیں، دورانیے، فارمیٹنگ |
| `rand` | بے ترتیب اعداد |
| `semver` | سیمنٹک ورژنز |
| `uuid` | UUIDs |
| `cmp` | موازنہ کے مددگار |
| `bytes` | بائٹ بفر کے مددگار |
| `bitfield` | بٹ فیلڈز |
| `datatypes` | جنرک کنٹینرز (سیٹس، اسٹیکس، کیوز) |
| `sync` | `Mutex`، `RwMutex`، `WaitGroup`، `Once`، `Pool`، `arc` (`Arc`، `Weak`، `Atomic`) |
| `pool` | آبجیکٹ پولز |
| `arena`، `dlmalloc` | الاکیٹرز |
| `coroutines`، `goroutines` | کوروٹین مددگار |
| `eventbus` | پبلش/سبسکرائب |
| `context` | درخواست کا سیاق، آخری تاریخیں، منسوخی |
| `metrics`، `trace` | مشاہدہ پذیری |
| `benchmark` | وقت ناپنا |

## OS، I/O اور ٹرمینل

| ماڈیول | کیا ہے |
|---|---|
| `os` | فائلیں، ڈائریکٹریز، پروسیسز، ماحول |
| `io` | ریڈرز، رائٹرز، بفر شدہ اسٹریمز |
| `flag` | کمانڈ لائن فلیگز |
| `log` | لاگنگ |
| `term` | ٹرمینل رنگ اور کنٹرول |
| `readline` | انٹرایکٹو لائن ان پٹ |
| `clipboard` | سسٹم کلپ بورڈ |
| `path` | راستوں کی تبدیلی |
| `mime` | MIME ٹائپس |
| `config` | کنفیگریشن کے مددگار |
| `debug` | ڈیبگنگ کے مددگار |
| `dl` | متحرک لائبریریوں کی لوڈنگ |

## ڈیٹا فارمیٹس اور متن

| ماڈیول | کیا ہے |
|---|---|
| `json2` | JSON اینکوڈنگ اور ڈیکوڈنگ |
| `toml`، `yaml` | کنفیگریشن فارمیٹس |
| `regex` | ریگولر اظہارات |
| `encoding.base64`، `encoding.hex`، `encoding.csv`، `encoding.xml`، `encoding.protobuf`، `encoding.utf8` | اینکوڈرز اور ڈیکوڈرز |
| `hash` | ہیشنگ کے مددگار |
| `archive`، `compress` | آرکائیوز اور کمپریشن |

## ویب، نیٹ ورک اور ڈیٹا بیس

| ماڈیول | کیا ہے |
|---|---|
| `net.http` | HTTP کلائنٹ اور سرور (HTTP/2؛ `-d http3` کے ساتھ HTTP/3 کلائنٹ) |
| `net.websocket`، `net.ssl`، `net.urllib`، `net.html` | متعلقہ نیٹ ورک حصے |
| `veb` | یہ کتاب جس ویب فریم ورک کو استعمال کرتی ہے |
| `fasthttp` | نچلی سطح کے HTTP primitives |
| `mcp` | Model Context Protocol (0.5.2 میں نیا؛ `v mcp` اس کے ذریعے کمپائلر پیش کرتا ہے) |
| `ratelimit` | ریٹ لمیٹنگ |
| `db`، `orm` | ڈیٹا بیس رسائی اور ORM |

## کرپٹوگرافی

| ماڈیول | کیا ہے |
|---|---|
| `crypto.sha256`، `crypto.sha512`، `crypto.md5`، ... | ہیشز |
| `crypto.aes`، `crypto.chacha20`... | سائفرز |
| `crypto.rand` | کرپٹوگرافک بے ترتیبی |
| `crypto.x509` | سرٹیفکیٹس |

## پلیٹ فارمز اور گرافکس

| ماڈیول | کیا ہے |
|---|---|
| `js` | JS بیک اینڈ کے لیے JavaScript API ریپرز |
| `wasm` | WebAssembly کے مددگار |
| `ios`، `macos` | Objective-C کے بغیر ایپل پلیٹ فارم APIs (0.5.2 میں نیا) |
| `gg` | 2D گرافکس |
| `sokol`، `fontstash`، `stbi` | ونڈو، فونٹس، تصاویر |
| `ncurses` | ٹرمینل UI |
| `simd` | مقررہ سائز کے SIMD ویکٹر ٹائپس |

## `x` - باقی سب کچھ

`vlib/x/` میں وہ کمیونٹی اور تجرباتی ماڈیولز ہیں جو V کے ساتھ آتے ہیں۔ وہ اسی طرح امپورٹ ہوتے ہیں (`import x.foo`) اور معیاری ماڈیولز سے زیادہ آزادی سے بدل سکتے ہیں۔

## کوئی ماڈیول ڈھونڈنا

1. اس نقشے سے کام کے حساب سے شروع کریں: فائلیں → `os`، JSON → `json2`، HTTP → `net.http`۔
2. سورس اور اس کی `*_test.v` مثالوں کے لیے `vlib/<module>/` دیکھیں۔
3. مکمل API کے لیے `https://modules.vlang.io/` دیکھیں۔

## مشقیں

1. `strings` والی مثال بلڈر کے بجائے `+` سے دوبارہ لکھیں، اور سمجھائیں کہ کون سی بار بار کاپی سے بچتی ہے۔
2. `math` کو انتخابی طور پر امپورٹ کریں اور `sqrt(2)` پرنٹ کریں۔

