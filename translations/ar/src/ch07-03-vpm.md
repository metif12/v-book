# VPM

VPM هو سجل حزم V، والأدوات التي تتحدث إليه تأتي مع
المصرِّف. لا شيء آخر يُثبَّت: `v install` و `v search` و `v update`
والباقي أوامر فرعية لـ `v`. الحزمة مجرد وحدة، لذا استخدامها
يبدو تماماً كاستيراد وحدة من المكتبة القياسية.

## الأساسيات

### التثبيت

```bash
v install PACKAGE
```

تُنزَّل الحزمة إلى VMODULES - مجلد الوحدات العام. شغّل
`v env` لترى مكانه بالضبط؛ على Windows هو تحت ملف المستخدم
(`...\.vmodules`)، ومتغير البيئة `VMODULES` يتجاوزه.

بعد التثبيت، استورد الوحدة باسمها:

```v ignore
import mypackage

fn main() {
    println(mypackage.hello())
}
```

لا يظهر أي مسار في المصدر. تحلّ V الاسم عبر مسار بحث الوحدات:
مجلد المشروع أولاً، ثم `vlib`، ثم VMODULES.

### البحث

```bash
v search json
```

`v search` يستعلم السجل ويطبع الحزم المطابقة. الفهرس
يتغير باستمرار، لذا ابحث قبل التثبيت بدلاً من الثقة باسم
تتذكره.

### إدارة ما هو مثبّت

```bash
v list                 # everything installed
v outdated             # installed modules that have newer versions
v show PACKAGE         # details of a package on VPM
v update PACKAGE       # update one
v update               # update all
v upgrade              # upgrade all outdated modules
v remove PACKAGE       # uninstall one
```

`v update` و `v remove` يعيدان كتابة `v.mod.lock` الخاص بالمشروع أيضاً عندما
يُشغّلان داخل مشروع، فيبقى ملف القفل متسقاً مع ما هو مثبّت.

### الاعتماديات في v.mod

يسجّل المشروع ما يحتاجه في `v.mod`:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

وبعد إدراج الحزم هناك، يثبّت `v install` بلا وسائط كلها:

```bash
v install
```

يمكن أن تكون سلسلة الاعتمادية إصداراً أو نطاقاً، ويمكن للبيان أن يقول أكثر من مجرد ما يجب تثبيته:

```v ignore
Module {
    dependencies: ['vsl@^0.1.47', 'nedpals.args@>=0.4.0 <0.6.0']
    dev_dependencies: ['markdown'] // needed by this project, not by its users
    min_v: '0.5.3'                 // refuse to resolve on an older V
}
```

تختار VPM إصداراً موسوماً يحقق كل شرط، وترجع إلى الإصدارات الأقدم عند التعارض. و`dependency_overrides` في بيان الجذر يمكنه فرض إصدار حزمة واحدة على الرسم كله.

تُسجَّل الالتزامات المحلولة في `v.mod.lock`، بجانب `v.mod`. التزم بملف القفل
عندما تريد أن يبني كل نسخة من المشروع بإصدارات الاعتماديات نفسها.

## التعمق أكثر

### التثبيتات المحلية

`v install --local` يضع الحزمة في مجلد الوحدات الخاص بالمشروع -
المجلد الذي يحمل `v.mod` - بدلاً من VMODULES:

```bash
v install --local PACKAGE
```

هذا يبقي المشروع مكتفياً بذاته ويجعل الاعتمادية جزءاً من
النسخة. و`--locked` يرفض حل اعتمادية بشكل مختلف عن
`v.mod.lock`، وهذا عادةً ما يريده CI.

المشاريع ذات النطاقات لها تحديثات أدق: `v update -p PACKAGE --precise REF` يختار مرجعاً واحداً محدداً مع فحص كل قيد، و`v update --latest` يوسّع المتطلبات المباشرة إلى نطاقات caret لأحدث إصدار مستقر قابل للحل. و`v install --frozen` يستخدم ملف القفل دون كتابته. لمعرفة *لماذا* اختير إصدار ما، يعرض `v why PACKAGE` قيد كل أب، ويطبع `v mod graph` حواف الاعتماديات مع إصداراتها.

### ربط وحدة تطوّرها

الوحدة التي تعدّلها غير مثبّتة - بل مربوطة. `v link` ينشئ رابطاً رمزياً
للمشروع الحالي في VMODULES، باستخدام حقل `name` في `v.mod`:

