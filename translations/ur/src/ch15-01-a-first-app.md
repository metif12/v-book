# A First App

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Hello, veb!')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

چار ٹکڑے مل کر ایپ بناتے ہیں:

- `App` وہ حالت رکھتا ہے جو پورے پروسیس تک زندہ رہے - ڈیٹا بیس ہینڈل،
  کنفگ قدر، کاؤنٹرز۔
- `Context` ہر درخواست کے لیے بنتا ہے اور اسے `veb.Context` ایمبیڈ کرنا لازم ہے۔ یہ
  درخواست، جواب، اور جو کچھ آپ فی درخواست منسلک کریں، رکھتا ہے۔
- روٹ، `App` پر ایک میتھڈ ہے جس پر پاتھ ایٹریبیوٹ ہے۔ ہینڈلر `mut ctx Context`
  وصول کرتا ہے اور `veb.Result` واپس کرتا ہے۔
- `veb.run[App, Context](mut app, 8080)` سرور شروع کرتا ہے اور ہمیشہ کے لیے رکتا ہے۔

`veb.Context` ایمبیڈ کرنا چھوڑ دینا کمپائل خرابی ہے، رن ٹائم نہیں:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

## روٹس، پاتھ پیرامیٹرز اور کوئری اسٹرنگز

`:name` لکھا گیا پاتھ سیگمنٹ اسی نام کی ہینڈلر دلیل بن جاتا ہے۔
دلیل `string`، کوئی انٹیجر، یا `bool` ہو سکتی ہے؛ veb URL سے متن کنورٹ کرتا ہے
اور کنورژن ناکام ہونے پر `400 Bad Request` جواب دیتا ہے۔

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/users/:id']
fn (app App) user(mut ctx Context, id int) veb.Result {
	return ctx.text('User ${id}')
}

@['/search']
fn (app App) search(mut ctx Context) veb.Result {
	q := ctx.query['q'] or { '(none)' }
	return ctx.text('Search: ${q}')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`/users/42` فنکشن `user` کو `id == 42` کے ساتھ بلاتا ہے؛ `/users/abc` کو 400 ملتا ہے۔
`/search?q=v` کوئری قدر `ctx.query` سے پڑھتا ہے، جو ایک `map[string]string` ہے۔
`q` کے بغیر `/search` کی درخواست `or` شاخ لے لیتی ہے۔

کوئی پاتھ ایٹریبیوٹ نہ رکھنے والا میتھڈ بھی روٹڈ ہوتا ہے، اپنے نام سے: `fn (app App)
auto(...)`، `/auto` پر جواب دیتا ہے۔
