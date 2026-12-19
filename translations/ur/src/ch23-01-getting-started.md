# Getting Started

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
