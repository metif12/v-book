# ہیلو، ورلڈ!

ہر V پروگرام کہیں سے شروع ہوتا ہے۔ یہ صفحہ پوری رسم ہے، مثال کے ذریعے -
نثر کے لیے [ہیلو، ورلڈ!](ch01-02-hello-world.md) دیکھیں۔

## سب سے چھوٹا پروگرام

```v
fn main() {
	println('Hello, World!')
}
```
```output
Hello, World!
```

`main` داخلی نقطہ ہے، اور `println` معیاری آؤٹ پٹ پر ایک سطر لکھتا ہے۔

## سطر میں قدریں

اسٹرنگ انٹرپولیشن سنگل کوٹس کے اندر `${...}` استعمال کرتی ہے:

```v
fn main() {
	name := 'V'
	println('Hello, ${name}!')
	println('2 + 3 = ${2 + 3}')
}
```
```output
Hello, V!
2 + 3 = 5
```

## تبصرے

```v
// A comment on its own line.
fn main() {
	/* A block comment
	   can span lines. */
	println('still runs') // and one at the end of a line
}
```
```output
still runs
```

## اسٹیٹمنٹس ترتیب سے چلتے ہیں

بریسز اسٹیٹمنٹس کو گروپ کرتے ہیں، کوئی سیمی کولن نہیں ہوتا، اور `main` انہیں اوپر سے
نیچے چلاتا ہے:

```v
fn main() {
	println('first')
	println('second')
}
```
```output
first
second
```

## اگلا

[متغیرات اور اقسام](by-example-02-variables-and-types.md) کے ساتھ جاری رکھیں، یا
پوری کہانی کے لیے [باب ۱: آغاز](ch01-getting-started.md) پڑھیں۔
