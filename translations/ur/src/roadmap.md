# V کا روڈ میپ

اس کتاب سے گزرنے کا راستہ، پہلے `println` سے اس پروگرام تک جسے آپ کسی اور کے سامنے رکھیں۔ ہر مرحلہ وہ باب بتاتا ہے جو اسے سکھاتا ہے، تاکہ روڈ میپ اور کتاب ایک ساتھ پڑھے جا سکیں۔

## V ڈویلپر کیا بناتا ہے

V قابلِ دیکھ بھال سافٹ ویئر کے لیے ایک جامد طور پر ٹائپ شدہ کمپائل شدہ زبان ہے، جس کی معیاری لائبریری پروگرام کی زیادہ تر ضروریات پوری کرتی ہے۔ یہ C میں کمپائل ہوتی ہے، اس لیے بائنریز C جیسی تیز ہیں اور کوئی رن ٹائم انسٹال کرنے کی ضرورت نہیں۔ ڈویلپر اسے کمانڈ لائن ٹولز، ویب سروسز، کراس پلیٹ فارم یوٹیلیٹیز، اور ایسے سافٹ ویئر کے لیے استعمال کرتے ہیں جسے C سے بات کرنی ہو — ڈرائیورز، کرنلز، گرافکس، ایمبیڈڈ۔

یہ کردار زیادہ تر کسی بھی کمپائل شدہ زبان کے کام جیسا ہے: کوڈ لکھیں، ڈھانچہ سادہ رکھیں، ٹیسٹ کریں، پروفائل کریں، ایک بائنری بھیجیں۔ V میں جو بدلتا ہے وہ یہ ہے کہ ارادے اور مشین کوڈ کے درمیان کتنا کم ہے۔

## راستہ

مراحل ترتیب سے طے کریں۔ ہر ایک کچھ ایسا پر ختم ہوتا ہے جو آپ چلا سکیں۔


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


## ٹریک چنیں

اوپر والے مراحل ہر V پروگرام کے لیے عام ہیں۔ آپ آگے کیا بناتے ہیں اس پر منحصر ہے کہ آپ V کس لیے استعمال کرنا چاہتے ہیں، اور ہر ٹریک کتاب کے مختلف حصے دوبارہ استعمال کرتا ہے۔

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

## پروجیکٹس، مشکل کی ترتیب سے

1. **ایک ورڈ کاؤنٹر** — فائل اندر، جدول باہر۔ مرحلہ 3۔
2. **veb اور SQLite کے ساتھ JSON API** — روٹس، پرسٹنس، خرابی کی عاملہ کاری۔
   مرحلہ 3۔
3. **ایک اسٹیٹک سائٹ جنریٹر** — Markdown اندر، HTML باہر، اس کے گرد ایک CLI۔ یہ
   کتاب خود ایک ہے۔
4. **ایک چیٹ سرور** — گورٹینز، چینلز، ایک پورٹ۔
5. **ایک بینچ مارک ہارنیس** — اسٹاپ واچز، `v -profile`، اور ایسی رپورٹ جو آپ کسی کو
   دکھائیں۔ مرحلہ 4۔

## اکثر پوچھے جانے والے سوالات

**کیا V پروڈکشن میں استعمال ہوتا ہے؟** V 1.0 سے پہلے ہے اور زبان مستحکم ہے، لیکن 1.0 کے فریز سے پہلے توڑنے والی تبدیلیاں اب بھی ہوتی ہیں، اور معیاری لائبریری اس کے بعد بغیر توڑے بڑھتی ہے۔ اگر آپ کسی ورژن پر انحصار کریں تو اسے پن کریں، اور توقع رکھیں کہ چینج لاگ پڑھنا پڑے گا۔

**V اصل میں کس چیز میں اچھا ہے؟** چھوٹی بائنریز کے ساتھ تیز پروگرام، کوڈ جو پڑھنے کے قابل رہے، اور C کو بلانا۔ اگر پروجیکٹ کمانڈ لائن ٹول، سروس، یا ایسی مشینری ہو جسے موجودہ C لائبریری سے بات کرنی ہو، V وہاں اپنی بہترین حالت میں ہے۔

**کیا میں V <چیز> کے لیے استعمال کر سکتا ہوں؟** V میں veb ایپس، ٹرمینل UIs، گرافکس پروگرام، اور آپریٹنگ سسٹم کے اجزاء لکھے گئے ہیں۔ جو ابھی نہیں ہے وہ گہرا پیکج ایکو سسٹم ہے: معیاری لائبریری بہت کچھ ڈھانپ لیتی ہے، اور VPM چھوٹا ہے، اس لیے اس کوڈ کے لیے وقت رکھیں جو آپ ورنہ انسٹال کرتے۔

**یہ کتاب کتنا وقت لے گی؟** V کی دستاویزات ایک ویک اینڈ میں پڑھنے کے لیے بنائی گئی ہیں؛ یہ کتاب آگے جاتی ہے، زیادہ مثالوں اور ان کے پیچھے کی وجہ کے ساتھ۔ ہر باب پڑھنا اور چلانا چند شاموں کا کام ہے، چند گھنٹوں کا نہیں۔
