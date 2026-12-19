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

## In this chapter

- [Project Setup](ch20-01-project-setup.md)
- [The Database Layer](ch20-02-the-database-layer.md)
- [The Web Layer](ch20-03-the-web-layer.md)
- [Putting Them Together](ch20-04-putting-them-together.md)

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
