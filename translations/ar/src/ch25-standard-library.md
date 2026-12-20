# Chapter 25: The Standard Library

The modules that ship with V, grouped by what they are for. Everything here is part of `vlib`: it is already installed, works offline, and builds on every platform V supports. Each module is a section, and the chapters that teach one in depth are linked from it.

## In this chapter

- [JSON وصيغ البيانات](ch25-01-json-and-data-formats.md)
- [Terminals and Logging](ch25-02-terminals-and-logging.md)
- [Time and Randomness](ch25-03-time-and-randomness.md)
- [Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md)
- [Data Structures](ch25-05-data-structures.md)
- [Everyday Modules](ch25-06-everyday-modules.md)
- [Concurrency, Network and Tooling](ch25-07-concurrency-network-and-tooling.md)
## الاستيراد

| الشكل | ما يستورده |
|---|---|
| `import os` | الوحدة كاملة |
| `import net.http` | وحدة فرعية |
| `import os as system` | باسم بديل |
| `import os { input }` | رموز محددة فقط |

الثوابت يجب أن تُكتب دائماً ببادئة وحدتها (`math.pi`، حتى
بعد استيراد انتقائي).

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

## اللغة الأساسية وبيئة التشغيل

| الوحدة | ما هي |
|---|---|
| `builtin` | متاحة دائماً: `println`، المصفوفات، الخرائط، النصوص |
| `runtime` | داخليات بيئة التشغيل |
| `arrays` | مساعدات لخوارزميات المصفوفات |
| `maps` | مساعدات للخرائط |
| `strings` | بناء النصوص ومساعداتها |
| `strconv` | تحويلات بين النصوص والأعداد |
| `math` | ثوابت ودوال عددية |
| `time` | التواريخ والمدد والتنسيق |
| `rand` | أعداد عشوائية |
| `semver` | الإصدارات الدلالية |
| `uuid` | معرّفات UUID |
| `cmp` | مساعدات المقارنة |
| `bytes` | مساعدات مخازن البايتات |
| `bitfield` | حقول بتية |
| `datatypes` | حاويات معممة (مجموعات، مكدسات، طوابير) |
| `sync` | `Mutex`، `RwMutex`، `WaitGroup`، `Once`، `Pool`، `arc` (`Arc`, `Weak`, `Atomic`) |
| `pool` | برك كائنات |
| `arena`, `dlmalloc` | مخصصات |
| `coroutines`, `goroutines` | مساعدات coroutines |
| `eventbus` | نشر/اشتراك |
| `context` | سياقات الطلبات، المهل، الإلغاء |
| `metrics`, `trace` | المراقبة |
| `benchmark` | قياس الوقت |

## نظام التشغيل والإدخال/الإخراج والطرفية

| الوحدة | ما هي |
|---|---|
| `os` | الملفات والمجلدات والعمليات والبيئة |
| `io` | قارئات وكاتبات وتدفقات مخزنة |
| `flag` | أعلام سطر الأوامر |
| `log` | التسجيل |
| `term` | ألوان الطرفية وتحكمها |
| `readline` | إدخال سطر تفاعلي |
| `clipboard` | حافظة النظام |
| `path` | تعديل المسارات |
| `mime` | أنواع MIME |
| `config` | مساعدات الإعداد |
| `debug` | مساعدات التصحيح |
| `dl` | تحميل المكتبات الديناميكية |

## صيغ البيانات والنصوص

| الوحدة | ما هي |
|---|---|
| `json2` | ترميز وفك ترميز JSON |
| `toml`, `yaml` | صيغ الإعداد |
| `regex` | التعبيرات النمطية |
| `encoding.base64`, `encoding.hex`, `encoding.csv`, `encoding.xml`, `encoding.protobuf`, `encoding.utf8` | مرمّزات وفاكّات ترميز |
| `hash` | مساعدات التجزئة |
| `archive`, `compress` | الأرشيفات والضغط |

## الويب والشبكة وقواعد البيانات

| الوحدة | ما هي |
|---|---|
| `net.http` | عميل وخادم HTTP (HTTP/2؛ وعميل HTTP/3 مع `-d http3`) |
| `net.websocket`, `net.ssl`, `net.urllib`, `net.html` | قطع شبكية ذات صلة |
| `veb` | إطار الويب المستخدم في هذا الكتاب |
| `fasthttp` | أوليات HTTP منخفضة المستوى |
| `mcp` | Model Context Protocol (جديد في 0.5.2؛ و`v mcp` يقدّم المصرِّف من خلاله) |
| `ratelimit` | تحديد المعدل |
| `db`, `orm` | الوصول إلى قواعد البيانات والـ ORM |

## التشفير

| الوحدة | ما هي |
|---|---|
| `crypto.sha256`, `crypto.sha512`, `crypto.md5`, ... | دوال التجزئة |
| `crypto.aes`, `crypto.chacha20`... | الشيفرات |
| `crypto.rand` | عشوائية تشفيرية |
| `crypto.x509` | الشهادات |

## المنصات والرسومات

| الوحدة | ما هي |
|---|---|
| `js` | أغلفة JavaScript API لخلفية JS |
| `wasm` | مساعدات WebAssembly |
| `ios`, `macos` | واجهات منصات Apple دون Objective-C (جديد في 0.5.2) |
| `gg` | رسومات ثنائية الأبعاد |
| `sokol`, `fontstash`, `stbi` | النوافذ والخطوط والصور |
| `ncurses` | واجهة طرفية |
| `simd` | أنواع متجهات SIMD ثابتة الحجم |

## `x` - كل شيء آخر

`vlib/x/` يحوي وحدات المجتمع والتجريبية التي تشحنها V. تُستورد
بالطريقة نفسها (`import x.foo`) وقد تتغير بحرية أكبر من
الوحدات القياسية.

## إيجاد وحدة

1. ابدأ من هذه الخريطة حسب المهمة: الملفات → `os`، JSON → `json2`، HTTP → `net.http`.
2. تصفح `vlib/<module>/` للمصدر وأمثلته `*_test.v`.
3. راجع `https://modules.vlang.io/` للـ API الكامل.

## تمارين

1. أعد كتابة مثال `strings` بـ `+` بدلاً من الباني، واشرح أيهما يتجنب النسخ المتكرر.
2. استورد `math` انتقائياً واطبع `sqrt(2)`.

