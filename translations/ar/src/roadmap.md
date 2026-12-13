# خارطة طريق V

مسار عبر هذا الكتاب، من أول `println` إلى برنامج تضعِه أمام شخص آخر. كل خطوة تذكر الفصل الذي يعلّمها، لذا يمكن قراءة خارطة الطريق والكتاب معاً.

## ما يبنيه مطوّر V

V لغة مصرَّفة ذات أنواع ساكنة لبناء برمجيات قابلة للصيانة، مع مكتبة قياسية تغطي معظم ما يحتاجه البرنامج. تُصرَّف إلى C، لذا فإن الملفات التنفيذية سريعة كـ C ولا تحتاج إلى بيئة تشغيل (runtime) تُثبَّت. يستخدمها المطوّرون لأدوات سطر الأوامر، وخدمات الويب، والأدوات متعددة المنصات، والبرمجيات التي يجب أن تتحدث إلى C — برامج التشغيل، والأنوية، والرسومات، والأنظمة المدمجة.

الدور في الغالب هو عمل أي لغة مصرَّفة: اكتب الكود، حافظ على بساطة البنية، اختبره، قِس أداءه (profile)، وانشر ملفاً تنفيذياً واحداً. ما يتغير في V هو قلة ما يقف بين النية وشيفرة الآلة.

## المسار

اعمل عبر المراحل بالترتيب. كل مرحلة تنتهي بشيء يمكنك تشغيله.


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


## اختر مساراً

المراحل أعلاه مشتركة في كل برنامج V. ما تبنيه بعدها يعتمد على ما تريد استخدام V لأجله، وكل مسار يعيد استخدام أجزاء مختلفة من الكتاب.

| المسار | ما يحتاجه | أين في هذا الكتاب |
|-------|---------------|--------------------|
| أدوات CLI | وحدة `os`، الوسائط، رموز الخروج، الاختبارات | [مشروع الإدخال/الإخراج](ch12-io-project.md)، [الاختبار](ch11-testing.md) |
| خدمات الويب | veb، JSON، SQL | [Veb](ch15-veb-web-framework.md)، [ORM](ch23-orm.md) |
| الأنظمة والمستوى المنخفض | الذاكرة، unsafe، التفاعل مع C | [التفاعل مع C](ch16-c-interop.md)، [إدارة الذاكرة](ch18-memory-management.md) |
| الرسومات والألعاب | `gg`، `sokol`، وحدة UI | [الميزات المتقدمة](ch17-advanced-features.md) |
| السكربتات والأتمتة | `.vsh`، `os.exec`، `os.system` | [الأدوات](ch19-tooling.md) |
| المصرِّفات والبرمجة الوصفية | comptime `$for`، `$if`، reflection | [الميزات المتقدمة](ch17-advanced-features.md)، [التعميمات](ch10-generics.md) |

## مشاريع، بترتيب الصعوبة

1. **عدّاد كلمات** — ملف يدخل، جدول يخرج. المرحلة 3.
2. **واجهة JSON API بـ veb و SQLite** — المسارات، والحفظ الدائم، ومعالجة الأخطاء. المرحلة 3.
3. **مولّد موقع ثابت** — Markdown يدخل، HTML يخرج، وأداة CLI حوله. هذا الكتاب واحد منها.
4. **خادم دردشة** — goroutines، وقنوات، ومنفذ واحد.
5. **منصة قياس أداء** — ساعات إيقاف، و`v -profile`، وتقرير تعرضه على أحدهم. المرحلة 4.

## الأسئلة الشائعة

**هل تُستخدم V في الإنتاج؟** V قبل 1.0 واللغة مستقرة، لكن التغييرات الكاسرة ما زالت تحدث قبل تجميد 1.0، والمكتبة القياسية تنمو بعده دون أن تكسر شيئاً. ثبّت إصداراً معيناً إن كنت تعتمد عليه، وتوقّع أن تقرأ سجل التغييرات.

**في ماذا تجيد V فعلاً؟** برامج سريعة بملفات تنفيذية صغيرة، وكود يبقى مقروءاً، واستدعاء C. إذا كان المشروع أداة سطر أوامر، أو خدمة، أو قطعة آلة يجب أن تتحدث إلى مكتبة C موجودة، فـ V في أفضل حالاتها هناك.

**هل يمكنني استخدام V لـ <شيء>؟** توجد تطبيقات veb، وواجهات طرفية، وبرامج رسومات، ومكوّنات أنظمة تشغيل مكتوبة بـ V. ما لا يوجد بعد هو نظام بيئي عميق للحزم: المكتبة القياسية تغطي الكثير، وVPM صغير، لذا خصص وقتاً للكود الذي كنت ستثبّته.

**كم يستغرق هذا الكتاب؟** وثائق V مصممة لتُقرأ في عطلة نهاية أسبوع؛ هذا الكتاب يذهب أبعد، بأمثلة أكثر والمنطق وراءها. قراءة كل فصل وتشغيله عمل عدة أمسيات، لا عدة ساعات.
