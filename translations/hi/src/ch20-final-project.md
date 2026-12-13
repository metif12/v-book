# अध्याय 20: फाइनल प्रोजेक्ट: वेब एप्लिकेशन

यह अध्याय शुरू से अंत तक एक छोटा वेब एप्लिकेशन बनाता है: [Veb](ch15-veb-web-framework.md) से सर्व किया गया और SQLite पर टिका एक यूज़र
डायरेक्टरी। यही वह प्रोजेक्ट है जहाँ राउटिंग, JSON, फ़ॉर्म, एक डेटाबेस और एरर हैंडलिंग
एक प्रोग्राम में मिलते हैं - और जहाँ बाकी पुस्तक की आदतें तय करती हैं कि नतीजा
कितना सुहावना है।

ऐप के चार राउट हैं:

- `GET /` - एक स्वागत पेज
- `GET /hello/:name` - एक पाथ पैरामीटर
- `GET /users` - यूज़र सूची JSON के रूप में
- `POST /users` - फ़ॉर्म फ़ील्ड से एक यूज़र बनाएँ

डेटाबेस एक अकेली फ़ाइल है, `app.db`, जो पहली बार चलने पर बनती है।

## प्रोजेक्ट सेटअप

```bash
mkdir myapp
cd myapp
v init
```

`veb` और `db.sqlite` दोनों V के साथ आते हैं, इसलिए इंस्टॉल करने को कुछ नहीं। बनी हुई `v.mod` रखें और `main.v` बदल दें।

## डेटाबेस लेयर

V ORM structs को टेबल्स में बदल देता है। `@[primary; sql: serial]` `id` को
ऑटो-इंक्रीमेंटिंग प्राइमरी की बनाता है:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

एक पूरा प्रोग्राम जो टेबल बनाता, डालता, चुनता, अपडेट और
हटाता है - `:memory:` इसे फ़ाइलसिस्टम से बाहर रखता है:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

fn main() {
	mut db := sqlite.connect(':memory:')!
	sql db {
		create table User
	}!
	alice := User{ name: 'Alice', email: 'alice@example.com' }
	bob := User{ name: 'Bob', email: 'bob@example.com' }
	sql db {
		insert alice into User
	}!
	sql db {
		insert bob into User
	}!

	for u in sql db {
		select from User
	}! {
		println('${u.id} ${u.name} ${u.email}')
	}

	sql db {
		update User set name = 'Alicia' where id == 1
	}!
	one := sql db {
		select from User where id == 1
	}!
	println(one[0].name)

	sql db {
		delete from User where id == 2
	}!
	println(db.q_int('select count(*) from User')!)
}
```
```output
1 Alice alice@example.com
2 Bob bob@example.com
Alicia
1
```

तीन नियम याद रखें:

- `sql db { ... }` एक्सप्रेशन result लौटाता है; `!` एरर फैलाता है,
  `or { ... }` उसे संभालता है।
- `insert` वेरिएबल लेता है, struct लिटरल नहीं। पहले असाइन करें।
- `db.q_int('select ...')` कच्चे SQL का रास्ता है जब ORM काफ़ी न हो। यह भी result लौटाता है।

## वेब लेयर

Veb [अध्याय 15](ch15-veb-web-framework.md) में कवर है; छोटा संस्करण है
`veb.Context` एम्बेड करने वाला `Context` struct, साझा स्थिति रखने वाला `App` struct,
और राउट एट्रिब्यूट्स से एनोटेट मेथड्स:

```v no_run
import veb

struct Context {
	veb.Context
}

struct App {}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`veb.run` सर्वर शुरू करता है और कभी नहीं लौटता, इसलिए ये ब्लॉक
`v no_run` चिह्नित हैं: `v -check` इन्हें फिर भी कंपाइल करता है, लेकिन एक को चलाने पर
हमेशा के लिए ब्लॉक हो जाएगा।

context आर्ग्युमेंट `mut` होना चाहिए - रिस्पॉन्स मेथड उसके ज़रिए लिखते हैं -
और हैंडलर `veb.Result` लौटाता है, जो `ctx.text`, `ctx.json`
वगैरह बनाते हैं।

## दोनों को जोड़ना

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

## गहराई में जाना

**JSON वही struct है।** `ctx.json(users)` `[]User` स्लाइस को फ़ील्ड नामों को की बनाकर सीरियलाइज़ करता है, इसलिए API के लिए बना struct ही API का
डॉक्युमेंटेशन है।

**क्वेरी स्ट्रिंग्स एक मैप हैं।** `ctx.query` URL पैरामीटर्स रखता है -
`/search?q=v` से `ctx.query['q'] == 'v'` - जबकि `ctx.form` रिक्वेस्ट बॉडी रखता है। GET पर `form` की ओर न जाएँ।

