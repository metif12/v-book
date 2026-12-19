# The Project

```
wordcount/
  v.mod
  main.v
```

اس سائز کے ٹول کے لیے ایک فائل کافی ہے۔ `main.v` میں گنتی کی منطق،
دلیل پارسر اور `fn main` ہے؛ بعد میں اس کے ساتھ ایک ٹیسٹ فائل آتی ہے۔

## پروجیکٹ سیٹ اپ

`v init` ماڈیول فائل اور ایک hello-world `main.v` بناتا ہے:

```bash
mkdir wordcount
cd wordcount
v init
```

یہ پروجیکٹ کے نام والا `v.mod`، اور ایک `main.v` لکھتا ہے جو
`Hello World!` پرنٹ کرتا ہے۔ اب سے ہم `main.v` کو اپنے کوڈ سے بدلیں گے اور اسے
`v run .` سے چلائیں گے۔
