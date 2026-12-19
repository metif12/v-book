# अध्याय 15: Veb वेब फ्रेमवर्क

`veb` V का वेब फ्रेमवर्क है, जो स्टैंडर्ड लाइब्रेरी के साथ आता है। यह
पुराने `vweb` फ्रेमवर्क की जगह लेता है, जो अब vlib का हिस्सा नहीं है। यह आपको
एक छोटे API में राउट टेबल, टाइप्ड पाथ पैरामीटर्स, JSON और HTML रिस्पॉन्स, मिडलवेयर, स्टैटिक
फ़ाइल सर्विंग और कंपाइल-टाइम टेम्पलेट देता है। एक ऐप एक struct है, एक
रिक्वेस्ट एक struct है, और एक राउट एट्रिब्यूट वाला मेथड है। पूरी चीज़
एक अकेली बाइनरी में कंपाइल होती है, टेम्पलेट सहित।

इस पेज के जो उदाहरण सर्वर शुरू करते हैं वे कंपाइल होते हैं पर चलते नहीं
(`v no_run`), क्योंकि सर्वर रुकने तक ब्लॉक करता है।


## In this chapter

- [A First App](ch15-01-a-first-app.md)
- [Requests and Responses](ch15-02-requests-and-responses.md)
- [Middleware and Static Files](ch15-03-middleware-and-static-files.md)
- [Templates](ch15-04-templates.md)
- [Dependency Injection](ch15-05-dependency-injection.md)

## गहराई में जाना

### ऐप स्टेट और रिक्वेस्ट स्टेट

`App` हर रिक्वेस्ट में साझा होता है, इसलिए लंबे जीवन की स्थिति वहीं रखें। हैंडलर
रिसीवर तय करता है कि उसे कैसे एक्सेस किया जाए: `fn (app App)` struct की कॉपी पाता है
(छोटे structs के लिए सस्ता), `fn (app &App)` उसे रेफरेंस से पढ़ता है, और
`fn (mut app App)` हैंडलर को उसे बदलने देता है। `Context` हर रिक्वेस्ट का है: वहाँ वे
वैल्यूज़ रखें जो एक ही रिक्वेस्ट की हों, जैसे डिकोड किया यूज़र या पार्स किया
फ़ॉर्म।

### राउट मिलान

ज़्यादा विशिष्ट राउट कम विशिष्ट पर भारी पड़ते हैं। `/priority/static`
और `/priority/:name` दोनों परिभाषित हों, तो `/priority/static` स्टैटिक राउट पर जाता है और
`/priority/other` पैरामीटर राउट पर। आखिरी `:path...` URL के बाकी हिस्से से मेल खाता है,
शुरुआती स्लैश भी शामिल:

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c` `path == '/a/b/c'` के रूप में आता है। जिन रिक्वेस्टों से कोई राउट नहीं मिलता उन्हें veb का
404 पेज मिलता है; `ctx.not_found()` आप खुद किसी कैच-ऑल राउट से भेज सकते हैं।

### वे हैंडलर जो फ़ेल हो सकते हैं

हैंडलर `!veb.Result` लौटा सकता है। एरर लौटाने पर एरर रिस्पॉन्स जाता है:
डिफ़ॉल्ट रूप से `500` JSON कंटेंट टाइप के साथ, वह स्टेटस जो आपने पहले
`ctx.res.set_status` से सेट किया हो, और एरर का अपना स्टेटस जब उसमें हो -
`os.read_file` से न मिली फ़ाइल `404` जवाब देती है।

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

`os.read_file(path)` पर `!` फ़ेलियर veb तक फैला देता है; हैंडलर में कोई
`or` ब्लॉक नहीं।

### `run` बनाम `run_at`

`veb.run[App, Context](mut app, port)` छोटा रूप है: यह `run_at` कॉल करता है और
सर्वर शुरू न हो पाए तो पैनिक करता है। `veb.run_at` नामित `RunParams` लेता है और
Result लौटाता है, इसलिए व्यस्त पोर्ट आप खुद संभाल सकते हैं:

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### रिस्पॉन्स विस्तार से

`veb.Result` एक अपारदर्शी मार्कर struct है: हैंडलर `ctx.res` (एक
`http.Response`) भरता है, आम तौर पर `ctx.text()` वगैरह से, और उसे लौटाता है।

| कॉल | असर |
|---|---|
| `ctx.text(s)` | 200, `text/plain`, बॉडी `s` |
| `ctx.html(s)` | 200, `text/html`, बॉडी `s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200, `application/json` |
| `ctx.file(path)` | अनुमानित कंटेंट टाइप के साथ फ़ाइल भेजें |
| `ctx.no_content()` | 204 बिना बॉडी |
| `ctx.redirect(url, typ: .see_other)` | `url` पर 303 (दूसरे टाइप: `.found`, `.moved_permanently`, `.temporary_redirect`, `.permanent_redirect`) |
| `ctx.res.set_status(.not_found)` | रिस्पॉन्स का स्टेटस बदलें |
| `ctx.set_header(.content_type, 'text/csv')` | मानक हेडर सेट करें |
| `ctx.set_custom_header('X-Id', '7') or {}` | कोई भी हेडर सेट करें |
| `ctx.set_cookie(http.Cookie{ ... })` | `Set-Cookie` हेडर जोड़ें |
| `ctx.get_cookie('token') or { '' }` | रिक्वेस्ट से कुकी पढ़ें |