```bash
cd mymodule
v link
# now other projects can `import mymodule`
v unlink
```

هذا سير العمل لتطوير مكتبة ومستهلك في الوقت نفسه:
عدّل المكتبة، شغّل المستهلك، ورَ التغيير فوراً.

### لماذا هذه الوحدة هنا؟

أمران يجيبان أسئلة متشابهة من مصادر مختلفة:

```bash
v mod why mymodule    # the import chain that brings it into the build
v mod graph           # dependency edges declared in v.mod
v why                 # the v.mod dependency graph
```

`v mod why` يقرأ عبارات `import` الفعلية، فيشرح البناء.
أما `v why` فيقرأ بيانات `v.mod`، ولا يلمس الشبكة أبداً، ويشرح
الاعتماديات المعلنة - بما فيها ما لم يعد شيء يستورده.

### نطاقات الإصدار ومصادر أخرى

```bash
v install vsl@^0.1.47            # a version range
v install --git https://example.com/foo.git
v install --once PACKAGE        # only if not already installed
```

النطاقات تختار الوسوم التي تحقق كل شرط، وترجع عبر الإصدارات
عند الحاجة. الحل الفاشل يطبع سلاسل الشروط قبل تغيير
أي شيء مثبّت.

### تشغيل الأدوات

يمكن أن تكون الحزمة برنامجاً لا مكتبة:

```bash
v tool            # list the tool modules that can be seen
v tool greet      # build and run the module named greet
```

`v tool NAME` يحلّ الاسم كما يفعل الاستيراد، فتنطبق قواعد البحث
نفسها. يبني ويشغّل كوداً من مسار بحث الوحدات - الثقة نفسها التي
تمنحها لحزمة عندما تثبّتها.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| استيراد وحدة غير مثبّتة | `cannot import module "nosuchmodule" (not found)` | `v install PACKAGE` |
| تعديل ملفات في VMODULES مباشرة | تختفي تغييراتك في التحديث التالي وليست في التحكم بالإصدارات | طوّر في مجلد ثم `v link` له |
| نسيان إدراج اعتمادية في `v.mod` | لا يستطيع جهاز آخر إعادة إنتاج البناء | أضفها إلى `dependencies` والتزم بـ `v.mod.lock` |
| توقع أن `v why` يقرأ الاستيرادات | يقرأ بيانات `v.mod` فقط | استخدم `v mod why` |
| تشغيل `v update` داخل مشروع وتجاهل فرق القفل | يتغير `v.mod.lock` مع التحديث | راجع تغيير القفل والتزم به |
| افتراض أن اسم حزمة متاح | يتغير السجل؛ قد يكون الاسم مأخوذاً | `v search` أولاً |

## مرجع

| الأمر | الغرض |
|---|---|
| `v install PACKAGE` | ثبّت حزمة واحدة في VMODULES |
| `v install` | ثبّت كل ما في `v.mod` |
| `v install --local PACKAGE` | ثبّت في مجلد المشروع |
| `v search TERM` | ابحث في VPM |
| `v list` | اسرد الحزم المثبّتة |
| `v outdated` | اسرد الحزم التي لها تحديثات |
| `v show PACKAGE` | اعرض تفاصيل حزمة |
| `v update [PACKAGE]` | حدّث واحدة أو الكل |
| `v upgrade` | ارقِ كل الوحدات القديمة |
| `v remove [PACKAGE]` | أزل واحدة أو الكل |
| `v link` / `v unlink` | أضف / أزل المشروع الحالي في VMODULES |
| `v mod why MODULE` | اعرض سلسلة الاستيراد لوحدة |
| `v why` | اعرض رسم اعتماديات `v.mod` |
| `v tool [NAME]` | اسرد أو شغّل وحدات الأدوات |
| `v env` | اطبع VMODULES و VROOT والمسارات ذات الصلة |

## تمارين

1. شغّل `v search` عن موضوع يهمك، ثبّت حزمة، واستوردها
   في مشروع تجريبي.
2. أضف اعتمادية إلى `v.mod`، ثم شغّل `v install` المجرد وتأكد من ظهور
   `v.mod.lock`.
3. أنشئ وحدة صغيرة، اربطها بـ `v link` في VMODULES، استخدمها من مشروع
   ثانٍ، ثم `v unlink` ولاحظ فشل الاستيراد.

## التالي

[الفصل 8: المجموعات](ch08-collections.md)
