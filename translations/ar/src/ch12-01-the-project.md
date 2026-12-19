# The Project

```
wordcount/
  v.mod
  main.v
```

ملف واحد يكفي لأداة بهذا الحجم. `main.v` يحمل منطق العدّ،
ومحلل الوسائط و`fn main`؛ وملف اختبار يجلس بجانبه لاحقاً.

## إعداد المشروع

`v init` ينشئ ملف الوحدة و`main.v` مرحباً بالعالم:

```bash
mkdir wordcount
cd wordcount
v init
```

يكتب `v.mod` باسم المشروع، و`main.v` يطبع
`Hello World!`. من هنا نستبدل `main.v` بكودنا ونشغّله
بـ `v run .`.
