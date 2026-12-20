# প্রথম অ্যাপ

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

চারটি টুকরো মিলে অ্যাপ হয়:

- `App` এমন অবস্থা ধরে যা পুরো প্রসেস জুড়ে থাকে - ডেটাবেস হ্যান্ডেল, একটি
  কনফিগ মান, কাউন্টার।
- `Context` প্রতিটি রিকোয়েস্টে তৈরি হয় আর অবশ্যই `veb.Context` এমবেড করবে। এটি
  রিকোয়েস্ট, রেসপন্স, আর প্রতি রিকোয়েস্টে যা যুক্ত করেন তা ধরে।
- রাউট হল `App`-এর মেথড, পাথ attribute সহ। হ্যান্ডলার `mut ctx Context` পায় আর
  `veb.Result` ফেরত দেয়।
- `veb.run[App, Context](mut app, 8080)` সার্ভার শুরু করে আর চিরকাল ব্লক করে।

`veb.Context` এমবেড বাদ দেওয়া রানটাইম নয়, কম্পাইল এরর:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

## রাউট, পাথ প্যারামিটার আর query string

`:name` লেখা পাথ সেগমেন্ট একই নামের হ্যান্ডলার আর্গুমেন্টে পরিণত হয়। আর্গুমেন্ট `string`, ইন্টিজার বা `bool` হতে পারে; veb URL থেকে টেক্সট রূপান্তর করে আর রূপান্তর ব্যর্থ হলে `400 Bad Request` উত্তর দেয়।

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

`/users/42` `id == 42` দিয়ে `user` কল করে; `/users/abc` 400 পায়। `/search?q=v` query মান `ctx.query` থেকে পড়ে, যা `map[string]string`। `q` ছাড়া `/search`-এর রিকোয়েস্ট `or` শাখায় যায়।

পাথ attribute না থাকা মেথডও রাউট হয়, তার নাম দিয়ে: `fn (app App)
auto(...)` উত্তর দেয় `/auto`-তে।
