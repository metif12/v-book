# अध्याय 23: ORM और डेटाबेस

ज़्यादातर प्रोग्राम आखिरकार कुछ न कुछ संग्रहीत करते हैं: एक यूज़र, एक ऑर्डर, एक नोट। आम
जवाब एक रिलेशनल डेटाबेस है, और V के साथ एक ORM (object-relational
mapping) आता है जो आपको V में ही क्वेरी लिखने देता है।

ORM **alpha स्थिति** में है: यह काम करता है, लेकिन मानें कि यह बदलेगा।

## ORM आपको क्या देता है

- कई SQL डेटाबेसों के लिए एक सिंटैक्स - आज SQLite, MySQL और Postgres।
- V में लिखी क्वेरी, जिन्हें कंपाइलर जाँचता है।
- पैरामीटरयुक्त क्वेरी, इसलिए यूज़र इनपुट SQL नहीं डाल सकता।
- नतीजे टाइप्ड structs के रूप में - हाथ से पंक्ति पार्स करने की ज़रूरत नहीं।

## कनेक्ट करना

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` उदाहरणों और टेस्टों के लिए बढ़िया है: प्रोग्राम खत्म होते ही डेटाबेस
गायब हो जाता है। असली एप्लिकेशन फ़ाइल इस्तेमाल करता है।

## एक struct एक टेबल है

हर फ़ील्ड एक कॉलम है, और struct का नाम टेबल का नाम है:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- इंटीजर टाइप की `id` नामक फ़ील्ड पहली होनी चाहिए; `@[primary; serial]`
  उसे ऑटो-इंक्रीमेंटिंग प्राइमरी की बनाता है।
- `?string` एक ऐसा कॉलम बनता है जो `NULL` हो सकता है।
- struct के ऊपर `@[table: 'customers']` टेबल का नाम बदल देता है (डिफ़ॉल्ट
  struct का नाम है, केस-संवेदी)।

## एक पूरा उदाहरण

```v
import db.sqlite

struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}

db := sqlite.connect(':memory:')!

sql db {
	create table Customer
}!

bob := Customer{
	name: 'Bob'
	nr_orders: 10
	country: 'uk'
}

sql db {
	insert bob into Customer
}!

println('inserted ${bob.name}')

sql db {
	update Customer set nr_orders = nr_orders + 1 where name == 'Bob'
}!

nr := sql db {
	select count from Customer
}!

println('customers: ${nr}')

uk := sql db {
	select from Customer where country == 'uk' && nr_orders > 0 order by id desc limit 10
}!

println('uk customers: ${uk.len}')

for c in uk {
	println('${c.id}: ${c.name}')
}

partial := sql db {
	select id, name from Customer
}!

println(partial)

sql db {
	delete from Customer where name == 'Bob'
}!

after := sql db {
	select from Customer
}!

println('after delete: ${after.len}')
```
```output
inserted Bob
customers: 1
uk customers: 1
1: Bob
[Customer{
    id: 1
    name: 'Bob'
    nr_orders: 0
    country: Option(none)
}]
after delete: 0
```

हर `sql db { ... }` ब्लॉक एक एक्सप्रेशन है। डेटाबेस एरर फैलाने के लिए `!` जोड़ें (या उसे
`or { ... }` से संभालें)।

## नतीजे पढ़ना

- `select from Customer` `[]Customer` लौटाता है - एक टाइप्ड ऐरे जिस पर आप लूप कर सकते हैं।
- `select count from Customer` एक `int` लौटाता है।
- `select id, name from Customer` फिर भी `[]Customer` लौटाता है; जो फ़ील्ड्स चुनी नहीं
  गईं वे अपनी ज़ीरो वैल्यू रखती हैं।
- Optional फ़ील्ड `Option(...)` में लिपटकर प्रिंट होती है - सेट वैल्यू के लिए `Option('uk')`।

## क्वेरी रेफरेंस

| स्टेटमेंट | उदाहरण |
|---|---|
| टेबल बनाना | `create table Customer` |
| एक पंक्ति डालना | `insert customer into Customer` |
| अपडेट | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| हटाना | `delete from Customer where name == 'Bob'` |
| सब चुनना | `select from Customer` |
| फ़िल्टर और सॉर्ट | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| गिनना | `select count from Customer` |
| कुछ कॉलम | `select id, name from Customer` |

शर्तें V ऑपरेटर्स इस्तेमाल करती हैं: `==`, `!=`, `<`, `>`, `&&`, `||`।

## गहराई में जाना

- ORM आपके ब्लॉक को कंपाइल टाइम पर SQL में बदलता है: struct पर जो फ़ील्ड नहीं है
  वह कंपाइल एरर है, रनटाइम वाला नहीं।
- पुराना फ़ंक्शन-कॉल API (`orm.new_query`, `QueryBuilder`) डेप्रिकेटेड है और
  2027-08-17 के बाद हटा दिया जाएगा; नए कोड के लिए `sql db { ... }` सिंटैक्स इस्तेमाल करें।
- रेफरेंस और ड्राइवरों की सूची `vlib/orm/` और `vlib/db/` में है।

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| `insert Customer{...} into Customer` | कंपाइल एरर: ORM insert को वेरिएबल चाहिए | पहले struct को वेरिएबल में असाइन करें |
| पहले कोई `id` फ़ील्ड नहीं | टेबल में वह प्राइमरी की नहीं जो ORM इस्तेमाल कर सके | `id int @[primary; serial]` से शुरू करें |
| `!` या `or` भूल जाना | कंपाइल एरर: क्वेरी result लौटाती है | `!` या `or { ... }` जोड़ें |
| `?string` को `string` मानना | यह एक option है | उसे `or { '' }` से खोलें या match करें |

## एक्सरसाइज़

1. title, author और year वाला `Book` मॉडल करें, उनमें से दो डालें और 2000 के बाद वाले चुनें।
2. एक `?string` फ़ील्ड जोड़ें और वे पंक्तियाँ प्रिंट करें जहाँ वह `none` है।
3. एक पंक्ति अपडेट करें और नए select से बदलाव दिखाएँ।

## अगला

[अध्याय 24: फ़ॉर्मल वेरिफ़िकेशन और V](ch24-formal-verification.md)
