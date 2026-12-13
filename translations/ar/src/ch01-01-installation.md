# التثبيت

يُثبَّت V عبر بنائه من المصدر. مستودع V يتضمن سكربت البناء الذي يقوم بذلك، والنتيجة ملف تنفيذي واحد لا يحتاج إلى بيئة تشغيل تُثبَّت. يتبع هذا الفصل التعليمات الرسمية في [مستودع V](https://github.com/vlang/v#installing-v-from-source).

## ما تحتاجه

- سلسلة أدوات C: يقوم `make` بتنزيل المصرِّف Tiny C Compiler نيابةً عنك، لذا يكفي عادةً وجود `git` يعمل وصدفة (shell). على Ubuntu و Debian قد تحتاج إلى أدوات البناء أولاً:

```bash
sudo apt install git build-essential make
```

- على Windows، شغّل `makev.bat` بدلاً من `make` — في CMD، أو `./makev.bat` في PowerShell. يبني `makev.bat -msvc` باستخدام Visual Studio بدلاً من ذلك.
- على FreeBSD و OpenBSD و NetBSD و DragonFly و Solaris، ثبّت GNU `make` وشغّله باسم `gmake`.

## تثبيت V

الطريقة المفضلة، على Linux و macOS و Windows و BSDs و WSL سواءً:

```bash
git clone --depth=1 https://github.com/vlang/v
cd v
make
```

يستغرق ذلك بضع ثوانٍ. عند الانتهاء، يكون المصرِّف هو الملف التنفيذي `v` في ذلك المجلد، ويمكن أن يكون `[path to V repo]` في أي مكان.

شغّل المثال الأول، يكون المصرِّف قد أثبت نفسه:

```bash
./v run examples/hello_world.v
```

على Windows، استخدم `v run examples/hello_world.v` في صدفة CMD، أو `.\v run examples/hello_world.v` في PowerShell.

> **ملاحظة**
> البناء من المصدر هو الطريقة التي توصي بها وثائق V، وهي التي تنتج دائماً مصرِّفاً يعمل. قد تتأخر حزمة التوزيع — `pkg`، بصرف النظر عن `gmake` — عن ذلك، والمشكلات التي يواجهها الناس تكون تقريباً دائماً مع حزمة قديمة وليس مع البناء من المصدر.

## وضع V على PATH

كتابة المسار الكامل في كل مرة تصبح مملاً، لذا ضع V على PATH. تأتي V بأمر لذلك: `v symlink`.

على Unix ينشئ رابطاً رمزياً (symlink) باسم `v` في `/usr/local/bin`:

```bash
sudo ./v symlink
```

مجلد آخر يعمل أيضاً: `./v symlink ~/.local/bin`.

على Windows، افتح صدفة كمسؤول، وانتقل بـ `cd` إلى مجلد V، وشغّل:

```bat
v symlink
```

أعد تشغيل الصدفة والمحرر بعد ذلك، حتى يلتقطا PATH الجديد. لا حاجة لتشغيل `v symlink` مرة أخرى — يبقى V على PATH عبر `v up` وإعادة التشغيل. شغّله مجدداً فقط إذا نقلت مستودع V.

## التحقق من نجاح التثبيت

```bash
v version
```

```console
V 0.5.3
```

يطبع `v version` الإصدار ثم يخرج. إذا طبع إصداراً، فالمصرِّف وسلسلة أدوات C يعملان معاً.

لتحقق أقوى، يصرّف `v self` المصرِّف بالمصرِّف الذي بناه للتو:

```bash
v self
```

## تحديث V

يُحدَّث V كثيراً. يسحب `v up` أحدث المصادر ويعيد البناء في مكانه، كما يحدّث ملفات TCC التنفيذية المرفقة:

```bash
v up
```

لا حاجة لتعديل PATH بعد ذلك — ما زال الرابط الرمزي يشير إلى الملف التنفيذي نفسه.

## عندما يسوء شيء ما

يحتفظ فريق V بلوحة مناقشة [Installation Issues](https://github.com/vlang/v/discussions/categories/installation-issues). ابحث فيها عن نظام التشغيل الخاص بك قبل فتح موضوع، وأرفق مخرجات `v doctor`، التي تطبع إصدار المصرِّف وحالة git وتفاصيل سلسلة أدوات C التي يحتاجها المشرف.

## تمارين

1. ثبّت V من المصدر، شغّل `v version`، ثم شغّل `v up` وشغّله مرة أخرى.
2. شغّل `sudo ./v symlink` (أو `v symlink` على Windows)، أعد تشغيل الصدفة، وتحقق من أن `v` يعمل من مجلدك الرئيسي.
3. ابنِ أحد الأمثلة، `v examples/word_counter/word_counter.v`، وشغّله على ملف العينة الخاص به.
