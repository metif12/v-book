# Getting Started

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
