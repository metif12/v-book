# Templates

V टेम्पलेट कंपाइल होते हैं, इंटरप्रेट नहीं। `$tmpl` कंपाइल
टाइम पर फ़ाइल पढ़ता है और उसे कोड बना देता है, इसलिए टूटा टेम्पलेट कंपाइलर एरर है:

```v ignore
struct Page {
	title string
	body  string
}

@['/page']
fn (app App) page(mut ctx Context) veb.Result {
	page := Page{
		title: 'My Page'
		body:  'Welcome to Veb templates!'
	}
	return ctx.html($tmpl('templates/page.html', page))
}
```

```v ignore
<h1>@page.title</h1>
<p>@page.body</p>
```

टेम्पलेट के अंदर `@page.title` उस struct की फ़ील्ड पढ़ता है जो `$tmpl` को दिया गया।
प्रोग्राम के कंपाइल होते समय टेम्पलेट फ़ाइल मौजूद होनी चाहिए; इसलिए यह उदाहरण इस
पुस्तक में `v ignore` चिह्नित है - स्निपेट की अपनी कोई टेम्पलेट फ़ाइल नहीं है। जब पेज को कोई
टेम्पलेट फ़ाइल न चाहिए, `ctx.html('<h1>Hello</h1>')` HTML सीधे लिख देता है।
