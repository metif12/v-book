# مرحباً، عالم!

كل برنامج V يبدأ من مكان ما. هذه الصفحة هي الطقس كله، بالمثال -
راجع [مرحباً، عالم!](ch01-02-hello-world.md) للنص الشرحي.

## أصغر برنامج

```v
fn main() {
	println('Hello, World!')
}
```
```output
Hello, World!
```

`main` هي نقطة الدخول، و`println` يكتب سطراً واحداً إلى المخرجات القياسية.

## القيم داخل السطر

استبدال النصوص (string interpolation) يستخدم `${...}` داخل علامات الاقتباس المفردة:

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

## التعليقات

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

## تُنفَّذ العبارات بالترتيب

الأقواس المعقوفة تجمع العبارات، ولا توجد فواصل منقوطة، و`main` ينفّذها من الأعلى
إلى الأسفل:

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

## التالي

تابع مع [المتغيرات والأنواع](by-example-02-variables-and-types.md)، أو اقرأ
[الفصل 1: البداية](ch01-getting-started.md) للقصة الكاملة.
