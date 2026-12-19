# Types and Exhaustiveness

enum اور `match` مل کر غائب کیس کو کمپائل خرابی بنا دیتے ہیں:

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

چوتھا ویریئنٹ شامل کریں اور یہ فنکشن کمپائل ہونا بند کر دیتا ہے جب تک ہر `match`
اسے نہ سنبھالے۔ یہ تعمیر سے ثبوت ہے: کمپائلر ادھورا پروگرام رد کر دیتا ہے۔

## null کے بجائے آپشنز

ٹائپ سسٹم غائب کیس کو سنبھالنا لازم کر دیتا ہے:

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

قدر استعمال کرنے کا کوئی طریقہ نہیں بغیر یہ طے کیے کہ `none` کا مطلب کیا ہے۔
