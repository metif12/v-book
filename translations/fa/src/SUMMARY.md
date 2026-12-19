# خلاصه

[پیشگفتار](preface.md)

[مقدمه](ch00-introduction.md)

[فلسفه و اهداف V](v-philosophy.md)

[نقشه راه V](roadmap.md)

# بخش اول: شروع کار

- [فصل ۱: شروع کار](ch01-getting-started.md)
  - [نصب](ch01-01-installation.md)
  - [سلام، دنیا!](ch01-02-hello-world.md)
  - [سلام، V!](ch01-03-hello-v.md)
- [فصل ۲: ساخت یک پروژه](ch02-building-a-project.md)
  - [ساختار پروژه](ch02-01-project-structure.md)
  - [v.mod](ch02-02-vmod.md)
  - [قالب‌بندی با v fmt](ch02-03-formatting.md)
  - [تست با v test](ch02-04-testing.md)

# بخش دوم: مفاهیم رایج برنامه‌نویسی

- [فصل ۳: مفاهیم رایج](ch03-common-concepts.md)
  - [متغیرها و تغییرپذیری](ch03-01-variables.md)
  - [انواع داده](ch03-02-data-types.md)
  - [توابع](ch03-03-functions.md)
  - [کامنت‌ها](ch03-04-comments.md)
  - [کنترل جریان](ch03-05-control-flow.md)
- [فصل ۴: مالکیت و حافظه](ch04-ownership-and-memory.md)
  - [پشته و هیپ](ch04-01-stack-and-heap.md)
  - [جمع‌آوری زباله](ch04-02-garbage-collection.md)
  - [آزادسازی خودکار](ch04-03-autofree.md)
  - [مراجع](ch04-04-references.md)
- [فصل ۵: struct ها](ch05-structs.md)
  - [تعریف struct ها](ch05-01-defining-structs.md)
  - [متدها](ch05-02-methods.md)
  - [struct های تودرتو](ch05-03-embedded-structs.md)
  - [اصلاح‌کننده‌های دسترسی](ch05-04-access-modifiers.md)
  - [Interfaces](ch05-05-interfaces.md)
- [فصل ۶: enum ها و انواع جمع](ch06-enums-and-sum-types.md)
  - [enum ها](ch06-01-enums.md)
  - [انواع جمع](ch06-02-sum-types.md)
  - [تطبیق الگو](ch06-03-pattern-matching.md)
- [فصل ۷: ماژول‌ها و بسته‌ها](ch07-modules-and-packages.md)
  - [سیستم ماژول](ch07-01-module-system.md)
  - [قابلیت مشاهده](ch07-02-visibility.md)
  - [VPM](ch07-03-vpm.md)
- [فصل ۸: مجموعه‌ها](ch08-collections.md)
  - [آرایه‌ها](ch08-01-arrays.md)
  - [نقشه‌ها](ch08-02-maps.md)
  - [رشته‌ها](ch08-03-strings.md)
- [فصل ۹: مدیریت خطا](ch09-error-handling.md)
  - [نوع Option](ch09-01-option-type.md)
  - [نوع Result](ch09-02-result-type.md)
  - [خطاهای سفارشی](ch09-03-custom-errors.md)

# بخش سوم: V سطح متوسط

- [فصل ۱۰: ژنریک‌ها](ch10-generics.md)
- [فصل ۱۱: تست‌نویسی](ch11-testing.md)
- [فصل ۱۲: پروژه I/O: ساخت یک ابزار CLI](ch12-io-project.md)
- [فصل ۱۳: ویژگی‌های تابعی](ch13-functional-features.md)
- [فصل ۱۴: همزمانی](ch14-concurrency.md)
- [فصل ۱۵: فریم‌ورک وب Veb](ch15-veb-web-framework.md)
- [فصل ۱۶: همکاری با C](ch16-c-interop.md)
- [فصل ۱۷: ویژگی‌های پیشرفته](ch17-advanced-features.md)
- [فصل ۱۸: بررسی عمیق مدیریت حافظه](ch18-memory-management.md)
- [فصل ۱۹: ابزارها](ch19-tooling.md)
- [فصل ۲۰: پروژه پایانی: برنامه وب](ch20-final-project.md)
- [فصل ۲۱: کامپایل متقابل و انتشار](ch21-cross-compilation-and-deployment.md)
- [فصل ۲۲: کارایی و بنچمارک](ch22-performance-and-benchmarking.md)
- [فصل ۲۳: ORM و پایگاه‌های داده](ch23-orm.md)
- [فصل ۲۴: تأیید رسمی و V](ch24-formal-verification.md)
- [Chapter 25: Games and Graphics](ch25-game-development.md)
- [Chapter 26: JSON and Data Formats](ch26-json-and-data-formats.md)

# بخش چهارم: V با مثال

- [سلام، دنیا!](by-example-01-hello-world.md)
- [متغیرها و انواع](by-example-02-variables-and-types.md)
- [کنترل جریان](by-example-03-flow-of-control.md)
- [توابع و کلوزرها](by-example-04-functions-and-closures.md)
- [struct ها، enum ها و match](by-example-05-structs-and-enums.md)
- [مجموعه‌ها](by-example-06-collections.md)
- [خطاها: Option و Result](by-example-07-errors.md)
- [ژنریک‌ها و comptime](by-example-08-generics-and-comptime.md)
- [همزمانی](by-example-09-concurrency.md)

# پیوست‌ها

- [پیوست A: کلمات کلیدی](appendix-a-keywords.md)
- [پیوست B: عملگرها](appendix-b-operators.md)
- [پیوست C: مرجع نحوی V](appendix-c-syntax-reference.md)
- [پیوست D: نمای کلی کتابخانه استاندارد](appendix-d-stdlib-overview.md)
- [پیوست E: مرجع همکاری V و C](appendix-e-c-interop-reference.md)
- [پیوست F: ترجمه‌ها](appendix-f-translations.md)
- [پیوست G: V چگونه ساخته شده است](appendix-g-how-v-is-made.md)
- [پیوست H: تمرین‌ها](appendix-h-exercises.md)
- [پیوست I: تاریخچه V](appendix-i-history.md)
- [پیوست J: این کتاب چگونه ساخته شده است](appendix-j-how-this-book-is-made.md)
- [پیوست K: مشارکت در V](appendix-k-contributing-to-v.md)
