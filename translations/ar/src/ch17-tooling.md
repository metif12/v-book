# الفصل 17: الأدوات

الأمر `v` سلسلة أدوات، لا مجرد مصرِّف. يغطي هذا الفصل
الأوامر التي ستمتد إليها فعلاً، وما يفعله كل واحد، وما يطبعه.


## في هذا الفصل

- [الأوامر اليومية](ch17-01-everyday-commands.md)
- [التصحيح والاسكربتات](ch17-02-debugging-and-scripts.md)
- [طباعة تعبير (dump)](ch17-03-dumping-an-expression.md)
- [Shaders على GPU](ch17-04-gpu-shaders.md)
- [Working with Coding Agents](ch17-05-working-with-coding-agents.md)

## الحزم والأدوات

تُثبَّت الوحدات من [VPM](https://vpm.url4e.com) في `~/.vmodules`:

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

الاعتماديات المحلولة لمشروع تُسجَّل في `v.mod.lock`، و
`v install --locked` يرفض حلها بشكل مختلف.

`v link` ينشئ رابطاً رمزياً للمشروع الحالي في `~/.vmodules`، وهكذا
تطوّر وحدة وتستخدمها في الوقت نفسه. `v unlink` يتراجع عن ذلك.

`v tool NAME` يبني ويشغّل وحدة أداة بالاسم، كما يحلها الاستيراد -
دون مسار تتذكره:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| تشغيل `v fmt` وتوقع تغير الملف | المصدر المنسّق يُطبع فقط | استخدم `v fmt -w` |
| استخدام `v fmt -c` كبوابة CI الوحيدة | أسرع لكن أقل دقة من `-verify` | استخدم `-verify` في CI |
| خطأ مطبعي في `-run-only` | لا شيء يطابق، وتبلّغ V بالنجاح مع 0 اختبار | افحص النمط والإجمالي |
| توقع أن `v -check` يلتقط أخطاء C | يُحلَّل ويُفحص كود V فقط | نفّذ بناءً حقيقياً أيضاً |
| `v up` داخل خط أنابيب CI | يغيّر المصرِّف تحت البناء | ثبّت إصداراً |
| اعتبار `v doctor` اختيارياً في تقرير خطأ | يحمل تحذيرات تعارض vlib/المصرِّف | الصقه كاملاً |
| تشغيل `v watch` في سكربت | يظل يعمل ويعيد التشغيل عند كل تغيير | شغّله في طرفية |
| إعادة استخدام مجلد تغطية | العدادات تُضاف، فالتقرير قديم | احذفه بين التشغيلات |
| تحليل تشخيصات ملوّنة في سكربت | تهربات ANSI تلوّث النص | `-nocolor`، أو `-json-errors` للبنية |
| توقع أن `v mcp install` يحتاج رمزاً | المدخل يسمّي المصرِّف، لا شيء غيره | لا شيء لإعداده |

## مرجع

| الأمر | عمّن يجيب |
|---|---|
| `v fmt` | هل المصدر منسّق؟ (`-w`، `-diff`، `-l`، `-verify`، `-c`) |
| `v vet` | هل يبدو شيء مشبوهاً؟ (`-W`، `-F`، `-I`، `-r`، `-p`) |
| `v test` | هل تنجح الاختبارات؟ (`-run-only`، `-stats`، `VTEST_ONLY`) |
| `v doc` | ماذا توثّق هذه الوحدة؟ (`-all`، `-f`، `-o`، `-os cross`) |
| `v ast` | ما شكل هذا الملف؟ (`-p` لـ JSON على المخرجات القياسية) |
| `v where` | أين يُعرَّف هذا الرمز؟ (`-mod`، `-dir`، `-vis`) |
| `v mod why` | ما الذي يستورد هذه الوحدة؟ |
| `v reduce` | ما أصغر مصدر ما زال يفشل؟ |
| `v cover` | ماذا نفّذ تشغيل الاختبارات؟ (`-H`، `--uncovered`، `--lcov`) |
| `v missdoc` | أي الدوال العامة تفتقد تعليق توثيق؟ (`-p`، `--verify`) |
| `v check-md` | هل كتل V في هذا Markdown تُصرَّف؟ |
| `v bump` | قدّم الإصدار في `v.mod` (`--patch`، `--minor`، `--major`) |
| `v bin2v` | ضمّن هذه الملفات كثوابت V |
| `v time`، `v repeat`، `v retry` | كم يستغرق، وهل هو متقلب؟ |
| `v mcp` | كيف يتحدث وكيل برمجة إلى هذا المصرِّف؟ (`serve`، `tools`، `install`) |
| `v skills` | أي مهارات وكلاء يشحنها هذا المصرِّف؟ (`list`، `add`، `update`، `remove`، `path`) |
| `v -check` | هل كود V ما زال يُصرَّف؟ |
| `v -json-errors`، `v -agent-errors` | هل يستطيع أداة قراءة التشخيصات كـ JSON؟ (صيغة الوكيل تستلزم صيغة JSON) |
| `v -color`، `v -nocolor` | هل يجب أن تحتفظ التشخيصات بألوان ANSI؟ |
| `v -profile` | أين يقضي البرنامج وقته؟ |
| `v doctor`، `v env` | ماذا يفعل هذا التثبيت؟ |
| `v up`، `v clean` | حدّث المصرِّف، أزل بقايا البناء |
| `v install`، `v list`، `v outdated`، `v update`، `v upgrade`، `v remove` | إدارة الحزم |
| `v link`، `v unlink` | استخدم نسخة محلية كوحدة مثبّتة |
| `v tool` | شغّل وحدة أداة بالاسم |

## تمارين

1. شغّل `v fmt -l .` في مشروع، نسّق ملفاً واحداً مسروداً بـ `-w`، وتأكد أنه اختفى من القائمة.
2. أضف دالتي `test_`، اجعل واحدة تفشل، وشغّل الأخرى فقط بـ `-run-only`.
3. صرّف برنامجاً صغيراً بـ `-profile profile.txt`، ثم رتّب التقرير بالوقت الحصري وسمِّ أبطأ دالة.

## التالي

[الفصل 18: التصريف المتقاطع والنشر](ch18-cross-compilation-and-deployment.md)
