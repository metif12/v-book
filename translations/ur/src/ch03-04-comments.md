# تبصرے

کوڈ ایک بار خود کو سمجھاتا ہے، اس شخص کو جو اسے لکھ رہا ہے۔ تبصرے اسے بعد میں دوبارہ سمجھاتے ہیں، اس شخص کو جو اسے بغیر سیاق و سباق کے پڑھتا ہے۔ V کا تبصرہ نحو بہت کم سے کم ہے، اور نیچے دیے گئے اصول وہی ہیں جن کی معیاری لائبریری پیروی کرتی ہے۔

## لائن تبصرے

`//` ایسا تبصرہ شروع کرتا ہے جو سطر کے آخر تک چلتا ہے:

```v
fn main() {
	// The discount applies to orders over the threshold.
	threshold := 100
	order := 120
	if order > threshold {
		println('Discount applies')
	}
}
```
```output
Discount applies
```

V میں کوئی بلاک تبصرہ نہیں۔ ایسا تبصرہ جو چار سطروں کا ہو، یہ اشارہ ہے کہ کوڈ کو نئے نام کی ضرورت ہے، یا وضاحت README میں ہونی چاہیے۔

## دستاویزاتی تبصرے

کسی اعلان کے بالکل اوپر رکھا گیا `//` تبصرہ اس کی دستاویز ہے۔ `v doc` اور `v missdoc` اسے پڑھتے ہیں، اور ہوور پر ایڈیٹرز یہی دکھاتے ہیں:

```v
// norm returns the Euclidean length of a point.
fn norm(x f64, y f64) f64 {
	return (x * x + y * y) ** 0.5
}

fn main() {
	println(norm(3, 4))
	assert norm(3, 4) == 5.0
}
```
```output
5.0
```

ڈاک تبصرے اس چیز کے نام سے شروع ہوتے ہیں جسے وہ دستاویز کرتے ہیں، تیسرے شخص، حال کے زمانے میں: "returns"، نہ کہ "Return"۔ وہ بتاتے ہیں کہ کالر کو کیا ملتا ہے، نہ کہ فنکشن اندر سے کیسے کام کرتا ہے۔

ایک ماڈیول کا ایک ہی دستاویزاتی تبصرہ ہوتا ہے، فائل کے اوپر، `module` لائن کے بعد:

```v
// Package shapes is this chapter's example, and it computes areas.
module main

// area returns the area of a circle of radius r.
fn area(r f64) f64 {
	return 3.14159 * r * r
}

fn main() {
	println('${area(2):.2f}')
}
```
```output
12.57
```

ماڈیول کا تبصرہ `module` لائن اور پہلے اعلان کے درمیان بیٹھتا ہے، اور کسی ایک فنکشن کے بجائے پورے ماڈیول کو بیان کرتا ہے۔

> **نوٹ**
> `module main` فائل میں `fn main` کے اوپر والا ڈاک تبصرہ خود پروگرام کی وضاحت ہے، اس لیے اسے ایک جملے تک رکھیں۔

## ادھورے کام کو نشان زد کرنا

`TODO` یا `FIXME` تبصرہ اگلے قاری کے لیے ایک نوٹ ہے، اور ایڈیٹرز اسے انڈر لائن کرتے ہیں:

```v
fn main() {
	// TODO: move this constant into the config module.
	limit := 50
	// FIXME: overflow for very large batches.
	mut total := 0
	for i in 1 .. limit {
		total += i
	}
	println(total)
}
```
```output
1225
```

انہیں اس لائن کے پاس رکھیں جسے وہ بیان کرتے ہیں، اور کوئی وجہ شامل کریں — "TODO: support negative widths (#42)" ایک کام ہے، "TODO" ایک سجاوٹ۔

## وہ تبصرے جو اپنی جگہ کے حقدار ہیں

مفید تبصرہ یہ بتاتا ہے کہ کیوں، کیونکہ کوڈ پہلے ہی بتا دیتا ہے کہ کیا:

```v
fn main() {
	// A retry delay that grows with the attempt keeps the service from
	// hammering a dependency that is already struggling.
	for attempt in 1 .. 5 {
		delay_ms := 100 * (1 << (attempt - 1))
		println('attempt ${attempt} waits ${delay_ms} ms')
	}
}
```
```output
attempt 1 waits 100 ms
attempt 2 waits 200 ms
attempt 3 waits 400 ms
attempt 4 waits 800 ms
```

اگلا قاری دیکھ سکتا ہے کہ تاخیر دگنی ہوتی ہے۔ وہ یہ نہیں دیکھ سکتا کہ یہ جان بوجھ کر ہے۔

## مشقیں

1. ایسا تبصرہ لیں جو کوڈ کو دوبارہ کہتا ہے (`i++ // increment i`) اور اسے حذف کر دیں۔ دہرائیں جب تک کوئی چیز کوڈ کو دوبارہ نہ کہے۔
2. اپنے پہلے لکھے گئے کسی فنکشن کے لیے ڈاک تبصرہ لکھیں، اسی انداز میں جس کی `v doc` توقع کرتا ہے۔
3. اپنے کسی ماڈیول پر `v doc` چلائیں اور جانچیں کہ ہر برآمد شدہ اعلان کا تبصرہ موجود ہے۔
