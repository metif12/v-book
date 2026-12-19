# الفصل 20: المشروع النهائي: تطبيق ويب

يبني هذا الفصل تطبيق ويب صغيراً من البداية إلى النهاية: دليل
مستخدمين يقدّمه [Veb](ch15-veb-web-framework.md)، مدعوم بـ SQLite. إنه
المشروع الذي تلتقي فيه التوجيهات و JSON والنماذج وقاعدة بيانات ومعالجة الأخطاء
في برنامج واحد - وحيث تحدد العادات من بقية الكتاب
مدى متعة النتيجة.

للتطبيق أربعة مسارات:

- `GET /` - صفحة ترحيب
- `GET /hello/:name` - معامل مسار
- `GET /users` - قائمة المستخدمين كـ JSON
- `POST /users` - أنشئ مستخدماً من حقل نموذج

قاعدة البيانات ملف واحد، `app.db`، يُنشأ عند أول تشغيل.

## In this chapter

- [Project Setup](ch20-01-project-setup.md)
- [The Database Layer](ch20-02-the-database-layer.md)
- [The Web Layer](ch20-03-the-web-layer.md)
- [Putting Them Together](ch20-04-putting-them-together.md)

## التعمق أكثر

**JSON هو الـ struct.** `ctx.json(users)` يرمّز شريحة `[]User` بأسماء الحقول كمفاتيح، فـ struct مشكَّل للـ API هو توثيق الـ API.

**سلاسل الاستعلام خريطة.** `ctx.query` يحمل معاملات URL -
`/search?q=v` تعطي `ctx.query['q'] == 'v'` - بينما `ctx.form` يحمل
جسم الطلب. لا تمتد إلى `form` في طلب GET.

**الأخطاء استجابات.** `ctx.request_error(msg)` يرسل 400،
و`ctx.server_error(msg)` يرسل 500، وكلاهما يعيد `veb.Result` فيستطيع المعالج
`return` بهما. المعالج الذي يعيد `ctx.text` يجيب 200 افتراضياً.

**اتصال واحد، طلبات كثيرة.** `App` مشترك بين كل الطلبات، و
`sqlite.DB` مقبض. افتحه مرة في `main` بدلاً من كل طلب، وأبقِ
الكتابات قصيرة - فـ SQLite تسمح بكاتب واحد في كل مرة.

**SQL الخام أداة حادة.** الـ ORM يمرر القيم كمعاملات. بناء استعلام نصياً
بمدخلات المستخدم - `db.exec("select * from User where name = '${name}'")`
- هو كيف يحدث حقن SQL؛ أبقِ بيانات المستخدم خارج نص SQL.

**تقديم HTML والملفات.** `ctx.html('<h1>Users</h1>')` يرسل HTML مباشرة.
للصفحات الحقيقية، يدعم Veb قوالب V بـ `$tmpl`، المغطاة في الفصل 15.
ويمكن ربط مجلد CSS وصور بـ
`app.mount_static_folder_at(dir, '/assets')`.

**نشره.** خادم ويب V ملف تنفيذي واحد. ابنِه بـ `-prod`،
وضع `app.db` على وحدة تخزين دائمة، واقرأ
[الفصل 21](ch21-cross-compilation-and-deployment.md) للحاويات والبناءات المتقاطعة.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | خطأ تصريف: `veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | خطأ تصريف: `ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}` ثم `insert u into User` |
| تجاهل نتيجة `sqlite` | خطأ تصريف: الاستدعاء يعيد نتيجة ويجب معالجتها | أضف `!` أو `or { ... }` |
| نسيان `create table` | توقف V: `no such table: user` | أنشئ المخطط عند البدء |
| قراءة `ctx.form` في GET | لا تُضبط بيانات نموذج | استخدم `ctx.query` لـ URL |
| فتح DB لكل طلب | اتصال لكل طلب، بلا حالة مشتركة | `sqlite.DB` واحدة في `App` |
| بناء SQL بمدخلات المستخدم | حقن SQL | استخدم ORM، أو المعاملات |

## مرجع

| القطعة | الشكل |
|---|---|
| المسار | `@['/path']` فوق دالة مرتبطة |
| مسار بدالة | `@['/path'; post]` |
| معامل مسار | `@['/users/:id']`، وسيط المعالج `id string` |
| التطبيق | `veb.run[App, Context](mut app, port)` |
| نص / HTML / JSON | `ctx.text(s)`، `ctx.html(s)`، `ctx.json(v)` |
| الأخطاء | `ctx.request_error(msg)`، `ctx.server_error(msg)` |
| إعادة التوجيه | `ctx.redirect(url, typ: .see_other)` |
| نموذج / استعلام | `ctx.form['name']`، `ctx.query['q']` |
| الجدول | `struct User { id int @[primary; sql: serial] ... }` |
| بلوك SQL | `sql db { select from User where id == 1 }!` |
| SQL خام | `db.exec(sql)!`، `db.q_int(sql)!` |

## تمارين

1. أضف `GET /users/:id` يعيد مستخدماً واحداً كـ JSON، و404 عندما لا
   يوجد المعرّف.
2. أضف حقل نموذج `email` إلى مسار الإنشاء، وارفض عنواناً بلا
   `@` باستخدام `ctx.request_error`.
3. اعرض قائمة المستخدمين كجدول HTML بـ `ctx.html`، واربط نقطة JSON
   من الصفحة.

لقد بنيت الآن برنامج V حقيقياً متكامل الطبقات: طبقة قاعدة بيانات مكتوبة الأنواع، وخادم
ويب، و API. الفصلان التاليان يأخذانه بقية الطريق -
بناء ملفات تنفيذية لأجهزة أخرى، وجعلها سريعة.
