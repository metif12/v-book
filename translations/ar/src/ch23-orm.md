# الفصل 23: ORM وقواعد البيانات

معظم البرامج تخزّن شيئاً في النهاية: مستخدماً، أو طلباً، أو ملاحظة. الجواب المعتاد
قاعدة بيانات علائقية، وتأتي V مع ORM (object-relational
mapping) يتيح كتابة الاستعلامات بـ V نفسها.

الـ ORM في **حالة alpha**: يعمل، لكن توقّع أن يتغير.

## ما يمنحك الـ ORM

- بناء جملة واحد لعدة قواعد بيانات SQL - SQLite وMySQL وPostgres اليوم.
- استعلامات مكتوبة بـ V، يفحصها المصرِّف.
- استعلامات بمعاملات، فلا تستطيع مدخلات المستخدم حقن SQL.
- نتائج كـ structs مكتوبة الأنواع - بلا تحليل صفوف يدوي.

## الاتصال

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` مثالي للأمثلة والاختبارات: تختفي قاعدة البيانات عند
انتهاء البرنامج. التطبيق الحقيقي يستخدم ملفاً.

## الـ struct جدول

كل حقل عمود، واسم الـ struct اسم الجدول:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- الحقل المسمّى `id` من نوع صحيح يجب أن يكون الحقل الأول؛ و`@[primary; serial]`
  يجعله المفتاح الأساسي المتزايد تلقائياً.
- `?string` يصبح عموداً يمكن أن يكون `NULL`.
- `@[table: 'customers']` فوق الـ struct يعيد تسمية الجدول (الافتراضي هو
  اسم الـ struct، حساس لحالة الأحرف).

## مثال كامل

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

كل بلوك `sql db { ... }` تعبير. أضف `!` لتمرير خطأ قاعدة
البيانات (أو عالجه بـ `or { ... }`).

## قراءة النتائج

- `select from Customer` يعيد `[]Customer` - مصفوفة مكتوبة النوع يمكنك المرور عليها.
- `select count from Customer` يعيد `int`.
- `select id, name from Customer` ما زال يعيد `[]Customer`؛ والحقول التي لم
  تخترها تحتفظ بقيمها الصفرية.
- الحقل الاختياري يُطبع ملفوفاً في `Option(...)` - `Option('uk')` لقيمة مضبوطة.

## مرجع الاستعلامات

| العبارة | المثال |
|---|---|
| أنشئ جدولاً | `create table Customer` |
| أدرج صفاً | `insert customer into Customer` |
| حدّث | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| احذف | `delete from Customer where name == 'Bob'` |
| اختر الكل | `select from Customer` |
| صفِّ ورتّب | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| عُدّ | `select count from Customer` |
| بعض الأعمدة | `select id, name from Customer` |

الشروط تستخدم معاملات V: `==`، `!=`، `<`، `>`، `&&`، `||`.

## التعمق أكثر

- يحوّل الـ ORM بلوكك إلى SQL وقت التصريف: اسم حقل غير
  موجود على الـ struct خطأ تصريف، لا خطأ وقت تشغيل.
- واجهة استدعاء الدوال القديمة (`orm.new_query`، `QueryBuilder`) مهملة و
  ستُزال بعد 2027-08-17؛ استخدم صيغة `sql db { ... }` للكود الجديد.
- المرجع وقائمة السائقين في `vlib/orm/` و `vlib/db/`.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `insert Customer{...} into Customer` | خطأ تصريف: ORM insert requires a variable | أسند الـ struct إلى متغير أولاً |
| لا حقل `id` أولاً | الجدول بلا مفتاح أساسي يمكن للـ ORM استخدامه | ابدأ بـ `id int @[primary; serial]` |
| نسيان `!` أو `or` | خطأ تصريف: الاستعلام يعيد نتيجة | أضف `!` أو `or { ... }` |
| معاملة `?string` كـ `string` | إنه option | فُكّها بـ `or { '' }` أو match |

## تمارين

1. موذج `Book` بعنوان ومؤلف وسنة، أدرج كتابين واختر الذين بعد 2000.
2. أضف حقلاً `?string` واطبع الصفوف التي تكون فيه `none`.
3. حدّث صفاً وأظهر التغيير باستعلام جديد.

## التالي

[الفصل 24: التحقق الشكلي و V](ch24-formal-verification.md)
