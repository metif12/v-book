# Templates

V টেমপ্লেট কম্পাইল হয়, ইন্টারপ্রেট নয়। `$tmpl` কম্পাইল টাইমে ফাইল পড়ে তাকে কোডে বদলায়, তাই ভাঙা টেমপ্লেট কম্পাইলার এরর:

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

টেমপ্লেটের ভিতরে `@page.title` `$tmpl`-এ পাঠানো struct-এর একটি ফিল্ড পড়ে। প্রোগ্রাম কম্পাইল হওয়ার সময় টেমপ্লেট ফাইলটি থাকতে হবে; এজন্যই এই বইয়ে উদাহরণটি `v ignore` চিহ্নিত - স্নিপেটের নিজের কোনো টেমপ্লেট ফাইল নেই। পৃষ্ঠায় টেমপ্লেট ফাইল দরকার না হলে `ctx.html('<h1>Hello</h1>')` HTML সরাসরি লেখে।