### कॉनकरेंसी और सर्वर

`veb.run` ब्लॉक करता है, इसलिए जो कुछ सर्वर के साथ-साथ होना चाहिए उसे उससे पहले
शुरू करना होगा - या किसी मिडलवेयर या हैंडलर में। हैंडलर खुद पिछले अध्याय के कॉनकरेंसी
औज़ार इस्तेमाल कर सकते हैं: `spawn` से पृष्ठभूमि का काम शुरू करें, ऐप स्टेट सँभालकर साझा करें,
और याद रखें कि `App` रिक्वेस्टों के पार साझा है जबकि `Context` नहीं।

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| `Context` `veb.Context` एम्बेड न करे | अनसपोर्टेड context टाइप के बारे में कंपाइल एरर | `veb.Context` एम्बेड करें |
| `veb.Middleware[Context]` एम्बेड किए बिना मिडलवेयर रजिस्टर करना | कंपाइल एरर: unknown method `App.use` | मिडलवेयर struct एम्बेड करें |
| `veb.run` के बिना सर्वर शुरू करना | प्रोग्राम कंपाइल होता है, कुछ नहीं करता, निकल जाता है | `veb.run[App, Context](mut app, port)` कॉल करें |
| बिना `or` छूटी क्वेरी वैल्यू पढ़ना | आपको मैप की ज़ीरो वैल्यू (`''`) मिलती है, एरर नहीं | `ctx.query['q'] or { default }` इस्तेमाल करें |
| गलत टाइप का पाथ पैरामीटर | रनटाइम पर `400 Bad Request` | `string`, कोई इंटीजर, या `bool` इस्तेमाल करें |
| मानना कि `v` ब्लॉक में सर्वर चलेगा | ब्लॉक हमेशा के लिए ब्लॉक हो जाता | सर्वर उदाहरण `v no_run` चिह्नित करें |
| न मौजूद डायरेक्टरी माउंट करना | `mount_static_folder_at` एरर लौटाता है | `or` ब्रांच संभालें |

## रेफरेंस

राउट एट्रिब्यूट्स:

| एट्रिब्यूट | अर्थ |
|---|---|
| `@['/path']` | `/path` पर GET राउट |
| `@['/path'; post]` | सिर्फ़ POST |
| `@['/path'; get; post]` | दोनों मेथड्स |
| `@[get]` | सिर्फ़ मेथड एट्रिब्यूट, पाथ फ़ंक्शन के नाम से |
| `@['/users/:id']` | पाथ पैरामीटर आर्ग्युमेंट के रूप में |
| `@['/:path...']` | कैच-ऑल पैरामीटर |

Context के सदस्य:

| सदस्य | टाइप / उपयोग |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | URL पैरामीटर्स का `map[string]string` |
| `ctx.form` | डिकोड किए फ़ॉर्म फ़ील्ड्स का `map[string]string` |
| `ctx.files` | अपलोड की फ़ाइलें |
| `ctx.text/html/json/file/no_content` | रिस्पॉन्स बनाएँ |
| `ctx.redirect` | रीडायरेक्ट रिस्पॉन्स |
| `ctx.ip()` | सर्वर को दिखता क्लाइंट एड्रेस |

एम्बेड करने लायक ऐप structs:

| Struct | ऐप को देता है |
|---|---|
| `veb.Middleware[Context]` | `use`, `route_use` |
| `veb.StaticHandler` | स्टैटिक फ़ाइल सर्विंग |

## एक्सरसाइज़

1. एक `/hello/:name` राउट जोड़ें जो `Hello, <name>!` जवाब दे, और एक `/hello`
   राउट जो `Hello, stranger!` जवाब दे।
2. एक मिडलवेयर लिखें जो `App` फ़ील्ड में रिक्वेस्ट गिने और गिनती
   `X-Request-Count` हेडर में लौटाए।
3. `public` फ़ोल्डर `/assets` पर सर्व करें, एक `index.html` जोड़ें, और `/` को
   `/assets/index.html` पर रीडायरेक्ट करें।

## अगला

[अध्याय 16: C इंटरॉप](ch16-c-interop.md)
