# Reading Results and Queries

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
