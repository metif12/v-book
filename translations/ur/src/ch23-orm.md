# باب ۲۳: ORM اور ڈیٹا بیسز

زیادہ تر پروگرام بالآخر کچھ نہ کچھ محفوظ کرتے ہیں: ایک صارف، ایک آرڈر، ایک نوٹ۔ عام
جواب ریلیشنل ڈیٹا بیس ہوتا ہے، اور V میں ایک ORM (object-relational
mapping) آتا ہے جو آپ کو V میں ہی کوئریز لکھنے دیتا ہے۔

ORM **الفا حالت** میں ہے: یہ کام کرتا ہے، لیکن توقع رکھیں کہ بدلے گا۔

## ORM آپ کو کیا دیتا ہے

- کئی SQL ڈیٹا بیسز کے لیے ایک ہی نحو - آج SQLite، MySQL اور Postgres۔
- V میں لکھی کوئریز، جو کمپائلر جانچتا ہے۔
- پیرامیٹرائزڈ کوئریز، اس لیے صارف کا ان پٹ SQL انجیکٹ نہیں کر سکتا۔
- نتائج ٹائپ شدہ structs کے طور پر - کوئی دستی قطار پارسنگ نہیں۔

## کنیکٹ کرنا

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` مثالیوں اور ٹیسٹس کے لیے بہترین ہے: پروگرام ختم ہونے پر ڈیٹا بیس غائب ہو جاتا ہے۔ حقیقی ایپلیکیشن فائل استعمال کرتی ہے۔

## struct ہی جدول ہے

ہر فیلڈ ایک کالم ہے، اور struct کا نام جدول کا نام:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- انٹیجر ٹائپ کی `id` نامی فیلڈ پہلی ہونی چاہیے؛ `@[primary; serial]`
  اسے خود بڑھنے والی پرائمری کلید بناتا ہے۔
- `?string` ایسا کالم بنتا ہے جو `NULL` ہو سکتا ہے۔
- struct کے اوپر `@[table: 'customers']` جدول کا نام بدل دیتا ہے (ڈیفالٹ
  struct کا نام ہے، حروف کے فرق کے ساتھ)۔

## ایک مکمل مثال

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

ہر `sql db { ... }` بلاک ایک اظہار ہے۔ ڈیٹا بیس کی خرابی آگے بھیجنے کے لیے `!` لگائیں (یا اسے `or { ... }` سے سنبھالیں)۔

## نتائج پڑھنا

- `select from Customer`، `[]Customer` واپس کرتا ہے - ٹائپ شدہ ارے جس پر لوپ کر سکتے ہیں۔
- `select count from Customer` ایک `int` واپس کرتا ہے۔
- `select id, name from Customer` پھر بھی `[]Customer` واپس کرتا ہے؛ جو فیلڈز منتخب نہیں کیں وہ اپنی صفر قدریں رکھتی ہیں۔
- اختیاری فیلڈ `Option(...)` میں لپٹی پرنٹ ہوتی ہے - سیٹ قدر کے لیے `Option('uk')`۔

## کوئری حوالہ

| اسٹیٹمنٹ | مثال |
|---|---|
| جدول بنائیں | `create table Customer` |
| قطار داخل کریں | `insert customer into Customer` |
| اپ ڈیٹ | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| حذف | `delete from Customer where name == 'Bob'` |
| سب منتخب کریں | `select from Customer` |
| فلٹر اور ترتیب | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| گنتی | `select count from Customer` |
| کچھ کالم | `select id, name from Customer` |

شرائط V آپریٹرز استعمال کرتی ہیں: `==`، `!=`، `<`، `>`، `&&`، `||`۔

## گہرا جائزہ

- ORM آپ کے بلاک کو کمپائل ٹائم پر SQL میں بدلتا ہے: ایسا فیلڈ نام جو struct پر
  موجود نہ ہو، رن ٹائم کے بجائے کمپائل خرابی ہے۔
- پرانا فنکشن کال API (`orm.new_query`، `QueryBuilder`) ڈیپریکیٹ ہے اور
  2027-08-17 کے بعد ہٹا دیا جائے گا؛ نئے کوڈ کے لیے `sql db { ... }` نحو استعمال کریں۔
- حوالہ اور ڈرائیور فہرست `vlib/orm/` اور `vlib/db/` میں ہے۔

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| `insert Customer{...} into Customer` | کمپائل خرابی: ORM insert متغیر چاہتا ہے | پہلے struct کو متغیر میں اسمائن کریں |
| پہلے `id` فیلڈ نہ ہونا | جدول کے پاس کوئی پرائمری کلید نہیں جو ORM استعمال کر سکے | `id int @[primary; serial]` سے شروع کریں |
| `!` یا `or` بھول جانا | کمپائل خرابی: کوئری رزلٹ واپس کرتی ہے | `!` یا `or { ... }` شامل کریں |
| `?string` کو `string` سمجھنا | یہ ایک آپشن ہے | اسے `or { '' }` سے کھولیں یا match کریں |

## مشقیں

1. تین فیلڈز والا `Book` ماڈل بنائیں: عنوان، مصنف اور سال، اس کے دو اندراج کریں اور 2000 کے بعد والے منتخب کریں۔
2. ایک `?string` فیلڈ شامل کریں اور وہ قطاریں پرنٹ کریں جہاں وہ `none` ہے۔
3. ایک قطار اپ ڈیٹ کریں اور نئی select سے تبدیلی دکھائیں۔

## اگلا

[باب ۲۴: رسمی تصدیق اور V](ch24-formal-verification.md)
