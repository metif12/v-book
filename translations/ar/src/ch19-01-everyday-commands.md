# Everyday Commands

ينسّق مصدر V. `v fmt` يكتب المصدر المنسّق إلى المخرجات القياسية،
فـ `-w` هو ما يغيّر الملف:

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify` و `-c` يفحصان كليهما، و`-c` أسرعهما و`-verify`
الأدق. `-w` هو ما تريده عند الحفظ. لإبقاء كتلة كود كما كُتبت
بالضبط، غلّفها بـ `// vfmt off` و `// vfmt on`.

افتراضياً يهاجر `v fmt` أيضاً وحدة `json` المحذوفة إلى `json2`؛ مرّر
`-no-migrate-json2` لترك الاستيرادات كما هي.

## v vet

يبلّغ عن تراكيب كود مشبوهة. إنه معنيّ بالصحة والشكل، لا
بالتصريف، لذا شغّله قبل `v test`:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

يعلّم أيضاً زلات الأسلوب مثل المسافات البادئة بمسافات، مما يجعله
زوج عيون رخيصاً على ملف لم يمر بـ `v fmt` بعد.

## v test

يشغّل ملفات `_test.v` في مجلد أو ملف:

```bash
v test .
v test mymodule/mymodule_test.v
```

دوال `test_` تُستدعى تلقائياً، و`assert` داخلها يسجّل
الفشل مع موقعه.

### تشغيل اختبار محدد

`-run-only` يأخذ نمط glob، ولا تعمل إلا دوال `test_` المطابقة.
والملف بلا دالة مطابقة يُتخطى:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

أنماط glob تدعم `*` و `?` - وليست تعبيرات نمطية. خطأ مطبعي في النمط
لا يطابق شيئاً، ومع ذلك تبلّغ V بالنجاح، لذا افحص الإجمالي.

### خيارات اختبار أخرى

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

## v doc

يولّد توثيق وحدة من تعليقات توثيقها. الوحدة تُسمّى
ولا يُشار إليها بمسار:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` يعرض توثيق كل وحدات المكتبة القياسية
دفعة واحدة. `-all` يشمل التعريفات الخاصة، و`-os cross` يوثّق رموز كل
المنصات، و`-check-examples` يصرّف الأمثلة في تعليقات
التوثيق دون تشغيلها.
