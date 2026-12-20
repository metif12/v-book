# Chapter 25: The Standard Library

The modules that ship with V, grouped by what they are for. Everything here is part of `vlib`: it is already installed, works offline, and builds on every platform V supports. Each module is a section, and the chapters that teach one in depth are linked from it.

## In this chapter

- [JSON ও ডেটা ফরম্যাট](ch25-01-json-and-data-formats.md)
- [Terminals and Logging](ch25-02-terminals-and-logging.md)
- [Time and Randomness](ch25-03-time-and-randomness.md)
- [Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md)
- [Data Structures](ch25-05-data-structures.md)
- [Everyday Modules](ch25-06-everyday-modules.md)
- [Concurrency, Network and Tooling](ch25-07-concurrency-network-and-tooling.md)
## Import করা

| রূপ | যা import করে |
|---|---|
| `import os` | পুরো module |
| `import net.http` | একটি সাবমডিউল |
| `import os as system` | alias দিয়ে |
| `import os { input }` | শুধু নির্দিষ্ট symbol |

কনস্ট্যান্ট সবসময় module উপসর্গসহ লিখতে হয় (`math.pi`, নির্বাচিত import-এর পরেও)।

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

## মূল ভাষা আর রানটাইম

| Module | কী |
|---|---|
| `builtin` | সবসময় পাওয়া যায়: `println`, অ্যারে, ম্যাপ, স্ট্রিং |
| `runtime` | রানটাইমের ভেতরের অংশ |
| `arrays` | অ্যারে অ্যালগরিদমের helper |
| `maps` | ম্যাপের helper |
| `strings` | স্ট্রিং গড়া আর helper |
| `strconv` | স্ট্রিং আর সংখ্যার মাঝে রূপান্তর |
| `math` | কনস্ট্যান্ট আর সংখ্যাসূচক ফাংশন |
| `time` | তারিখ, duration, ফরম্যাটিং |
| `rand` | এলোমেলো সংখ্যা |
| `semver` | সিম্যান্টিক সংস্করণ |
| `uuid` | UUID |
| `cmp` | তুলনার helper |
| `bytes` | বাইট-বাফারের helper |
| `bitfield` | বিট ফিল্ড |
| `datatypes` | জেনেরিক কন্টেইনার (set, stack, queue) |
| `sync` | `Mutex`, `RwMutex`, `WaitGroup`, `Once`, `Pool`, `arc` (`Arc`, `Weak`, `Atomic`) |
| `pool` | অবজেক্ট পুল |
| `arena`, `dlmalloc` | অ্যালোকেটর |
| `coroutines`, `goroutines` | করুটিন helper |
| `eventbus` | পাবলিশ/সাবস্ক্রাইব |
| `context` | রিকোয়েস্ট context, deadline, বাতিলকরণ |
| `metrics`, `trace` | অবজারভেবিলিটি |
| `benchmark` | সময় মাপা |

## OS, I/O আর টার্মিনাল

| Module | কী |
|---|---|
| `os` | ফাইল, ডিরেক্টরি, প্রসেস, এনভায়রনমেন্ট |
| `io` | Reader, writer, বাফার্ড স্ট্রিম |
| `flag` | কমান্ড-লাইন ফ্ল্যাগ |
| `log` | লগিং |
| `term` | টার্মিনালের রঙ আর নিয়ন্ত্রণ |
| `readline` | ইন্টারঅ্যাকটিভ লাইন ইনপুট |
| `clipboard` | সিস্টেম ক্লিপবোর্ড |
| `path` | পাথ ম্যানিপুলেশন |
| `mime` | MIME টাইপ |
| `config` | কনফিগারেশনের helper |
| `debug` | ডিবাগিং helper |
| `dl` | ডাইনামিক লাইব্রেরি লোড |

## ডেটা ফরম্যাট আর টেক্সট

| Module | কী |
|---|---|
| `json2` | JSON এনকোডিং ও ডিকোডিং |
| `toml`, `yaml` | কনফিগারেশন ফরম্যাট |
| `regex` | রেগুলার এক্সপ্রেশন |
| `encoding.base64`, `encoding.hex`, `encoding.csv`, `encoding.xml`, `encoding.protobuf`, `encoding.utf8` | Encoder আর decoder |
| `hash` | Hashing helper |
| `archive`, `compress` | আর্কাইভ আর কম্প্রেশন |

## ওয়েব, নেটওয়ার্ক আর ডেটাবেস

| Module | কী |
|---|---|
| `net.http` | HTTP ক্লায়েন্ট আর সার্ভার (HTTP/2; `-d http3` দিয়ে HTTP/3 ক্লায়েন্ট) |
| `net.websocket`, `net.ssl`, `net.urllib`, `net.html` | সংশ্লিষ্ট নেটওয়ার্কের টুকরো |
| `veb` | এই বইয়ে ব্যবহৃত ওয়েব ফ্রেমওয়ার্ক |
| `fasthttp` | লো-লেভেল HTTP primitive |
| `mcp` | Model Context Protocol (0.5.2-এ নতুন; `v mcp` এর মাধ্যমে কম্পাইলারটি সার্ভ করে) |
| `ratelimit` | রেট লিমিটিং |
| `db`, `orm` | ডেটাবেস অ্যাক্সেস আর ORM |

## ক্রিপ্টোগ্রাফি

| Module | কী |
|---|---|
| `crypto.sha256`, `crypto.sha512`, `crypto.md5`, ... | Hash |
| `crypto.aes`, `crypto.chacha20`... | Cipher |
| `crypto.rand` | ক্রিপ্টোগ্রাফিক র‍্যান্ডমনেস |
| `crypto.x509` | সার্টিফিকেট |

## প্ল্যাটফর্ম আর গ্রাফিক্স

| Module | কী |
|---|---|
| `js` | JS backend-এর জন্য JavaScript API wrapper |
| `wasm` | WebAssembly helper |
| `ios`, `macos` | Objective-C ছাড়া Apple প্ল্যাটফর্ম API (0.5.2-এ নতুন) |
| `gg` | 2D গ্রাফিক্স |
| `sokol`, `fontstash`, `stbi` | উইন্ডো, ফন্ট, ছবি |
| `ncurses` | টার্মিনাল UI |
| `simd` | নির্দিষ্ট আকারের SIMD ভেক্টর টাইপ |

## `x` - বাকি সব

`vlib/x/` V-এর সাথে আসা কমিউনিটি আর পরীক্ষামূলক module ধরে। সেগুলোও একইভাবে import হয় (`import x.foo`) আর স্ট্যান্ডার্ড module-গুলোর চেয়ে অবাধে বদলাতে পারে।

## একটি module খোঁজা

1. কাজ অনুযায়ী এই মানচিত্র থেকে শুরু করুন: ফাইল → `os`, JSON → `json2`, HTTP → `net.http`।
2. সোর্স আর তার `*_test.v` উদাহরণের জন্য `vlib/<module>/` ঘুরে দেখুন।
3. সম্পূর্ণ API-র জন্য `https://modules.vlang.io/` দেখুন।

## অনুশীলনী

1. `strings` উদাহরণ builder-এর বদলে `+` দিয়ে আবার লিখুন, আর ব্যাখ্যা করুন কোনটি বারবার কপি এড়ায়।
2. `math` নির্বাচিতভাবে import করে `sqrt(2)` প্রিন্ট করুন।

