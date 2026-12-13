# نقشه راه V

مسیری از میان این کتاب، از اولین `println` تا برنامه‌ای که جلوی دیگران قرار می‌دهید. هر قدم فصلی را نام می‌برد که آن را آموزش می‌دهد، تا نقشه راه و کتاب با هم خوانده شوند.

## یک توسعه‌دهنده V چه می‌سازد

V یک زبان کامپایل‌شده با تایپ ایستا برای نرم‌افزارهای قابل نگهداری است، با کتابخانه استانداردی که بیشتر نیازهای یک برنامه را پوشش می‌دهد. به C کامپایل می‌شود، بنابراین باینری‌ها به سرعت C هستند و زمان اجرایی برای نصب ندارند. توسعه‌دهندگان از آن برای ابزارهای خط فرمان، سرویس‌های وب، ابزارهای چندسکویی و نرم‌افزاری که باید با C صحبت کند استفاده می‌کنند — درایورها، کرنل‌ها، گرافیک، سیستم‌های نهفته.

نقش، بیشتر همان کار هر زبان کامپایل‌شده است: کد را بنویس، ساختار را ساده نگه دار، تست کن، پروفایل بگیر، یک باینری تحویل بده. چیزی که در V تغییر می‌کند این است که چقدر کم بین نیت و کد ماشین قرار می‌گیرد.

## مسیر

مراحل را به ترتیب طی کنید. هر مرحله با چیزی تمام می‌شود که می‌توانید اجرا کنید.


```roadmap
Stage 1 — The language
  Install V and run your first program | ch01-01-installation
  Read a program out loud | ch01-02-hello-world
  Set up the workflow: v fmt and v test | ch02-building-a-project
  Learn the core concepts | ch03-common-concepts
  Model data with structs, enums and match | ch05-structs
  Split a program into modules | ch07-modules-and-packages
Stage 2 — Data and errors
  Arrays, maps and the methods that replace loops | ch08-collections
  ?T for a value that may not exist, !T for one that can fail | ch09-error-handling
  Stack, heap and the GC modes | ch04-ownership-and-memory
Stage 3 — Build something a stranger can use
  Tests first: _test.v and assert | ch11-testing
  Ship a command-line tool | ch12-io-project
  Closures, map, filter and sort with a comparator | ch13-functional-features
  Goroutines, channels and shared state | ch14-concurrency
  Routes, JSON, templates, middleware, static files | ch15-veb-web-framework
  Call C, and let C call you | ch16-c-interop
  Store data in SQL with the ORM | ch23-orm
Stage 4 — Go deeper
  Generics and comptime | ch17-advanced-features
  What the compiler checks, and what it cannot prove | ch24-formal-verification
  GC modes, autofree and what a profile says | ch18-memory-management
  Measure: stopwatches and v -profile | ch22-performance-and-benchmarking
  The toolchain: v -check, v clean, v doctor | ch19-tooling
  Cross-compile and ship one binary | ch21-cross-compilation-and-deployment
  A whole application | ch20-final-project
```


## یک مسیر را انتخاب کنید

مراحل بالا بین همه برنامه‌های V مشترک است. آنچه بعد می‌سازید به این بستگی دارد که می‌خواهید V را برای چه چیزی استفاده کنید، و هر مسیر بخش‌های متفاوتی از کتاب را دوباره به کار می‌گیرد.

| مسیر | چه چیزی لازم دارد | کجای این کتاب |
|-------|---------------|--------------------|
| ابزارهای CLI | ماژول `os`، آرگومان‌ها، کدهای خروج، تست‌ها | [پروژه I/O](ch12-io-project.md)، [تست‌نویسی](ch11-testing.md) |
| سرویس‌های وب | veb، JSON، SQL | [Veb](ch15-veb-web-framework.md)، [ORM](ch23-orm.md) |
| سیستم‌ها و سطح پایین | حافظه، unsafe، همکاری با C | [همکاری با C](ch16-c-interop.md)، [مدیریت حافظه](ch18-memory-management.md) |
| گرافیک و بازی | `gg`، `sokol`، ماژول UI | [ویژگی‌های پیشرفته](ch17-advanced-features.md) |
| اسکریپت‌ها و خودکارسازی | `.vsh`، `os.exec`، `os.system` | [ابزارها](ch19-tooling.md) |
| کامپایلرها و فرابرنامه‌نویسی | comptime `$for`، `$if`، بازتاب | [ویژگی‌های پیشرفته](ch17-advanced-features.md)، [ژنریک‌ها](ch10-generics.md) |

## پروژه‌ها، به ترتیب سختی

1. **یک شمارنده کلمات** — یک فایل ورودی، یک جدول خروجی. مرحله ۳.
2. **یک API از نوع JSON با veb و SQLite** — مسیرها، ماندگاری داده، مدیریت خطا. مرحله ۳.
3. **یک تولیدکننده سایت ایستا** — Markdown ورودی، HTML خروجی، یک CLI دور آن. این کتاب خودش یکی است.
4. **یک سرور چت** — goroutine ها، کانال‌ها، یک پورت.
5. **یک مهارکننده بنچمارک** — کرنومترها، `v -profile` و گزارشی که به کسی نشان دهید. مرحله ۴.

## پرسش‌های پرتکرار

**آیا V در محیط تولید استفاده می‌شود؟** V پیش از 1.0 است و زبان پایدار است، اما تغییرات ناسازگار هنوز پیش از تثبیت 1.0 رخ می‌دهند، و کتابخانه استاندارد پس از آن بدون شکستن سازگاری رشد می‌کند. اگر به نسخه‌ای وابسته‌اید آن را پین کنید و انتظار داشته باشید تغییرات را بخوانید.

**V واقعاً در چه چیزی خوب است؟** برنامه‌های سریع با باینری‌های کوچک، کدی که خوانا می‌ماند، و فراخوانی C. اگر پروژه‌ای یک ابزار خط فرمان، یک سرویس یا بخشی از ماشینی است که باید با یک کتابخانه C موجود صحبت کند، V همان‌جا در بهترین حالت خود است.

**آیا می‌توانم از V برای <چیزی> استفاده کنم؟** برنامه‌های veb، رابط‌های ترمینال، برنامه‌های گرافیکی و اجزای سیستم‌عامل با V نوشته شده‌اند. آنچه هنوز نیست، یک زیست‌بوم عمیق بسته‌ها است: کتابخانه استاندارد چیزهای زیادی را پوشش می‌دهد و VPM کوچک است، پس برای کدی که در غیر این صورت نصب می‌کردید زمان بودجه بگذارید.

**این کتاب چقدر طول می‌کشد؟** مستندات V طوری طراحی شده که در یک آخر هفته خوانده شود؛ این کتاب جلوتر می‌رود، با مثال‌های بیشتر و استدلال پشت آن‌ها. خواندن و اجرای هر فصل چند شب کار است، نه چند ساعت.
