# Building for a Target

بلا أعلام، `v file.v` يكتب ملفاً تنفيذياً بجانب المصدر، و`-o`
يقول أين:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app` الذي ينشئ `build/` ليس تخميناً: V تنشئ مسار المخرجات.

## اختيار هدف

`-os` يختار نظام التشغيل و`-arch` معمارية المعالج:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

الأهداف المختبرة باستمرار هي `windows` و `linux` و `macos`. `v help
build-c` يسرد الباقي - `freebsd`، `openbsd`، `android`، `ios`، `haiku`،
`wasm32` وأكثر - لكن دعمها يتغير بمرور الوقت، فمخرجات المساعدة
لـ `v` لديك هي المرجع.

تتضمن إصدارات V نفسها ملفات تنفيذية أصلية لـ Windows ARM64، لذا يعمل المصرِّف أصلياً على تلك المنصة أيضاً. أما التصريف المتقاطع *إلى* معمارية ما فيظل خاضعاً لقواعد سلسلة أدوات المضيف أدناه.

ما يحدث فعلاً يعتمد على المضيف. البرنامج الذي يستخدم V البحتة فقط
لا يحتاج مكتبات هدف *لتوليد* الكود، لكن الربط النهائي ما زال يشغّل
مصرِّف C للهدف. على مضيف Windows بالمصرِّف الافتراضي، هدف Linux
يتوقف عند الربط:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

الرسالة هي التعليمة. ولّد C وسلّمه إلى سلسلة أدوات
تعرف الهدف:

```bash
v -os linux -o app.c main.v
```

على مضيف فيه مصرِّف متقاطع مطابق مثبّت، يمكن للأمر نفسه
أن يربط مباشرة؛ `-cc` يختار مصرِّف C، ومتغير البيئة
`VCROSS_COMPILER_NAME` يتجاوز المصرِّف المتقاطع الافتراضي
لجلسة (تشير المساعدة إلى `x86_64-w64-mingw32-gcc` لأهداف Windows
و `clang` لأهداف Linux).
