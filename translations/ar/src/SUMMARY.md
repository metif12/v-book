# الملخص

[تمهيد](preface.md)

[المقدمة](ch00-introduction.md)

[فلسفة V وأهدافها](v-philosophy.md)

[خارطة طريق V](roadmap.md)

# الجزء الأول: البداية

- [الفصل 1: البداية](ch01-getting-started.md)
  - [التثبيت](ch01-01-installation.md)
  - [مرحباً، عالم!](ch01-02-hello-world.md)
  - [مرحباً، V!](ch01-03-hello-v.md)
- [الفصل 2: بناء مشروع](ch02-building-a-project.md)
  - [بنية المشروع](ch02-01-project-structure.md)
  - [v.mod](ch02-02-vmod.md)
  - [التنسيق مع v fmt](ch02-03-formatting.md)
  - [الاختبار مع v test](ch02-04-testing.md)

# الجزء الثاني: مفاهيم البرمجة الشائعة

- [الفصل 3: المفاهيم الشائعة](ch03-common-concepts.md)
  - [المتغيرات والتغيير](ch03-01-variables.md)
  - [أنواع البيانات](ch03-02-data-types.md)
  - [الدوال](ch03-03-functions.md)
  - [التعليقات](ch03-04-comments.md)
  - [التحكم في التدفق](ch03-05-control-flow.md)
- [الفصل 4: الملكية والذاكرة](ch04-ownership-and-memory.md)
  - [المكدس والكومة](ch04-01-stack-and-heap.md)
  - [جمع القمامة](ch04-02-garbage-collection.md)
  - [التحرير التلقائي](ch04-03-autofree.md)
  - [المراجع](ch04-04-references.md)
- [الفصل 5: Structs](ch05-structs.md)
  - [تعريف Structs](ch05-01-defining-structs.md)
  - [الدوال المرتبطة (Methods)](ch05-02-methods.md)
  - [Structs المضمنة](ch05-03-embedded-structs.md)
  - [محددات الوصول](ch05-04-access-modifiers.md)
  - [Interfaces](ch05-05-interfaces.md)
- [الفصل 6: Enums وأنواع الجمع](ch06-enums-and-sum-types.md)
  - [Enums](ch06-01-enums.md)
  - [أنواع الجمع](ch06-02-sum-types.md)
  - [مطابقة الأنماط](ch06-03-pattern-matching.md)
- [الفصل 7: الوحدات والحزم](ch07-modules-and-packages.md)
  - [نظام الوحدات](ch07-01-module-system.md)
  - [الظهور](ch07-02-visibility.md)
  - [VPM](ch07-03-vpm.md)
- [الفصل 8: المجموعات](ch08-collections.md)
  - [المصفوفات](ch08-01-arrays.md)
  - [الخرائط](ch08-02-maps.md)
  - [النصوص](ch08-03-strings.md)
- [الفصل 9: معالجة الأخطاء](ch09-error-handling.md)
  - [نوع الخيار (Option)](ch09-01-option-type.md)
  - [نوع النتيجة (Result)](ch09-02-result-type.md)
  - [أخطاء مخصصة](ch09-03-custom-errors.md)

# الجزء الثالث: V المتوسط

- [الفصل 10: التعميمات (Generics)](ch10-generics.md)
- [الفصل 11: الاختبار](ch11-testing.md)
- [الفصل 12: مشروع الإدخال/الإخراج: بناء أداة CLI](ch12-io-project.md)
- [الفصل 13: الميزات الوظيفية](ch13-functional-features.md)
- [الفصل 14: التزامن](ch14-concurrency.md)
- [الفصل 15: إطار عمل Veb للويب](ch15-veb-web-framework.md)
- [الفصل 16: التفاعل مع C](ch16-c-interop.md)
- [الفصل 17: الميزات المتقدمة](ch17-advanced-features.md)
- [الفصل 18: إدارة الذاكرة بالتفصيل](ch18-memory-management.md)
- [الفصل 19: الأدوات](ch19-tooling.md)
- [الفصل 20: المشروع النهائي: تطبيق ويب](ch20-final-project.md)
- [الفصل 21: التصريف المتقاطع والنشر](ch21-cross-compilation-and-deployment.md)
- [الفصل 22: الأداء والقياس المرجعي](ch22-performance-and-benchmarking.md)
- [الفصل 23: ORM وقواعد البيانات](ch23-orm.md)
- [الفصل 24: التحقق الشكلي و V](ch24-formal-verification.md)
- [Chapter 25: Games and Graphics](ch25-game-development.md)
- [Chapter 26: JSON and Data Formats](ch26-json-and-data-formats.md)

# الجزء الرابع: V بالأمثلة

- [مرحباً، عالم!](by-example-01-hello-world.md)
- [المتغيرات والأنواع](by-example-02-variables-and-types.md)
- [التحكم في التدفق](by-example-03-flow-of-control.md)
- [الدوال والإغلاقات](by-example-04-functions-and-closures.md)
- [Structs وEnums والمطابقة](by-example-05-structs-and-enums.md)
- [المجموعات](by-example-06-collections.md)
- [الأخطاء: Option وResult](by-example-07-errors.md)
- [التعميمات ووقت التصريف](by-example-08-generics-and-comptime.md)
- [التزامن](by-example-09-concurrency.md)

# الملاحق

- [الملحق A: الكلمات المفتاحية](appendix-a-keywords.md)
- [الملحق B: المعاملات](appendix-b-operators.md)
- [الملحق C: مرجع بناء جملة V](appendix-c-syntax-reference.md)
- [الملحق D: نظرة عامة على المكتبة القياسية](appendix-d-stdlib-overview.md)
- [الملحق E: مرجع التفاعل بين V و C](appendix-e-c-interop-reference.md)
- [الملحق F: الترجمات](appendix-f-translations.md)
- [الملحق G: كيف يُصنع V](appendix-g-how-v-is-made.md)
- [الملحق H: التمارين](appendix-h-exercises.md)
- [الملحق I: تاريخ V](appendix-i-history.md)
- [الملحق J: كيف يُصنع هذا الكتاب](appendix-j-how-this-book-is-made.md)
- [Appendix K: Contributing to V](appendix-k-contributing-to-v.md)
