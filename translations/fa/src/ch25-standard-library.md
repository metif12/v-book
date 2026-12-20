# فصل ۲۵: کتابخانهٔ استاندارد

ماژول‌هایی که همراه V می‌آیند، دسته‌بندی‌شده بر اساس کاربردشان. همهٔ این‌ها بخشی از `vlib` هستند: از قبل نصب‌اند، آفلاین کار می‌کنند و روی هر پلتفرمی که V پشتیبانی می‌کند ساخته می‌شوند. هر ماژول یک بخش است و فصل‌هایی که آن را عمیق آموزش می‌دهند از همان‌جا لینک شده‌اند.

## در این فصل

- [JSON و قالب‌های داده](ch25-01-json-and-data-formats.md)
- [Terminals and Logging](ch25-02-terminals-and-logging.md)
- [Time and Randomness](ch25-03-time-and-randomness.md)
- [Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md)
- [Data Structures](ch25-05-data-structures.md)
- [Everyday Modules](ch25-06-everyday-modules.md)
- [Concurrency, Network and Tooling](ch25-07-concurrency-network-and-tooling.md)
## ایمپورت

| شکل | چه چیزی ایمپورت می‌کند |
|---|---|
| `import os` | کل ماژول |
| `import net.http` | یک زیرماژول |
| `import os as system` | زیر یک نام مستعار |
| `import os { input }` | فقط نمادهای مشخص |

ثابت‌ها همیشه باید با پیشوند ماژولشان نوشته شوند (`math.pi`، حتی پس از یک ایمپورت انتخابی).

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

## هسته زبان و زمان اجرا

| ماژول | چیست |
|---|---|
| `builtin` | همیشه در دسترس: `println`، آرایه‌ها، نقشه‌ها، رشته‌ها |
| `runtime` | درونی‌های زمان اجرا |
| `arrays` | کمک‌تابع‌های الگوریتم‌های آرایه |
| `maps` | کمک‌تابع‌های نقشه‌ها |
| `strings` | ساخت رشته و کمک‌تابع‌ها |
| `strconv` | تبدیل بین رشته‌ها و اعداد |
| `math` | ثابت‌ها و توابع عددی |
| `time` | تاریخ‌ها، مدت‌ها، قالب‌بندی |
| `rand` | اعداد تصادفی |
| `semver` | نسخه‌های معنایی |
| `uuid` | UUID ها |
| `cmp` | کمک‌تابع‌های مقایسه |
| `bytes` | کمک‌تابع‌های بافر بایتی |
| `bitfield` | فیلدهای بیتی |
| `datatypes` | نگهدارنده‌های ژنریک (مجموعه‌ها، پشته‌ها، صف‌ها) |
| `sync` | `Mutex`، `RwMutex`، `WaitGroup`، `Once`، `Pool`، `arc` (`Arc`، `Weak`، `Atomic`) |
| `pool` | استخرهای شیء |
| `arena`، `dlmalloc` | تخصیص‌دهنده‌ها |
| `coroutines`، `goroutines` | کمک‌تابع‌های coroutine |
| `eventbus` | انتشار/اشتراک |
| `context` | context های درخواست، مهلت‌ها، لغو |
| `metrics`، `trace` | قابلیت مشاهده |
| `benchmark` | اندازه‌گیری زمان |

## سیستم‌عامل، I/O و ترمینال

| ماژول | چیست |
|---|---|
| `os` | فایل‌ها، پوشه‌ها، فرایندها، محیط |
| `io` | خواننده‌ها، نویسنده‌ها، جریان‌های بافرشده |
| `flag` | فلگ‌های خط فرمان |
| `log` | لاگ‌گیری |
| `term` | رنگ‌ها و کنترل ترمینال |
| `readline` | ورودی خط تعاملی |
| `clipboard` | کلیپ‌بورد سیستم |
| `path` | دستکاری مسیر |
| `mime` | انواع MIME |
| `config` | کمک‌تابع‌های پیکربندی |
| `debug` | کمک‌تابع‌های اشکال‌زدایی |
| `dl` | بارگذاری کتابخانه‌های پویا |

## قالب‌های داده و متن

| ماژول | چیست |
|---|---|
| `json2` | کدگذاری و کدگشایی JSON |
| `toml`، `yaml` | قالب‌های پیکربندی |
| `regex` | عبارات منظم |
| `encoding.base64`، `encoding.hex`، `encoding.csv`، `encoding.xml`، `encoding.protobuf`، `encoding.utf8` | کدگذارها و کدگشاها |
| `hash` | کمک‌تابع‌های هش |
| `archive`، `compress` | آرشیوها و فشرده‌سازی |

## وب، شبکه و پایگاه‌های داده

| ماژول | چیست |
|---|---|
| `net.http` | کلاینت و سرور HTTP (HTTP/2؛ کلاینت HTTP/3 با `-d http3`) |
| `net.websocket`، `net.ssl`، `net.urllib`، `net.html` | اجزای شبکه مرتبط |
| `veb` | فریم‌ورک وب این کتاب |
| `fasthttp` | ابتدایی‌های HTTP سطح پایین |
| `mcp` | Model Context Protocol (جدید در 0.5.2؛ `v mcp` کامپایلر را از طریق آن سرو می‌کند) |
| `ratelimit` | محدودسازی نرخ |
| `db`، `orm` | دسترسی به پایگاه داده و ORM |

## رمزنگاری

| ماژول | چیست |
|---|---|
| `crypto.sha256`، `crypto.sha512`، `crypto.md5`، ... | هش‌ها |
| `crypto.aes`، `crypto.chacha20`... | رمزها |
| `crypto.rand` | تصادفی‌بودن رمزنگاری |
| `crypto.x509` | گواهی‌ها |

## پلتفرم‌ها و گرافیک

| ماژول | چیست |
|---|---|
| `js` | پوشش‌های API جاوااسکریپت برای backend JS |
| `wasm` | کمک‌تابع‌های WebAssembly |
| `ios`، `macos` | API های پلتفرم اپل بدون Objective-C (جدید در 0.5.2) |
| `gg` | گرافیک دوبعدی |
| `sokol`، `fontstash`، `stbi` | پنجره، فونت‌ها، تصاویر |
| `ncurses` | UI ترمینال |
| `simd` | انواع برداری SIMD با اندازه ثابت |

## `x` - هر چیز دیگر

`vlib/x/` ماژول‌های جامعه و آزمایشی را نگه می‌دارد که همراه V می‌آیند. به همان شکل ایمپورت می‌شوند (`import x.foo`) و ممکن است آزادانه‌تر از ماژول‌های استاندارد تغییر کنند.

## پیدا کردن یک ماژول

1. از این نقشه بر اساس کار شروع کنید: فایل‌ها → `os`، JSON → `json2`، HTTP → `net.http`.
2. `vlib/<module>/` را برای سورس و مثال‌های `*_test.v` آن بگردید.
3. برای API کامل `https://modules.vlang.io/` را ببینید.

## تمرین‌ها

1. مثال `strings` را با `+` به جای builder بازنویسی کنید و توضیح دهید کدام‌یک از کپی مکرر پرهیز می‌کند.
2. `math` را انتخاباً ایمپورت کنید و `sqrt(2)` را چاپ کنید.

