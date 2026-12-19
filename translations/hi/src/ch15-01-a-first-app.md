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

ऐप चार टुकड़ों से बनता है:

- `App` वह स्थिति रखता है जो पूरे प्रोसेस तक रहती है - डेटाबेस हैंडल, कोई
  कॉन्फ़िग वैल्यू, काउंटर।
- `Context` हर रिक्वेस्ट के लिए बनता है और उसे `veb.Context` एम्बेड करना चाहिए। यह
  रिक्वेस्ट, रिस्पॉन्स, और वह सब रखता है जो आप हर रिक्वेस्ट में जोड़ें।
- राउट `App` पर पाथ एट्रिब्यूट वाला मेथड है। हैंडलर `mut ctx Context` लेता है और
  `veb.Result` लौटाता है।
- `veb.run[App, Context](mut app, 8080)` सर्वर शुरू करता है और हमेशा के लिए ब्लॉक करता है।

`veb.Context` एम्बेड छोड़ना रनटाइम नहीं, कंपाइल एरर है:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

## राउट्स, पाथ पैरामीटर्स और क्वेरी स्ट्रिंग्स

`:name` लिखा पाथ सेगमेंट उसी नाम के हैंडलर आर्ग्युमेंट में बदल जाता है।
आर्ग्युमेंट `string`, कोई इंटीजर, या `bool` हो सकता है; veb URL से टेक्स्ट
कन्वर्ट करता है और कन्वर्ज़न फ़ेल होने पर `400 Bad Request` जवाब देता है।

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

`/users/42` `user` को `id == 42` के साथ कॉल करता है; `/users/abc` को 400 मिलता है। `/search?q=v`
`ctx.query` से क्वेरी वैल्यू पढ़ता है, जो `map[string]string` है। बिना `q` के
`/search` की रिक्वेस्ट `or` ब्रांच लेती है।

बिना पाथ एट्रिब्यूट वाला मेथड भी राउट होता है, अपने नाम से: `fn (app App)
auto(...)` `/auto` पर जवाब देता है।
