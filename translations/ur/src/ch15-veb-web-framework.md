# باب ۱۵: Veb ویب فریم ورک

`veb` V کا ویب فریم ورک ہے، جو معیاری لائبریری کے ساتھ آتا ہے۔ یہ پرانے `vweb`
فریم ورک کی جگہ لیتا ہے، جو اب vlib کا حصہ نہیں۔ یہ آپ کو ایک چھوٹی API میں
روٹ ٹیبل، ٹائپ شدہ پاتھ پیرامیٹرز، JSON اور HTML جوابات، مڈل ویئر، اسٹیٹک
فائل سروس، اور کمپائل ٹائم ٹیمپلیٹس دیتا ہے۔ ایپ ایک struct ہے، درخواست
ایک struct ہے، اور روٹ ایک میتھڈ ہے جس پر ایٹریبیوٹ ہے۔ پوری چیز، ٹیمپلیٹس سمیت،
ایک ہی بائنری میں کمپائل ہو جاتی ہے۔

اس صفحے کی جن مثالوں میں سرور شروع ہوتا ہے، وہ کمپائل ہوتی ہیں مگر چلتی نہیں
(`v no_run`)، کیونکہ سرور روکے جانے تک رکتا ہے۔


## In this chapter

- [A First App](ch15-01-a-first-app.md)
- [Requests and Responses](ch15-02-requests-and-responses.md)
- [Middleware and Static Files](ch15-03-middleware-and-static-files.md)
- [Templates](ch15-04-templates.md)
- [Dependency Injection](ch15-05-dependency-injection.md)

## گہرا جائزہ

### ایپ کی حالت اور درخواست کی حالت

`App` ہر درخواست میں مشترک ہے، اس لیے طویل المدتی حالت کی جگہ وہی ہے۔
ہینڈلر کا ریسیور طے کرتا ہے کہ اس تک کیسے رسائی ہوگی: `fn (app App)` struct کی کاپی لیتا ہے
(چھوٹے structs کے لیے سستا)، `fn (app &App)` اسے حوالے سے پڑھتا ہے، اور
`fn (mut app App)` ہینڈلر کو اسے بدلنے دیتا ہے۔ `Context` فی درخواست ہے: وہاں
ایسی قدریں رکھیں جو ایک درخواست کی ہوں، جیسے ڈی کوڈ شدہ صارف یا پارس شدہ
فارم۔

### روٹ میچنگ

زیادہ مخصوص روٹس کم مخصوص پر جیتتے ہیں۔ جب `/priority/static`
اور `/priority/:name` دونوں ہوں، `/priority/static` اسٹیٹک روٹ پر جاتا ہے اور
`/priority/other` پیرامیٹر روٹ پر۔ آخر میں `:path...` URL کے باقی حصے سے مطابقت کرتا ہے،
شروع کا سلیش بھی شامل:

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c`، `path == '/a/b/c'` کے طور پر آتا ہے۔ جن درخواستوں سے کوئی روٹ مطابقت نہ رکھے، انہیں veb کا
404 صفحہ ملتا ہے؛ `ctx.not_found()` آپ خود catch-all روٹ سے بھیج سکتے ہیں۔

### ناکام ہو سکنے والے ہینڈلرز

ہینڈلر `!veb.Result` واپس کر سکتا ہے۔ خرابی واپس کرنا خرابی کا جواب بھیجتا ہے:
ڈیفالٹ طور پر `500`، JSON کانٹینٹ ٹائپ کے ساتھ، `ctx.res.set_status` سے سیٹ کیا گیا اسٹیٹس اگر آپ پہلے سیٹ کریں، اور
خرابی کا اٹھایا ہوا اسٹیٹس جب اس میں ہو - `os.read_file` سے غائب فائل پڑھنا `404` جواب دیتا ہے۔

```v no_run
import os
import veb

struct App {}

struct Context {
	veb.Context
}

