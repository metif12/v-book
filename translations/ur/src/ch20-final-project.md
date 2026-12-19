# باب ۲۰: حتمی پروجیکٹ: ویب ایپلیکیشن

یہ باب ایک چھوٹی ویب ایپلیکیشن سرے سے سرے تک بناتا ہے: [Veb](ch15-veb-web-framework.md) سے سروس ہونے والی صارف ڈائریکٹری،
SQLite کی پشت پناہی کے ساتھ۔ یہی وہ پروجیکٹ ہے جہاں روٹنگ، JSON، فارمز، ڈیٹا بیس اور خرابی کی عاملہ کاری ایک ہی پروگرام میں ملتے ہیں -
اور جہاں کتاب کے باقی حصے کی عادتیں طے کرتی ہیں کہ نتیجہ کتنا خوشگوار ہوگا۔

ایپ کے چار روٹس ہیں:

- `GET /` - خوش آمدید صفحہ
- `GET /hello/:name` - ایک پاتھ پیرامیٹر
- `GET /users` - صارف فہرست بطور JSON
- `POST /users` - فارم فیلڈ سے صارف بنانا

ڈیٹا بیس ایک ہی فائل ہے، `app.db`، جو پہلی بار چلنے پر بنتی ہے۔

## In this chapter

- [Project Setup](ch20-01-project-setup.md)
- [The Database Layer](ch20-02-the-database-layer.md)
- [The Web Layer](ch20-03-the-web-layer.md)
- [Putting Them Together](ch20-04-putting-them-together.md)

## گہرا جائزہ

**JSON ہی struct ہے۔** `ctx.json(users)`، `[]User` سلائس کو فیلڈ ناموں کی کلیدوں کے ساتھ سیریلائز کرتا ہے، اس لیے API کے لیے بنایا گیا struct ہی API کی دستاویز ہے۔

**کوئری اسٹرنگز ایک میپ ہیں۔** `ctx.query` URL پیرامیٹرز رکھتا ہے -
`/search?q=v` سے `ctx.query['q'] == 'v'` - جبکہ `ctx.form` درخواست کی باڈی رکھتا ہے۔ GET پر `form` کی طرف نہ بڑھیں۔

**خرابیاں جوابات ہیں۔** `ctx.request_error(msg)` 400 بھیجتا ہے،
`ctx.server_error(msg)` 500، اور دونوں `veb.Result` واپس کرتے ہیں تاکہ ہینڈلر انہیں
`return` کر سکے۔ جو ہینڈلر `ctx.text` واپس کرے وہ ڈیفالٹ طور پر 200 جواب دیتا ہے۔

**ایک کنکشن، کئی درخواستیں۔** `App` ہر درخواست میں مشترک ہے، اور
`sqlite.DB` ایک ہینڈل ہے۔ اسے فی درخواست کے بجائے `main` میں ایک بار کھولیں، اور لکھنا مختصر رکھیں - SQLite ایک وقت میں ایک لکھنے والا اجازت دیتا ہے۔

**خام SQL تیز دھار اوزار ہے۔** ORM قدروں کو پیرامیٹرائز کرتا ہے۔ صارف کے ان پٹ سے اسٹرنگ جوڑ کر کوئری بنانا -
`db.exec("select * from User where name = '${name}'")` - اسی طرح SQL انجیکشن ہوتا ہے؛ صارف کا ڈیٹا SQL متن سے باہر رکھیں۔

**HTML اور فائلیں سروس کرنا۔** `ctx.html('<h1>Users</h1>')` سیدھا HTML بھیجتا ہے۔
حقیقی صفحات کے لیے Veb `$tmpl` والے V ٹیمپلیٹس کی حمایت کرتا ہے، جو باب 15 میں بیان ہیں۔
CSS اور تصاویر کی ڈائریکٹری `app.mount_static_folder_at(dir, '/assets')` سے ماؤنٹ کی جا سکتی ہے۔

**اسے تعینات کرنا۔** V ویب سرور ایک ہی بائنری ہے۔ اسے `-prod` سے بنائیں،
`app.db` کسی مستقل والیوم پر رکھیں، اور کنٹینرز و کراس بلڈز کے لیے
[باب ۲۱](ch21-cross-compilation-and-deployment.md) پڑھیں۔

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | کمپائل خرابی: `veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | کمپائل خرابی: `ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}` پھر `insert u into User` |
| `sqlite` رزلٹ نظر انداز کرنا | کمپائل خرابی: کال رزلٹ واپس کرتی ہے اور اسے سنبھالنا ہوگا | `!` یا `or { ... }` شامل کریں |
| `create table` بھول جانا | V پینک: `no such table: user` | اسٹارٹ اپ پر اسکیما بنائیں |
| GET پر `ctx.form` پڑھنا | کوئی فارم ڈیٹا سیٹ نہیں | URL کے لیے `ctx.query` استعمال کریں |
| فی درخواست DB کھولنا | ہر درخواست پر کنکشن، مشترکہ حالت کے بغیر | `App` میں ایک `sqlite.DB` |
| صارف ان پٹ سے SQL بنانا | SQL انجیکشن | ORM، یا پیرامیٹرز استعمال کریں |

## حوالہ

| جزو | شکل |
|---|---|
| روٹ | میتھڈ کے اوپر `@['/path']` |
| میتھڈ والا روٹ | `@['/path'; post]` |
| پاتھ پیرامیٹر | `@['/users/:id']`، ہینڈلر دلیل `id string` |
| ایپ | `veb.run[App, Context](mut app, port)` |
| متن / HTML / JSON | `ctx.text(s)`، `ctx.html(s)`، `ctx.json(v)` |
| خرابیاں | `ctx.request_error(msg)`، `ctx.server_error(msg)` |
| ری ڈائریکٹ | `ctx.redirect(url, typ: .see_other)` |
| فارم / کوئری | `ctx.form['name']`، `ctx.query['q']` |
| جدول | `struct User { id int @[primary; sql: serial] ... }` |
| SQL بلاک | `sql db { select from User where id == 1 }!` |
| خام SQL | `db.exec(sql)!`، `db.q_int(sql)!` |

## مشقیں

1. `GET /users/:id` شامل کریں جو ایک صارف JSON میں واپس کرے، اور id
   موجود نہ ہو تو 404 دے۔
2. بنانے والے روٹ میں `email` فارم فیلڈ شامل کریں، اور `@` کے بغیر پتہ
   `ctx.request_error` سے رد کریں۔
3. صارف فہرست `ctx.html` سے HTML جدول کے طور پر رینڈر کریں، اور صفحے سے JSON
   اینڈ پوائنٹ کا لنک دیں۔

اب آپ نے ایک حقیقی فل اسٹیک V پروگرام بنا لیا ہے: ٹائپ شدہ ڈیٹا بیس کی تہہ، ایک
ویب سرور، اور ایک API۔ اگلے دو ابواب اسے باقی راستہ دکھاتے ہیں -
دوسری مشینوں کے لیے بائنریز بنانا، اور انہیں تیز کرنا۔
