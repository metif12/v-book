# پیوست K: مشارکت در V

V متن‌باز است، به‌صورت عمومی روی GitHub توسعه داده می‌شود و خودش با V نوشته شده. یک مشارکت می‌تواند رفع باگ در کامپایلر باشد، یک تابع در ماژول `vlib`، اصلاح مستندات، یا یک گزارش باگ قابل بازتولید. این پیوست نقشهٔ راه است؛ راهنمای مرجع `CONTRIBUTING.md` در [مخزن vlang/v](https://github.com/vlang/v/blob/master/CONTRIBUTING.md) است.

## راه‌های کمک، از ساده تا پیشرفته

پروژهٔ V کارهایش را بر اساس زمان و انرژی لازم مرتب کرده:

1. مستندات [زبان](https://docs.vlang.io) و [ماژول‌ها](https://modules.vlang.io) را بخوانید. هر جملهٔ مبهم یک pull request بالقوه است.
2. در حوزه‌هایی که دوست دارید برنامهٔ V بنویسید و منتشرشان کنید: در `#showcase-discussion` در [Discord](https://discord.gg/vlang) ارسال کنید یا به [awesome-v](https://github.com/vlang/awesome-v) اضافه کنید.
3. به سؤال‌ها در `#help` یا `#v-chat` در Discord، یا در [صفحهٔ discussions](https://github.com/vlang/v/discussions) پاسخ دهید.
4. issueهای جدید tracker را بخوانید.
5. سعی کنید آن‌ها را روی سیستم خودتان بازتولید کنید و نتیجه را کامنت کنید.
6. pull requestها را بخوانید، خطاها را پیدا کنید و نظر بدهید.
7. pull requestهایی بفرستید که باگ‌های تأییدشده را رفع می‌کنند.
8. قابلیت‌ها یا ابزارهای جدید پیشنهاد دهید، بعد pull requestهایی که آن‌ها را پیاده‌سازی می‌کنند بفرستید.
9. روی [RFCهای V](https://github.com/vlang/rfcs) کار کنید: بازبینی، بازخورد یا پیاده‌سازی.

## یک باگ خوب گزارش کنیم

گزارش باگ هم مشارکت است. قبل از باز کردن:

- در [issueها](https://github.com/vlang/v/issues) دنبال همان مشکل بگردید.
- کد را به کوچک‌ترین برنامه‌ای برسانید که هنوز خطا می‌دهد.
- بگویید انتظار چه داشتید و در عوض چه اتفاقی افتاد.
- خروجی `v version` و `v doctor` را بچسبانید و سیستم‌عاملتان را نام ببرید.

یک بازتولید کوتاه و اجراشدنی رفع می‌شود؛ یک برنامهٔ طولانی که «کار نمی‌کند» معمولاً منتظر می‌ماند.

## آماده‌سازی مخزن

```bash
git clone --depth=1 https://github.com/vlang/v
cd v
make          # or makev.bat on Windows: builds from the committed C bootstrap
./v self      # rebuilds the compiler from V source
```

`v self` فرمانی است که هنگام کار روی کامپایلر بیشترین استفاده را از آن خواهید کرد. قبل از rebuild یک باینری سالم `v` جای دیگری نگه دارید: یک تغییر breaking می‌تواند کامپایلری برایتان بگذارد که نمی‌تواند خودش را کامپایل کند. اگر این اتفاق افتاد، `make` نجاتتان می‌دهد، چون از `vc/v.c` شروع می‌کند.

اختیاری است ولی توصیه می‌شود: hook پیش از commit را نصب کنید تا تغییراتتان پیش از هر commit فرمت شوند:

```bash
cp cmd/tools/git_pre_commit_hook.vsh .git/hooks/pre-commit
chmod 755 .git/hooks/pre-commit
```

## کامپایلر کجاست

نقطهٔ ورود `cmd/v/v.v` است (dispatcher فرمان‌ها)، و `vlib/v/v.v` همراه `vlib/v/driver/` مسئول هماهنگی build هستند. pipeline زنجیره‌ای از پوشه‌ها زیر `vlib/v/` است:

| مرحله | پوشه | کار |
|---|---|---|
| Scan | `scanner/`, `token/` | تبدیل متن سورس به token |
| Parse | `parser/`, `flat/` | ساختن درخت نحوی فشرده |
| Check | `types/` | resolve نام‌ها، بررسی نوع‌ها، گزارش خطا |
| Simplify | `transform/` | بازنویسی درخت بررسی‌شده |
| Prune | `markused/` | حذف تعریف‌های دست‌نیافتنی |
| Generate | `gen/` | تولید زبان مقصد |

`vlib/v/gen/c/` بک‌اند اصلی C است؛ `gen/` بک‌اندهای JavaScript، WebAssembly و native را هم دارد. هر چیزی خارج از `vlib/v/` یک ماژول کتابخانه‌ای است: `builtin/`، `os/`، `time/`، `net/` و بقیه.

## گردش کار fork

1. روی GitHub مخزن `vlang/v` را fork کنید؛ کپی شما `https://github.com/<you>/v` خواهد بود.
2. مخزن اصلی را clone کنید و forkتان را به‌عنوان remote اضافه کنید:

```bash
git clone --depth=1 https://github.com/vlang/v
cd v
git remote add pullrequest https://github.com/<you>/v
```

3. برای تغییرتان یک branch بسازید: `git checkout -b fix_something`.
4. کد را تغییر دهید، بعد فرمت و تست کنید:

```bash
v fmt -w changed_file.v      # V code
v check-md changed_file.md  # Markdown
v test vlib/mymodule        # the tests of one module
v test-all                  # the whole suite, when the change is broad
```

5. به forkتان push کنید: `git push pullrequest`.
6. pull request را در <https://github.com/vlang/v/pulls> باز کنید و تا پایان review به همان branch push کنید.

## تست همراه با رفع باگ است

V هنوز specification رسمی زبان ندارد: مجموعهٔ تست کامپایلر خودش specification است. تست‌ها در فایل‌های `_test.v` کنار ماژولی که تست می‌کنند قرار دارند، پس یک رفع در `vlib/math` با تستی در `math_test.v` همراه است. تست‌های یک ماژول را با `v test vlib/math` اجرا کنید؛ `TESTS.md` در مخزن `v test-all` و jobهای CI را توضیح می‌دهد.

pull requestی که باگی را رفع می‌کند باید تستی را داشته باشد که قبل از رفع خطا می‌داد. این همچنین سریع‌ترین راه برای نشان دادن باگ به بازبین است.

## دیباگ کامپایلر

```bash
./v -v file.v                 # verbose stage output
./v -show-timings file.v      # stage timings and memory, without the verbose log
./v -showcc -keepc -cg file.v # show the C compiler call, keep the C, add C locations
./v -printfn main__main -o file.c file.v  # write the generated C
```

`-cg` مکان‌های سورس C را برای debugger داخل باینری می‌گذارد؛ در عوض `-g` مکان‌های سورس V را. روی macOS، `-show-instructions` دستورهای CPU بازنشسته هر مرحله را هم گزارش می‌کند.

## مستندات و این کتاب

مرجع زبان `doc/docs.md` است. مستندات ماژول‌ها از کامنت‌های `//` بالای تعریف‌ها ساخته می‌شوند، پس یک کامنت مستند خوب هم مشارکت است؛ `v doc <module>` آن را محلی رندر می‌کند. ترجمه‌های این کتاب گردش کار خودشان را در [translations/README.md](https://github.com/metif12/v-book/blob/main/translations/README.md) دارند.

## جامعه

- Discord: <https://discord.gg/vlang> - `#help`، `#v-chat`، `#showcase-discussion`
- GitHub Discussions: <https://github.com/vlang/v/discussions>
- V RFCs: <https://github.com/vlang/rfcs>

در issueها، pull requestها و chat محترمانه و سازنده باشید.

## چک‌لیست

| قبل از فرستادن pull request | فرمان |
|---|---|
| فرمت کد V | `v fmt -w <files>` |
| بررسی Markdown | `v check-md <files>` |
| اجرای تست‌های ماژول | `v test vlib/<module>` |
| rebuild کامپایلر | `v self` |
| نوشتن توضیحات | چه چیزی عوض شد، چرا، و کدام issue را می‌بندد |
