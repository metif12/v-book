# Building for a Target

فلیگز کے بغیر `v file.v` سورس کے ساتھ ایک ایگزیکیوٹیبل لکھتا ہے، اور `-o`
بتاتا ہے کہاں:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app` کا `build/` بنانا کوئی اندازہ نہیں: V آؤٹ پٹ راستہ بنا دیتا ہے۔

## ہدف چننا

`-os` آپریٹنگ سسٹم چنتا ہے اور `-arch` CPU آرکیٹیکچر:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

مسلسل جانچے جانے والے ہدف `windows`، `linux` اور `macos` ہیں۔ `v help
build-c` باقی گنواتا ہے - `freebsd`، `openbsd`، `android`، `ios`، `haiku`،
`wasm32` وغیرہ - لیکن ان کی معاونت وقت کے ساتھ بدلتی ہے، اس لیے آپ کے اپنے `v` کا
ہیلپ آؤٹ پٹ ہی حتمی حوالہ ہے۔

V کی اپنی ریلیزز میں نیٹو Windows ARM64 بائنریز شامل ہیں، اس لیے کمپائلر اس پلیٹ فارم پر بھی نیٹو چلتا ہے۔ کسی آرکیٹیکچر *کی طرف* کراس کمپائلیشن پھر بھی نیچے دیے گئے میزبان ٹول چین قواعد کے تابع ہے۔

اصل میں کیا ہوتا ہے، میزبان پر منحصر ہے۔ جو پروگرام صرف خالص V استعمال کرے
اسے کوڈ *پیدا* کرنے کے لیے ہدف کی لائبریریوں کی ضرورت نہیں، لیکن آخری لنک پھر بھی ہدف کے لیے
ایک C کمپائلر چلاتا ہے۔ ونڈوز میزبان پر ڈیفالٹ کمپائلر کے ساتھ، لینکس ہدف لنک پر رک جاتا ہے:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

یہ پیغام ہی ہدایت ہے۔ C پیدا کریں اور اسے ایسی ٹول چین کو دیں جو
ہدف جانتی ہو:

```bash
v -os linux -o app.c main.v
```

جس میزبان پر مطابق کراس کمپائلر انسٹال ہو، وہاں وہی کمانڈ سیدھا
لنک کر سکتی ہے؛ `-cc` C کمپائلر چنتا ہے، اور
`VCROSS_COMPILER_NAME` ماحولیاتی متغیر سیشن کے لیے ڈیفالٹ کراس
کمپائلر کو بدل دیتا ہے (ہیلپ ونڈوز ہدف کے لیے `x86_64-w64-mingw32-gcc` اور
لینکس ہدف کے لیے `clang` نوٹ کرتا ہے)۔
