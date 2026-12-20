# मिडलवेयर और स्टैटिक फ़ाइलें

मिडलवेयर हर राउट के आस-पास चलता है (या चुने हुए राउट्स के आस-पास)। ऐप में
`veb.Middleware[Context]` एम्बेड करें, एक फ़ंक्शन लिखें जो आपका context लेता है
और `bool` लौटाता है, और उसे रजिस्टर करें:

```v no_run
import veb

struct App {
	veb.Middleware[Context]
}

struct Context {
	veb.Context
}

fn log_request(mut ctx Context) bool {
	println('${ctx.req.method} ${ctx.req.url}')
	return true
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Hello, veb!')
}

fn main() {
	mut app := &App{}
	app.use(handler: log_request)
	veb.run[App, Context](mut app, 8080)
}
```

राउट तक जाने के लिए `true` लौटाएँ, मिडलवेयर के अपना रिस्पॉन्स भेज देने के बाद रुकने के लिए `false`।
`app.use(handler: ..., after: true)` फ़ंक्शन को राउट के बाद चलाता है, पहले नहीं; `app.route_use('/admin', handler: ...)`
इसे एक राउट तक सीमित करता है। अगर ऐप `veb.Middleware[Context]` एम्बेड नहीं करता, तो
कंपाइलर रिपोर्ट करता है `` unknown method or field: `App.use` ``।

## स्टैटिक फ़ाइलें

`veb.StaticHandler` एम्बेड करें और कोई डायरेक्टरी माउंट करें:

```v no_run
import veb

struct App {
	veb.StaticHandler
}

struct Context {
	veb.Context
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Static file server')
}

fn main() {
	mut app := &App{}
	app.mount_static_folder_at('public', '/assets') or {
		eprintln('cannot serve assets: ${err}')
		return
	}
	veb.run[App, Context](mut app, 8080)
}
```

तब `public/style.css` `/assets/style.css` पर सर्व होती है। `handle_static('public',
false)` फ़ोल्डर को उसके अपने नाम के नीचे माउंट करता है (`/public/...`), और `true` देने पर
साइट रूट पर। दोनों Result लौटाते हैं क्योंकि डायरेक्टरी का
मौजूद और पढ़ने योग्य होना ज़रूरी है।
