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
  Tests first: _test.v and assert | ch16-testing
  Ship a command-line tool | ch22-io-project
  Closures, map, filter and sort with a comparator | ch11-functional-features
```


## یک مسیر را انتخاب کنید

مراحل بالا بین همه برنامه‌های V مشترک است. آنچه بعد می‌سازید به این بستگی دارد که می‌خواهید V را برای چه چیزی استفاده کنید، و هر مسیر بخش‌های متفاوتی از کتاب را دوباره به کار می‌گیرد.

```tracks
Web and APIs | Services, APIs and data-backed apps
  Routes, JSON, templates, middleware, static files | ch20-veb-web-framework
  Store data in SQL with the ORM | ch21-orm
  A whole web application | ch23-final-project
  Deploy it | ch18-cross-compilation-and-deployment
CLI tools and automation | Small programs that do one job well
  The toolchain: v -check, v clean, v doctor | ch17-tooling
  Cross-compile and ship one binary | ch18-cross-compilation-and-deployment
  Generics and comptime | ch12-advanced-features
Systems and performance | Memory, C and speed
  Call C, and let C call you | ch15-c-interop
  GC modes, autofree and what a profile says | ch04-ownership-and-memory
  Goroutines, channels and shared state | ch14-concurrency
  Measure: stopwatches and v -profile | ch19-performance-and-benchmarking
Games and graphics | The real-time loop, from first window to 60 fps
  Build the loop, draw, collide and keep entities | ch24-game-development
  Goroutines, channels and shared state | ch14-concurrency
  Measure: stopwatches and v -profile | ch19-performance-and-benchmarking
  Call C, and let C call you | ch15-c-interop
Compilers and metaprogramming | Generics, comptime and correctness
  Generics | ch10-generics
  Comptime, reflection and the AST | ch12-advanced-features
  What the compiler checks, and what it cannot prove | ch13-formal-verification
  The toolchain: v -check, v clean, v doctor | ch17-tooling
```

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