**एरर्स रिस्पॉन्स हैं।** `ctx.request_error(msg)` 400 भेजता है,
`ctx.server_error(msg)` 500, और दोनों `veb.Result` लौटाते हैं ताकि हैंडलर उन्हें
`return` कर सके। जो हैंडलर `ctx.text` लौटाता है वह डिफ़ॉल्ट रूप से 200 का जवाब देता है।

**एक कनेक्शन, कई रिक्वेस्ट।** `App` हर रिक्वेस्ट में साझा है, और
`sqlite.DB` एक हैंडल है। इसे हर रिक्वेस्ट के बजाय `main` में एक बार खोलें, और
लिखाई छोटी रखें - SQLite एक बार में एक लेखक की अनुमति देता है।

**कच्चा SQL तेज़ औज़ार है।** ORM वैल्यूज़ को पैरामीटराइज़ करता है। यूज़र इनपुट से क्वेरी की स्ट्रिंग बनाना -
`db.exec("select * from User where name = '${name}'")
- SQL injection का तरीका है; यूज़र डेटा को SQL टेक्स्ट से बाहर रखें।

**HTML और फ़ाइलें सर्व करना।** `ctx.html('<h1>Users</h1>')` सीधे HTML भेजता है।
असली पेजों के लिए Veb `$tmpl` वाले V टेम्पलेट सपोर्ट करता है, जो अध्याय 15 में कवर हैं।
CSS और इमेजों की डायरेक्टरी
`app.mount_static_folder_at(dir, '/assets')` से माउंट की जा सकती है।

**इसे डिप्लॉय करना।** V वेब सर्वर एक अकेली बाइनरी है। इसे `-prod` से बनाएँ,
`app.db` किसी स्थायी वॉल्यूम पर रखें, और कंटेनरों व
क्रॉस बिल्ड्स के लिए [अध्याय 21](ch21-cross-compilation-and-deployment.md) पढ़ें।

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | कंपाइल एरर: `veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | कंपाइल एरर: `ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}` फिर `insert u into User` |
| `sqlite` result अनदेखा करना | कंपाइल एरर: कॉल result लौटाता है और उसे संभालना होगा | `!` या `or { ... }` जोड़ें |
| `create table` भूल जाना | V पैनिक: `no such table: user` | स्टार्टअप पर स्कीमा बनाएँ |
| GET पर `ctx.form` पढ़ना | कोई फ़ॉर्म डेटा सेट नहीं होता | URL के लिए `ctx.query` इस्तेमाल करें |
| हर रिक्वेस्ट पर DB खोलना | हर रिक्वेस्ट पर एक कनेक्शन, बिना साझा स्थिति | `App` में एक `sqlite.DB` |
| यूज़र इनपुट से SQL बनाना | SQL injection | ORM, या पैरामीटर्स इस्तेमाल करें |

## रेफरेंस

| हिस्सा | रूप |
|---|---|
| राउट | मेथड के ऊपर `@['/path']` |
| मेथड सहित राउट | `@['/path'; post]` |
| पाथ पैरामीटर | `@['/users/:id']`, हैंडलर आर्ग्युमेंट `id string` |
| ऐप | `veb.run[App, Context](mut app, port)` |
| टेक्स्ट / HTML / JSON | `ctx.text(s)`, `ctx.html(s)`, `ctx.json(v)` |
| एरर्स | `ctx.request_error(msg)`, `ctx.server_error(msg)` |
| रीडायरेक्ट | `ctx.redirect(url, typ: .see_other)` |
| फ़ॉर्म / क्वेरी | `ctx.form['name']`, `ctx.query['q']` |
| टेबल | `struct User { id int @[primary; sql: serial] ... }` |
| SQL ब्लॉक | `sql db { select from User where id == 1 }!` |
| कच्चा SQL | `db.exec(sql)!`, `db.q_int(sql)!` |

## एक्सरसाइज़

1. `GET /users/:id` जोड़ें जो एक यूज़र JSON के रूप में लौटाए, और id
   न होने पर 404 दे।
2. क्रिएट राउट में `email` फ़ॉर्म फ़ील्ड जोड़ें, और बिना `@` वाला एड्रेस
   `ctx.request_error` से रद्द करें।
3. यूज़र सूची को `ctx.html` से HTML टेबल के रूप में रेंडर करें, और पेज से JSON
   एंडपॉइंट लिंक करें।

अब आपने असली फ़ुल-स्टैक V प्रोग्राम बना लिया है: टाइप्ड डेटाबेस लेयर, वेब सर्वर, और API। अगले दो अध्याय इसे बाकी रास्ता पूरा कराते हैं - दूसरी मशीनों के लिए बाइनरी बनाना, और उन्हें तेज़ करना।