@['/read/:path']
fn (app App) read_file(mut ctx Context, path string) !veb.Result {
	content := os.read_file(path)!
	return ctx.text(content)
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`os.read_file(path)` پر `!` ناکامی کو veb تک بھیج دیتا ہے؛ ہینڈلر میں کوئی
`or` بلاک نہیں۔

### `run` بمقابلہ `run_at`

`veb.run[App, Context](mut app, port)` مختصر شکل ہے: یہ `run_at` بلاتا ہے اور
سرور شروع نہ ہو سکے تو پینک کرتا ہے۔ `veb.run_at` نام والا `RunParams` لیتا ہے اور
Result واپس کرتا ہے، اس لیے آپ مصروف پورٹ خود سنبھال سکتے ہیں:

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### جوابات تفصیل سے

`veb.Result` ایک مبہم مارکر struct ہے: ہینڈلر `ctx.res` (ایک
`http.Response`) بھرتا ہے، عام طور پر `ctx.text()` وغیرہ کے ذریعے، اور اسے واپس کرتا ہے۔

| کال | اثر |
|---|---|
| `ctx.text(s)` | 200، `text/plain`، باڈی `s` |
| `ctx.html(s)` | 200، `text/html`، باڈی `s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200، `application/json` |
| `ctx.file(path)` | اندازہ لگائے کانٹینٹ ٹائپ کے ساتھ فائل بھیجیں |
| `ctx.no_content()` | 204 بغیر باڈی |
| `ctx.redirect(url, typ: .see_other)` | `url` پر 303 (دوسری ٹائپس: `.found`، `.moved_permanently`، `.temporary_redirect`، `.permanent_redirect`) |
| `ctx.res.set_status(.not_found)` | جواب کا اسٹیٹس بدلیں |
| `ctx.set_header(.content_type, 'text/csv')` | معیاری ہیڈر سیٹ کریں |
| `ctx.set_custom_header('X-Id', '7') or {}` | کوئی بھی ہیڈر سیٹ کریں |
| `ctx.set_cookie(http.Cookie{ ... })` | `Set-Cookie` ہیڈر شامل کریں |
| `ctx.get_cookie('token') or { '' }` | درخواست سے کوکی پڑھیں |

### ہم آہنگی اور سرور

`veb.run` رکتا ہے، اس لیے جو کچھ سرور کے ساتھ ساتھ ہونا چاہیے وہ اس سے پہلے شروع کرنا ہوگا -
یا مڈل ویئر یا ہینڈلر میں۔ ہینڈلرز خود پچھلے
باب کے ہم آہنگی کے اوزار استعمال کر سکتے ہیں: `spawn` سے پس منظر کا کام شروع کریں،
ایپ کی حالت احتیاط سے شیئر کریں، اور یاد رکھیں کہ `App` درخواستوں کے درمیان مشترک ہے
جبکہ `Context` نہیں۔

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| `Context`، `veb.Context` ایمبیڈ نہ کرے | غیر معاون کانٹیکسٹ ٹائپ کے بارے میں کمپائل خرابی | `veb.Context` ایمبیڈ کریں |
| `veb.Middleware[Context]` ایمبیڈ کیے بغیر مڈل ویئر رجسٹر کرنا | کمپائل خرابی: unknown method `App.use` | مڈل ویئر struct ایمبیڈ کریں |
| `veb.run` کے بغیر سرور شروع کرنا | پروگرام کمپائل ہوتا ہے، کچھ نہیں کرتا، ختم ہو جاتا ہے | `veb.run[App, Context](mut app, port)` بلائیں |
| غائب کوئری قدر `or` کے بغیر پڑھنا | آپ کو میپ کی صفر قدر (`''`) ملتی ہے، خرابی نہیں | `ctx.query['q'] or { default }` استعمال کریں |
| غلط ٹائپ کا پاتھ پیرامیٹر | رن ٹائم پر `400 Bad Request` | `string`، کوئی انٹیجر، یا `bool` استعمال کریں |
| یہ سمجھنا کہ `v` بلاک میں فائل سرور چلاتی ہے | بلاک ہمیشہ کے لیے رک جائے گا | سرور کی مثالیں `v no_run` نشان زد کریں |
| غیر موجود ڈائریکٹری ماؤنٹ کرنا | `mount_static_folder_at` خرابی واپس کرتا ہے | `or` شاخ سنبھالیں |

## حوالہ

روٹ ایٹریبیوٹس:

| ایٹریبیوٹ | مطلب |
|---|---|
| `@['/path']` | `/path` پر GET روٹ |
| `@['/path'; post]` | صرف POST |
| `@['/path'; get; post]` | دونوں میتھڈز |
| `@[get]` | صرف میتھڈ والا ایٹریبیوٹ، پاتھ فنکشن کے نام سے |
| `@['/users/:id']` | پاتھ پیرامیٹر بطور دلیل |
| `@['/:path...']` | سب کچھ پکڑنے والا پیرامیٹر |

Context کے ارکان:

| رکن | ٹائپ / استعمال |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | URL پیرامیٹرز کا `map[string]string` |
| `ctx.form` | ڈی کوڈ شدہ فارم فیلڈز کا `map[string]string` |
| `ctx.files` | اپ لوڈ شدہ فائلیں |
| `ctx.text/html/json/file/no_content` | جواب بنائیں |
| `ctx.redirect` | ری ڈائریکٹ جواب |
| `ctx.ip()` | کلائنٹ کا پتہ جیسا سرور دیکھتا ہے |

ایپ میں ایمبیڈ کرنے والے structs:

| Struct | ایپ کو دیتا ہے |
|---|---|
| `veb.Middleware[Context]` | `use`، `route_use` |
| `veb.StaticHandler` | اسٹیٹک فائل سروس |

## مشقیں

1. `/hello/:name` روٹ شامل کریں جو `Hello, <name>!` جواب دے، اور `/hello`
   روٹ جو `Hello, stranger!` جواب دے۔
2. ایسا مڈل ویئر لکھیں جو `App` کی فیلڈ میں درخواستیں گنے اور گنتی
   `X-Request-Count` ہیڈر میں واپس کرے۔
3. `public` فولڈر `/assets` پر سروس کریں، `index.html` شامل کریں، اور `/` کو
   `/assets/index.html` پر ری ڈائریکٹ کرائیں۔

## اگلا

[باب ۱۶: C انٹراپ](ch16-c-interop.md)
