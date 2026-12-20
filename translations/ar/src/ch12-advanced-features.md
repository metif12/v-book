# الفصل 12: الميزات المتقدمة

معظم V كود عادي: قيم، ودوال، وتحكم في التدفق. هذا الفصل عن الطبقة
فوق ذلك - أجزاء اللغة التي تعمل بينما البرنامج ما زال يُصرَّف. السمات تخبر المصرِّف
بشيء عن تعريف، و`$if` و `$for` تقرران ما سيحتويه البرنامج، والتحميل الزائد
للمعاملات والانعكاس وقت التصريف يتيحان لنوع أن يصف نفسه. عند استخدامها جيداً،
تزيل التكرار ولا تكلف شيئاً وقت التشغيل.


## في هذا الفصل

- [السمات](ch12-01-attributes.md)
- [شروط وقت الترجمة](ch12-02-compile-time-conditions.md)
- [حلقات وقت الترجمة](ch12-03-compile-time-loops.md)
- [Operator Overloading](ch12-04-operator-overloading.md)

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `@[if debug]` على دالة تعيد قيمة | خطأ تصريف: only functions that do NOT return values can have `@[if debug]` tags | أعِد عبر معامل، أو انقل `$if` إلى الجسم |
| `$for x in some_array` | الجسم لا يعمل أبداً بصمت - `$for` ليست حلقة وقت تشغيل | استخدم `for` عادية للمصفوفات |
| `println('${u.$(field.name)}')` | خطأ تحليل: unexpected token `${`, expecting name | اقرأها في متغير محلي: `value := u.$(field.name)` |
| تعريف `>` أو `!=` | خطأ تصريف: they are auto generated from `==` and `<` | عرّف `==` و `<` بدلاً من ذلك |
| استدعاء دالة `@[unsafe]` خارج `unsafe` | تحذير: must be called from an `unsafe` block | غلّف الاستدعاء في `unsafe { }` |
| `$if sizeof(int) == 1` | خطأ تصريف: cannot evaluate the condition at compile time | استخدم `if` وقت التشغيل، أو `$compile_error` داخل `$if` مدعوم |

## مرجع

### السمات

| السمة | التأثير |
|---|---|
| `@[deprecated]` | حذّر حيث يُستخدم التعريف |
| `@[deprecated: 'reason']` | الشيء نفسه، مع السبب في التحذير |
| `@[inline]` / `@[noinline]` | اطلب من مصرِّف C تضمين دالة (أو عدم تضمينها) |
| `@[unsafe]` | علّم دالة غير آمنة؛ يُحذَّر المستدعون خارج `unsafe` |
| `@[if flag]` | صرّف التعريف فقط عندما يتحقق `flag`؛ يجب ألا تعيد الدوال شيئاً |
| `@[direct_array_access]` | ثق بفهارس المصفوفة في الدالة، متجاوزاً فحوص الحدود |
| `@[heap]` | خصص الـ struct على الكومة دائماً (راجع [الفصل 4](ch04-ownership-and-memory.md)) |
| `@[packed]` | احزم حقول الـ struct بلا حشو (راجع [الفصل 4](ch04-ownership-and-memory.md)) |

### أشكال وقت التصريف

| الشكل | المعنى |
|---|---|
| `$if cond { } $else { }` | صرّف الفرع المطابق فقط |
| `$if flag ? { }` | فرّع على `-d flag` |
| `$if cond { a } $else { b }` | الشيء نفسه، كتعبير |
| `$for field in T.fields` | افرد على حقول struct |
| `$for e in T.values` | افرد على قيم enum |
| `$for v in T.variants` | افرد على متغيرات نوع جمع |
| `$for m in T.methods` | افرد على الدوال المرتبطة |
| `$for a in T.attributes` | افرد على سمات التعريف |
| `$for part in 'a/b'.split('/')` | افرد على تقسيم نص وقت التصريف |
| `$d('name', default)` | اقرأ قيمة `-d name=value` |
| `$(field.name)` | وصل إلى حقل باسمه المعكوس |
| `$method(args)` | استدعِ دالة باسمها المعكوس |
| `$embed_file(path)` | ضمّن ملفاً في الملف التنفيذي وقت التصريف |
| `$compile_error('msg')` / `$compile_warn('msg')` | أوقف / حذّر التصريف |

### شروط `$if`

| الشرط | يتحقق عندما |
|---|---|
| `windows`, `linux`, `macos` | البناء لذلك النظام |
| `x64` | البناء لهدف 64-بت |
| `debug` | بُني بـ `-g` |
| `test` | بُني بـ `v test` |
| `prealloc` | بُني بـ `-prealloc` |
| `autofree` | بُني بـ `-autofree` |
| `ownership` | بُني بـ `-ownership` |
| `gcboehm` | باستخدام جامع Boehm |
| `vgc` | باستخدام جامع V الخاص |
| `myflag ?` | بُني بـ `-d myflag` |

### معاملات يمكنك تحميلها زائداً

| المعامل | صيغة الدالة | ملاحظات |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | الإسناد المركّب يُولَّد |
| `< ==` | `fn (a T) < (b T) bool` | يولّد `> <= >=` و `!=` |
| `[]` | `fn (a T) [] (i int) E` | قراءة فهرس |
| `[]=` | `fn (mut a T) []= (i int, v E)` | كتابة فهرس |

## تمارين

1. اكتب غلافاً `@[deprecated: 'use area2']` حول دالة، استدعِه، واقرأ التحذير.
2. اكتب `fn sum[T](values []T) T` لا تُصرَّف إلا لأنواع `T` الرقمية باستخدام `$if T is int { ... } $else $if T is f64 { ... }`.
3. أضف دالة `validate` تستخدم `$for field in Config.fields` لرفض النصوص الفارغة، وسمة `@[json: 'name']` على حقل واحد تطبعها الحلقة.

## التالي

[الفصل 13: التحقق الشكلي و V](ch13-formal-verification.md)
