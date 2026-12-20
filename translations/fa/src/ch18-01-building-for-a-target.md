# ساخت برای یک target

بدون فلگ، `v file.v` یک فایل اجرایی کنار سورس می‌نویسد و `-o` می‌گوید کجا:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

اینکه `-o build/app` پوشه `build/` را می‌سازد حدس نیست: V مسیر خروجی را ایجاد می‌کند.

## انتخاب یک هدف

`-os` سیستم‌عامل را انتخاب می‌کند و `-arch` معماری پردازنده:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

هدف‌هایی که پیوسته تست می‌شوند `windows`، `linux` و `macos` هستند. `v help build-c` بقیه را فهرست می‌کند - `freebsd`، `openbsd`، `android`، `ios`، `haiku`، `wasm32` و بیشتر - اما پشتیبانی آن‌ها با گذشت زمان تغییر می‌کند، پس خروجی help خود `v` شما مرجع است.

انتشارهای خود V باینری‌های بومی Windows ARM64 را شامل می‌شوند، پس کامپایلر روی آن پلتفرم هم بومی اجرا می‌شود. کامپایل متقابل *به* یک معماری هنوز تابع قواعد زنجیره ابزار میزبان در ادامه است.

آنچه واقعاً رخ می‌دهد به میزبان بستگی دارد. برنامه‌ای که فقط از V خالص استفاده می‌کند برای *تولید* کد به کتابخانه‌های هدف نیاز ندارد، اما لینک نهایی هنوز یک کامپایلر C برای هدف اجرا می‌کند. روی میزبان ویندوز با کامپایلر پیش‌فرض، هدف لینوکس در مرحله لینک متوقف می‌شود:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

پیام همان دستورالعمل است. C تولید کنید و به زنجیره ابزاری بسپارید که هدف را می‌شناسد:

```bash
v -os linux -o app.c main.v
```

روی میزبانی که کامپایلر متقابل منطبق نصب دارد، همان دستور می‌تواند مستقیم لینک کند؛ `-cc` کامپایلر C را انتخاب می‌کند و متغیر محیطی `VCROSS_COMPILER_NAME` کامپایلر متقابل پیش‌فرض را برای یک نشست بازنویسی می‌کند (help برای هدف‌های ویندوز `x86_64-w64-mingw32-gcc` و برای هدف‌های لینوکس `clang` را یادداشت می‌کند).
