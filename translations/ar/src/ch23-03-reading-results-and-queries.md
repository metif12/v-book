# Reading Results and Queries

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
