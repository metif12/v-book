# Requests and Responses

एट्रिब्यूट एक या ज़्यादा मेथड्स के नाम ले सकता है। बिना मेथड एट्रिब्यूट वाला राउट
सिर्फ़ `GET` रिक्वेस्ट का जवाब देता है:

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/login'; get; post]
fn (app App) login(mut ctx Context) veb.Result {
	if ctx.req.method == .get {
		return ctx.html('<form method="post"><input name="user"></form>')
	}
	user := ctx.form['user'] or { 'anonymous' }
	return ctx.redirect('/welcome?user=${user}', typ: .see_other)
}

@['/welcome']
fn (app App) welcome(mut ctx Context) veb.Result {
	ctx.res.set_status(.accepted)
	return ctx.text('welcome')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`POST`, `PUT` और `PATCH` के लिए डिकोड किए फ़ॉर्म फ़ील्ड्स `ctx.form` में और अपलोड की
फ़ाइलें `ctx.files` में होती हैं। कच्ची रिक्वेस्ट `ctx.req` पर है, इसलिए `ctx.req.method`,
`ctx.req.url` और `ctx.req.header` हमेशा उपलब्ध हैं।

## JSON रिस्पॉन्स

```v no_run
import veb

struct User {
	id   int
	name string
}

struct App {}

struct Context {
	veb.Context
}

@['/api/users']
fn (app App) users(mut ctx Context) veb.Result {
	users := [
		User{id: 1, name: 'Alice'},
		User{id: 2, name: 'Bob'},
	]
	return ctx.json(users)
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`ctx.json(value)` किसी V वैल्यू को JSON में एनकोड करता है और
`Content-Type: application/json` सेट करता है। ऊपर के राउट का रिस्पॉन्स संक्षिप्त है:
`[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`। `ctx.json_pretty` इंडेंट वाला रूप है।
