# Putting Them Together

`App` डेटाबेस हैंडल रखता है, इसलिए हर हैंडलर उसे इस्तेमाल कर सकता है:

```v no_run
import veb
import db.sqlite

pub struct Context {
	veb.Context
}

pub struct App {
mut:
	db sqlite.DB
}

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

@['/hello/:name']
fn (mut app App) hello(mut ctx Context, name string) veb.Result {
	return ctx.text('Hello, ${name}!')
}

@['/users']
fn (mut app App) users(mut ctx Context) veb.Result {
	users := sql app.db {
		select from User
	} or { []User{} }
	return ctx.json(users)
}

@['/users'; post]
fn (mut app App) create_user(mut ctx Context) veb.Result {
	name := ctx.form['name']
	if name == '' {
		return ctx.request_error('name is required')
	}
	user := User{ name: name }
	sql app.db {
		insert user into User
	} or { return ctx.server_error(err.msg()) }
	return ctx.redirect('/users', typ: .see_other)
}

fn main() {
	mut app := &App{
		db: sqlite.connect('app.db')!
	}
	sql app.db {
		create table User
	} or { panic(err) }
	veb.run[App, Context](mut app, 8080)
}
```

टुकड़ों को क्रम से पढ़ें:

- `db: sqlite.connect('app.db')!` फ़ाइल खोलता है, ज़रूरत पड़ने पर उसे बनाता है। `main`
  में एरर घातक है, इसलिए `!` ठीक है; हैंडलर के अंदर नहीं।
- `create table User` स्टार्टअप पर एक बार चलता है; मौजूदा
  डेटाबेस पर दोबारा चलाना सुरक्षित है, इसलिए रीस्टार्ट के लिए नई फ़ाइल नहीं चाहिए। असली ऐप्स यहाँ
  माइग्रेशन कदम जोड़ते हैं, लेकिन इस प्रोजेक्ट के लिए इतना काफ़ी है।
- पाथ पैरामीटर सामान्य फ़ंक्शन आर्ग्युमेंट के रूप में आता है: `:name` `name string` बन जाता है।
- `ctx.form['name']` POST बॉडी फ़ील्ड पढ़ता है। खाली वैल्यू को डेटाबेस पंक्ति के
  बजाय `ctx.request_error` से 400 रिस्पॉन्स मिलता है।
- `ctx.redirect('/users', typ: .see_other)` 303 के साथ जवाब देता है, इसलिए
  ब्राउज़र POST को सूची की GET में बदल देता है।

सर्वर चलने पर राउट ऐसे जवाब देते हैं:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```
